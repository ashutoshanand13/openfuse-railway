# OpenFuse API (Hono server + in-process task worker), built from a pinned
# upstream commit so a breaking change upstream never reaches new deploys
# until this template is bumped and re-tested.
FROM node:22-bookworm-slim
ARG OPENFUSE_REPO=https://github.com/CopilotKit/openfuse.git
ARG OPENFUSE_REF=34007f164c87831ccdf32c2fcdeb6564c9fb3d8d
RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates git tini \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
RUN git init -q . && git remote add origin "$OPENFUSE_REPO" \
 && git fetch -q --depth 1 origin "$OPENFUSE_REF" && git checkout -q FETCH_HEAD \
 && rm -rf .git
RUN corepack enable && corepack prepare "$(node -p "require('./package.json').packageManager")" --activate \
 && pnpm install --frozen-lockfile && pnpm build:server
COPY api/start.sh /usr/local/bin/start.sh
RUN chmod 755 /usr/local/bin/start.sh
ENV NODE_ENV=production HOST=0.0.0.0 WORKSPACE_MODE=live AGENT_BACKEND=model \
    DATA_DIR=/data/openfuse TRUST_PROXY=true TASK_WORKER_ENABLED=true PORT=8787
ENTRYPOINT ["/usr/bin/tini", "--"]
CMD ["/usr/local/bin/start.sh"]
