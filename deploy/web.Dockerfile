# Queue web app (Flutter web) for Railway, served by nginx. Build context:
# the repo root. Railway passes service variables as build args.
FROM ghcr.io/cirruslabs/flutter:3.38.4 AS build
WORKDIR /app
COPY . .
# The API's public URL, ending in "/", e.g. https://queue-api.up.railway.app/
ARG SERVER_URL
# This site's own URL, for share links and QR codes (optional on web).
ARG PUBLIC_BASE_URL=""
# "true" only for the public demo (server has QUEUE_DEMO_MODE=1).
ARG DEMO=false
RUN test -n "$SERVER_URL" || (echo "Set the SERVER_URL variable on this service" && exit 1)
RUN flutter pub get && flutter build web --release \
      --dart-define=BACKEND=server \
      --dart-define=SERVER_URL="$SERVER_URL" \
      --dart-define=PUBLIC_BASE_URL="$PUBLIC_BASE_URL" \
      --dart-define=DEMO="$DEMO"

FROM nginx:1.27-alpine
# nginx fills ${PORT} from the environment (Railway sets it).
ENV PORT=8080
COPY deploy/nginx.conf.template /etc/nginx/templates/default.conf.template
COPY --from=build /app/build/web /usr/share/nginx/html
