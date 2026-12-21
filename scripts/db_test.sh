#!/usr/bin/env bash
# Build the database from the migrations and run the database checks.
#
# Two ways:
#   1. Plain PostgreSQL 16 + PostGIS + pgTAP (this machine, or GitHub):
#        scripts/db_test.sh
#      Makes a fresh database and adds a small stand-in for Supabase's
#      login system (supabase/local/supabase_stub.sql).
#   2. Supabase's own database image (GitHub Actions):
#        REAL_SUPABASE=1 PGHOST=localhost PGUSER=postgres PGPASSWORD=... scripts/db_test.sh
#      Uses the image's real login system; no stand-in.
set -euo pipefail
cd "$(dirname "$0")/.."

PSQL=(psql -X -q -v ON_ERROR_STOP=1)

if [ "${REAL_SUPABASE:-0}" = "1" ]; then
  DB=postgres
  # The bare database image has a minimal login table. Supabase's login
  # service (which is not running here) adds the phone column when it
  # starts; add it the same way so the tests see a real project's shape.
  PGUSER=supabase_admin "${PSQL[@]}" -d "$DB" \
    -c "alter table auth.users add column if not exists phone text unique default null"
else
  DB=${TEST_DB:-kaam_mitra_test}
  "${PSQL[@]}" -d postgres -c "drop database if exists $DB" -c "create database $DB"
  "${PSQL[@]}" -d "$DB" -f supabase/local/supabase_stub.sql
fi

for f in supabase/migrations/*.sql; do
  echo "migration: $f"
  "${PSQL[@]}" -d "$DB" -f "$f"
done
"${PSQL[@]}" -d "$DB" -f supabase/seed.sql
"${PSQL[@]}" -d "$DB" -c "create extension if not exists pgtap with schema extensions"

PGOPTIONS="-c search_path=public,extensions" pg_prove -d "$DB" --ext .sql -r supabase/tests/database

if [ "${REAL_SUPABASE:-0}" = "1" ]; then
  n=$("${PSQL[@]}" -d "$DB" -tAc "select count(*) from cron.job where jobname = 'kaam-mitra-maintenance'")
  if [ "$n" != "1" ]; then
    echo "The 5-minute automatic jobs were not scheduled" >&2
    exit 1
  fi
  echo "ok - automatic jobs scheduled every 5 minutes"
fi
