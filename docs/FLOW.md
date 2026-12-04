# Flows and rules

Everything here is **behaviour**, independent of which backend we pick. If code disagrees with this file, either the code is wrong or this file needs an update plus an ADR.

## 1. Big picture

```mermaid
flowchart LR
  C[Customer app] -- join / cancel --> B[Backend]
  S[Staff console] -- walk-in / call next / triage / beds --> B
  B -- read/write --> DB[(PostgreSQL)]
  B -- live events --> RT[Realtime channel per branch]
  RT --> C
  RT --> S
  RT --> D[Waiting-room screen]
  B -- push --> FCM[FCM] --> C
```

## 2. Ticket state machine

```mermaid
stateDiagram-v2
  [*] --> BOOKED: appointment created
  [*] --> WAITING: remote join / walk-in
  BOOKED --> WAITING: check-in (or slot day starts, if check-in not required)
  WAITING --> CALLED: call next / call specific
  CALLED --> IN_SERVICE: start
  CALLED --> CALLED: recall
  CALLED --> WAITING: skip (back in line)
  CALLED --> NO_SHOW: no-show / timeout
  WAITING --> NO_SHOW: left / appointment never checked in
  BOOKED --> NO_SHOW: staff marks
  IN_SERVICE --> COMPLETED: complete
  IN_SERVICE --> WAITING: transfer to another service/counter
  BOOKED --> CANCELLED: customer/staff cancel
  WAITING --> CANCELLED: customer/staff cancel
  COMPLETED --> [*]
  CANCELLED --> [*]
  NO_SHOW --> [*]
```

- **Active** states: `BOOKED`, `WAITING`, `CALLED`, `IN_SERVICE`. A customer can hold at most one active ticket per business (FR-12).
- **Terminal** states: `COMPLETED`, `CANCELLED`, `NO_SHOW`.
- **Skip is an action, not a stored status** (ADR-017): the ticket goes straight back to `WAITING` and a `ticket_events` row with `action = 'skip'` records it. New position: see Q-2 in DECISIONS.md (default: keeps its original place).
- Any transition not in this diagram is rejected by the server.
- Every transition writes a `ticket_events` row: `from_status, to_status, by_user, at, reason`.

## 3. Queue ordering ("who is next")

For a counter, the candidates are `WAITING` tickets of the services that counter serves, at that branch, for today (branch timezone). If the branch has `require_check_in = true`, only tickets with `checked_in_at` set are candidates; the others **keep their place** and become callable once they check in (ADR-024).

A ticket with `held_until > now` ("Need 5 more minutes", ADR-041) is **not** a candidate for "call next" or auto-assign, even if nobody else is waiting. It keeps its place and becomes callable again when the hold ends; the minutely job re-announces the branch so boards and estimates refresh. Staff can still call it by hand.

Sort key, in order:

0. Held tickets (`held_until > now`) after all others. This keeps boards, positions and estimates honest during the hold.
1. `priority` ascending (triage 1 = most urgent). Non-hospital tickets all have the default priority `3`, so this has no effect for them.
2. Appointment due: tickets with `slot_time <= now` come before walk-ins/remote joins of the same priority, ordered by `slot_time`.
3. `queue_entered_at` ascending (time the ticket entered `WAITING`). Check-in does not change it.

Ties broken by `token_no`.

## 4. Estimated wait (ADR-034)

Simulate the line (`lib/core/domain/eta.dart`):

```
for each OPEN counter c:
  free_at[c] = remaining time of its current customer
               (service avg × c.speed − time since start; 0 if idle)
for each callable WAITING ticket ahead, in call order (§3):
  c = earliest-free counter that offers its service (and is its preferred counter, if any)
  free_at[c] += service avg of that ticket × c.speed
wait = free_at of the earliest-free counter that can serve the target
```

A held ticket's own estimate is never shorter than the minutes left on its hold.

- *service avg* = rolling average of the last 20 completed of that service (fallback: configured `avg_minutes` until 5 samples).
- *speed* = mean of the counter's last 20 (actual ÷ expected), needs 5 samples, clamped 0.5–2.0.
- Shown as a range: `floor(wait × 0.8)` – `ceil(wait × 1.2)` minutes; "No wait" under a minute.
- No open counter can serve it → fall back to `people_ahead × avg ÷ max(1, open_counters)`.
- In hospitals show "urgent cases may be seen first". The estimate at join is stored and scored in reports.

## 5. Critical operations (must be atomic on the server)

### 5.1 Create ticket (join queue / walk-in)

```mermaid
sequenceDiagram
  participant App
  participant Server
  participant DB
  App->>Server: create_ticket(branch, service, idempotency_key)
  Server->>DB: BEGIN
  Server->>DB: check business approved, branch open now, service active
  Server->>DB: check customer has no active ticket at this business
  Server->>DB: check queue size < service.max_queue
  Server->>DB: UPDATE branch_daily_counters SET last_token = last_token + 1 RETURNING last_token
  Server->>DB: INSERT ticket (token_no, status WAITING) + ticket_event
  Server->>DB: COMMIT
  Server-->>App: ticket + token + estimate
  Server->>Server: broadcast queue.updated, push "confirmed"
```

- Token counter row key: `(branch_id, service_date)` with `service_date` in **branch timezone**. Insert the row on first ticket of the day (`INSERT … ON CONFLICT DO UPDATE`).
- DB unique index `(branch_id, service_date, token_no)` is the last line of defence.
- DB partial unique index on active tickets per `(business_id, customer_id)` enforces FR-12 even under races.
- Same `idempotency_key` returns the same ticket instead of creating a second one.

### 5.2 Call next

```
call_next(counter_id, staff_id, idempotency_key):
  BEGIN
    SELECT counter FOR UPDATE                       -- one call at a time per counter
    verify staff belongs to counter's branch and counter is OPEN
    if counter already has a CALLED/IN_SERVICE ticket: error "finish current first"
    t = first candidate by the sort key in section 3
        FOR UPDATE SKIP LOCKED                      -- two counters never get the same ticket
    if none: return QUEUE_EMPTY
    t.status = CALLED; t.counter_id = counter_id; t.called_at = now()
    INSERT ticket_event
  COMMIT
  broadcast queue.updated + ticket.called
  push "your turn" to t.customer; "almost your turn" to those now 1–3 ahead
```

### 5.3 Assign bed

```
assign_bed(bed_id, ticket_id, staff_id):
  BEGIN
    UPDATE beds SET status = 'OCCUPIED'
      WHERE id = bed_id AND status IN ('AVAILABLE','RESERVED')
      RETURNING id
    if no row: error BED_TAKEN  (someone else got it; app refreshes the board)
    INSERT bed_allocations (bed_id, ticket_id, started_at = now(), assigned_by)
      -- partial unique index: one open allocation per bed and per ticket
  COMMIT
  broadcast bed.updated
```

Release/discharge: close allocation (`ended_at = now()`), bed → `CLEANING`. Staff marks cleaned → `AVAILABLE`. Then offer the bed to the top of the ward's waitlist (by triage level, then waiting time).

## 6. Bed state machine

```mermaid
stateDiagram-v2
  [*] --> AVAILABLE
  AVAILABLE --> RESERVED: reserve for waitlisted patient
  RESERVED --> AVAILABLE: reservation expires/cancelled
  AVAILABLE --> OCCUPIED: assign
  RESERVED --> OCCUPIED: assign
  OCCUPIED --> CLEANING: discharge / transfer out
  CLEANING --> AVAILABLE: cleaned
  AVAILABLE --> MAINTENANCE
  MAINTENANCE --> AVAILABLE
```

## 7. End-to-end: customer journey

1. Customer opens app → searches → picks business, branch, service. Sees current wait.
2. Taps **Join** → server runs 5.1 → app shows token, position, estimate, and subscribes to the branch realtime channel.
3. As the queue moves, app receives `queue.updated` and recomputes/refetches position. Push at 3 ahead.
4. (Phase 2) On arrival, scans the branch QR → `checked_in_at` set.
5. Staff calls → push "your turn, counter 2". Waiting-room screen shows the token.
6. Staff starts and completes service → ticket `COMPLETED` → app shows "done" and (phase 4) asks for feedback.
7. If customer doesn't show within `no_show_minutes` → `NO_SHOW`. Repeated no-shows (e.g. 3 in 30 days) temporarily block remote joining at that business.

## 8. End-to-end: hospital patient

1. Patient joins OPD/emergency queue (or reception creates a walk-in). Optional "urgent" flag → alerts staff only.
2. Triage nurse sets priority 1–5 (`set_priority`) → ticket re-sorts, all estimates update, event logged.
3. Doctor's counter calls next (5.2) → patient seen.
4. If admitted: staff assigns a bed (5.3). Ward full → patient goes on that ward's waitlist.
5. Discharge → bed `CLEANING` → `AVAILABLE` → next waitlisted patient offered the bed.

## 9. Realtime and notifications

Realtime channel per branch. Events carry **no personal data**, only ids/tokens/counts:

| Event | Payload | Who listens |
|---|---|---|
| `queue.updated` | branch_id, service_id, version | Customers in that queue, staff, display |
| `ticket.called` | ticket_id, token_no, counter name | Display, staff, that customer |
| `bed.updated` | bed_id, status | Staff bed board |

Clients treat events as "something changed, refetch" (using `version` to skip stale ones). This keeps the protocol simple and the server authoritative.

Customer messages (ADR-037): after each queue change the server checks the branch's active tickets with `messagesDue` (`lib/core/domain/notifications.dart`) and writes **confirmed**, **N ahead**, **your turn** and **delayed** to the `notifications` outbox, each once per ticket. "Delayed" also runs from the minutely job, because a stalled line changes only the clock. App users get push (FCM); walk-ins and web guests with a phone get WhatsApp or SMS if the branch turned it on. A sender drains the outbox and records delivery status.

## 10. Offline and retries

- Customer app caches last ticket state and shows "updated 2 min ago" when offline.
- Every mutating call carries a client-generated `idempotency_key` (UUID). The server stores it and returns the original result on repeat. Staff app may queue actions while offline and retry them in order.
- The app never reorders the queue locally.

## 11. Day rollover

- "Today" is per branch timezone.
- At branch closing time (or a nightly job), still-`WAITING`/`CALLED` tickets of that day are closed as `CANCELLED` with reason `day_closed` (exact rule: see Q-3 in DECISIONS.md).
- Token numbers restart at 1 the next day.

## 12. Opening hours (FR-5, ADR-021)

- Each branch has 7 `DayHours` (Monday first): `open` range or closed, plus breaks. Times are minutes from branch-local midnight; `1440` = 24:00.
- Holidays are branch-local dates; the whole day is closed.
- `isOpenAt(local)` = not a holiday AND inside today's open range AND not in a break. End times are exclusive.
- Remote join checks `isOpenAt(now)` → `BRANCH_CLOSED`. Walk-ins added by staff skip this check.
- Validation (client and server): close after open; breaks inside hours; breaks don't overlap → `INVALID_INPUT`.

## 13. Business onboarding (FR-2, FR-3, ADR-022, ADR-023)

```mermaid
sequenceDiagram
  participant Owner
  participant Server
  participant Admin as Platform admin
  participant Customer
  Owner->>Server: registerBusiness(name, type, branch, address)
  Server-->>Owner: business PENDING, owner = business_admin
  Owner->>Server: add services, counters, hours, invite staff (by phone)
  Admin->>Server: setBusinessStatus(APPROVED)
  Customer->>Server: search → now visible → join
```

## 14. Check-in, no-show and the waiting-room screen (FR-15–17)

```mermaid
sequenceDiagram
  participant C as Customer app
  participant D as Waiting-room screen
  participant S as Server
  participant St as Staff console
  D->>S: displayBoard(branch, displayToken)
  S-->>D: now serving, up next, QR "queue:checkin:<branch>:<today's code>"
  C->>S: checkIn(ticket, scanned QR or typed code)
  S-->>C: checked_in_at set (keeps place)
  St->>S: callNext → only checked-in tickets
  S-->>C: CALLED, deadline = called_at + no_show_minutes
  Note over S: every minute: CALLED past deadline → NO_SHOW
```

- Display data never includes names. Wrong/rotated token → `FORBIDDEN` → screen asks to reopen the link.
- Customer ticket screen shows a check-in card while `requiresCheckIn`, and "Please arrive within N minutes" while CALLED.
- 3 no-shows at a business in 30 days → `TOO_MANY_NO_SHOWS` on remote join (ADR-025).

## 15. Appointments (FR-14, ADR-027)

```mermaid
sequenceDiagram
  participant C as Customer
  participant S as Server
  C->>S: slots(branch, service, date)
  S-->>C: start times + remaining capacity
  C->>S: bookAppointment(slot) → BOOKED, token of that day
  C->>S: reschedule(ticket, newSlot) (optional, BOOKED only)
  Note over S: job: slot − 30 min → WAITING (queue_entered_at = slot)
  Note over S: slot due → called before walk-ins of same priority
  Note over S: check-in branch: not checked in by slot + no-show min → NO_SHOW
```

- Errors: `SLOT_UNAVAILABLE` (full, not a slot boundary, too soon, outside window), `TOO_EARLY` (check-in before the day), plus FR-12 / no-show limits.
- The customer home banner and ticket screen show "Appointment <day> at <time>" while BOOKED.

## 16. Reports (FR-22, ADR-028)

Staff console (admin) → Reports. Range: Today / last 7 / last 30 days (branch-local dates). Shows: served, average wait, no-show rate, average service time, **revenue**, **left without service** (rate, count, how long they had waited) (ADR-035); a **Staff** table (served, avg service, speed, no-shows, revenue); ticket mix (walk-ins / online / appointments / cancelled); arrivals by hour (busiest hour labelled); served + no-shows per day (chart or table); per-service table.

## 17. Hospital: triage and beds (FR-18–20, ADR-029)

- **Triage:** staff console → ⋮ on a waiting patient → *Set triage level* (1–5). The line re-sorts immediately for everyone (FLOW §3 rule 1). Patients can tap *I need urgent attention* on their ticket: staff see a ❗ next to the name; order does not change.
- **Bed board** (staff console → bed icon): wards with beds; each bed shows icon + status label (+ patient and "since" when occupied). Tap a bed (bed managers only):
  - AVAILABLE/RESERVED → *Assign patient* (today's patients without a bed, most urgent first) or *Take out of service*.
  - OCCUPIED → *Move to another bed* (transfer) or *Discharge* (→ CLEANING).
  - CLEANING → *Mark cleaned* (→ AVAILABLE). MAINTENANCE → *Back in service*.
- Every bed change emits `bed.updated`; boards refetch live. A lost race shows "That bed was just taken" and refreshes.
- Setup → **Wards** (admins): add a ward with N beds (labels `<prefix>-1..N`), add single beds later.

## 18. Bed waitlist (FR-21, ADR-030)

```mermaid
sequenceDiagram
  participant N as Nurse
  participant S as Server
  N->>S: addToWaitlist(ward, patient)
  Note over S: order = triage level, then time added
  S-->>N: if a bed is free → bed RESERVED for first patient (OFFERED)
  Note over S: bed cleaned / back in service → hold for next WAITING patient
  N->>S: assignBed(held bed, that patient) → OCCUPIED, entry DONE
  N->>S: cancelReservation(bed) → patient off list, bed to next patient
```

Bed board shows each ward's waitlist (position, name, T-level, "Bed G-5 held" or "added 10:42") and "Held for <name>" on reserved beds. Reserved-bed actions: *Admit <name>*, *Release hold*. Available-bed actions add *Hold for a patient*.

## 19. No-install join: public page and guest ticket (FR-25, FR-26, ADR-032)

```mermaid
sequenceDiagram
  participant V as Visitor (phone browser, no app)
  participant S as Server
  participant St as Staff console
  V->>S: GET /b/<slug> (scanned shop QR or shared link)
  S-->>V: business, services, live wait, open/closed
  V->>S: joinAsGuest(service, name, phone?)
  S-->>V: ticket + secret → redirect /t/<id>?k=<secret>
  St->>S: callNext / start / complete
  S-->>V: branch events → page refetches position (live)
  V->>S: guestCheckIn(code) / guestCancel()
```

- Staff see guests like any customer, with a 🌐 "Web" marker.
- Admin: Setup → Settings → *Public page*: link name, "Show in search", open/copy link, printable **join QR**.

## 20. Per-staff queues and assignment (FR-29, ADR-033)

- Branch settings: **Customers can choose who serves them** (off by default) and **Assign the next customer: Manually / Automatically**.
- Join (app or web): if choosing is on, a sheet asks *Who would you like?* → "Anyone available" or a counter, each with its own wait. The ticket shows "With Chair 2"; staff see "for Chair 2".
- A preferred ticket is a call candidate only for that counter (FLOW §3 order otherwise).
- Manual: *Call next* or ⋮ → *Call to my counter* on a specific customer.
- Automatic: whenever something changes (join, complete, no-show, counter opened…), each open idle counter is given its next candidate; staff just Start / Complete. Skip sends the ticket to the back of the line.

