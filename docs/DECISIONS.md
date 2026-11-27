# Decision log (ADRs)

How to use:
- **Accepted** decisions must be followed. To change one, add a new ADR with status `Accepted` that says `Supersedes ADR-x`, and mark the old one `Superseded by ADR-y`.
- **Open** decisions must not be assumed. Write code that works either way, or ask.
- Keep entries short: context, decision, consequences.
- Next free number: **ADR-031**. Next open question: **Q-10**.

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
**Status:** **Open** (decide before phase 1 backend work starts)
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

---

## Open questions

| ID | Question | Notes / default until decided |
|---|---|---|
| Q-1 | Backend platform | See ADR-004 |
| Q-2 | Where does a SKIPPED ticket re-enter the queue? | Default: keeps original `queue_entered_at` (goes back to front). Alternative: behind N people. Make N a branch setting? |
| Q-3 | Day rollover: what happens to unfinished tickets at closing? | Default: `CANCELLED` with reason `day_closed` + push. Hospitals may need tickets that span days (emergency/admitted) — likely exempt `IN_SERVICE` and admitted patients. |
| Q-4 | Walk-ins with a phone but no app: SMS updates? | Phase 1: printed/written token + display screen only. Phase 4: SMS. |
| Q-9 | Should a bed hold expire (e.g. after 30 min) and pass to the next patient automatically? | Default: no expiry; staff release it. |
| Q-8 | Per-provider calendars (book a specific doctor/barber)? | Default: capacity per service slot; add provider choice when a pilot needs it. |
| Q-7 | Limit how early a customer can join remotely (e.g. only when ≤ N people or ≤ X minutes ahead)? | Default: no limit; revisit after pilot. |
| Q-6 | Should staff invites need an explicit accept (and an SMS invite)? | Default: no; membership is active on first sign-in with that phone (ADR-023). |
| Q-5 | Estimated wait when counters serve different service mixes | Default formula in FLOW §4 divides by counters serving that service; refine after pilot data. |
