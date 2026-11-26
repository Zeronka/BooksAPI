#!/bin/sh
set -e

until pg_isready -h db -p 5432 -U books_user; do
  echo "Waiting for postgres..."
  sleep 2
done

# Keep the signing key across container restarts unless explicitly configured.
if [ -z "$SECRET_KEY" ]; then
  mkdir -p /app-secrets
  if [ ! -s /app-secrets/secret_key ]; then
    umask 077
    python -c 'import secrets; print(secrets.token_hex(32))' > /app-secrets/secret_key
  fi
  export SECRET_KEY="$(cat /app-secrets/secret_key)"
fi

echo "Postgres is ready, running migrations..."
alembic upgrade head

echo "Starting app..."
exec "$@"
