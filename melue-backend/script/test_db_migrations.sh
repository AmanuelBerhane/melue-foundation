#!/usr/bin/env bash
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
BACKEND_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
cd "${BACKEND_DIR}"

export RAILS_ENV="${RAILS_ENV:-test}"

if [[ "${RAILS_ENV}" != "test" ]]; then
  echo "Refusing to run against RAILS_ENV=${RAILS_ENV}. Only RAILS_ENV=test is allowed." >&2
  exit 1
fi

echo "==> [1/5] Dropping, creating, and migrating test database (RAILS_ENV=${RAILS_ENV})..."
bin/rails db:drop db:create db:migrate

echo "==> [2/5] Verifying all migrations are UP..."
if bin/rails db:migrate:status | grep -qE '^\s+down\s+'; then
  echo "ERROR: Some migrations are still down after db:migrate:" >&2
  bin/rails db:migrate:status | grep -E '^\s+down\s+' >&2
  exit 1
fi

echo "==> [3/5] Rolling back all migrations to VERSION=0..."
bin/rails db:migrate VERSION=0

echo "==> [4/5] Verifying all migrations are DOWN..."
if bin/rails db:migrate:status | grep -qE '^\s+up\s+'; then
  echo "ERROR: Some migrations are still up after VERSION=0:" >&2
  bin/rails db:migrate:status | grep -E '^\s+up\s+' >&2
  exit 1
fi

echo "==> [5/5] Migrating back UP from VERSION=0..."
bin/rails db:migrate

if bin/rails db:migrate:status | grep -qE '^\s+down\s+'; then
  echo "ERROR: Some migrations failed to migrate back up:" >&2
  bin/rails db:migrate:status | grep -E '^\s+down\s+' >&2
  exit 1
fi

echo "==> SUCCESS: Full up -> VERSION=0 -> up migration cycle passed cleanly."
