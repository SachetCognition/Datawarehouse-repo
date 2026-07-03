#!/usr/bin/env bash
#
# validate.sh — Verify that the data estate was assembled correctly.
#
# Exit codes:
#   0 — all checks passed
#   1 — one or more checks failed
#
set -uo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

PASS=0
FAIL=0
WARN=0

pass() { ((PASS++)); echo -e "  \033[1;32m✓\033[0m $*"; }
fail() { ((FAIL++)); echo -e "  \033[1;31m✗\033[0m $*"; }
warn() { ((WARN++)); echo -e "  \033[1;33m!\033[0m $*"; }

check_dir() {
  local dir="$1" desc="$2" min_files="${3:-1}"
  if [ ! -d "$dir" ]; then
    fail "$desc — directory '$dir' not found"
    return 1
  fi
  local count
  count=$(find "$dir" -type f 2>/dev/null | wc -l)
  if [ "$count" -lt "$min_files" ]; then
    fail "$desc — expected ≥$min_files files, found $count in '$dir'"
    return 1
  fi
  pass "$desc — $count files in '$dir'"
  return 0
}

check_file() {
  local file="$1" desc="$2"
  if [ -f "$file" ]; then
    pass "$desc — '$file' exists"
    return 0
  else
    fail "$desc — '$file' not found"
    return 1
  fi
}

check_pattern() {
  local dir="$1" pattern="$2" desc="$3" min="${4:-1}"
  if [ ! -d "$dir" ]; then
    fail "$desc — directory '$dir' not found"
    return 1
  fi
  local count
  count=$(find "$dir" -type f -name "$pattern" 2>/dev/null | wc -l)
  if [ "$count" -lt "$min" ]; then
    fail "$desc — expected ≥$min '$pattern' files, found $count"
    return 1
  fi
  pass "$desc — $count '$pattern' files found"
  return 0
}

echo ""
echo "╔══════════════════════════════════════════════════════════════╗"
echo "║  Meridian Financial Group — Estate Validation               ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# ─── Teradata ────────────────────────────────────────────────────────────────
echo "Teradata (Retail Banking):"
check_dir  "teradata/utility_scripts" "Utility scripts" 1
check_dir  "teradata/export_scripts"  "Export scripts"   1
echo ""

# ─── Oracle ──────────────────────────────────────────────────────────────────
echo "Oracle (Wealth Management):"
check_dir  "oracle"             "Oracle SH schema"    1
check_pattern "oracle" "*.sql"  "SQL files present"   1
echo ""

# ─── SQL Server ──────────────────────────────────────────────────────────────
echo "SQL Server (Insurance):"
check_dir  "sqlserver/whatthehack"   "WhatTheHack 019"         1
check_dir  "sqlserver/ssis_project"  "SSIS project"            1
check_dir  "sqlserver/wwi"           "WideWorldImporters"      1
check_dir  "sqlserver/ceds"          "CEDS Data Warehouse"     1
echo ""

# ─── TPC-DS ──────────────────────────────────────────────────────────────────
echo "TPC-DS (Consumer Lending):"
check_dir  "tpcds-kit"              "TPC-DS kit"        1
check_pattern "tpcds-kit" "*.sql"   "SQL query files"   1
echo ""

# ─── Informatica ─────────────────────────────────────────────────────────────
echo "Informatica (Shared Services):"
check_dir  "informatica"            "Informatica project" 1
echo ""

# ─── Lakebridge Fixtures ────────────────────────────────────────────────────
echo "Lakebridge Fixtures:"
check_dir  "lakebridge-fixtures"            "Fixtures directory"   1
check_pattern "lakebridge-fixtures" "*.sql"  "SQL fixture files"   1
echo ""

# ─── Docs ────────────────────────────────────────────────────────────────────
echo "Documentation:"
check_file "docs/DEVIN_TASK.md"         "Migration task brief"
check_file "docs/ESTATE_INVENTORY.md"   "Estate inventory"
check_file "README.md"                  "Main README"
check_file "assemble.sh"               "Assembly script"
echo ""

# ─── Summary ─────────────────────────────────────────────────────────────────
echo "──────────────────────────────────────────────────────"
TOTAL=$((PASS + FAIL))
echo -e "Results: \033[1;32m$PASS passed\033[0m, \033[1;31m$FAIL failed\033[0m, \033[1;33m$WARN warnings\033[0m out of $TOTAL checks"

if [ "$FAIL" -gt 0 ]; then
  echo -e "\033[1;31mValidation FAILED.\033[0m Run ./assemble.sh first."
  exit 1
else
  echo -e "\033[1;32mAll checks passed!\033[0m"
  exit 0
fi
