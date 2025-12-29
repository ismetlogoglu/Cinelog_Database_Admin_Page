#!/usr/bin/env bash
set -euo pipefail

# DANGER: Drops and recreates the public schema.
# Usage: DATABASE_URL=postgresql://user:pass@localhost:5432/dbname ./scripts/db-reset.sh

if [[ -z "${DATABASE_URL:-}" ]]; then
  echo "DATABASE_URL is not set. Example: postgresql://user:pass@localhost:5432/dbname"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "Dropping schema public..."
psql "${DATABASE_URL}" -v ON_ERROR_STOP=1 -c 'DROP SCHEMA IF EXISTS public CASCADE; CREATE SCHEMA public;'

"${ROOT_DIR}/scripts/db-init.sh"
