# Decision log (ADRs)

How to use:
- **Accepted** decisions must be followed. To change one, add a new ADR with status `Accepted` that says `Supersedes ADR-x`, and mark the old one `Superseded by ADR-y`.
- **Open** decisions must not be assumed. Write code that works either way, or ask.
- Keep entries short: context, decision, consequences.
- Next free number: **ADR-037**. Next open question: **Q-15**.

---

## ADR-001 — Product scope: multi-business platform, hospital as a module
**Status:** Accepted
**Context:** Target is any business with a queue; hospitals need extra features.
**Decision:** One platform, multi-tenant. `businesses.modules` switches features (queue, appointments, triage, beds). Launch simple businesses first, hospital module in phase 3.
**Consequences:** Hospital-specific code must be behind module checks; core queue must not depend on triage/beds.

## ADR-002 — One Flutter codebase for all clients
**Status:** Accepted
**Decision:** Customer app, staff/owner app, admin web and waiting-room display are one Flutter project. Role decides which screens a user sees. (May later split into flavors/entry points; that would be a new ADR.)
**Consequences:** Router has role-based guards. Web build must stay working.

## ADR-003 — PostgreSQL as the database
**Status:** Accepted
**Context:** NFR-2 needs transactions, row locks, unique and partial unique indexes. Both backend options under consideration (Supabase, custom) use Postgres.
**Decision:** PostgreSQL. Consistency rules are enforced by DB constraints, not only app code. Firebase/Firestore is **rejected** for the core data (no row locks / partial unique indexes; harder reporting).
**Consequences:** Schema in ARCHITECTURE.md is the reference. Schema changes go through migrations.

## ADR-004 — Backend platform
**Status:** **Decided 2026-12-11: custom backend on Serverpod (Dart), see ADR-042.** The options below are kept for the record.
**Options:**

| | A. Supabase | B. Custom (ASP.NET Core + Postgres) |
|---|---|---|
| Speed to MVP | Fastest: auth, DB, realtime, storage built in | Slower: build auth, realtime (SignalR), admin, deploy |
| Critical ops | Postgres functions (`plpgsql`) called via RPC | C# services with EF Core / Dapper transactions |
| Tenancy | Row Level Security policies | Middleware + repository filters |
| Realtime | Supabase Realtime (broadcast / Postgres changes) | SignalR (or WebSockets) |
| Phone OTP | Built in, needs an SMS provider (e.g. Twilio, or a local Pakistani gateway if supported) | Any SMS provider you integrate |
| Control / complexity later | Business logic split between SQL functions and Edge Functions; harder to unit-test SQL | Full control, normal unit tests, easier complex logic |
| Lock-in | Low for data (plain Postgres, can migrate); medium for auth/realtime | None |
| Cost at start | Low (managed) | Hosting + ops time |

**Recommendation (not decided):** Supabase for launch speed, with all critical logic in versioned SQL migrations/functions, so a move to a custom backend later only replaces the API layer, not the data. Pick B if the team is stronger in C# than SQL, or if heavy custom logic / integrations (hospital systems) are expected early.
**Also check before deciding:** data region / latency to Pakistan, SMS-OTP delivery to Pakistani numbers, and any data-residency rule for health data.
**Until decided:** Flutter code stays backend-agnostic (ADR-006).

## ADR-005 — Flutter state management and routing
**Status:** Accepted
**Decision:** Riverpod (flutter_riverpod 3.x) for state and DI; go_router for navigation. No Riverpod code generation for now (see ADR-018).

## ADR-006 — Feature-first clean architecture, backend behind interfaces
**Status:** Accepted
**Decision:** `lib/features/<feature>/{data,domain,presentation}`. `domain/` is pure Dart with repository interfaces. Only `data/` may import a backend SDK or HTTP client.
**Consequences:** ADR-004 can be decided without rewriting UI. Use fakes of repositories for widget tests and for building UI before the backend exists.

## ADR-007 — Server is the source of truth for order, tokens and beds
**Status:** Accepted
**Decision:** Clients never compute who is next, never assign token numbers, never set bed status locally. Realtime events mean "refetch", not "apply this diff".
**Consequences:** Simple, consistent clients; slight extra reads (acceptable).

## ADR-008 — Concurrency strategy
**Status:** Accepted
**Decision:**
- Token numbers: per-branch per-day counter row incremented in the same transaction as the ticket insert + unique index `(branch_id, service_date, token_no)`.
- Call next: lock counter row; pick ticket with `FOR UPDATE SKIP LOCKED`.
- Bed assign: conditional `UPDATE … WHERE status IN ('AVAILABLE','RESERVED')` + partial unique indexes on open allocations.
- One active ticket per customer per business: partial unique index.
**Consequences:** Must have concurrency tests (ARCHITECTURE.md §6).

## ADR-009 — Idempotent mutations
**Status:** Accepted
**Decision:** Every mutating call carries a client-generated UUID `idempotency_key`; server returns the stored result on repeat (kept 24 h).
**Consequences:** Staff app can safely retry and queue actions offline (NFR-7).

## ADR-010 — Triage is set by staff only
**Status:** Accepted
**Decision:** Priority 1–5, default 3 for everyone. Only staff can change it. Customers may set `urgent_flag`, which only alerts staff. App shows "not an emergency service".
**Consequences:** Legal/safety: the platform never decides medical priority.

## ADR-011 — Ticket states and check-in rule
**Status:** Accepted
**Decision:** States and transitions exactly as FLOW.md §2. Remote joins and walk-ins start in `WAITING`. Appointments start in `BOOKED` and move to `WAITING` on check-in. Branch setting `require_check_in` (phase 2) makes only checked-in tickets callable.

## ADR-012 — Time and "today"
**Status:** Accepted
**Decision:** Store UTC `timestamptz`. Each branch has an IANA `timezone` (default `Asia/Karachi`). `service_date` and token reset use branch-local date.

## ADR-013 — Privacy defaults
**Status:** Accepted
**Decision:** No diagnosis or medical notes stored. Public display and other customers see token numbers only. Realtime payloads carry no personal data. Account deletion supported. Hospital data reads are audit-logged.

## ADR-014 — Localisation
**Status:** Accepted
**Decision:** Flutter `gen_l10n` with ARB files, English + Urdu from the start (strings in ARB even in phase 1; Urdu translation can land in phase 2). Layouts must work RTL.

## ADR-015 — Push notifications via FCM
**Status:** Accepted
**Decision:** Firebase Cloud Messaging for Android, iOS and web push, regardless of backend choice. SMS fallback is phase 4.

## ADR-016 — Shared domain lives in `lib/core/domain/`
**Status:** Accepted
**Context:** Ticket, Branch, Service, Counter and the state machines are used by booking, queue, staff console, triage and display.
**Decision:** Shared entities, enums, state machines and queue rules live in `lib/core/domain/` (pure Dart). Feature `domain/` folders hold only that feature's repository interface and feature-specific types.

## ADR-017 — `SKIPPED` is an action, not a stored ticket status
**Status:** Accepted (refines ADR-011)
**Context:** The original design listed SKIPPED as a state that immediately returns to WAITING.
**Decision:** No `SKIPPED` status value. `skip` moves CALLED → WAITING and is recorded in `ticket_events.action`. Reports count skips from events.

## ADR-018 — Riverpod without code generation; fake backend until ADR-004
**Status:** Accepted
**Decision:** Hand-written providers (`Provider`, `NotifierProvider`, `AsyncNotifierProvider`, `FutureProvider`, `StreamProvider`); no build_runner yet. `lib/core/fake_backend/FakeBackend` implements all repository interfaces in memory so UI and tests can be built now. It mirrors the server rules but is single-threaded, so it is **not** a reference for server-side locking.
**Consequences:** When the real backend lands, keep `FakeBackend` for widget tests and offline demo; delete `fake_backend_provider.dart` usage from `data/` providers.

## ADR-019 — Riverpod retry only for network errors
**Status:** Accepted
**Context:** Riverpod 3 retries any failing provider by default, which would re-send FORBIDDEN / NOT_FOUND calls forever.
**Decision:** `ProviderScope(retry: appRetry)` (`lib/app/retry_policy.dart`): retry only `AppFailure(NETWORK)`, up to 5 times with exponential backoff. Real backend data sources must map transport errors to `AppErrorCode.network`.

## ADR-020 — Where idempotency keys are created
**Status:** Accepted (refines ADR-009)
**Decision:** The presentation layer creates the key once per **user intent**: per service on the branch page (reused until success or a definite failure), once per walk-in dialog, once per leave confirmation, and per tap for staff actions (buttons disable while a call runs). The data layer reuses the same key for automatic retries.

## ADR-021 — What "open" means for joining
**Status:** Accepted
**Decision:** Customers can join remotely only while the branch is open: inside that weekday's hours, not during a break, not on a holiday (branch-local time, ADR-012). Staff can still add walk-ins at any time. Closing time is exclusive (21:00 means the last join is 20:59). Rules live in `lib/core/domain/schedule.dart` with tests.
**Consequences:** Branch page shows "Closed now" and disables Join. Per-counter schedules (FR-5 "per provider") are not modelled yet; when added, they should affect estimates and which counters can call, not whether the branch accepts joins.

## ADR-022 — Business lifecycle and setup while pending
**Status:** Accepted
**Decision:** Any signed-in user can register a business. It starts `PENDING` with one branch and default hours (Mon–Sat 09:00–21:00); the registrant becomes `business_admin`. While pending or suspended the business is hidden from search and joins fail with `BUSINESS_NOT_APPROVED`, but its admin can fully set it up and use the staff console. Platform admin approves, suspends, or re-approves. Modules come from `defaultModulesFor(type)`.
**Consequences:** One branch per business until multi-branch (phase 4).

## ADR-023 — Staff invites are by phone; memberships are derived
**Status:** Accepted
**Decision:** `staff_members` rows are keyed by phone, so an admin can invite someone who hasn't signed up. On sign-in, memberships are computed from those rows (no separate accept step for now). Roles: `business_admin` (setup + console) and `staff` (console only). A business must always keep at least one admin (`LAST_ADMIN`). Session is re-read after registration (`SessionController.refresh`) so guards update.
**Consequences:** Real schema: `staff_members(phone, user_id NULL, business_id, branch_id NULL, role)`, with `user_id` filled when the phone signs in. Consider an explicit accept step + SMS invite later (Q-6).

## ADR-024 — Check-in keeps your place; daily rotating code
**Status:** Accepted (refines FLOW §3)
**Context:** The original design ordered check-in branches by check-in time, which would make remote joining pointless.
**Decision:** With `require_check_in`, tickets keep their original `queue_entered_at` place but are **skipped by call next until checked in**. "People ahead" counts only callable tickets. Check-in proves presence with a per-branch code that **rotates daily** (6 chars, no 0/O/1/I), shown as a QR (`queue:checkin:<branchId>:<code>`) and as text on the waiting-room screen. Customers scan (Android/iOS/macOS) or type it; staff can check anyone in manually.
**Consequences:** A branch with check-in on but no screen relies on staff check-in. Risk: people join very early to hold a place — mitigate later with a max-ahead window if pilots show abuse (Q-7).

## ADR-025 — No-show job and repeat no-show block
**Status:** Accepted
**Decision:** A CALLED ticket becomes NO_SHOW when `now >= called_at + branch.no_show_minutes` (default 10, allowed 1–120). The server runs this as a **scheduled job every minute** (fake: lazy sweep before reads + 15 s timer). A customer with **3 no-shows at one business in 30 days** gets `TOO_MANY_NO_SHOWS` on remote join there; staff can still add them as walk-ins.

## ADR-026 — Waiting-room screen auth and language setting
**Status:** Accepted
**Decision:** The display route runs signed out and is authorised by a per-branch **display token** in the URL (admin can copy/rotate it). It only ever returns token numbers, counter names, counts and the check-in QR. The UI language is a **device-local** setting (`shared_preferences`), `null` = follow the device; not synced to the user profile yet (`users.language` exists for SMS/push language later).

## ADR-027 — Appointment model
**Status:** Accepted
**Decision:**
- Per service: `allows_appointments`, `slot_minutes` (default = avg minutes), `slot_capacity` (default 1). Requires the business `appointments` module.
- Slots are back-to-back from opening time, must fit inside hours, never overlap a break, none on holidays/closed days. Window: today + 13 days. Lead time: a slot must start ≥ 15 min from now (rules in `lib/core/domain/appointments.dart`).
- Booking creates a `BOOKED` ticket with the **token of the slot's day**. It counts as the customer's one active ticket at that business (FR-12) and is subject to the no-show block.
- Reschedule: only `BOOKED`, only to a bookable slot of the same service, not within 15 min of the current slot. Same day keeps the token; a new day assigns a new one.
- On the day, the server job moves `BOOKED → WAITING` **30 min before the slot** with `queue_entered_at = slot_time`; it is called first once the slot is due (FLOW §3). Customers can also check in early on the day (`TOO_EARLY` on other days).
- At a check-in branch, an appointment not checked in by `slot + no_show_minutes` becomes `NO_SHOW`. To support this, `WAITING → NO_SHOW` and `BOOKED → NO_SHOW` are now valid transitions (staff can also mark someone who left).
**Consequences:** One shared calendar per service, not per doctor/chair yet (Q-8).

## ADR-028 — Report definitions
**Status:** Accepted
**Decision:** Reports are computed per branch over tickets whose `service_date` is in an inclusive range of at most 92 days (`lib/core/domain/reports.dart` is the reference; the server may run equivalent SQL over `tickets`/`ticket_events`).
- **Served** = COMPLETED. **No-show rate** = no-shows ÷ (served + no-shows).
- **Wait** = `called_at − queue_entered_at` for tickets that were called (an appointment called before its slot counts as 0).
- **Service time** = `completed_at − started_at` for COMPLETED.
- **Arrivals by hour** = tickets by the branch-local hour of `queue_entered_at`.
- Business admins only. Charts are plain Flutter widgets with validated colours, tooltips and a table view.
**Consequences:** Bed occupancy is added with the hospital module (phase 3).

## ADR-029 — Hospital module rules (triage and beds)
**Status:** Accepted
**Decision:**
- **Module gates:** `setPriority` and the patient urgent flag need the `triage` module; anything bed-related needs `beds` (`FORBIDDEN` otherwise). Hospitals get both by default.
- **Triage:** only active tickets; levels 1–5 labelled Resuscitation, Emergent, Urgent, Less urgent, Non-urgent. Shown to staff as T1–T5 chips (text, not colour alone). Patients never see their level.
- **Urgent flag:** a patient can raise it once per ticket; it alerts staff (icon on the console) and never changes order (ADR-010).
- **Bed permissions:** any staff of the business can *view* the board; `business_admin` or staff with `can_manage_beds` can change bed status; only admins add wards/beds. Bed labels are unique per branch (case-insensitive).
- **Who can be admitted:** today's tickets at that branch that are active or COMPLETED and have no open stay. One open stay per bed and per ticket (FLOW §5.3).
- **Transfer** closes the old stay (old bed → CLEANING) and opens a new one on an AVAILABLE/RESERVED bed in the same branch; otherwise `BED_TAKEN`.
**Consequences:** Admissions are tied to a day's ticket; long stays survive day rollover because Q-3's default must exempt admitted patients.

## ADR-030 — Bed waitlist, holds and occupancy
**Status:** Accepted
**Decision:**
- One active waitlist entry per patient (one ward). Order = the ticket's **live** triage level, then time added; re-triage reorders instantly.
- Whenever a bed becomes AVAILABLE (cleaned, back in service, hold released, patient added), the server **holds** it (RESERVED) for the first WAITING patient of that ward (`OFFERED`). Beds are picked in label order.
- A RESERVED bed can only be assigned to the patient it is held for (`BED_TAKEN` otherwise). Staff can also hold a bed manually for any admissible patient (one hold per patient).
- **Release hold** takes a waitlisted patient off the list (they no longer need it) and offers the bed to the next one. Removing a patient from the list does the same. A patient whose ticket is cancelled / no-show leaves the list automatically.
- When a patient is admitted anywhere, their waitlist entry is done and any other bed held for them is released (and re-offered).
- No automatic hold expiry yet (Q-9).
- **Occupancy** = occupied bed-time ÷ (current bed count × elapsed time in range, up to now). Admissions = stays started in range; average stay = stays ended in range.

## ADR-031 — Product scope and business model (from strategy review)
**Status:** Accepted (direction chosen by the founder; see STRATEGY.md)
**Decision:**
- **Platform scope:** multi-industry, business SaaS **and** consumer experience, **global-ready** from day one (time zones, currencies, phone formats, languages, data-protection controls). One shared core with industry configurations, never separate apps per industry.
- **Business model:** B2B subscription (Free / Starter / Professional / Business-Enterprise) plus usage-based SMS/WhatsApp credits. Consumers never pay to join a queue.
- **No install required** for customers: web ticket, QR and messaging links are first-class (FR-25–27).
- **Discovery is opt-in** per business (FR-35); every business also gets a private public link.
- Redis/cache is never the source of truth; PostgreSQL is (already ADR-003, ADR-007).
**Consequences:** Pilot-readiness work (ROADMAP "Pilot readiness") comes before Phase 4 extras. Go-to-market still focuses on one segment and city (S-1).

## ADR-032 — No-install customer flow (public page + guest ticket)
**Status:** Accepted (answers Q-13 for queue joins)
**Decision:**
- Every business has a unique **link name** (`slug`: 3–40 chars, `a-z 0-9 -`, generated from the name at registration, editable by admins; `SLUG_TAKEN` on clash). Public page: `/b/<slug>` — works signed out, only for APPROVED businesses (`NOT_FOUND` otherwise), even when not listed in search (FR-35).
- **Guest join** (signed out): name (required, ≤ 60) + optional phone. Creates a normal ticket with `source = WEB`, `walk_in_name`, `walk_in_phone`, plus a random **access token**. The ticket page `/t/<id>?k=<token>` is the only key (bookmark/share; WhatsApp/SMS will send it later). Wrong token → `FORBIDDEN`.
- Limits: with a phone, one active ticket per phone per business and the 3-no-shows rule apply by phone; without a phone, only the queue size limit applies. Opening hours are enforced like app joins.
- Guests can view position, leave, and check in with the branch code; they cannot book appointments or flag urgent (sign-in needed).
- Signed-in users on the public page join as their account (normal app ticket).
- Tickets now record **source** (`APP`, `WEB`, `STAFF`). Reports count STAFF as walk-ins and APP/WEB as online joins.
- Shareable links use `PUBLIC_BASE_URL` (`--dart-define`), falling back to the web origin.
**Consequences:** Real backend: store a **hash** of the access token, rate-limit guest joins per IP/phone, and consider a CAPTCHA if abused. SEO for public pages may later need a small server-rendered site (Q-10).

## ADR-033 — Per-staff queues and assignment modes
**Status:** Accepted (default answer to S-3; revisit after pilots)
**Decision:**
- Counters double as "staff members" for choosing (a chair, a doctor's room). A ticket may carry `preferred_counter_id`; only that counter can call it. `null` = anyone.
- **Customers may choose** only when the branch enables `customer_chooses_staff` (default off). Staff can always put a walk-in in a specific line. Choosing shows each counter's own estimate (`people that counter would serve before you × avg ÷ 1`) next to "Anyone available".
- **Assignment mode per branch** (`manual` default, `auto`):
  - manual: staff press *Call next* (next candidate for *their* counter) or *Call to my counter* on a specific waiting customer (`WRONG_COUNTER` if they asked for someone else, `NOT_CHECKED_IN` when required).
  - auto: after any queue change, every open idle counter (by name) is given its next candidate immediately. Skip in auto mode moves the ticket to the **back of the line** (otherwise the free counter would take it again); manual mode keeps Q-2's default.
- Call order rules (FLOW §3) are unchanged; preference only filters candidates.
**Consequences:** Estimates for "anyone" still use all open counters (FR-30 will refine). Real server: run auto-assignment inside the same transaction/lock as the triggering change, or as a short follow-up job per branch.

## ADR-034 — Wait estimates by line simulation, and measuring them
**Status:** Accepted (supersedes the formula in FLOW §4 for open branches; answers Q-5 and Q-14)
**Decision:**
- Estimates come from a **deterministic simulation** (`lib/core/domain/eta.dart`): each open counter has a time until free (remaining part of its current customer); callable tickets ahead are given, in call order, to the earliest-free counter that offers their service and matches their preferred counter; each takes its service's rolling average × the counter's **speed** (last 20 actual ÷ expected, ≥ 5 samples, clamped 0.5–2.0). The target's start time is the wait, shown as ±20 % whole minutes.
- When no open counter can serve the ticket, fall back to the old formula (and the UI says "No counter open").
- The range shown at join is **stored on the ticket** (`eta_min_at_join`, `eta_max_at_join`). Reports show the share of called customers whose real wait fell inside it (±0.5 min) and the mean absolute error vs its middle.
- Search shows each business's shortest "join now" estimate across its services; closed / no open counter → none. "Shortest wait first" sorts by the top of the range (display order only; never the queue order).
- No machine learning until the simulation's measured error says it's needed (STRATEGY §7).
**Consequences:** Real server must run the same simulation (or call the same rules) to keep app, web and reports consistent; cost is O(line × counters) per estimate, fine for branch-sized lines.

## ADR-035 — Business analytics definitions (extends ADR-028)
**Status:** Accepted
**Decision:**
- **Revenue** = service price × COMPLETED tickets, per service, per counter and total. Prices are in the business currency (Rs today; per-business currency when going international).
- **Left without service** = tickets that entered the line (`queue_entered_at` set) and ended CANCELLED before being called, or NO_SHOW. Cancelled appointments that never joined the line don't count. **Walk-away rate** = left ÷ (served + left). Also shown: average time those who cancelled had waited.
- **Staff table** (per counter = staff member, ADR-033): served, average service time, **speed** = mean actual ÷ expected (service `avg_minutes`), shown as "x % faster/slower" (±3 % = "Average"), no-shows called to that counter, revenue.
- Business admins only; same ranges as ADR-028.
**Consequences:** Staff speed here is the report view of the same ratio the ETA uses (ADR-034). Speed is for coaching and staffing, not for ranking customers.

## ADR-036 — Visual design system (from the Stitch designs)
**Status:** Accepted
**Decision:** Screens follow the Stitch designs (prompts in `docs/design/STITCH_PROMPTS.md`). Shared pieces live in `lib/app/theme.dart`: `AppColors` (deep teal primary `#2E6B63`, amber accent, light page `#F5F7FA`), card radius 16, button radius 12, `Pill`, `AppLogo`; `LanguageToggle` (EN | اردو) in `lib/app/language_button.dart`. Big bold token numbers; status always icon/label + colour.
Design elements without real data are adapted, not faked: no photos/ratings until FR-33 (branded banner instead), no promised token number before joining (server assigns, ADR-007), no "NADRA verified" claims, counters stand in for named staff (ADR-033).
Layout rules learned: on phones every row of pills/actions must wrap or flex (Urdu text is longer); keep primary actions reachable without scrolling (login step 2 replaces step 1; branch page has a fixed bottom bar).
Business screens share `StaffShell` (`lib/features/staff_console/presentation/staff_shell.dart`): brand, branch, counter controls (console), Console / Triage·Beds / Reports / Setup tabs, language, sign-out. Hospital screens never show diagnoses, vitals, age or sex even when a design does (AGENTS.md "Must not").
Charts use the validated aqua `#00B894`/`#00A888` + amber `#F2A600`/`#D28E05` (the brand teal is too grey for data marks).
Registration is a 3-step flow (business info → location & hours → review); the design's Capacity step stays in Setup after submitting, and its verification items (NTN, storefront photo, WhatsApp business number) wait on an onboarding-verification decision. Booking follows the "Book Appointment" design without staff choice (bookings aren't per counter yet), ratings, notes (could carry medical details) or a cancellation-policy promise.
Customer side has a bottom bar (Explore / Live ticket / Profile). The "Profile & History" design is built without the WhatsApp/SMS/reminder toggles (customers already get every message in the app; per-customer channel choice would move cost to businesses — needs a decision), city, "avg wait saved" (no honest baseline) and Help & support (no destination yet). "Saved Places" is built with real open status from branch hours (`openStateAt`) and live waiting counts; the design's "Book Slot" button is one "Join queue" (open) or "View details" (closed) button that opens the branch page, where booking already lives. Saved places are per customer on the server (max 100), unsaving always works, and places of suspended businesses drop out of the list.
Setup, Beds and Reports are **top-level routes** (same URLs under `/staff/...`): nested under `/staff` they kept a hidden, paused console underneath whose data went stale.
Dialogs, bottom sheets, menus, snackbars and switches are styled once in the theme (white, radius 20 / 24, no tint), not per screen. On phones (< 600 px) StaffShell is three thin rows (logo + branch + language + ⋮ menu; section tabs; console controls), under a quarter of the screen. Every screen is checked at 390×844 for RenderFlex overflow before a UI change is done. New screens follow the same system; refine as more Stitch screenshots arrive.

---

## ADR-037 — Customer messages: rules, channels, outbox (FR-27)
**Status:** Accepted (provider still open: Q-12)
**Decision:**
- Three messages: **confirmed** (joined or booked), **N ahead** (line shrank to `branches.near_turn_at`, default 3, options 1/2/3/5), **your turn** (called, with counter name). Each at most once per ticket: unique `(ticket_id, type)`; recall never resends.
- "N ahead" only if the line was longer than N at confirmation (the confirmation already says how many are ahead). Bookings confirmed before entering the line may still get it.
- Channel: app users get **push** (free). Walk-ins and web guests get the branch's `notify_channel` (**OFF** / WHATSAPP / SMS) only if they gave a phone. Default OFF (costs money); demo Fade Barbers uses WhatsApp.
- Decided on the server after every queue change (a trigger / job over the branch's active tickets), written to the `notifications` outbox with template type + values (token, people ahead, counter), never free text: WhatsApp needs pre-approved templates and the sender renders the customer's language. A sender drains the outbox.
- Tickets already in line when messaging is turned on get no stale "confirmed".
- Staff see today's log in Setup → Settings: token, type, channel, time, masked phone. No names.
- Spec: `lib/core/domain/notifications.dart` + `test/core/domain/notifications_test.dart`.
- **Delayed** (added 2026-12-03): sent once when even the earliest call time now expected is more than 15 min after the latest one promised at join (`queue_entered_at + eta_max_at_join`). Compares clock times, not minutes left. Never after "N ahead". Checked on queue changes **and** by the minutely job, since a stalled line changes nothing but the clock. Carries the new estimate.
**Not yet:** message credits/billing (FR-32), real sending (ADR-004, Q-12), customer language on the ticket.

---

## ADR-038 — Device location for "nearest first" (FR-28)
**Status:** Accepted
**Decision:** Package `geolocator`, behind `LocationService` (`lib/core/location/location_service.dart`) so tests and other platforms can swap it. Location is requested **only when the customer taps "Nearest"**, at low accuracy (city block), sent with that search request and **never stored** on the server or device. Denied/off → a message and results stay unsorted. The server returns `distanceKm` per branch (haversine in `lib/core/domain/geo.dart`, tested; PostGIS or the same formula on the real backend); ordering results for display stays in the app like "shortest wait". Permissions: iOS/macOS `NSLocationWhenInUseUsageDescription`, macOS location entitlement, Android `ACCESS_COARSE_LOCATION` only.
**Consequences:** Branches without coordinates sort last. Owners set the pin with "Use my current location" while at the venue (registration step 2, Setup → Settings → Venue location), via `registerBusiness(lat, lng)` / `saveBranchLocation`; the server checks both-or-neither and a valid range (`isValidCoordinate`). No map tiles yet (no map package); geocoding a typed address is a later option.

---

## ADR-039 — Platform admin overview: counts only
**Status:** Accepted
**Decision:** The platform admin home (Stitch "Platform Super Admin · Overview") shows cross-tenant **counts**: approved / pending businesses, waiting now, served today, messages today by channel, businesses by type, and one live row per branch (counters open, waiting, today's average join→call wait, Live / Busy / Closed). It never shows customer names, phones or tickets; it is the one place allowed to read across tenants, and only for the platform_admin role. No branch event stream covers the whole platform, so it refreshes on demand (button, after approve/suspend) rather than polling. "Busy" = 8+ waiting per open counter, or people waiting with none open: a support hint, not an SLA.
Left out of the design until real data exists: FBR NTN / PMC licence / storefront-photo verification, city load (branches have no city field), alert-delivery rate and latency (no sender yet), audit-log export.

---

## Open questions

| ID | Question | Notes / default until decided |
|---|---|---|
| S-1 | **Beachhead:** which segment and city do we sell to first? | Recommended: barber shops and salons in one city (Lahore?), then clinics. Global-ready product, local go-to-market. |
| S-2 | **Availability modes per business:** (A) remote queue, arrive near your turn; (B) guaranteed position even if late; (C) time slot; (D) business chooses any mix | Recommended D. A and C exist today; B needs hold and expiry rules. |
| S-3 | **Staff assignment:** manual (staff pick) vs automatic (system assigns next customer to the free staff member) | **Built as recommended (ADR-033):** both, per-branch setting, manual by default. Confirm with pilots. |
| S-4 | **Pricing:** validate Rs 999 / 2,499 / 4,999+ (PK) and $19 / $49 / custom (intl.) in interviews | Hypothesis only. |
| Q-10 | **Business dashboard tech:** keep one Flutter codebase (ADR-002, already built) or move the dashboard to Next.js/React as one review suggests? | Default: keep Flutter (web build works). Revisit only if web dashboard UX/SEO needs it; the public business page (FR-26) may suit a small SSR site for SEO. |
| Q-11 | **Appointments vs queue entries:** the review advises separate lifecycles; today one `Ticket` with `kind` + BOOKED status covers both | Default: keep one ticket model (shared tokens, ordering, reports) but review before the real schema; split if restaurants/workshops need it. |
| Q-12 | **WhatsApp provider** (Meta Cloud API direct vs a BSP like Twilio/360dialog) and template approval | Decide with ADR-004. |
| Q-13 | **Web ticket identity:** phone + OTP, or name only with a secret link? | **Answered for joins by ADR-032:** name + optional phone + secret link. Open: should businesses be able to require a verified phone (OTP) for web joins? |
| Q-14 | **ETA error tracking:** store estimate at join time to measure prediction error | **Done (ADR-034):** `eta_min/max_at_join` + accuracy in reports. |
| Q-1 | Backend platform | See ADR-004 |
| Q-2 | Where does a SKIPPED ticket re-enter the queue? | Default: keeps original `queue_entered_at` (goes back to front). Alternative: behind N people. Make N a branch setting? |
| Q-3 | Day rollover: what happens to unfinished tickets at closing? | Default: `CANCELLED` with reason `day_closed` + push. Hospitals may need tickets that span days (emergency/admitted) — likely exempt `IN_SERVICE` and admitted patients. |
| Q-4 | Walk-ins with a phone but no app: SMS updates? | Phase 1: printed/written token + display screen only. Phase 4: SMS. |
| Q-9 | Should a bed hold expire (e.g. after 30 min) and pass to the next patient automatically? | Default: no expiry; staff release it. |
| Q-8 | Per-provider calendars (book a specific doctor/barber)? | Default: capacity per service slot; add provider choice when a pilot needs it. |
| Q-7 | Limit how early a customer can join remotely (e.g. only when ≤ N people or ≤ X minutes ahead)? | Default: no limit; revisit after pilot. |
| Q-6 | Should staff invites need an explicit accept (and an SMS invite)? | Default: no; membership is active on first sign-in with that phone (ADR-023). |
| Q-5 | Estimated wait when counters serve different service mixes | **Answered by ADR-034** (simulation handles service mixes and preferred counters). |

## ADR-040 — Customer issue reports and Help & support (FR-36)

**Status:** Accepted (2026-12-04)

**Decision:** Customers can report one problem per ticket (wrong wait time, missed turn, something else, plus an optional note of up to 500 characters) for tickets from the last 7 days, from the app (Profile → Help & support) or the web ticket. Reports go only to that business's admins (Reports → "Customer reports"), shown by token number, never by name. The note field asks people not to write medical details. Stored server-side in an `issue_reports` table (tenant-scoped, unique on `ticket_id`).

The Stitch "Help & Support" design is adapted:
- **No "Chat on WhatsApp" support desk, hours or reply time.** There is no support number or team yet; add it when one exists (open question).
- Terms, Privacy and the version footer were added later as drafts (ADR-041).
- **FAQs describe only real features**, including "Need 5 more minutes" (ADR-041). FAQs cover turn alerts, missed calls, cancel/reschedule, how waits are estimated, using it without the app, and "not an emergency service — call 1122".

**Why:** The queue is only as good as its accuracy (STRATEGY.md §2); customer reports give businesses a direct signal about wrong estimates and missed turns, tied to a real ticket so they can't be used for spam about other businesses.

## ADR-041 — "Need 5 more minutes", legal pages, version footer

**Status:** Accepted (2026-12-04)

**"Need 5 more minutes" (pushback).** A waiting customer (app or web ticket) can ask once per ticket, before being called, not to be called for 5 minutes (`pushbackDuration`). The server sets `tickets.held_until = now + 5 min`. While held, the ticket is skipped by "call next" and auto-assign (even if it is the only one waiting), sorts after everyone callable, and keeps its original place: when the hold ends it is next again if nobody passed it in the meantime. Staff see a "Back at …" pill and can still call the ticket by hand. Rules and tests: `isHeld`, `canPushBack`, `compareForCall` step 0 in `queue_rules.dart` (FLOW.md §3).
- *Why a hold, not "move back N places":* N places means different times at different speeds; a fixed time is what the customer asked for and is easy to explain.
- *Why once:* repeated holds would let one person block a counter's line indefinitely.

**Terms of Service and Privacy Policy.** Drafts in `assets/legal/{terms,privacy}_{en,ur}.md`, written from what the app actually does (no diagnoses stored, token numbers only on public screens, location not stored, message providers). Bracketed parts (company name, contact, retention, age, governing law, liability) are open for the legal review. While `AppConfig.legalReviewed` is false both pages show a "Draft" banner. The text lives in assets, not ARB files: it is long, reviewed as a whole and versioned as a document. Public routes `/legal/terms` and `/legal/privacy` (work signed out); linked from login and Help & support. The Urdu text needs a professional translation check along with the legal review.

**Version footer.** `AppConfig.version` is shown in Help & support; a test keeps it equal to `version:` in pubspec.yaml (no `package_info_plus` dependency for one string).

## ADR-042 — Backend: Serverpod (Dart) sharing the app's domain rules

**Status:** Accepted (2026-12-11). Decides ADR-004.

**Decision:** The backend is a custom server on **Serverpod** (open source, BSD licence) with PostgreSQL (ADR-003).

**Why:**
- **One copy of the rules.** The queue rules (`queue_rules`, `eta`, `notifications`, `schedule`, …) and their tests already exist in Dart. They move to `packages/queue_domain/` (pure Dart) and both the app and the server import them, so "who is next" and wait estimates cannot drift between client and server (ADR-007 still holds: only the server decides).
- **The fake backend is the design.** `FakeBackend` already implements every operation with permission checks, idempotency and tenant scoping; the server ports it to SQL transactions.
- **One language** for the team; normal unit and integration tests (not SQL functions).

**Layout:**
- `packages/queue_domain/`: shared entities and rules. `lib/core/domain/*.dart` in the app re-export it, so app imports did not change.
- `server/queue_server/`: endpoints (`lib/src/endpoints/`), business logic (`lib/src/business/`), models and tables (`lib/src/models/*.spy.yaml`), migrations, integration tests.
- `server/queue_client/`: generated client the app will use from its `data/` layer (ADR-006 unchanged: UI depends on repository interfaces only).

**Rules for the server:**
- Concurrency-critical work locks the branch row (`SELECT … FOR UPDATE`) inside one transaction: token numbers, call next, state changes. Tested with real parallel calls.
- Every mutation goes through `once()` (idempotency key table) and every ticket change through `saveTransition()` (writes `ticket_event`).
- Every staff operation calls `requireStaffAt()` for the target's business (tenant check).
- "Now" is `serverClock()` (UTC); branch-local dates use `branch.utcOffsetMinutes` (Pakistan +300, no DST).
- Internal tables (`otp_challenge`, `idempotency_record`, `app_user`, `membership`) are `serverOnly`: never sent to clients.

**Sign-in:** phone one-time code via our `PhoneAuthEndpoint`, which issues Serverpod's own JWT access/refresh tokens (`serverpod_auth_core`). Only an HMAC of the code is stored; 5-minute expiry, 5 tries per code, 3 codes per 10 minutes per phone (`RATE_LIMITED`). Development and test runs use the fixed code `123456` (same as the demo backend); production refuses to issue codes until an SMS provider is plugged in (`productionOtpSender`).

**Realtime:** `watchBranch` streams a `BranchEvent` ("refetch") per branch, matching the app's liveQuery pattern. Single server for now; running several servers needs Redis so events are global.

**Versions:** Serverpod 3.4.14 (4.x needs a newer Dart SDK than the project's 3.10; upgrade together later).

**Not decided yet:** hosting (needs low latency to Pakistan), SMS provider (Q-12), backups. Local development uses Homebrew PostgreSQL 16 (Docker optional).


## ADR-043 — App switch between the demo backend and the server

**Status:** Accepted (2026-12-11).

**Decision:** The app picks its backend at build time: `--dart-define=BACKEND=server` (with `SERVER_URL`, default `http://localhost:8080/`) uses `ServerBackend` (`lib/core/server_backend/`); anything else uses `FakeBackend`. Every repository provider in `features/*/data/` reads `AppConfig.useServer`. Tests and `flutter run` without defines stay on the demo backend.

**How:**
- `ServerBackend` implements every repository interface, like `FakeBackend`, on the generated `queue_client`. Sign-in tokens are kept by `serverpod_auth_core_flutter` (secure storage).
- Server types map to domain entities in `server_mappers.dart` (pure, unit-tested): int ids → String ids (a non-numeric id is `NOT_FOUND`), string enums → enums, UTC instants → device-local times. `serviceDate` is a branch-local date sent as UTC midnight and keeps its calendar day. The device is assumed to be in the branch's time zone (Pakistan).
- Server `AppException(code)` → `AppFailure(code)`; client/HTTP failures → `NETWORK` (401/403 → `FORBIDDEN`).
- **Reports** are built in the app with queue_domain's `buildReport` / `computeBedOccupancy` from rows the server sends (`ReportData`: tickets without names or phones, services, counters, bed stays). Same code the demo backend runs; admins only; at most 92 days.

**Server side (slices 2 and 3, same rules as `FakeBackend`):**
- `BranchCtx` (`server/queue_server/lib/src/business/branch_ctx.dart`) loads a branch's day inside the locked transaction; ordering, estimates (rolling averages, counter speed), auto-assign (FR-29) and the message outbox (FR-27) run on it after every change.
- Branch time: `toWall()` / `toInstant()` convert between UTC and branch wall-clock using `utcOffsetMinutes`; schedule and slot rules run on wall-clock times. Run servers with `TZ=UTC`.
- Opening hours are stored as JSON (`queue_domain` `encodeSchedule`); modules on `business.modules` (null = defaults for the type).
- Timed rules (no-shows, appointment activation, expired holds, "delayed" messages) run every 30 s in `server.dart` and before staff calls. Single server only; several servers need a FutureCall or a lock.
- No-install ticket links (FR-25): the secret is an HMAC of the ticket id with the server pepper, so a retried join returns the same link and nothing secret is stored. Check-in codes are derived the same way per branch per day.
- `watchBranch` is public (DiscoveryEndpoint): events carry no personal data (ADR-007), and the display and guest pages are signed out.
- Staff invites create the person's account row; `app_user.signedInAt` null = pending.

## ADR-044 — English only for now

**Status:** Accepted (2026-12-11). Narrows FR-23 (language switcher) for launch.

The owner doesn't want Urdu yet. The app runs in English only:
- `AppConfig.urdu` (`--dart-define=URDU=true`, default off) feeds `urduEnabledProvider`. Off: `supportedLocales` is English only, the locale is fixed to English (a saved Urdu choice and an Urdu device are ignored), and `LanguageToggle` / `LanguageButton` render nothing.
- The Urdu translations and RTL support stay in the repo; tests that cover Urdu override `urduEnabledProvider` to true.
- New strings need only `app_en.arb`; untranslated Urdu keys fall back to English. Before Urdu returns: fill the gaps, native-speaker review, Urdu font.

## ADR-045 — Theme-aware tints, readable width, accessible names

**Status:** Accepted (2026-12-17). Extends ADR-036 after a UI audit (impeccable audit/craft floor, UI UX Pro Max checklist; taste-skill rules for the public page).

The audit found dark mode unreadable in many places (pale tints with light text, dark teal prices on near-black, invisible token numbers) because screens used the light-only `AppColors` constants and `Colors.white` directly.
- `AppTones` (a `ThemeExtension` in `lib/app/theme.dart`) holds the accent tints for light and dark; screens read `context.tones.*`. `AppColors` stays for building the theme and for surfaces that are always dark teal (branch/public hero).
- Text and icons on primary use `colorScheme.onPrimary`; selected chips are primary in both modes.
- A disabled "current tab" button sets `disabledBackgroundColor`/`disabledForegroundColor` (it was grey-on-teal).
- Customer screens use `ReadableWidth` (max 720, public page 560) so they don't stretch on desktop.
- Repeated buttons carry the place or token in their screen-reader name (`joinQueueAt`, `savePlaceNamed`, `bookAgainAt`, `callTokenToMyCounter`, `moreActionsForToken`); text fields have their own label (login phone and code).
- The waiting-room display keeps its own always-dark palette.
- Loading: screens show `LoadingSkeleton` (`lib/app/skeleton.dart`, content-shaped placeholders, still under reduced motion) instead of a centred spinner; the splash and the TV display keep spinners.
- Wide customer screens (>= 840 px) use a `NavigationRail` (`CustomerNavLayout`) instead of the bottom bar.
- Large text: `test/features/large_text_test.dart` opens the main screens at 200% on a 390 px phone and fails on any overflow. Patterns: wide action buttons use `ButtonLabel` (label wraps), and rows that cannot fit stack when `textScaler.scale(10) > 14`.


## ADR-046 — Offline handling: never crash, keep last data, retry

**Status:** Accepted (2026-12-17). Builds on NFR-7 (keep last known data) and ADR-007 (events mean refetch).

No connectivity package: "offline" means "the last server call didn't get through", which is what matters to the user.
- **Errors:** `failureOf` maps every "couldn't reach the server" error to `AppErrorCode.network`. That covers Serverpod client exceptions, method-stream/WebSocket exceptions, `TimeoutException` and, on mobile/desktop, `SocketException`/`HttpException`/`HandshakeException` (`lib/core/errors/network_error*.dart`, split by platform so web builds).
- **Status:** `connectionOnlineProvider` (`lib/core/realtime/connection_status.dart`) is set by `liveQuery` and `runAction`. `QueueApp` shows `OfflineBanner` at the top of every screen while it is false.
- **Live screens:** `liveQuery` errors only if the first fetch fails. After that, failures keep the last value. When a refetch fails or the realtime stream drops, it retries with backoff (1s → 30s) and resubscribes after the next successful fetch.
- **Error states:** screens use `ErrorRetryView` (`lib/app/error_view.dart`) instead of bare text. Offline errors show "You're offline" with Try again and retry by themselves every 15s, so the waiting-room TV recovers unattended. Other errors show the translated message with Try again (`ref.invalidate(provider)`).
- **Launch:** if the saved session can't be loaded because of the network, the router stays on `StartupScreen` ("You're offline · Try again"). The user is not sent to login and the saved sign-in is kept.
- **Sign out** always works on the device, even if the server can't be told.
- **Last resort:** `main.dart` installs `FlutterError.onError`, `PlatformDispatcher.onError` (log, don't crash) and, in release, a quiet `ErrorWidget`.
- Actions are not queued offline. They fail with "No internet connection… try again", and the idempotency key makes a retry safe.

## ADR-047 — Report export: CSV and PDF built in the app

**Status:** Accepted (2026-12-17). Completes FR-22 export.

- **Where:** the app builds the files from the `BranchReport` the server already returned (`lib/features/reports/presentation/report_export.dart`), so the file always matches the screen and the server needs no new endpoint. Reports hold counts and times only, never customer names or phone numbers. The PDF says so.
- **CSV:** one file with sections (summary, per day, per service, per staff, per hour), separated by blank lines. Numbers are plain (minutes, Rs, %) for spreadsheets. UTF-8 with BOM for Excel, RFC 4180 quoting, and cells starting with `= + - @` are prefixed with `'` (no formula injection from service or staff names).
- **PDF:** package `pdf` (pure Dart), A4, with the same KPIs and tables as the screen. Font: bundled Noto Sans Regular/Bold (`assets/fonts/`, SIL OFL), loaded only when exporting, because the PDF base fonts can't draw `–`, `…` or future Urdu.
- **Saving:** `fileSharerProvider` (`lib/core/utils/file_share.dart`). Browser: a normal download (`package:web`). Phones/desktop app: the share sheet (`share_plus`). Tests override the provider.
- **Dependency note:** `image` is capped `<4.11` in pubspec, because image 4.11 needs archive ≥ 4.1 and `pdf` 3.12 allows archive < 4.1. Remove the cap when `pdf` is upgraded (needs Dart ≥ 3.12).

## ADR-048 — Business-level lock for FR-12 and database guards

**Status:** Accepted (2026-12-17). Extends ADR-042 (row locks) and FLOW.md §5.

- **Bug fixed:** the server checked "one active ticket per customer per business" (FR-12) while holding only the branch lock. Two joins by the same customer at two branches of one business, at the same moment, could both pass. `_checkCustomerLimits` / `_checkPhoneLimits` now also take `lockBusiness()` (`SELECT … FROM business FOR UPDATE`). The order is always branch lock first, then business lock, so there is no deadlock.
- **Database guards:** partial unique indexes from ARCHITECTURE.md §2, created by `ensureDbGuards()` (`server/queue_server/lib/src/business/db_guards.dart`) on every server start and in the test seed:
  - `ticket_one_active_per_customer`
  - `ticket_one_active_per_guest_phone` (web guests)
  - `bed_allocation_one_per_bed`
  - `bed_allocation_one_per_ticket`
  - `bed_waitlist_one_active_per_ticket`
  
  Serverpod model files can't declare partial indexes, and a hand-edited migration would be dropped by a later repair migration, so they are created with `CREATE UNIQUE INDEX IF NOT EXISTS`. Each guard is never stricter than the code's own check. A guard that can't be created (existing rows break it) is logged as an error and skipped.
- **Errors:** `withBranch` maps a guard violation (Postgres 23505) to the code the app already handles: `ALREADY_HAS_ACTIVE_TICKET`, `BED_TAKEN`, `INVALID_INPUT`.
- **Expected log line:** at startup Serverpod prints "The database does not match the target database … Missing Index …" for these five. That is expected. Don't "repair" it.
- **Tests:** `test/integration/load_test.dart` covers the guards existing, the cross-branch race (fails without the fix), two staff on one bed, and a busy morning (40 joins while 2 counters call/start/complete: unique tokens, everyone served once, audit rows for every step).
- New rules that span branches (per business or per customer) must take `lockBusiness()` too.

## ADR-049 — Role review fixes: business status rules, last admin, setup forms

**Status:** Accepted (2026-12-18). Came out of a code review of the platform admin, business admin and customer flows.

- **Business status moves** (`canChangeBusinessStatus` in `queue_domain/entities.dart`): pending → approved or suspended ("Decline"); approved → suspended; suspended → approved. Nothing goes back to pending. Server and fake both check this (`INVALID_TRANSITION`).
- **Suspending a business** cancels its waiting and booked tickets, one branch lock at a time, with a `ticket_events` row each, and wakes every branch's live screens. Staff can't call tickets while the business isn't approved (`BUSINESS_NOT_APPROVED`). The app asks for confirmation first.
- **Admin audit:** every status change writes an `admin_audit_event` row (actor, business, from, to, time). The table is server-only.
- **Server-only fields:** `Branch.displayToken` and `Business.ownerUserId` are `scope=serverOnly`. The display token used to reach clients through public search, and today's check-in code can be worked out from it.
- **Secrets:** OTP hashes, check-in codes and guest links use `serverPepper()`. Outside development and test it refuses to fall back to a built-in value. Compares are constant-time (`sameSecret`). Each OTP attempt is counted with one atomic `UPDATE … WHERE attempts < max` before the code is checked, so parallel guesses can't get past the limit.
- **Last admin:** a business always keeps at least one admin. Removing or demoting the last one fails with `LAST_ADMIN`, checked under `lockBusiness()`. Admins cover every branch, so an admin invite with a branch is `INVALID_INPUT`.
- **Transfer** refuses an inactive service and drops a chosen staff member who doesn't serve the new service. **A busy counter can't be closed** (`COUNTER_BUSY`).
- **App routes:** `/staff/setup/<id>` and `/staff/reports/<id>` need an admin membership for that business. Being admin somewhere else isn't enough.
- **Setup forms** (`lib/features/business_setup/presentation/setup_form.dart`): all business setup add/edit forms use `showSetupForm` + `SetupForm`. That gives a bottom sheet on phones (< 600 px) and a 540 px dialog on wider screens, with an icon header, a subtitle, grouped sections (`FormSection`), whole-card switches (`ToggleCard`), radio cards (`ChoiceCard`), `FieldRow` for side-by-side fields (stacked on small or large-text screens), and a fixed action bar. New setup forms must use it. Destructive staff actions ask first.

## ADR-050 — Rate limits per address, safe first sign-in, deep links through login

**Status:** Accepted (2026-12-18). Follows ADR-049.

- **Rate limits** live in the database (`rate_bucket` table, one atomic upsert per hit, fixed window), so they hold across several server instances. Helpers: `rateLimit()` / `rateLimitIp()` in `core.dart`. Limits:
  - OTP requests: 60 per hour per address. This is on top of the existing 3 per 10 minutes per phone.
  - OTP checks: 120 per hour per address. This is on top of the 5 tries per code.
  - Web guest joins: 30 per hour per address, and 120 per 10 minutes per branch.

  The limits are generous because Pakistani mobile networks put many phones behind one address (CGNAT). Old rows are deleted by the minutely job. Over the limit, the server returns `RATE_LIMITED`, which the app already shows.
- **Caller address:** the socket address by default. Behind a proxy or load balancer, set `QUEUE_TRUST_PROXY=1` to use the last `X-Forwarded-For` entry. Never set it without a proxy in front, because clients could then fake their address. In-process calls (no HTTP request) are not limited. Tests set `testClientIp`.
- **First sign-in:** `findOrCreateUser` makes the auth user and the app user in one transaction under a per-phone advisory lock. Two sign-ins at once, or a sign-in and a staff invite at once, give one person and no orphan auth user.
- **Platform overview:** counted by grouped SQL queries instead of loading every branch. "Today" (tickets and messages) is each branch's own local day.
- **`setCounterStatus`** now takes an idempotency key on the server like every other mutation (rule 11).
- **Fake backend:** staff limited to one branch can't act at another branch, the same as the server.
- **Deep links:** a signed-out user opening an app link goes to `/login?from=<link>` (via the start screen while loading) and lands back on it after signing in, if their role may open it. Only in-app paths are accepted.

## ADR-051 — Hosting on Railway; public demo mode; path URLs on web

**Status:** Accepted (2026-12-18). Hosting choice for the pilot and demo. See docs/DEPLOY.md.

- **Railway**, three services built from the GitHub repo: PostgreSQL, `queue-api` (`deploy/server.Dockerfile`: AOT-compiled Serverpod in a scratch image, `--mode production --apply-migrations`) and `queue-web` (`deploy/web.Dockerfile`: Flutter web built with `BACKEND=server`, served by nginx). All config and secrets come from environment variables (`SERVERPOD_*`, `SERVERPOD_PASSWORD_*`). `config/production.yaml` runs only the API server (no Insights or web server).
- **Demo mode** (`QUEUE_DEMO_MODE=1`): fixed sign-in code `123456` and the demo data seeded on start, until an SMS provider is chosen (ADR-004). Anyone can sign in as anyone, so it's only for demos. The web build's `DEMO=true` shows the code on the sign-in screen. The real secrets (`otpHashPepper`, JWT keys) are still required in demo mode.
- **Path URLs on web** (`usePathUrlStrategy`): share links and QR codes (`/b/<slug>`, `/t/<id>?k=`, `/display/...`) are plain paths, so the web host must serve `index.html` for unknown paths (`deploy/nginx.conf.template`).
- **One API replica** until the minutely job moves to a FutureCall.
