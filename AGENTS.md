# AGENTS.md

Read this first. It is the entry point for any coding agent (or new developer) working on this repo.

## What this project is

**Queue** (working name) is a multi-tenant queue and appointment platform for any business where customers wait: clinics, hospitals, barbers, salons, labs, banks. Customers join a queue or book a slot from their phone and watch their live position. Staff run the queue from a console. Hospitals get two extra modules: **triage priority** and **bed management**.

It is a **real product meant for launch** (first market: Pakistan, Urdu + English), not a demo. Build for correctness under concurrency, security and multi-tenancy from day one.

## Current state

- **Phase 0 skeleton is in place**: shared domain (`lib/core/domain/`), repository interfaces per feature, an in-memory `FakeBackend` (`lib/core/fake_backend/`) behind every repository, l10n (en/ur), go_router with role guards, and placeholder screens (login works; customer home lists businesses; staff console shows the board).
- **Demo logins** (fake backend): OTP is always `123456`. `03000000001` = admin of "Fade Barbers", `03000000002` = admin of "City Clinic", `03000000003` = admin of "Green Valley Hospital" (triage + beds), `03000000009` = platform admin, any other number = customer (who can register a business or be invited as staff).
- **Phase 1 slices 1 and 2 are done** on the fake backend:
  - Slice 1: customer search → branch page → join → live ticket → leave; staff console with counters, call next, every ticket action, transfer, walk-ins.
  - Slice 2: register business (pending) → platform admin approves; business setup (services, counters, hours/breaks/holidays, staff invites); joins refused when closed.
  - Phase 2 slice A: QR check-in, auto no-show, waiting-room display (`/display/<branchId>?t=<token>`, open from Business setup → Settings), language switcher.
  - Phase 2 slice B: appointments — Book button on bookable services, day/time picker, reschedule & cancel from the ticket screen.
  - Phase 2 slice C: reports (staff console → chart icon, admins only), with CSV / PDF export (ADR-047).
  - Phase 3 slice A: triage (console menu + chips, patient urgent flag), bed board (staff console → bed icon), Setup → Wards, staff "Can manage beds".
  - Phase 3 slice B: bed waitlist per ward (auto-holds freed beds), manual holds, bed occupancy in reports.
  - Pilot readiness slice 1: public page `/b/<slug>` and no-install guest ticket `/t/<id>?k=<secret>` (both signed out), join QR + link name + "Show in search" in Setup → Settings. Demo links: `/b/fade-barbers`, `/b/city-clinic`, `/b/green-valley-hospital`.
  - Pilot readiness slice 2: per-staff queues — Setup → Settings: "Customers can choose who serves them" + "Assign the next customer: Manually / Automatically"; console ⋮ → "Call to my counter".
  - Pilot readiness slice 3: wait estimates simulate the line (`lib/core/domain/eta.dart`); reports show estimate accuracy; search sorts by shortest wait.
  - Pilot readiness slice 4: reports add revenue, "left without service", and a Staff table.
  - Pilot readiness slice 5: customer messages (FR-27, ADR-037) decided + logged in the fake backend (`backend.outbox`), Setup → Settings → "Customer messages"; nothing is really sent until a provider is chosen; includes "delayed". CI runs analyze + test on GitHub.
  - Search "Nearest" (FR-28) with device location; compact business header on phones.
  - Registration is 3 steps with a map pin; Setup → Settings → Venue location; platform admin opens on an Overview (counts only, ADR-039).
  - "Need 5 more minutes" on app/web tickets (FR-37, held tickets skipped by call next); draft Terms/Privacy at `/legal/terms|privacy` (ADR-041).
  - Help & support (`/home/help`): FAQ + FR-36 issue reports (app and web ticket) → Reports → "Customer reports" (ADR-040).
  - Saved places (`/home/saved`, FR-33): bookmark icon on home cards and the branch page; Profile → "Saved places".
  - Customer Profile & history (`/home/profile`) with bottom bar Explore / Live ticket / Profile. Demo customer `03001234567` has past visits in the app's demo data.
  - Next: **Pilot readiness** in ROADMAP.md (backend decision, no-install web ticket, public business page, WhatsApp/SMS, per-staff queues, better ETA, subscriptions). Legal review before hospitals go live. Phase 1 slice 3 (real OTP + push) still waits on ADR-004. See ROADMAP.md.
- Demo data: the app's fake backend also seeds 14 past days of finished tickets for reports (`seedHistory: true`; tests usually leave it off).
- Demo data: "Fade Barbers" (2 walk-ins waiting, Chair 1 open, Chair 2 closed) and "City Clinic" (shows the not-an-emergency notice).
- **Backend: Serverpod (Dart), ADR-042.** `packages/queue_domain/` holds the rules shared by app and server (app's `lib/core/domain/*` re-export it). `server/queue_server/` implements every repository operation (slices 1–3) with integration tests; its dev seed matches the demo logins. The app runs on `FakeBackend` by default; `--dart-define=BACKEND=server` switches it to `ServerBackend` (`lib/core/server_backend/`, ADR-043). Keep UI on repository interfaces (ADR-006).
- Hosting: Railway (ADR-051, docs/DEPLOY.md); public demo uses `QUEUE_DEMO_MODE=1` (code 123456) until an SMS provider is chosen.
- Git: `main` on https://github.com/Ali-Flutter-1/queue-management. Commit/push only when asked. CI: `.github/workflows/ci.yml` (analyze + test).
- Progress is tracked in [docs/ROADMAP.md](docs/ROADMAP.md).

## Documents (read in this order)

| File | What it contains | Read when |
|---|---|---|
| [docs/STRATEGY.md](docs/STRATEGY.md) | Vision, who pays, beachhead market, pricing hypotheses, risks, metrics, gap analysis | Prioritising work; product questions |
| [docs/PRODUCT.md](docs/PRODUCT.md) | Roles, functional + non-functional requirements (FR-x / NFR) | Always, before building a feature |
| [docs/FLOW.md](docs/FLOW.md) | State machines, queue ordering, step-by-step flows with diagrams | Touching tickets, queue, beds, notifications |
| [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) | HLD, data model / schema, operations (API), Flutter structure | Writing any code |
| [docs/DECISIONS.md](docs/DECISIONS.md) | Decision log (ADRs): what is decided, what is open, and why | Before changing anything structural |
| [docs/ROADMAP.md](docs/ROADMAP.md) | Phases and task checklist with status | Picking up work; update when you finish work |

## Rules for agents

### Must
1. **Check DECISIONS.md before making a structural choice.** If a decision is `Accepted`, follow it. If you need to change it, add a new ADR that supersedes it. Never silently contradict one.
2. **Record new decisions.** If you choose a library, pattern or rule that others must follow, add an ADR (short is fine).
3. **Update ROADMAP.md** when you start or finish a task.
4. **Keep UI backend-agnostic**: UI and controllers depend only on repository interfaces in `domain/`. Backend-specific code (FakeBackend, Serverpod client) lives only in `data/`.
19. **Rules live in `packages/queue_domain`** (pure Dart, no Flutter). Add new rules there, not in the app or the server. Server rules: lock the branch row for queue changes, `once()` for idempotency, `saveTransition()` for audit rows, `requireStaffAt()` for tenant checks, `serverClock()` for time (ADR-042). Rules that span branches (per business / per customer) also take `lockBusiness()`; DB guard indexes live in `db_guards.dart` (ADR-048). Signed-out endpoints get `rateLimitIp()` (ADR-050); behind a proxy set `QUEUE_TRUST_PROXY=1`.
5. **The server is the single source of truth for queue order, token numbers and bed status.** The app never computes who is next or assigns token numbers locally.
6. **Every query is scoped to a tenant** (`business_id`). No endpoint, RPC or table policy may return another business's data.
7. **Concurrency-critical operations are atomic on the server**: create ticket + token number, call next, assign bed. See FLOW.md section 5.
8. **Every state change writes a `ticket_events` row** (audit + reports).
9. **All user-facing strings go through l10n**. No hardcoded UI text. The app is **English only for now** (ADR-044): the Urdu switch is hidden unless built with `--dart-define=URDU=true`. Add keys to `app_en.arb`; adding the Urdu to `app_ur.arb` is optional until Urdu returns (missing keys fall back to English); map `AppFailure` codes to messages in `core/errors/failure_message.dart`.
10. **Unit tests for queue logic** (ordering, wait estimate, state transitions) are required, not optional. `lib/core/domain/queue_rules.dart`, `eta.dart` and their tests are the spec any server implementation must match.
11. **Every mutating repository call takes an `idempotencyKey`** generated once per user intent (not per retry) with `uuid`.
12. **Run `flutter analyze` and `flutter test` before saying a task is done.**
13. **Live screens use `liveQuery` / `StreamProvider`** (fetch, then refetch on each branch event). Don't poll. To wait on several branch streams, listen to each and complete a `Completer` (see `myActiveTicketsProvider`); **don't use `StreamGroup.merge`** — its events arrived late under widget tests.
17. **UI follows ADR-036 and ADR-045**: accent tints come from `context.tones` (works in light and dark), never `AppColors.*` or `Colors.white` in screens (text on primary is `colorScheme.onPrimary`); use `Pill`, `AppLogo`, `LanguageToggle` from `lib/app/`; customer screens sit in `ReadableWidth`; loading states use `LoadingSkeleton`; new screens must pass `large_text_test.dart` (200% text); business pages use `StaffShell`; don't nest business pages under the `/staff` route; rows of chips/pills must wrap on phones. Widget tests of long pages set a tall window (see `_tallWindow` in `test/features/queue_flow_test.dart`).
16. **Charts**: build with plain widgets (no chart package yet). Series colours come from `ChartColors` in `lib/features/reports/presentation/report_charts.dart` (validated categorical slots 1–2, separate light/dark steps); text never uses series colours; every chart has tooltips and a table alternative.
15. **UI "now" comes from `clockProvider`** (`lib/core/utils/clock.dart`), never `DateTime.now()` directly in widgets that tests need to control. Server-side decisions use the backend's clock.
14. **Widget-test full flows with `FakeBackend`**: override `fakeBackendProvider`, use `backend.actAs(phone, ...)` to act as another user. See `test/features/queue_flow_test.dart`.

17. **Keep the staff side one-tap.** Staff are the daily users and the queue's accuracy depends on them (STRATEGY.md §2). Every common action must be one tap from the console.
18. **Never require the customer app.** Anything a customer can do in the app should also work from a web link (FR-25, ADR-031).

20. **Offline (ADR-046)**: error states use `ErrorRetryView` with `onRetry: () => ref.invalidate(...)`, not bare text; user actions go through `runAction` (or catch and show `failureMessage`); never let a repository call's error escape a callback.

### Must not
- Show customer names on public screens (waiting-room display) or to other customers. Token numbers only.
- Store diagnoses or medical details. Hospital data is limited to triage level, ward, bed and timestamps.
- Let a customer set their own triage level. Customers can only raise an "urgent" flag that alerts staff.
- Add the pub.dev package named `queue`: it clashes with this app's package name (`package:queue/...`).
- Commit secrets (API keys, service-role keys, `.env`).

## Tech (decided parts)

- Flutter (SDK ^3.10), one codebase: customer app, staff/owner app (role-based), admin web, waiting-room display.
- Other packages: `uuid`, `intl`, `geolocator` ("Nearest" sort only, ADR-038; use `locationServiceProvider`, override it in tests), `mobile_scanner` (QR scan; camera permission set for iOS/macOS, Android via plugin), `qr_flutter`, `shared_preferences` (device settings: language), `pdf` + `share_plus` + `web` (report export, ADR-047; save files via `fileSharerProvider`).
- State: **Riverpod**. Routing: **go_router**. Architecture: feature-first clean architecture (`data / domain / presentation`).
- Backend: **Serverpod 3.4** (ADR-042) on **PostgreSQL** (ADR-003). Sign-in: phone OTP → Serverpod JWT.
- Push: **Firebase Cloud Messaging**.

## Commands

```bash
flutter pub get
flutter gen-l10n        # after editing lib/core/l10n/*.arb (also runs on build)
flutter analyze
flutter test
flutter run            # pick a device
flutter run -d chrome --web-port 5000  # admin web (the server uses 8080)
flutter run -d chrome --web-port 5000 --dart-define=BACKEND=server  # app on the local server
flutter test test_server   # app's ServerBackend end to end against the running dev server (not in CI)

# Server (needs PostgreSQL on localhost:5432 with databases queue + queue_test;
# config/passwords.yaml is local only, never committed)
cd server/queue_server
dart run bin/main.dart --apply-migrations   # dev server on :8080, seeds demo data
dart test                                   # integration tests (real DB)
serverpod generate                          # after editing lib/src/models or endpoints
serverpod create-migration                  # after changing tables
```

## Glossary

| Term | Meaning |
|---|---|
| Business / tenant | A registered organisation. All data belongs to one tenant. |
| Branch | A physical location of a business. Queues are per branch. |
| Service | Something a customer queues for (e.g. "Haircut", "OPD consultation"), with an average duration. |
| Counter / provider | Who serves: a desk, chair, doctor or room. Staff call tickets to a counter. |
| Ticket | One customer's place in a queue or one appointment. Has a token number. |
| Token number | Human-readable number per branch per day (e.g. A-017). |
| Walk-in | Ticket created by staff for a customer with no app. |
| Triage level | 1 (most urgent) to 5. Hospital only, set by staff. |
| Ward / bed | Hospital module. Beds have their own state machine. |
