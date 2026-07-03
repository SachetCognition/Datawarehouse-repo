#!/usr/bin/env bash
#
# assemble.sh — builds the P&C insurance data estate from public sources.
# Re-cast as a UK P&C insurer: personal lines (Motor, Home, Travel, Pet).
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
# 1. Teradata estate (Personal Lines Policy Administration)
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
# 2. Oracle estate (Premium & Renewals Analytics) — SH schema re-cast
###############################################################################
log "--- Oracle ---"
rm -rf "$ROOT/oracle/sales-history"

clone https://github.com/oracle-samples/db-sample-schemas ora sales_history
copy "$WORK/ora/sales_history" "$ROOT/oracle/sales-history"

###############################################################################
# 3. SQL Server estate (Claims & Billing) — This Old Data Warehouse + SSIS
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
# 4. Informatica (MDM & Party Synchronisation)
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
# 4c. TPC-DS kit — Commercial Lines & Affinity Partnerships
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
# 6. P&C OVERLAY — Apply insurance domain scripts and seed data
###############################################################################
log "Applying P&C Insurance Overlay"

OVERLAY_DIR="$ROOT/pandc-overlay"

if [ -d "$OVERLAY_DIR" ]; then
  for div in oracle teradata sqlserver tpcds-kit informatica; do
    if [ -d "$ROOT/$div" ] && [ -d "$OVERLAY_DIR/$div" ]; then
      log "  Overlaying $div/ with P&C scripts..."
      cp -a "$OVERLAY_DIR/$div/"* "$ROOT/$div/"
    fi
  done

  if [ -d "$OVERLAY_DIR/seed-data" ]; then
    log "  Distributing conformed seed data to divisions..."
    for div in teradata oracle sqlserver tpcds-kit; do
      if [ -d "$ROOT/$div" ]; then
        mkdir -p "$ROOT/$div/pandc-seed-data"
        cp -a "$OVERLAY_DIR/seed-data/"* "$ROOT/$div/pandc-seed-data/"
      fi
    done
  fi

  # InsureCompare comparison platform overlay (Acquisition folder)
  ACQ_DIR="$ROOT/Acquisition"
  for div in overlay-sqlserver overlay-snowflake; do
    target="${div#overlay-}"  # strip "overlay-" prefix
    if [ -d "$ACQ_DIR/$div" ]; then
      mkdir -p "$ACQ_DIR/comparison-${target}"
      log "  Overlaying Acquisition/comparison-${target}/ with InsureCompare scripts..."
      cp -a "$ACQ_DIR/$div/"* "$ACQ_DIR/comparison-${target}/"
    fi
  done

  if [ -d "$ACQ_DIR/seed-data" ]; then
    log "  Distributing InsureCompare seed data..."
    for div in comparison-sqlserver comparison-snowflake; do
      mkdir -p "$ACQ_DIR/$div/seed-data"
      cp -a "$ACQ_DIR/seed-data/"* "$ACQ_DIR/$div/seed-data/"
    done
  fi

  log "P&C overlay applied."
  log "InsureCompare overlay applied."
else
  warn "pandc-overlay/ directory not found — skipping P&C overlay."
fi

###############################################################################
# Done
###############################################################################
log "Assembly complete. Estate summary:"
for d in teradata oracle sqlserver informatica tpcds-kit lakebridge-fixtures; do
  n=$(find "$ROOT/$d" -type f 2>/dev/null | wc -l | tr -d ' ')
  printf '  %-22s %s files\n' "$d/" "$n"
done
for d in Acquisition/comparison-sqlserver Acquisition/comparison-snowflake; do
  n=$(find "$ROOT/$d" -type f 2>/dev/null | wc -l | tr -d ' ')
  printf '  %-22s %s files\n' "$d/" "$n"
done
log "Next: see docs/DEVIN_TASK.md for the task brief."
log "P&C domain model: docs/pandc-model.md"
log "InsureCompare model: Acquisition/comparison-platform-model.md"
log "Cross-system mappings: docs/pandc-source-mappings.md"
log "Cross-estate dedup: Acquisition/comparison-platform-mappings.md"
