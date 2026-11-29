# OpenFuse private browser worker (Playwright + Chromium), pinned upstream commit.
FROM debian:bookworm-slim AS source
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates git && rm -rf /var/lib/apt/lists/*
ARG OPENFUSE_REPO=https://github.com/CopilotKit/openfuse.git
ARG OPENFUSE_REF=34007f164c87831ccdf32c2fcdeb6564c9fb3d8d
WORKDIR /src
RUN git init -q . && git remote add origin "$OPENFUSE_REPO" \
 && git fetch -q --depth 1 origin "$OPENFUSE_REF" && git checkout -q FETCH_HEAD

FROM mcr.microsoft.com/playwright:v1.62.1-noble
WORKDIR /app
COPY --from=source /src/apps/worker/package.json /src/apps/worker/package-lock.json ./
RUN npm ci --omit=dev --ignore-scripts && mkdir -p /data && chown pwuser:pwuser /data /app
COPY --from=source --chown=pwuser:pwuser /src/apps/worker/src ./src
# Railway's private network can be IPv6, so listen on all addresses ("::").
ENV NODE_ENV=production WORKER_DATA_DIR=/data WORKER_HOST=::
EXPOSE 8790
# Railway mounts volumes owned by root: fix ownership, then drop to pwuser.
USER root
CMD ["sh", "-c", "chown -R pwuser:pwuser /data && exec setpriv --reuid=pwuser --regid=pwuser --init-groups node --experimental-strip-types src/index.ts"]
