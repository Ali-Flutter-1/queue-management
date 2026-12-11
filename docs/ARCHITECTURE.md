# Architecture

Behaviour lives in [FLOW.md](FLOW.md). Requirements live in [PRODUCT.md](PRODUCT.md). This file says how it is built.

## 1. High-level design

```mermaid
flowchart TB
  subgraph Clients [Flutter - one codebase]
    CA[Customer app]
    SA[Staff / owner app]
    AW[Admin web]
    WD[Waiting-room display - web]
  end
  subgraph Backend [Backend - Serverpod, ADR-042]
    AUTH[Auth & tenants]
    BOOK[Booking]
    QE[Queue engine]
    HOS[Triage & beds]
    NOTI[Notifications]
    REP[Reports]
  end
  DB[(PostgreSQL)]
  RT[Realtime]
  FCM[FCM push]
  SMS[SMS / OTP provider]

  Clients --> AUTH & BOOK & QE & HOS & REP
  AUTH & BOOK & QE & HOS & REP --> DB
  QE & HOS --> RT --> Clients
  NOTI --> FCM
  AUTH --> SMS
  QE --> NOTI
```

| Component | Responsibility |
|---|---|
| Flutter apps | UI, local cache, receive push, subscribe to realtime for the live queue |
| Auth & tenants | Phone OTP, roles per business, business registration and approval |
| Booking | Join queue, slots, limits, cancel, reschedule, check-in |
| Queue engine | Ordering, call next, state transitions, wait estimates |
| Triage & beds | Priority, wards, bed board, allocation, waitlist |
| Notifications | Push (FCM), later SMS; records delivery |
| Reports | Aggregates from `ticket_events` and `bed_allocations` |
| PostgreSQL | Source of truth; transactions and constraints enforce NFR-2 |

The **critical operations** (create ticket, call next, assign bed) run as single server-side transactions that lock the branch row. The backend is Serverpod (ADR-042): `server/queue_server` (endpoints + business logic + migrations), `server/queue_client` (generated client for the app's `data/` layer), and `packages/queue_domain` (rules shared by app and server).

**Server endpoints:** `phoneAuth` (OTP → JWT), `account.me`, `discovery` (search, branch / business pages, public `watchBranch`), `queue` (signed-in customer: tickets, appointments, history, saved places, issues), `guest` (no-install ticket by link secret, waiting-room display by token), `staffQueue` (console), `setup` (registration, services, counters, hours, settings, staff, public link, display token, message log), `admin` (platform), `bed` (FR-19–21), `report` (report rows, customer reports). Every operation below runs on the server (ADR-043).

## 2. Data model

Postgres. All tenant-owned tables carry `business_id` so tenancy can be enforced by one rule (RLS policy or repository filter). `id` columns are UUID. Times are `timestamptz` (UTC); "today" is computed in `branches.timezone`.

```sql
-- people
users            (id, phone UNIQUE, name, language DEFAULT 'en', created_at, deleted_at)
device_tokens    (id, user_id, fcm_token, platform, updated_at)

-- tenants
businesses       (id, slug UNIQUE, listed_in_discovery bool DEFAULT true,   -- ADR-032
                  name, type /* barber|salon|clinic|hospital|bank|lab|other */,
                  status /* PENDING|APPROVED|SUSPENDED */, modules text[] /* queue,appointments,triage,beds */,
                  created_by, created_at)
branches         (id, business_id, name, address, lat, lng, timezone DEFAULT 'Asia/Karachi',
                  require_check_in bool DEFAULT false, no_show_minutes int DEFAULT 10, is_active,
                  customer_chooses_staff bool DEFAULT false, assignment_mode /* MANUAL|AUTO */ DEFAULT 'MANUAL')  -- ADR-033
staff_members    (phone, user_id NULL /* set when that phone signs in */, business_id,
                  branch_id NULL /* NULL = all branches */, role /* business_admin|staff */,
                  can_manage_beds bool, invited_by, created_at, UNIQUE (phone, business_id))   -- ADR-023

-- setup
services         (id, business_id, branch_id, name, avg_minutes, price NULL, max_queue int NULL, is_active,
                  allows_appointments bool DEFAULT false, slot_minutes int NULL, slot_capacity int DEFAULT 1)   -- ADR-027
businesses.owner_phone / created_by is shown to the platform admin.
counters         (id, business_id, branch_id, name, kind /* desk|chair|doctor|room */,
                  status /* OPEN|PAUSED|CLOSED */, current_staff_id NULL)
counter_services (counter_id, service_id, PRIMARY KEY (counter_id, service_id))
schedules        (id, business_id, branch_id, counter_id NULL, weekday 0-6, opens_at time, closes_at time)
schedule_breaks  (id, schedule_id, starts_at time, ends_at time)
holidays         (id, business_id, branch_id, counter_id NULL, date, reason)

-- queue
branch_daily_counters (branch_id, service_date date, last_token int, PRIMARY KEY (branch_id, service_date))
branch_daily_codes    (branch_id, service_date date, check_in_code char(6), PRIMARY KEY (branch_id, service_date))  -- ADR-024
display_tokens        (branch_id PRIMARY KEY, token text UNIQUE, rotated_at)                                       -- ADR-026
tickets          (id, business_id, branch_id, service_id, counter_id NULL,
                  customer_id NULL, walk_in_name NULL, walk_in_phone NULL,
                  source /* APP|WEB|STAFF */, guest_token_hash NULL,                 -- ADR-032
                  preferred_counter_id NULL,                                         -- ADR-033
                  eta_min_at_join int NULL, eta_max_at_join int NULL,                 -- ADR-034
                  kind /* QUEUE|APPOINTMENT */, service_date date, token_no int,
                  slot_time timestamptz NULL, priority smallint DEFAULT 3, urgent_flag bool DEFAULT false,
                  status, queue_entered_at, checked_in_at, called_at, started_at, completed_at,
                  cancelled_at, held_until (FR-37), idempotency_key UUID UNIQUE, created_by, created_at,
                  CHECK (customer_id IS NOT NULL OR walk_in_name IS NOT NULL))
  UNIQUE (branch_id, service_date, token_no)
  UNIQUE (business_id, customer_id) WHERE status IN ('BOOKED','WAITING','CALLED','IN_SERVICE')   -- FR-12
  INDEX  (branch_id, service_id, status, priority, queue_entered_at)                            -- call next
ticket_events    (id, business_id, ticket_id, from_status, to_status, action, by_user NULL,
                  reason NULL, idempotency_key NULL, at)
issue_reports    (id, business_id, branch_id, ticket_id UNIQUE, kind /* WRONG_WAIT|MISSED_TURN|OTHER */,
                  note varchar(500) NULL, created_at)                                -- FR-36, ADR-040
saved_places     (user_id, branch_id, created_at, PRIMARY KEY (user_id, branch_id))  -- FR-33, max 100 per user

-- hospital
wards            (id, business_id, branch_id, name, type /* GENERAL|ICU|EMERGENCY|... */)
beds             (id, business_id, ward_id, label, status /* AVAILABLE|RESERVED|OCCUPIED|CLEANING|MAINTENANCE */,
                  updated_at)
bed_allocations  (id, business_id, bed_id, ticket_id, started_at, ended_at NULL, assigned_by, released_by NULL)
  UNIQUE (bed_id)    WHERE ended_at IS NULL     -- one patient per bed
  UNIQUE (ticket_id) WHERE ended_at IS NULL     -- one bed per patient
bed_waitlist     (id, business_id, ward_id, ticket_id, added_at, status /* WAITING|OFFERED|DONE|CANCELLED */, offered_bed_id NULL)
  UNIQUE (ticket_id) WHERE status IN ('WAITING','OFFERED')    -- one active entry per patient
beds.reserved_for_ticket_id NULL   -- set while RESERVED (ADR-030)

-- messaging & audit
notifications    (id, business_id, branch_id, user_id NULL, ticket_id NULL, channel /* PUSH|WHATSAPP|SMS */, type /* CONFIRMED|NEAR_TURN|YOUR_TURN */,
                  to_phone NULL, params jsonb /* token, people_ahead, counter */, status /* QUEUED|SENT|FAILED */, created_at, sent_at NULL)
  UNIQUE (ticket_id, type)                                     -- each message once per ticket (ADR-037)
branches.notify_channel /* OFF|WHATSAPP|SMS */, branches.near_turn_at int DEFAULT 3
audit_log        (id, business_id NULL, actor_id, action, entity, entity_id, at, meta jsonb)
idempotency_keys (key UUID PRIMARY KEY, user_id, operation, response jsonb, created_at)  -- expire after 24h
```

Relationships: business 1–n branches; branch 1–n services, counters, wards; counter n–n services; ward 1–n beds; ticket 1–n events; bed 1–n allocations over time.

## 3. Operations (backend-agnostic API contract)

Names are operations; map them to REST routes or RPC functions once ADR-004 is decided. Every mutating operation accepts `idempotency_key`.

| Operation | Who | Notes |
|---|---|---|
| `auth.requestOtp(phone)` / `auth.verifyOtp(phone, code)` | anyone | Returns session |
| `business.register(...)` | customer → becomes business_admin | Status PENDING |
| `business.approve(id)` / `suspend(id)` | platform_admin | |
| `business.search(query, category, lat, lng, radius)` | anyone | Returns current wait per branch |
| `branch.details(id)` | anyone | Branch + active services with waiting count, open counters, estimate (`BranchDetails`) |
| `setup.myAdminBusinesses()`, `setup.branchesOf(business)` | business_admin | |
| `setup.servicesOf(branch)`, `setup.saveService(...)` | business_admin | Create or update; includes inactive |
| `setup.countersOf(branch)`, `setup.saveCounter(...)` | business_admin | Must serve ≥ 1 service of the same branch |
| `setup.scheduleOf(branch)`, `setup.saveSchedule(branch, schedule)` | staff read / admin write | Week + breaks + holidays; validated (FLOW §12) |
| `setup.staffOf(business)`, `setup.inviteStaff(phone, role)`, `setup.removeStaff(phone)` | business_admin | `LAST_ADMIN` guard |
| `admin.businesses(status?)`, `admin.setBusinessStatus(id, status)` | platform_admin | Pending first |
| `admin.overview()` | platform_admin | Cross-tenant **counts only** (ADR-039): approved/pending businesses, waiting now, served today, messages today by channel, businesses by type, per-branch live row |
| `slots.list(branch, service, date)` | anyone | Start times + remaining capacity (ADR-027) |
| `ticket.bookAppointment(branch, service, slotStart)` | customer | BOOKED; `SLOT_UNAVAILABLE` |
| `ticket.reschedule(id, slotStart)` | customer (owner) | BOOKED only |
| `ticket.create(branch, service, kind, slot?)` | customer / staff (walk-in) | FLOW 5.1 |
| `ticket.cancel(id)`, `ticket.reschedule(id, slot)` | customer / staff | |
| `ticket.checkIn(id, qrPayloadOrCode)` | customer | Must match today's branch code → `INVALID_CHECK_IN_CODE`. Staff use `ticket.act(checkIn)` |
| `discovery.savedPlaces(lat?, lng?)` | customer | Own saved places, newest first, approved businesses only, with live wait and open state |
| `discovery.setSaved(branchId, saved, idempotencyKey)` | customer | Save / unsave a place (max 100). Saving an unknown or unapproved branch is NOT_FOUND |
| `ticket.myHistory(limit = 50)` | customer | Own finished tickets (completed / cancelled / no-show), newest first, with business, branch and service names |
| `ticket.mine()` | customer | Active + recent |
| `ticket.position(id)` | customer | position + estimate range |
| `counter.open/pause/close(id)` | staff | |
| `counter.callNext(id)` | staff | FLOW 5.2; respects preferred counter |
| `counter.callTicket(counter, ticket)` | staff | Manual pick (ADR-033); `WRONG_COUNTER`, `NOT_CHECKED_IN`, `COUNTER_BUSY` |
| `ticket.recall/start/complete/skip/noShow/transfer(id, ...)` | staff | Validated against state machine |
| `ticket.setPriority(id, level)` | staff (hospital) | |
| `staff.myBranches()`, `staff.services(branch)`, `staff.counters(branch)` | staff | |
| `queue.board(branch)` | staff | Active tickets in call order as `BoardEntry` (ticket + display name + service + counter). Names: staff only |
| `display.board(branch, displayToken)` | display screen (no session) | Token numbers, counters, counts, check-in QR. `FORBIDDEN` on bad token |
| `setup.saveBranchLocation(branch, address, lat?, lng?)` | business_admin | Pin both-or-neither, valid range (ADR-038); no pin clears it |
| `setup.saveBranchSettings(branch, requireCheckIn, noShowMinutes)`, `setup.displayToken(branch)`, `setup.rotateDisplayToken(branch)` | business_admin | |
| _job_ `sweepNoShows()` | server, every minute | CALLED past deadline → NO_SHOW (ADR-025); BOOKED → WAITING 30 min before slot; un-checked-in appointment past slot + no-show min → NO_SHOW (ADR-027) |
| `beds.bedBoard(branch)` | any staff (beds module) | Wards → beds with current patient (ADR-029) |
| `beds.admissionCandidates(branch)` | bed managers | Today's patients without a bed, most urgent first |
| `beds.assignBed(bed, ticket)`, `beds.releaseBed(bed)`, `beds.transferBed(from, to)`, `beds.markBedCleaned(bed)`, `beds.setBedMaintenance(bed, on)` | admin or `can_manage_beds` | FLOW 5.3; `BED_TAKEN` |
| `beds.saveWard(...)`, `beds.addBed(ward, label)` | business_admin | Unique bed label per branch |
| `beds.addToWaitlist(ward, ticket)`, `beds.removeFromWaitlist(entry)`, `beds.reserveBed(bed, ticket)`, `beds.cancelReservation(bed)` | admin or `can_manage_beds` | ADR-030; freed beds auto-held for next patient |
| `ticket.flagUrgent(id)` | customer (owner), triage module | Alerts staff only |
| `ticket.pushBack(id)` / `public.guestPushBack(id, token)` | customer (owner) / link holder | FR-37. Sets `held_until = now + 5 min` once, WAITING only (`INVALID_TRANSITION` otherwise) |
| `ticket.reportIssue(id, kind, note?)` | customer (owner) | FR-36. Tickets from the last 7 days, one report per ticket (`ALREADY_REPORTED`), note ≤ 500 chars |
| `public.businessPage(slug)` | anyone (no session) | Approved businesses only; `NOT_FOUND` |
| `public.joinAsGuest(branch, service, name, phone?)` | anyone (no session) | Returns ticket + access token (ADR-032) |
| `public.guestReportIssue(id, token, kind, note?)` | holder of the ticket link | Same rules as `ticket.reportIssue` |
| `public.guestPosition / guestCancel / guestCheckIn(id, token, …)` | holder of the ticket link | `FORBIDDEN` on bad token |
| `setup.savePublicProfile(business, slug, listed)` | business_admin | `INVALID_INPUT`, `SLUG_TAKEN` |
| `waitlist.add/remove(ward, ticket)` | staff | |
| `reports.customerReports(branch, from, to)` | business_admin | FR-36 reports, newest first; token number, kind, note, service |
| `reports.branchReport(branch, from, to)` | business_admin | ≤ 92 days, inclusive dates; `BranchReport` (ADR-028) |

Error codes the app must handle: `RATE_LIMITED`, `WRONG_COUNTER`, `SLUG_TAKEN`, `SLOT_UNAVAILABLE`, `TOO_EARLY`, `TOO_MANY_NO_SHOWS`, `INVALID_CHECK_IN_CODE`, `INVALID_INPUT`, `LAST_ADMIN`, `COUNTER_BUSY`, `INVALID_OTP`, `NOT_FOUND`, `NETWORK`, `QUEUE_EMPTY`, `ALREADY_HAS_ACTIVE_TICKET`, `QUEUE_FULL`, `BRANCH_CLOSED`, `INVALID_TRANSITION`, `BED_TAKEN`, `NOT_CHECKED_IN`, `FORBIDDEN`, `BUSINESS_NOT_APPROVED`.

Realtime channels and events: see FLOW.md section 9.

## 4. Flutter structure

```
lib/
  main.dart                     # ProviderScope + QueueApp
  app/                          # MaterialApp.router, theme, router.dart (go_router + role guards)
  core/
    domain/                     # SHARED entities, enums, state machines, queue_rules.dart (ADR-016)
    auth/                       # Session model
    realtime/                   # RealtimeClient interface, BranchEvent types, provider, live_query.dart
    errors/                     # AppFailure / AppErrorCode, failure_message.dart (l10n mapping)
    l10n/                       # app_en.arb, app_ur.arb, l10n_labels.dart (enum → text); generated/ = `flutter gen-l10n` output
    fake_backend/               # in-memory backend implementing every repository (until ADR-004)
    settings/                   # device-local settings (language) via SettingsStore / shared_preferences
    utils/                      # run_action.dart (snackbar errors), clock.dart (clockProvider for UI "now")
    config/  network/           # (empty) env/flavors, HTTP client — add when the backend exists
  features/
    auth/
    discovery/                  # search, business/branch details
    booking/                    # join queue, slots, my tickets
    queue/                      # live position screen
    staff_console/              # counter view, call next, walk-ins, queue board
    triage/                     # hospital priority
    beds/                       # bed board (admit, transfer, discharge, cleaning, maintenance, holds) + ward waitlists
    business_setup/             # register, services, counters, hours, staff, settings (check-in, no-show, display link)
    display/                    # waiting-room screen (/display/:branchId?t=token)
    public_web/                 # public business page (/b/:slug) + guest ticket (/t/:id?k=…), signed out
    reports/
    platform_admin/
      <feature>/
        data/                   # DTOs, remote data source, repository impl (BACKEND-SPECIFIC CODE ONLY HERE)
        domain/                 # entities, repository interfaces, use cases (pure Dart, no Flutter/backend imports)
        presentation/           # screens, widgets, Riverpod controllers
test/                           # mirrors lib/
```

Rules:
- `domain/` imports nothing from `data/` or `presentation/` and no backend SDK.
- `presentation/` talks to use cases / repository interfaces through Riverpod providers, never to a backend SDK directly.
- Each feature's `data/<feature>_providers.dart` binds its repository interface. Today they all point to `FakeBackend`. Swapping backends = new `data/` implementations + changing those provider bodies; nothing else changes.
- Ticket status, bed status, roles are Dart enums in `domain/` with a single mapping to/from wire strings.
- Pure queue logic that is also useful on the client (e.g. formatting an estimate range, allowed staff actions for a status) lives in `domain/` and is unit-tested.

## 5. Security

- Auth: short-lived access token + refresh token.
- Authorisation on every operation: role at that business AND record's `business_id` matches. (Supabase: RLS policies + `SECURITY DEFINER` functions for critical ops. Custom: middleware + repository-level tenant filter.)
- Customers read only their own tickets; position/counts for others are anonymous.
- Display screens authenticate with a per-branch display token that can only read the public board.
- Hospital data: minimal, encrypted at rest, reads logged to `audit_log`.
- Rate-limit OTP requests and ticket creation per phone/device.

## 6. Testing strategy

- Unit: ordering, estimate, state machine (Dart `domain/` + server-side).
- Concurrency (server): two `callNext` at the same time on two counters → different tickets; same counter → one succeeds. Two `assign` on one bed → one `BED_TAKEN`. Parallel `create` → unique tokens.
- Widget tests for main screens; integration test of join → call → complete.
- Load test: a few thousand simulated clients on one branch channel.
- Pilot: one barber shop and one clinic before public launch.
