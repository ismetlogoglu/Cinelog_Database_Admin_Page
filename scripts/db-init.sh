#!/usr/bin/env bash
set -euo pipefail

# Usage: DATABASE_URL=postgresql://user:pass@localhost:5432/dbname ./scripts/db-init.sh
# Requires: psql installed and accessible.

if [[ -z "${DATABASE_URL:-}" ]]; then
  echo "DATABASE_URL is not set. Example: postgresql://user:pass@localhost:5432/dbname"
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"

echo "Applying schema.sql..."
psql "${DATABASE_URL}" -v ON_ERROR_STOP=1 -f "${ROOT_DIR}/database/schema.sql"

if [[ -f "${ROOT_DIR}/database/seed.sql" ]]; then
  echo "Applying seed.sql..."
  psql "${DATABASE_URL}" -v ON_ERROR_STOP=1 -f "${ROOT_DIR}/database/seed.sql"
fi

echo "Done."
