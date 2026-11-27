# Roadmap and status

Status markers: `[ ]` todo, `[~]` in progress, `[x]` done. Update this file when you start or finish a task (and note any ADR you added).

## Phase 0 — Foundations
- [ ] Decide backend (ADR-004)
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
- [~] FR-12 Limits — enforced in fake + UI errors ("View my ticket" shortcut). TODO: DB constraints in real backend
- [ ] FR-13 Push notifications
- [~] Concurrency tests + queue logic unit tests — Dart rules + fake + widget flow tests done; server concurrency tests pending backend
- [ ] Pilot with one barber shop and one clinic

## Phase 2
Order of work: **slice A** check-in, no-show, display, language → **slice B** appointments (FR-14) → **slice C** reports (FR-22).

- [x] FR-14 Appointments and rescheduling — per-service slots (length, capacity), 14-day window, book/reschedule/cancel, joins the line 30 min before, check-in on the day, late no-show. TODO: per-provider calendars, staff view of future days, reminders (needs push)
- [x] FR-15 QR check-in — daily rotating code, QR on display, scan (mobile) or type code, staff manual check-in; keeps place in line
- [x] FR-16 Auto no-show — per-branch minutes, "arrive within" countdown, 3 no-shows/30 days blocks remote join. Real server needs a scheduled job
- [x] FR-17 Waiting-room display — /display/:branch?t=token, signed out, tokens only, live, token rotation
- [~] FR-22 Reports — served, avg wait, no-show rate, avg service, peak hours, daily served/no-shows, per service, bed occupancy (hospitals); Today / 7 / 30 days. TODO: CSV export, per-counter/staff stats
- [~] FR-23 Language switcher (en/ur), remembered on device, RTL verified by test. TODO: native-speaker review of Urdu strings, Urdu font (e.g. Noto Nastaliq Urdu)

## Phase 3 — Hospital module
Order of work: **slice A** triage + wards/beds + admit/transfer/discharge → **slice B** bed waitlist + reservations + occupancy report.

- [x] FR-18 Triage — staff set level 1–5 from the console (T1–T5 chips), patient "urgent" flag alerts staff only; triage module required
- [x] FR-19 Wards and beds, live bed board; admins add wards/beds in Setup → Wards
- [x] FR-20 Assign / transfer / discharge / cleaning / out of service (FLOW 5.3); `can_manage_beds` permission for staff
- [x] FR-21 Bed waitlist — per ward, triage order, auto-hold freed beds for the next patient, manual holds, release/remove
- [ ] Legal/privacy review for health data in Pakistan

## Phase 4
- [ ] FR-24 SMS fallback, feedback, payments, multi-branch, subscriptions

## Change log
| Date | Change |
|---|---|
| 2026-11-27 | Initial docs created (AGENTS.md, docs/*) |
| 2026-11-27 | Phase 3 slice B: bed waitlist (triage order, auto-hold), manual holds, occupancy in reports; 143 tests. ADR-030 |
| 2026-11-27 | Phase 3 slice A: demo hospital, triage UI + urgent flag, wards/beds, bed board with admit/transfer/discharge/cleaning/maintenance, bed permission; 132 tests. ADR-029 |
| 2026-11-27 | Phase 2 slice C: reports (KPIs, arrivals by hour, daily stacked chart + table, by service); demo history; 116 tests. ADR-028 |
| 2026-11-27 | Phase 2 slice B: appointments (slots, book, reschedule, cancel, on-the-day activation, late no-show); live home banner; clockProvider; 105 tests. ADR-027 |
| 2026-11-27 | Phase 2 slice A: QR check-in, auto no-show + repeat no-show block, waiting-room display, language switcher; settings tab; 88 tests. ADR-024–026 |
| 2026-11-27 | Phase 1 slice 2: register business → pending → platform admin approve/suspend; setup screen (services, counters, hours/breaks/holidays, staff invites); joins blocked when closed; 67 tests. ADR-021–023 |
| 2026-11-27 | Phase 1 slice 1: customer search/branch/join/live ticket/leave; staff console (counters, call next, all ticket actions, transfer, walk-ins); 2nd demo business (City Clinic); 45 tests. ADR-019, ADR-020 |
| 2026-11-27 | Phase 0 skeleton: packages, folders, domain + queue rules, repository interfaces, FakeBackend, l10n (en/ur), router with role guards, placeholder screens, 36 tests. ADR-016–018 added |
