#!/bin/sh
set -e

LOCKFILE=/usr/src/app/package-lock.json
HASH_FILE=/usr/src/app/node_modules/.install-hash

# Include the Node version so native modules are reinstalled when the base image changes.
current="$(md5sum "$LOCKFILE" | cut -d' ' -f1)-$(node -v)"
stored=$(cat "$HASH_FILE" 2>/dev/null || echo "")

# Install before starting nodemon: nodemon itself lives in node_modules.
if [ "$current" != "$stored" ] || [ ! -x /usr/src/app/node_modules/.bin/nodemon ]; then
  echo "[dev] package-lock.json/Node version changed or node_modules incomplete -- running npm ci..."
  rm -f "$HASH_FILE"
  npm ci --cache /tmp/.npm-cache
  echo "$current" > "$HASH_FILE"
fi

exec /usr/src/app/node_modules/.bin/nodemon --exec "node server.js"
