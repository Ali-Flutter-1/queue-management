# Deploying to Railway

Three Railway services in one project, all built from this GitHub repo (ADR-051):

| Service | What | Built from |
|---|---|---|
| `Postgres` | Database | Railway's PostgreSQL template |
| `queue-api` | Serverpod API server | `deploy/server.Dockerfile` |
| `queue-web` | Flutter web app on nginx | `deploy/web.Dockerfile` |

Every push to `main` redeploys `queue-api` and `queue-web`. New database migrations run when the server starts (`--apply-migrations`).

## Public demo mode

`QUEUE_DEMO_MODE=1` on `queue-api`:
- turns off SMS: the sign-in code is always `123456`;
- seeds the demo businesses on first start (`03000000001` Fade Barbers admin, `03000000009` platform admin, and so on, as in AGENTS.md).

**Anyone can sign in as any number in demo mode**, platform admin included. Don't put real customers or businesses on a demo deployment. For a real launch, choose an SMS provider (ADR-004), set `productionOtpSender`, remove `QUEUE_DEMO_MODE`, and start from a fresh database.

## First setup

1. **Create the project.** On railway.com: New Project → Deploy from GitHub repo → pick `queue-management`. Pick a region near Pakistan (Southeast Asia, Singapore) in each service's Settings → Region.
2. **Database.** In the project, click + Create → Database → PostgreSQL. Keep its name `Postgres`, because the variables below refer to it by name.
3. **API service.** The service created from the repo becomes `queue-api` (rename it in Settings).
   - Settings → Root Directory: leave empty (the repo root).
   - Variables → Raw Editor: paste the `queue-api` block (see "Variables").
   - Settings → Networking → Generate Domain, target port `8080`. Copy the domain (e.g. `queue-api-production.up.railway.app`) into `SERVERPOD_API_SERVER_PUBLIC_HOST`, without `https://`.
4. **Web service.** + Create → GitHub Repo → the same repo. Rename it `queue-web`.
   - Variables: paste the `queue-web` block. Set `SERVER_URL=https://<api domain>/` (with the trailing `/`).
   - Networking → Generate Domain, target port `8080`. Put it in `PUBLIC_BASE_URL=https://<web domain>` (no trailing `/`), then redeploy so share links and QR codes use it.
5. **Check it.** Open the web domain. Sign in with `03000000001` and the code `123456`. The Fade Barbers console should load. Try `/b/fade-barbers` signed out.

## Variables

**`queue-api`:**
- `RAILWAY_DOCKERFILE_PATH=deploy/server.Dockerfile`
- `PORT=8080`
- `SERVERPOD_API_SERVER_PUBLIC_HOST`: the API domain.
- `SERVERPOD_DATABASE_HOST`, `SERVERPOD_DATABASE_PORT`, `SERVERPOD_DATABASE_NAME`, `SERVERPOD_DATABASE_USER`, `SERVERPOD_PASSWORD_database`: reference the `Postgres` service (`${{Postgres.PGHOST}}` and so on).
- `SERVERPOD_PASSWORD_serviceSecret`, `SERVERPOD_PASSWORD_otpHashPepper`, `SERVERPOD_PASSWORD_jwtHmacSha512PrivateKey`, `SERVERPOD_PASSWORD_jwtRefreshTokenHashPepper`, `SERVERPOD_PASSWORD_emailSecretHashPepper`: long random strings (`openssl rand -base64 48`). Set them once and never change them. Changing the JWT values signs everyone out, and changing `otpHashPepper` changes check-in codes and guest links.
- `QUEUE_DEMO_MODE=1`: public demo only (see above).
- `QUEUE_TRUST_PROXY=1`: rate limits use the visitor's address from Railway's proxy (ADR-050).

**`queue-web`** (used at build time):
- `RAILWAY_DOCKERFILE_PATH=deploy/web.Dockerfile`
- `SERVER_URL=https://<api domain>/`
- `PUBLIC_BASE_URL=https://<web domain>`
- `DEMO=true`: shows "the code is always 123456" on the sign-in screen. Use `false` for a real launch.

Never commit these values. `config/passwords.yaml` is for local development only and is git-ignored.

## Notes

- **Cost:** the Hobby plan ($5/month, includes $5 of usage) covers a demo of this size. The API (about 100 MB of RAM), nginx and a small Postgres stay within it at light load.
- **One API instance only.** The minutely job runs in every instance (see `server.dart`), so keep `queue-api` at 1 replica until it moves to a FutureCall.
- **Custom domain:** Settings → Networking → Custom Domain on each service. Then update `SERVERPOD_API_SERVER_PUBLIC_HOST`, `SERVER_URL` and `PUBLIC_BASE_URL`.
- **Logs:** each service's Deployments tab. The API logs in JSON.
- **Backups:** Railway's Postgres service has a Backups tab. Turn on scheduled backups before any real data.
