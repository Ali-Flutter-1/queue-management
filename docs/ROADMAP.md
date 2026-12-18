# Roadmap and status

Status markers: `[ ]` todo, `[~]` in progress, `[x]` done. Update this file when you start or finish a task (and note any ADR you added).

## Phase 0 — Foundations
- [x] Decide backend (ADR-004 → Serverpod, ADR-042)
- [~] `git init` + GitHub remote done (2026-11-27). TODO: CI (analyze + test on every push)
- [x] Add packages: flutter_riverpod, go_router, l10n (flutter_localizations, intl)
- [x] Project skeleton per ARCHITECTURE.md §4 (core/, features/, app/)
- [x] Theme, l10n setup (en + ur ARB), role-based router guards
- [x] Domain layer: entities + enums (TicketStatus, BedStatus, Role), repository interfaces
- [x] Fake repositories for building UI without a backend
- [ ] Backend project + migrations for the schema (ARCHITECTURE.md §2)

## Phase 1 — MVP for simple businesses (barber, salon, clinic)
Order of work: **slice 1** core loop (FR-6–12) → **slice 2** business setup & approval (FR-2–5) → **slice 3** real OTP + push once ADR-004 is decided (FR-1, FR-13).

- [ ] FR-1 Phone OTP login
- [x] FR-2 Business registration + platform admin approval (approve / suspend / re-approve)
- [x] FR-3 Staff invites by phone (admin / staff), remove, last-admin guard
- [x] FR-4 Services (minutes, price, max queue, active) and counters (kind, services served)
- [~] FR-5 Branch hours, breaks, holidays + BRANCH_CLOSED on join done. TODO: per-counter/provider schedules
- [~] FR-6 Search and business details with current wait — name search, category chips, branch page with live wait done (fake backend). TODO: distance sort / location
- [x] FR-7 Remote join with token (FLOW 5.1) — UI + fake; real server pending ADR-004
- [x] FR-8 Walk-ins — staff dialog
- [x] FR-9 Live position + estimate (realtime) — ticket screen, "updated X ago", keeps last value on failed refetch
- [x] FR-10 Staff console: call next (FLOW 5.2), recall, skip, no-show, transfer, start, complete, cancel; counter open/pause/close
- [x] FR-11 Cancel — customer "Leave queue" with confirm; staff cancel from the line
- [x] FR-12 Limits — enforced in fake + UI errors ("View my ticket" shortcut); server: business-level lock + DB guard indexes (ADR-048)
- [ ] FR-13 Push notifications
- [x] Concurrency tests + queue logic unit tests — Dart rules + fake + widget flow tests; server: parallel joins, parallel call next, cross-branch FR-12 race, two staff on one bed, busy-morning load test (ADR-048)
- [ ] Pilot with one barber shop and one clinic

## Phase 2
Order of work: **slice A** check-in, no-show, display, language → **slice B** appointments (FR-14) → **slice C** reports (FR-22).

- [x] FR-14 Appointments and rescheduling — per-service slots (length, capacity), 14-day window, book/reschedule/cancel, joins the line 30 min before, check-in on the day, late no-show. TODO: per-provider calendars, staff view of future days, reminders (needs push)
- [x] FR-15 QR check-in — daily rotating code, QR on display, scan (mobile) or type code, staff manual check-in; keeps place in line
- [x] FR-16 Auto no-show — per-branch minutes, "arrive within" countdown, 3 no-shows/30 days blocks remote join. Real server needs a scheduled job
- [x] FR-17 Waiting-room display — /display/:branch?t=token, signed out, tokens only, live, token rotation
- [x] FR-22 Reports — served, avg wait, no-show rate, avg service, peak hours, daily served/no-shows, per service, bed occupancy (hospitals); Today / 7 / 30 days / custom; CSV + PDF export (ADR-047)
- [~] FR-23 Language switcher (en/ur), remembered on device, RTL verified by test. Urdu hidden for now: English only, `--dart-define=URDU=true` turns it back on (ADR-044). Urdu polish (native-speaker review, Nastaliq font) deferred until the owner asks for it

## Phase 3 — Hospital module
Order of work: **slice A** triage + wards/beds + admit/transfer/discharge → **slice B** bed waitlist + reservations + occupancy report.

- [x] FR-18 Triage — staff set level 1–5 from the console (T1–T5 chips), patient "urgent" flag alerts staff only; triage module required
- [x] FR-19 Wards and beds, live bed board; admins add wards/beds in Setup → Wards
- [x] FR-20 Assign / transfer / discharge / cleaning / out of service (FLOW 5.3); `can_manage_beds` permission for staff
- [x] FR-21 Bed waitlist — per ward, triage order, auto-hold freed beds for the next patient, manual holds, release/remove
- [ ] Legal/privacy review for health data in Pakistan

## Validation (business, runs in parallel) — see STRATEGY.md §8
- [ ] Decide beachhead segment + city (S-1)
- [ ] Interview 10 barber/salon owners (current process, walk-aways, willingness to pay)
- [ ] Sign 3 pilot businesses; record baseline: avg wait, walk-away rate, served/day, staff time on queue
- [ ] Validate pricing (S-4)

## Pilot readiness (next build priority, before Phase 4) — ADR-031
Order: what a real pilot needs first.
- [x] Decide backend: Serverpod (ADR-042)
- [~] Server slice 1: shared `queue_domain` package, phone OTP sign-in (JWT), join / cancel / position / my tickets, call next + staff actions, board, live branch events, audit rows, idempotency, tenant checks; 14 integration tests incl. real concurrency; CI job with PostgreSQL; account `me`, search + branch page, staff branches / services / counters / counter status, named board rows. App connected (ADR-043): `--dart-define=BACKEND=server`. TODO: SMS provider, hosting
- [x] Server slice 2: business setup + approval, schedules (closed hours), check-in, no-show job, holds ("Need 5 more minutes"), walk-ins, transfer, per-staff queues + auto assign, guest web tickets, display
- [x] Server slice 3: appointments, reports, saved places, issue reports, messages outbox, triage + beds
- [x] FR-25 No-install web ticket — `/t/<id>?k=<secret>`: live position, leave, check-in by code; name + optional phone (ADR-032)
- [x] FR-26 Public business page `/b/<slug>` + shareable link + printable join QR (Setup → Settings)
- [~] FR-27 WhatsApp / SMS notifications — rules, outbox, per-branch channel + "N ahead" setting, live log in Settings done (ADR-037). "delayed" done. TODO: real sender (Q-12, ADR-004), credits
- [x] FR-29 Per-staff queues (customer picks a counter or anyone), manual + automatic assignment per branch (ADR-033)
- [x] FR-30 Better ETA (line simulation: per-service durations, parallel counters, current customer, counter speed) + estimate accuracy in reports (ADR-034)
- [x] FR-34 Walk-away rate (+ wait before leaving), staff table (served, avg service, speed, no-shows, revenue), revenue per service (ADR-035)
- [ ] FR-32 Subscriptions and plans
- [x] FR-35 Discovery opt-in ("Show in search")
- [x] FR-37 "Need 5 more minutes": one hold per ticket, app + web ticket, staff "Back at" pill (ADR-041)
- [~] Terms of Service + Privacy Policy: drafts in app (`/legal/*`), marked Draft until legal review
- [x] FR-36 Customer issue reports: Help & support → "Report a queue issue" and web ticket "Report a problem"; Reports → "Customer reports"
- [x] FR-28 Search shows each business's estimated wait + "Shortest wait first" + "Nearest" with km (ADR-038). Branch pin via device location in registration + Settings
- [x] CI (analyze + test) — `.github/workflows/ci.yml`

## Phase 4
- [ ] FR-24 SMS fallback, feedback, payments, multi-branch, subscriptions (SMS + subscriptions moved to Pilot readiness)

## Phase 5 — Industry expansion
- [ ] FR-31 Resources with capacity (restaurant tables, party size), workshop bays
- [~] FR-33 Customer history, favourites, rebook, ratings, loyalty — history + "Book again" + saved places (bookmark on home/branch, `/home/saved`) done; ratings, loyalty TODO
- [ ] Industry configurations: restaurants, workshops, government offices (STRATEGY.md §4)

## Change log
| Date | Change |
|---|---|
| 2026-11-27 | Initial docs created (AGENTS.md, docs/*) |
| 2026-12-11 | Backend decided: Serverpod (ADR-042). `packages/queue_domain` shared by app and server; `server/queue_server` slice 1 (phone OTP + JWT, join, call next, staff actions, board, live events) with 11 PostgreSQL integration tests and a CI job |
| 2026-12-11 | App talks to the server (ADR-043): `ServerBackend` behind the repository interfaces, `BACKEND=server` switch, discovery / account / staff lookup endpoints |
| 2026-12-17 | Server hardening (ADR-048): fixed FR-12 race across branches (business lock), DB guard indexes (one active ticket per customer / guest phone, one patient per bed, one bed per patient, one waitlist entry), guard violations mapped to app errors, `load_test.dart` (40 joins + 2 counters, bed race); 30 server tests |
| 2026-12-17 | Report export (ADR-047): Reports → Export → Spreadsheet (CSV) or PDF report; browser downloads, phones share; no personal data; `test/features/report_export_test.dart` |
| 2026-12-17 | Offline handling (ADR-046): offline banner, "You're offline · Try again" error states with auto-retry, offline launch keeps the sign-in, live screens keep last data and reconnect, more network errors recognised, global error handlers, sign-out works offline; `test/core/offline_test.dart` |
| 2026-12-18 | Role review (ADR-049): display token no longer public, OTP attempt race + secret fallback fixed, last-admin rule, business status transitions + suspend cancels tickets + admin audit table, transfer/close-counter rules, per-business route guard, public join double-tap, platform admin confirmations; redesigned setup forms (bottom sheet on phones, dialog on desktop); `review_fixes_test.dart`; 34 server tests |
| 2026-12-18 | Follow-ups (ADR-050): rate limits per address (OTP request/verify, web guest joins + per-branch cap) in a `rate_bucket` table, `QUEUE_TRUST_PROXY`; first sign-in in one transaction; platform overview counted in SQL per branch local day; `setCounterStatus` idempotency key; fake branch-limited staff; deep links return after login; 37 server tests, 272 app tests |
| 2026-12-18 | Railway deploy (ADR-051): server and web Dockerfiles, nginx with path URLs, production config from env vars, public demo mode (`QUEUE_DEMO_MODE`, `DEMO`), docs/DEPLOY.md |
| 2026-12-17 | UI follow-ups (ADR-045): loading skeletons instead of spinners, side rail on wide customer screens, large-text (200%) test + fixes (login, home cards, staff header and actions, counter picker), last raw colours themed |
| 2026-12-17 | UI audit + fixes (ADR-045): dark mode contrast across every screen (`AppTones`), login code field and phone field readable by screen readers, staff tab and counter status readable and on one line, named repeated buttons, readable width on desktop, public business page in the app's style, service icons per business type, "Open 24 hours", min 11–12px text |
| 2026-12-12 | End-to-end check `test_server/` (56 steps: customer, guest, staff, hospital, platform admin through the app's `ServerBackend` against the dev server); web build in server mode clicked through (login, home, profile history, console, setup, reports, beds, public page); `ServerBackend` takes an optional auth storage |
| 2026-12-11 | English only for now (ADR-044): Urdu switch hidden behind `--dart-define=URDU=true`; Urdu translations kept; 246 app tests |
| 2026-12-11 | Server slices 2 and 3: every repository operation runs on the server (setup, approval, hours, staff, walk-ins, transfer, triage, holds, check-in, guests, display, appointments, timed jobs, messages, issue reports, saved places, history, beds, reports); hospital + 14-day history in the dev seed; 25 server integration tests |
| 2026-12-04 | "Need 5 more minutes" (FR-37: hold per ticket, skipped by call next, keeps its place; staff pill), draft Terms of Service + Privacy Policy (en/ur, public `/legal/*`, linked from login and Help), version footer (ADR-041) |
| 2026-12-04 | Help & support (searchable FAQ, FR-36 issue reports from app and web ticket, "Customer reports" card in Reports); Business setup lists (services, counters, wards, staff) restyled with icons and pills, Hours tab laid out for phones; 230 tests |
| 2026-12-04 | Saved places (FR-33 favourites): bookmark on home cards and the branch page, `/home/saved` with search, type chips, live wait, open status (open until / break at / on break until / opens …) and Join or View details; Profile row "Saved places (N)"; 226 tests |
| 2026-12-04 | Customer Profile & history (`myHistory`, visits/active/avg wait, notifications list, filters, Book again, sign out) + customer bottom bar (Explore / Live ticket / Profile); demo customer 03001234567 has past visits; 219 tests |
| 2026-12-04 | Stitch round 3: booking (service card, date cards, slots by time of day, summary), registration as 3 steps with map pin, Setup → Settings venue location (`saveBranchLocation`), platform admin overview (KPIs, pending, messages, types, live venues; ADR-039); 215 tests |
| 2026-12-03 | FR-27 "delayed" message (clock-based, minutely job); FR-28 "Nearest" with device location (geolocator, ADR-038), km on cards; compact StaffShell header on phones (~22% of screen, ⋮ menu); 208 tests |
| 2026-12-03 | FR-27 customer messages (ADR-037): confirmed / N ahead / your turn, push for app users, WhatsApp/SMS per branch for guests, outbox + live log in Settings; CI workflow; settings save bar + quick walk-in fixed at phone width; 200 tests |
| 2026-12-03 | UI redesign part 3: ticket, booking, register business, platform admin, setup lists; dialogs/sheets/menus/snackbars themed; phone-width (390px) sweep fixed overflows in StaffShell tabs, admin title, workstation card, counter status, booking date; 187 tests. ADR-036 |
| 2026-12-01 | UI redesign part 2: business header (StaffShell), staff console (timer, complete & call next, waiting list, quick walk-in, today tiles), bed board (status tiles, triage panel), reports (insight banner, outcomes, custom range), settings (two columns, save bar); routes un-nested; 187 tests |
| 2026-12-01 | UI redesign from Stitch: theme + login (OTP boxes, resend timer), home (active ticket card, wait badges), branch page (service + who serves you inline, fixed join bar); 187 tests. ADR-036 |
| 2026-12-01 | Pilot readiness slice 4: revenue, left-without-service, staff performance in reports; 187 tests. ADR-035 |
| 2026-11-30 | Pilot readiness slice 3: wait-time simulation, estimate stored at join + accuracy in reports, search by shortest wait; 184 tests. ADR-034 |
| 2026-11-30 | Pilot readiness slice 2: per-staff queues, "Who would you like?" picker (app + web), Call to my counter, automatic assignment mode; 169 tests. ADR-033 |
| 2026-11-30 | Pilot readiness slice 1: public business page, no-install guest ticket, join QR, link name, search opt-in, ticket source (app/web/staff); 158 tests. ADR-032 |
| 2026-11-30 | Strategy review captured: docs/STRATEGY.md, FR-25–35, ADR-031, S-1–S-4, Q-10–Q-14, Validation + Pilot readiness sections |
| 2026-11-27 | Phase 3 slice B: bed waitlist (triage order, auto-hold), manual holds, occupancy in reports; 143 tests. ADR-030 |
| 2026-11-27 | Phase 3 slice A: demo hospital, triage UI + urgent flag, wards/beds, bed board with admit/transfer/discharge/cleaning/maintenance, bed permission; 132 tests. ADR-029 |
| 2026-11-27 | Phase 2 slice C: reports (KPIs, arrivals by hour, daily stacked chart + table, by service); demo history; 116 tests. ADR-028 |
| 2026-11-27 | Phase 2 slice B: appointments (slots, book, reschedule, cancel, on-the-day activation, late no-show); live home banner; clockProvider; 105 tests. ADR-027 |
| 2026-11-27 | Phase 2 slice A: QR check-in, auto no-show + repeat no-show block, waiting-room display, language switcher; settings tab; 88 tests. ADR-024–026 |
| 2026-11-27 | Phase 1 slice 2: register business → pending → platform admin approve/suspend; setup screen (services, counters, hours/breaks/holidays, staff invites); joins blocked when closed; 67 tests. ADR-021–023 |
| 2026-11-27 | Phase 1 slice 1: customer search/branch/join/live ticket/leave; staff console (counters, call next, all ticket actions, transfer, walk-ins); 2nd demo business (City Clinic); 45 tests. ADR-019, ADR-020 |
| 2026-11-27 | Phase 0 skeleton: packages, folders, domain + queue rules, repository interfaces, FakeBackend, l10n (en/ur), router with role guards, placeholder screens, 36 tests. ADR-016–018 added |
