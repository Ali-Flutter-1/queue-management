# queue_server

Serverpod backend for Queue (ADR-042). Shares rules with the app through
`packages/queue_domain`.

## Run locally

1. PostgreSQL 16 on `localhost:5432` with a `postgres` role and databases
   `queue` and `queue_test` (Homebrew: `brew install postgresql@16`).
2. `config/passwords.yaml` (not committed) with `database`, `otpHashPepper`,
   `jwtHmacSha512PrivateKey` and `jwtRefreshTokenHashPepper` per run mode.
3. `dart run bin/main.dart --apply-migrations`. In development it seeds the
   demo businesses and logins (code `123456`).

## Test

`dart test`. Integration tests use the `queue_test` database. The
concurrency group commits for real, so files run one at a time
(`dart_test.yaml`).

## Change the API

Edit `lib/src/models/*.spy.yaml` or `lib/src/endpoints/`, then
`serverpod generate` (and `serverpod create-migration` for table changes).
