# Queue

Multi-business queue, appointment and hospital bed platform (Flutter). Customers join a line or book a slot from their phone and watch their live position; staff run the line from a console; hospitals also get triage and bed management.

## Start here

- **[AGENTS.md](AGENTS.md)** — entry point for developers and coding agents: current state, rules, demo logins, commands.
- [docs/PRODUCT.md](docs/PRODUCT.md) — requirements
- [docs/FLOW.md](docs/FLOW.md) — state machines and flows
- [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md) — design, data model, API contract
- [docs/DECISIONS.md](docs/DECISIONS.md) — decision log (ADRs) and open questions
- [docs/ROADMAP.md](docs/ROADMAP.md) — progress

## Run

```bash
flutter pub get
flutter test
flutter run
```

The app currently runs on an in-memory fake backend (the real backend is not chosen yet, see ADR-004). Demo OTP is `123456`; demo phone numbers are listed in AGENTS.md.
