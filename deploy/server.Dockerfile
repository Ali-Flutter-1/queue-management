# Queue API server (Serverpod) for Railway. Build context: the repo root
# (the server uses packages/queue_domain). See docs/DEPLOY.md.
FROM dart:3.10.3 AS build
WORKDIR /app
COPY packages/queue_domain packages/queue_domain
COPY server/queue_server server/queue_server
WORKDIR /app/server/queue_server
RUN dart pub get
RUN dart compile exe bin/main.dart -o bin/server

FROM scratch
COPY --from=build /runtime/ /
WORKDIR /app
COPY --from=build /app/server/queue_server/bin/server server
COPY --from=build /app/server/queue_server/config/ config/
COPY --from=build /app/server/queue_server/migrations/ migrations/
COPY --from=build /app/server/queue_server/lib/src/generated/protocol.yaml lib/src/generated/protocol.yaml

EXPOSE 8080
# Applies new database migrations on every start (safe: they are versioned).
ENTRYPOINT ["/app/server", "--mode", "production", "--role", "monolith", "--apply-migrations"]
