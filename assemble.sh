#!/usr/bin/env bash
#
# assemble.sh — builds the legacy-dw-estate mono-repo from public sources.
# Safe to re-run: it wipes and repopulates the content folders each time.
#
set -uo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
WORK="$(mktemp -d)"
trap 'rm -rf "$WORK"' EXIT

log()  { printf '\033[1;34m==>\033[0m %s\n' "$*"; }
warn() { printf '\033[1;33mWARN:\033[0m %s\n' "$*"; }

# clone <url> <dest-name> [sparse-path ...]
clone() {
  local url="$1" name="$2"; shift 2
  log "Cloning $url"
  if [ "$#" -gt 0 ]; then
    git clone --depth 1 --filter=blob:none --sparse "$url" "$WORK/$name" \
      && git -C "$WORK/$name" sparse-checkout set "$@" \
      || { warn "sparse clone failed for $url — falling back to full shallow clone"; \
           rm -rf "$WORK/$name"; git clone --depth 1 "$url" "$WORK/$name"; }
  else
    git clone --depth 1 "$url" "$WORK/$name"
  fi
}

# copy <src> <dest> — copy if src exists, warn otherwise (repo layouts change over time)
copy() {
  local src="$1" dest="$2"
  if [ -e "$src" ]; then
    mkdir -p "$dest"
    cp -R "$src"/. "$dest"/ 2>/dev/null || cp -R "$src" "$dest"/
  else
    warn "expected path not found: $src (repo layout may have changed — check manually)"
  fi
}

###############################################################################
# 1. Teradata estate (Retail Banking division)
###############################################################################
log "--- Teradata ---"
rm -rf "$ROOT/teradata/utilities" "$ROOT/teradata/embedded-shell-scripts"

clone https://github.com/ptripa0/teradata_utilities_sample_scripts td-utils
copy "$WORK/td-utils" "$ROOT/teradata/utilities"
rm -rf "$ROOT/teradata/utilities/.git"

clone https://github.com/Snowflake-Labs/SC.TeradataExportScripts td-export
copy "$WORK/td-export" "$ROOT/teradata/embedded-shell-scripts"
rm -rf "$ROOT/teradata/embedded-shell-scripts/.git"

###############################################################################
# 2. Oracle estate (Wealth Management division) — Sales History star schema
###############################################################################
log "--- Oracle ---"
rm -rf "$ROOT/oracle/sales-history"

clone https://github.com/oracle-samples/db-sample-schemas ora sales_history
copy "$WORK/ora/sales_history" "$ROOT/oracle/sales-history"

###############################################################################
# 3. SQL Server estate (Insurance division) — This Old Data Warehouse + SSIS
###############################################################################
log "--- SQL Server ---"
rm -rf "$ROOT/sqlserver/this-old-data-warehouse" "$ROOT/sqlserver/ssis-dwh-project"

clone https://github.com/microsoft/WhatTheHack wth \
  019-ThisOldDataWarehouse
copy "$WORK/wth/019-ThisOldDataWarehouse" "$ROOT/sqlserver/this-old-data-warehouse"

clone https://github.com/RanaGaballah/DataWareHouse_SSIS ssis
copy "$WORK/ssis" "$ROOT/sqlserver/ssis-dwh-project"
rm -rf "$ROOT/sqlserver/ssis-dwh-project/.git"

###############################################################################
# 4. Informatica (shared services)
###############################################################################
log "--- Informatica ---"
rm -rf "$ROOT/informatica/iics-bteq-orchestration"

clone https://github.com/HiraShahbaz/teradata-bteq-informatica-cloud-data-migration infa
copy "$WORK/infa" "$ROOT/informatica/iics-bteq-orchestration"
rm -rf "$ROOT/informatica/iics-bteq-orchestration/.git"

###############################################################################
# 4b. SQL Server extras — official Microsoft samples + CEDS real-world DW
###############################################################################
log "--- SQL Server extras ---"
rm -rf "$ROOT/sqlserver/wide-world-importers" "$ROOT/sqlserver/adventureworks" "$ROOT/sqlserver/ceds-data-warehouse"

clone https://github.com/microsoft/sql-server-samples mssamples \
  samples/databases/wide-world-importers samples/databases/adventure-works
copy "$WORK/mssamples/samples/databases/wide-world-importers" "$ROOT/sqlserver/wide-world-importers"
copy "$WORK/mssamples/samples/databases/adventure-works" "$ROOT/sqlserver/adventureworks"

clone https://github.com/CEDStandards/CEDS-Data-Warehouse ceds
copy "$WORK/ceds" "$ROOT/sqlserver/ceds-data-warehouse"
rm -rf "$ROOT/sqlserver/ceds-data-warehouse/.git"

###############################################################################
# 4c. TPC-DS kit — same retail schema in multiple dialects ("4th division")
###############################################################################
log "--- TPC-DS kit ---"
rm -rf "$ROOT/tpcds-kit/kit"

clone https://github.com/gregrahn/tpcds-kit tpcds
copy "$WORK/tpcds" "$ROOT/tpcds-kit/kit"
rm -rf "$ROOT/tpcds-kit/kit/.git"

###############################################################################
# 5. Lakebridge dialect fixtures (multi-dialect SQL corpus + expected outputs)
###############################################################################
log "--- Lakebridge fixtures ---"
rm -rf "$ROOT/lakebridge-fixtures/resources"

clone https://github.com/databrickslabs/lakebridge lb tests/resources
copy "$WORK/lb/tests/resources" "$ROOT/lakebridge-fixtures/resources"

###############################################################################
# Done
###############################################################################
log "Assembly complete. Estate summary:"
for d in teradata oracle sqlserver informatica tpcds-kit lakebridge-fixtures; do
  n=$(find "$ROOT/$d" -type f 2>/dev/null | wc -l | tr -d ' ')
  printf '  %-22s %s files\n' "$d/" "$n"
done
log "Next: read docs/DEVIN_TASK.md and hand the repo to your migration engineer."
