# OpenFuse web app: Expo web export, served by Caddy with a single-page-app fallback.
# EXPO_PUBLIC_API_URL is baked into the bundle at build time; Railway passes the
# service variable as a build argument.
FROM node:22-bookworm-slim AS build
ARG OPENFUSE_REPO=https://github.com/CopilotKit/openfuse.git
ARG OPENFUSE_REF=34007f164c87831ccdf32c2fcdeb6564c9fb3d8d
ARG EXPO_PUBLIC_API_URL
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
RUN git init -q . && git remote add origin "$OPENFUSE_REPO" \
 && git fetch -q --depth 1 origin "$OPENFUSE_REF" && git checkout -q FETCH_HEAD
RUN test -n "$EXPO_PUBLIC_API_URL" || (echo "EXPO_PUBLIC_API_URL must be set" && exit 1)
RUN corepack enable && corepack prepare "$(node -p "require('./package.json').packageManager")" --activate \
 && pnpm install --frozen-lockfile \
 && pnpm --dir apps/mobile exec expo export --platform web --output-dir dist/web --clear

FROM caddy:2.11.9-alpine
COPY web/Caddyfile /etc/caddy/Caddyfile
COPY --from=build /app/apps/mobile/dist/web /srv
ENV PORT=8080
