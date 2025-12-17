#!/bin/bash

############################################################################
# Container Entrypoint script
############################################################################

if [[ "$PRINT_ENV_ON_LOAD" = true || "$PRINT_ENV_ON_LOAD" = True ]]; then
  echo "=================================================="
  printenv
  echo "=================================================="
fi

if [[ "$WAIT_FOR_DB" = true || "$WAIT_FOR_DB" = True ]]; then
  if [[ -n "$DB_HOST" && -n "$DB_PORT" ]]; then
    dockerize -wait "tcp://$DB_HOST:$DB_PORT" -timeout 300s
  elif [[ -n "$DATABASE_URL" ]]; then
    DB_WAIT_HOSTPORT="$(python - <<'PY'
import os
import urllib.parse

url = os.environ.get("DATABASE_URL", "")
parsed = urllib.parse.urlparse(url)
host = parsed.hostname or ""
port = parsed.port or 5432
if host:
  print(f"{host}:{port}")
PY
)"
    if [[ -n "$DB_WAIT_HOSTPORT" ]]; then
      dockerize -wait "tcp://$DB_WAIT_HOSTPORT" -timeout 300s
    fi
  fi
fi

############################################################################
# Start App
############################################################################

case "$1" in
  chill)
    ;;
  *)
    echo "Running: $@"
    exec "$@"
    ;;
esac

echo ">>> Hello World!"
while true; do sleep 18000; done
