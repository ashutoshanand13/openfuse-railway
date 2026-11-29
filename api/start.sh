#!/usr/bin/env bash
# Prepares the volume, makes sure the credential key exists, then runs the API
# as the unprivileged `node` user.
set -euo pipefail
log() { printf '[openfuse-railway] %s\n' "$*"; }

access_key="${OPENFUSE_ACCESS_KEY:-}"
if [ "${#access_key}" -lt 24 ]; then
  log "OPENFUSE_ACCESS_KEY is missing or shorter than 24 characters. Refusing to start."
  exit 1
fi
if [ -z "${CPK_INTELLIGENCE_API_KEY:-}" ]; then
  log "CPK_INTELLIGENCE_API_KEY is not set. OpenFuse needs it to start."
  log "Get it free: run 'npx copilotkit@latest login' then 'npx copilotkit@latest project select' on your computer."
  exit 1
fi

mkdir -p "$DATA_DIR" /data/secrets
chmod 700 /data/secrets

# OpenFuse needs exactly 32 random bytes in canonical base64. Generate it once
# and keep it on the volume, unless the user set their own.
if [ -z "${TOKEN_ENCRYPTION_KEY:-}" ]; then
  if [ ! -s /data/secrets/token_encryption_key ]; then
    node -e "process.stdout.write(require('crypto').randomBytes(32).toString('base64'))" \
      > /data/secrets/token_encryption_key
    log "generated TOKEN_ENCRYPTION_KEY on the volume"
  fi
  TOKEN_ENCRYPTION_KEY="$(cat /data/secrets/token_encryption_key)"
  export TOKEN_ENCRYPTION_KEY
fi

chown -R node:node /data
cd /app
exec setpriv --reuid=node --regid=node --init-groups env HOME=/home/node \
  node dist/apps/server/src/index.js
