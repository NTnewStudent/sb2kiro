#!/bin/sh
set -e

if [ "$(id -u)" = "0" ]; then
    mkdir -p /app/data
    chown -R sub2api:sub2api /app/data 2>/dev/null || true
    exec su-exec sub2api "$0" "$@"
fi

# Zeabur injects PORT, while Sub2API reads SERVER_PORT.
if [ -n "${PORT:-}" ] && [ -z "${SERVER_PORT:-}" ]; then
    export SERVER_PORT="$PORT"
fi

# Seed the bundled config into the writable data directory on first boot.
if [ ! -f /app/data/config.yaml ] && [ -f /etc/sub2api/config.yaml ]; then
    cp /etc/sub2api/config.yaml /app/data/config.yaml
fi

if [ "${1#-}" != "$1" ]; then
    set -- /app/sub2api "$@"
fi

exec "$@"
