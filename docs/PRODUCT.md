# Product requirements

## 1. Summary

A single platform where any business with waiting customers registers, sets up its services, and lets customers book a slot or take a token from their phone and watch their live position. The business type switches modules on or off:

| Business type | Modules |
|---|---|
| Barber, salon, bank, lab, generic | Queue, appointments, reports |
| Clinic | Queue, appointments, reports, (optional) triage |
| Hospital | All of the above + triage + wards and beds |

**Not an emergency service.** The app must say so where patients join hospital queues.

**Who pays:** businesses (B2B SaaS). Consumers never pay to join a queue. **Who uses it daily:** staff. See [STRATEGY.md](STRATEGY.md).

## 2. Users and roles

| Role | Can do |
|---|---|
| `customer` | Find a business, join a queue or book, track position, cancel, flag "urgent" (hospital) |
| `staff` | Add walk-ins, call next, recall, skip, no-show, transfer, complete; set triage; assign beds (if allowed) |
| `business_admin` | Everything staff can, plus set up branches, services, counters, hours, staff; view reports |
| `platform_admin` | Approve/suspend businesses, manage categories and plans |

A user can be a customer everywhere and staff at one or more businesses. Roles are per business (see `staff_members`).

## 3. Functional requirements

Priority: **M** must, **S** should, **C** could. Phase = roadmap phase (see ROADMAP.md); **P** = pilot readiness (before the first paying pilots). Why these exist: [STRATEGY.md](STRATEGY.md).

| ID | Requirement | Pri | Phase |
|---|---|---|---|
| FR-1 | Sign up / log in with phone OTP | M | 1 |
| FR-2 | Business registers (type, address, location, hours); platform admin approves | M | 1 |
| FR-3 | Business admin invites staff and assigns roles | M | 1 |
| FR-4 | Business admin defines services (name, avg minutes, price) and counters/providers | M | 1 |
| FR-5 | Working hours, breaks, holidays per branch and per counter | M | 1 |
| FR-6 | Customer searches by name, category, distance; sees current wait | M | 1 |
| FR-7 | Customer joins today's queue remotely and gets a token number | M | 1 |
| FR-8 | Staff adds walk-ins (no phone/app) to the same queue | M | 1 |
| FR-9 | Live position and estimated wait update in real time | M | 1 |
| FR-10 | Staff actions: call next, recall, skip, no-show, transfer, start, complete | M | 1 |
| FR-11 | Customer cancels / leaves the queue | M | 1 |
| FR-12 | Limits: one active ticket per customer per business; max queue size per service | M | 1 |
| FR-13 | Push: confirmed, "3 ahead of you", "your turn", delayed, cancelled | M | 1 |
| FR-14 | Book an appointment slot for a service/provider; reschedule | S | 2 |
| FR-15 | QR check-in on arrival; when enabled, only checked-in tickets can be called | S | 2 |
| FR-16 | Auto no-show if customer doesn't appear within X minutes of being called | S | 2 |
| FR-17 | Waiting-room "now serving" screen (token numbers only) | S | 2 |
| FR-18 | Hospital: staff sets triage level 1–5; more urgent called first | M* | 3 |
| FR-19 | Hospital: wards and beds (general, ICU, emergency) with live bed board | M* | 3 |
| FR-20 | Hospital: assign, transfer, discharge; bed → cleaning → available | M* | 3 |
| FR-21 | Hospital: bed waitlist ordered by triage when a ward is full | S | 3 |
| FR-22 | Reports: served count, avg wait, no-show rate, peak hours, bed occupancy | S | 2 |
| FR-23 | Urdu and English (Urdu RTL) | S | 2 |
| FR-24 | SMS fallback, feedback/ratings, payments, multi-branch, subscription plans | C | 4 |
| FR-25 | **No-install web ticket**: customer joins by QR or link in a mobile browser (phone + OTP or name), gets a ticket page that updates live | M | P |
| FR-26 | **Public business page** with a shareable link (e.g. `/b/<slug>`): availability, wait, join queue, book; works for businesses not listed in discovery | M | P |
| FR-27 | **WhatsApp / SMS notifications**: confirmation, "N ahead", "your turn", delay; per-business channel choice; usage-based credits | M | P |
| FR-28 | Discovery compares businesses by **estimated wait**, distance, price and rating | S | P |
| FR-29 | **Per-staff queues**: customer may pick a staff member or "anyone"; staff assignment manual or automatic (per business setting) | S | P |
| FR-30 | **Better ETA**: use each waiting customer's service duration, parallel staff, staff speed history; record ETA error | S | P |
| FR-31 | **Resources with capacity** (tables, chairs, rooms, bays), party size for restaurants | C | 5 |
| FR-32 | **Subscriptions and plans** (Free / Starter / Professional / Business), limits per plan, invoices | M | P |
| FR-33 | Customer history, favourites, rebook, ratings and reviews, loyalty | C | 5 |
| FR-34 | Analytics: walk-away rate, staff performance, revenue per service | S | P |
| FR-35 | Business chooses whether it appears in the public discovery marketplace (private link only vs listed) | S | P |
| FR-37 | Customer can ask once per ticket, before being called, not to be called for 5 minutes, keeping their place (app and web ticket) | C | P |
| FR-36 | Customer reports a problem with a recent visit (wrong wait, missed turn), from the app or the web ticket; the business sees it in Reports by token number | C, S | P |

\* Must-have only for the hospital module.

## 4. Non-functional requirements

| ID | Area | Target |
|---|---|---|
| NFR-1 | Performance | p95 API < 500 ms; queue change visible on phones within 2 s |
| NFR-2 | Consistency | No duplicate token numbers, no double-booked slot, no bed given to two patients, no ticket called by two counters |
| NFR-3 | Availability | 99.5% to start; higher for hospital tenants later |
| NFR-4 | Scalability | Stateless app servers; first target 1,000 businesses, a few thousand phones watching one busy queue |
| NFR-5 | Security | HTTPS only, short-lived tokens, role-based access, tenant check on every query, audit log |
| NFR-6 | Privacy | Minimum patient data (no diagnosis), consent screen, account deletion, access logging for hospital data. Check Pakistan's current data-protection and health-data rules before onboarding hospitals |
| NFR-7 | Poor network | App shows last known position + "updated X ago"; staff actions retry safely (idempotent) |
| NFR-8 | Usability | Join a queue in ≤ 3 taps; works on low-end Android |
| NFR-9 | Maintainability | Feature-first clean architecture, unit tests on queue logic, CI |
| NFR-10 | Recovery | Daily backups + point-in-time restore; crash and error monitoring |

## 5. Out of scope (for now)

- Telemedicine, medical records, prescriptions.
- Patient-decided urgency or emergency dispatch.
- Online payments (phase 4).
