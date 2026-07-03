#!/usr/bin/env bash
#
# assemble.sh — Clone all source repos and populate the Datawarehouse-repo folders.
#
# Requires: git 2.25+ (sparse checkout), bash 4+.
# Run time: ~2-5 min depending on connection speed.
#
set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Minimum git version check
MIN_GIT="2.25"
GIT_VER="$(git --version | grep -oP '\d+\.\d+')"
if [ "$(printf '%s\n' "$MIN_GIT" "$GIT_VER" | sort -V | head -n1)" != "$MIN_GIT" ]; then
  echo "ERROR: git $MIN_GIT+ required (found $GIT_VER)" >&2
  exit 1
fi

TEMP_DIR="$(mktemp -d "${SCRIPT_DIR}/.assemble-tmp.XXXXXX")"
trap 'rm -rf "$TEMP_DIR"' EXIT

info()  { echo -e "\033[1;34m[INFO]\033[0m  $*"; }
warn()  { echo -e "\033[1;33m[WARN]\033[0m  $*"; }
error() { echo -e "\033[1;31m[ERROR]\033[0m $*" >&2; }

# ─── helper: shallow clone with optional sparse-checkout ─────────────────────
# Usage: sparse_clone <url> <local_dir> [sparse_paths...]
sparse_clone() {
  local url="$1" local_dir="$2"
  shift 2
  local sparse_paths=("$@")

  # Resolve to absolute path so cp works from any cwd
  local abs_dir="$SCRIPT_DIR/$local_dir"

  local clone_name
  clone_name="$(basename "$url" .git)"
  local tmp_clone="$TEMP_DIR/$clone_name"

  if [ ${#sparse_paths[@]} -gt 0 ]; then
    info "Sparse-cloning $url → $local_dir (paths: ${sparse_paths[*]})"
    git clone --depth 1 --filter=blob:none --sparse "$url" "$tmp_clone" 2>&1 | tail -1 || true
    (
      cd "$tmp_clone"
      git sparse-checkout set "${sparse_paths[@]}" 2>/dev/null || \
        git sparse-checkout init --cone && git sparse-checkout set "${sparse_paths[@]}"
    )
  else
    info "Shallow-cloning $url → $local_dir"
    git clone --depth 1 "$url" "$tmp_clone" 2>&1 | tail -1 || true
  fi

  mkdir -p "$abs_dir"

  if [ ${#sparse_paths[@]} -gt 0 ]; then
    for sp in "${sparse_paths[@]}"; do
      if [ -e "$tmp_clone/$sp" ]; then
        cp -a "$tmp_clone/$sp" "$abs_dir/"
      fi
    done
  else
    # Copy everything except .git
    (cd "$tmp_clone" && find . -maxdepth 1 ! -name . ! -name .git -exec cp -a {} "$abs_dir/" \;)
  fi
}

# ─── helper: full shallow clone into target dir ──────────────────────────────
full_clone() {
  local url="$1" local_dir="$2"
  sparse_clone "$url" "$local_dir"
}

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Ageas UK P&C Insurance — Data Estate Assembly              ║"
echo "║  Assembling source repos + P&C overlay into divisions...    ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# ═══════════════════════════════════════════════════════════════════════════════
# 1. TERADATA — Personal Lines Policy Administration
# ═══════════════════════════════════════════════════════════════════════════════
info "═══ Teradata (Personal Lines Policy Admin) ═══"

mkdir -p teradata/utility_scripts teradata/export_scripts

# BTEQ/FLOAD/MLOAD samples
sparse_clone "https://github.com/ptripa0/teradata_utilities_sample_scripts.git" \
  "teradata/utility_scripts"

# Embedded-BTEQ shell patterns + extractors
sparse_clone "https://github.com/Snowflake-Labs/SC.TeradataExportScripts.git" \
  "teradata/export_scripts"

# ═══════════════════════════════════════════════════════════════════════════════
# 2. ORACLE — Premium & Renewals Analytics (SH schema re-cast)
# ═══════════════════════════════════════════════════════════════════════════════
info "═══ Oracle (Premium & Renewals Analytics) ═══"

sparse_clone "https://github.com/oracle-samples/db-sample-schemas.git" \
  "oracle" \
  "sales_history"

# ═══════════════════════════════════════════════════════════════════════════════
# 3. SQL SERVER — Claims & Billing
# ═══════════════════════════════════════════════════════════════════════════════
info "═══ SQL Server (Claims & Billing) ═══"

mkdir -p sqlserver/whatthehack sqlserver/ssis_project sqlserver/wwi sqlserver/ceds

# "This Old Data Warehouse" hack (019)
sparse_clone "https://github.com/microsoft/WhatTheHack.git" \
  "sqlserver/whatthehack" \
  "019-ThisOldDataWarehouse"

# Additional SSIS project
full_clone "https://github.com/RanaGaballah/DataWareHouse_SSIS.git" \
  "sqlserver/ssis_project"

# WideWorldImporters + AdventureWorks
sparse_clone "https://github.com/microsoft/sql-server-samples.git" \
  "sqlserver/wwi" \
  "samples/databases/wide-world-importers" \
  "samples/databases/adventure-works"

# CEDS education data warehouse
full_clone "https://github.com/CEDStandards/CEDS-Data-Warehouse.git" \
  "sqlserver/ceds"

# ═══════════════════════════════════════════════════════════════════════════════
# 4. TPC-DS — Commercial Lines & Affinity Partnerships
# ═══════════════════════════════════════════════════════════════════════════════
info "═══ TPC-DS (Commercial Lines & Affinity) ═══"

full_clone "https://github.com/gregrahn/tpcds-kit.git" \
  "tpcds-kit"

# ═══════════════════════════════════════════════════════════════════════════════
# 5. INFORMATICA — MDM & Party Synchronisation
# ═══════════════════════════════════════════════════════════════════════════════
info "═══ Informatica (MDM & Party Sync) ═══"

full_clone "https://github.com/HiraShahbaz/teradata-bteq-informatica-cloud-data-migration.git" \
  "informatica"

# ═══════════════════════════════════════════════════════════════════════════════
# 6. LAKEBRIDGE FIXTURES — Migration grading rubric
# ═══════════════════════════════════════════════════════════════════════════════
info "═══ Lakebridge Fixtures ═══"

sparse_clone "https://github.com/databrickslabs/lakebridge.git" \
  "lakebridge-fixtures" \
  "tests/resources/functional"

# ═══════════════════════════════════════════════════════════════════════════════
# 7. P&C OVERLAY — Apply insurance domain scripts and seed data
# ═══════════════════════════════════════════════════════════════════════════════
info "═══ Applying P&C Insurance Overlay ═══"

OVERLAY_DIR="$SCRIPT_DIR/pandc-overlay"

if [ -d "$OVERLAY_DIR" ]; then
  # Oracle — Premium & Renewals Analytics
  if [ -d "$SCRIPT_DIR/oracle" ] && [ -d "$OVERLAY_DIR/oracle" ]; then
    info "  Overlaying oracle/ with P&C Premium Analytics DDL..."
    cp -a "$OVERLAY_DIR/oracle/"* "$SCRIPT_DIR/oracle/"
  fi

  # Teradata — Personal Lines Policy Admin
  if [ -d "$SCRIPT_DIR/teradata" ] && [ -d "$OVERLAY_DIR/teradata" ]; then
    info "  Overlaying teradata/ with P&C Policy Admin scripts..."
    cp -a "$OVERLAY_DIR/teradata/"* "$SCRIPT_DIR/teradata/"
  fi

  # SQL Server — Claims + Billing
  if [ -d "$SCRIPT_DIR/sqlserver" ] && [ -d "$OVERLAY_DIR/sqlserver" ]; then
    info "  Overlaying sqlserver/ with P&C Claims & Billing DDL..."
    cp -a "$OVERLAY_DIR/sqlserver/"* "$SCRIPT_DIR/sqlserver/"
  fi

  # TPC-DS — Commercial Lines / Affinity
  if [ -d "$SCRIPT_DIR/tpcds-kit" ] && [ -d "$OVERLAY_DIR/tpcds-kit" ]; then
    info "  Overlaying tpcds-kit/ with P&C Commercial Lines schema..."
    cp -a "$OVERLAY_DIR/tpcds-kit/"* "$SCRIPT_DIR/tpcds-kit/"
  fi

  # Informatica — MDM Party Sync
  if [ -d "$SCRIPT_DIR/informatica" ] && [ -d "$OVERLAY_DIR/informatica" ]; then
    info "  Overlaying informatica/ with P&C Party MDM sync..."
    cp -a "$OVERLAY_DIR/informatica/"* "$SCRIPT_DIR/informatica/"
  fi

  # Seed data — copy to each division that needs it
  if [ -d "$OVERLAY_DIR/seed-data" ]; then
    info "  Distributing conformed seed data to divisions..."
    for div in teradata oracle sqlserver tpcds-kit; do
      if [ -d "$SCRIPT_DIR/$div" ]; then
        mkdir -p "$SCRIPT_DIR/$div/pandc-seed-data"
        cp -a "$OVERLAY_DIR/seed-data/"* "$SCRIPT_DIR/$div/pandc-seed-data/"
      fi
    done
  fi

  info "P&C overlay applied."
else
  warn "pandc-overlay/ directory not found — skipping P&C overlay."
fi

# ═══════════════════════════════════════════════════════════════════════════════
# Summary
# ═══════════════════════════════════════════════════════════════════════════════
echo ""
info "Assembly complete! Folder summary:"
echo ""
for d in teradata oracle sqlserver tpcds-kit informatica lakebridge-fixtures docs; do
  if [ -d "$d" ]; then
    count=$(find "$d" -type f 2>/dev/null | wc -l)
    printf "  %-25s %5d files\n" "$d/" "$count"
  else
    printf "  %-25s %s\n" "$d/" "(not assembled)"
  fi
done
echo ""
info "Next: see docs/DEVIN_TASK.md for the migration task brief."
info "P&C domain model: docs/pandc-model.md"
info "Cross-system mappings: docs/pandc-source-mappings.md"
