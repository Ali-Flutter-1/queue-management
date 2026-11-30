# Product strategy

Business context for the product: why we build what we build. Requirements live in [PRODUCT.md](PRODUCT.md); this file explains the bets behind them. Source: two strategy reviews (Nov 2026), condensed. Prices and timelines here are **hypotheses to validate**, not research.

## 1. Vision and positioning

- **Problem:** people waste time waiting because they don't know when a service provider will be free. True for barbers, salons, clinics, hospitals, restaurants, workshops, government offices.
- **Not** "another appointment app". The product helps people **avoid unnecessary waiting**.
- **Promise:** *Know before you go. Book, join a queue, and get served without wasting time.*
- **Long-term vision:** real-time availability infrastructure for physical businesses. It answers: *"Where can I get the service I need, at the time I need it, without unnecessary waiting?"*
- **Positioning:** a multi-industry, real-time availability and queue platform. One shared core with **industry configurations**, not separate apps per industry.

| Customer problem | Our answer |
|---|---|
| Don't know where there is availability | Availability discovery (compare waits nearby) |
| Don't know how long the wait is | Predictive waiting time |
| Have to wait physically | Virtual queue + notifications |
| Business can't manage customers well | Business dashboard (the paid product) |

## 2. Who pays and who uses it daily

- **The business is the paying customer** (B2B SaaS). Never charge consumers to join a queue.
- **The business dashboard matters more than the consumer app at first.** If staff don't keep the queue accurate, customers won't trust the estimates.
- Daily users are **staff** (barber, receptionist, nurse). Consumers use it only when they need a service, so don't design for daily consumer engagement.
- The real competitor is the **notebook, the receptionist, WhatsApp groups and phone calls**. The product must be clearly easier than those: **one tap per status change**.

## 3. Market focus

- **Design** the platform for all industries and global use (time zones, currencies, phone formats, languages, data-protection controls).
- **Sell** to one segment in one city first. The recommended beachhead is **barber shops and salons**: simple workflow, frequent visits, several staff in parallel, owners easy to reach, waits easy to estimate.
- Expand next to clinics, then restaurants, then workshops and government offices, each as an **industry configuration** once the core is proven.
- Hospitals need a clinical workflow (triage, emergency escalation). The queue must **never delay emergency care**. This is already reflected in ADR-010 and ADR-029.
- The network effect is **local and per category**: 10,000 barbers worldwide don't help someone find a restaurant nearby. Concentrate geographically.

## 4. Industry configurations (future core shape)

| Industry | Resource | Queue policy | Availability logic |
|---|---|---|---|
| Barber / salon | Staff member (chair) | FIFO, optionally per staff member | Staff availability, service duration, skills |
| Clinic | Doctor / room | Appointment-first + walk-ins | Schedules, slots |
| Hospital | Department, doctor, bed | **Priority (triage)** | Clinical priority, beds |
| Restaurant | Table | **Capacity-based** (party size) | Table size and turnover |
| Workshop | Service bay, mechanic | Skill-based | Bay + mechanic, long jobs |
| Government office | Counter | FIFO tokens | Counter capacity |

Engines the core should have: **availability**, **queue**, **ETA prediction**, **notification**, **analytics** (business management sits on top).

## 5. Business model (hypotheses)

| Plan | Pakistan (test price) | International (test price) | For |
|---|---|---|---|
| Free | Rs 0 | $0 | One location, basic queue, limited staff and analytics |
| Starter | Rs 999 / month | $19 / month | Single small business: queue, appointments, staff, notifications, analytics |
| Professional | Rs 2,499 / month | $49 / month | More staff and resources, advanced analytics, reminders, loyalty |
| Business / Enterprise | Rs 4,999+ / month | Custom | Multiple branches, central control, API, integrations |

Other revenue: SMS/WhatsApp credits (usage-based), premium analytics, white-label, enterprise licensing, and later optional booking deposits. Don't add transaction fees without a real payment use case.

## 6. Go-to-market

1. **Validate before building more** (see §8).
2. **Sell to businesses directly:** free onboarding, free trial, QR setup, staff training, importing their services. Target **20–30 active businesses in one area**.
3. **Customers come through the businesses:** QR codes in the shop, a **public booking link per business** (to put on Instagram, Google Business Profile, WhatsApp), referral incentives.
4. **Discovery marketplace comes last**, once enough businesses are active in one area (this avoids the chicken-and-egg problem).
5. Later: partnerships with POS, salon and restaurant software vendors, and business associations.

## 7. Risks and mitigations

| Risk | Mitigation |
|---|---|
| Staff don't update the queue, so estimates become wrong | One-tap actions, auto no-show, staff UI built for speed; later automatic signals |
| Customers won't install another app | **No install needed:** web ticket link, QR, WhatsApp/SMS updates |
| Businesses already "manage" with notebook or WhatsApp | Show measurable gains: fewer walk-aways, less receptionist time, better staff use |
| Marketplace chicken-and-egg | Sell the SaaS first; open discovery only after local density |
| Inaccurate ETA destroys trust | Transparent estimates and ranges first; "AI" only once it beats the baseline |
| Scope too broad (all industries, global, two apps) | Global-ready architecture, one beachhead segment and city |

## 8. Validation plan (before heavy building)

Interview **10 barber/salon owners** in one city:
- How many customers a day? How do you manage waiting today?
- How often do customers leave because of the wait?
- How do you estimate when someone will be served?
- Would you use software that runs your queue and notifies customers?
- Would you pay Rs 999–2,499 a month?

Don't stop at "do you like it". **Get 3 businesses into a real pilot** and measure, before and after:
- Average waiting time
- Walk-away (abandonment) rate
- Customers served per day
- Staff time spent managing the queue
- Whether they keep paying after the trial

## 9. Metrics

**North Star:** *successful services completed through the platform per week.*

Also track: active businesses, weekly active business users, queue completion rate, average wait, **ETA error** (estimated vs actual), abandonment rate, repeat booking rate, MRR, business churn, customer acquisition cost.

## 10. Where the product stands against this strategy (2026-11-30)

| Strategy item | Status |
|---|---|
| Business registration, profile, hours, services, staff | ✅ Built (fake backend) |
| Walk-ins, staff console, one-tap status changes | ✅ Built |
| Virtual queue, live position, ETA range | ✅ Built (basic ETA: people ahead × avg ÷ counters) |
| Appointments, reschedule | ✅ Built (shared service calendar) |
| QR check-in, auto no-show, waiting-room screen | ✅ Built |
| Daily analytics: served, wait, no-shows, peak hours | ✅ Built |
| Hospital triage and beds (clinical priority) | ✅ Built |
| Urdu/English, time zones in design | ✅ Built / designed |
| Concurrency, atomic ops, idempotency, multi-tenancy | ✅ Designed and in fake; needs real backend |
| **No-install web ticket (join by link/QR without the app)** | ❌ Gap (FR-25) |
| **Public business booking page / link** | ❌ Gap (FR-26) |
| **WhatsApp / SMS notifications** | ❌ Gap (FR-27, FR-13 push also pending) |
| **Compare waits across nearby businesses** | 🟡 Partial: list shows waiting count, not wait time or distance (FR-28) |
| **Per-staff queues and assignment (manual or auto)** | ❌ Gap (FR-29) |
| **Better ETA** (service mix of people ahead, parallel staff, history, ETA error) | 🟡 Partial (FR-30) |
| **Resources with capacity (tables, party size)** | ❌ Gap (FR-31), restaurant configuration |
| **Subscriptions and plans, billing** | ❌ Gap (FR-24 → FR-32) |
| Customer history, favourites, rebook, ratings, loyalty | ❌ Gap (FR-33) |
| Staff performance and revenue analytics, walk-away rate | ❌ Gap (FR-34) |
| Marketplace visibility opt-in per business | ❌ Gap (FR-35) |
