# Task Brief: Consolidate Meridian Financial's Data Warehouses

You are the migration engineer for Meridian Financial Group. The company runs four divisional
data warehouses on different platforms (Teradata, Oracle, SQL Server, and a Netezza-style
TPC-DS estate), plus Informatica-orchestrated loads. Leadership has approved consolidation
onto a single modern platform: **{{TARGET: Snowflake | Databricks}}**.

## Phase 1 — Assessment (deliverable: docs/assessment.md)
1. Inventory every code asset in `teradata/`, `oracle/`, `sqlserver/`, `tpcds-kit/`, and
   `informatica/`: object type (table/view/proc/macro/ETL job), dialect, LOC, and complexity
   (low/med/high).
2. Flag constructs with no direct equivalent on the target (e.g., Teradata QUALIFY/macros/
   MULTISET, Oracle materialized views/partitioning/PL/SQL packages, SSIS control flows,
   BTEQ embedded in shell scripts, Informatica command tasks).
3. Map cross-system dependencies (which ETL touches which tables).

## Phase 2 — Target design (deliverable: docs/target-model.md + target/ddl/)
1. Design one consolidated dimensional model covering all three divisions. Conform shared
   dimensions (Customer, Date/Time, Product, Geography) across divisions.
2. Produce target DDL (Snowflake SQL or Databricks SQL) with a layered structure:
   RAW / STAGING / CORE (conformed) / MART (per division).

## Phase 3 — Code migration (deliverable: target/)
1. Translate all source SQL/procs to the target dialect. Preserve business logic; document
   every semantic deviation in docs/deviations.md.
2. Re-platform ETL: SSIS + BTEQ/MLOAD + Informatica flows become target-native pipelines
   (e.g., Snowflake tasks/streams + dbt, or Databricks Workflows/DLT).
3. For anything untranslatable 1:1, propose and implement a re-architecture.

## Phase 4 — Validation (deliverable: tests/)
1. Write reconciliation checks: row counts, schema parity, sample aggregates per migrated table.
2. Optional grading: for constructs that also appear in `lakebridge-fixtures/resources/`,
   compare your translation with the expected Databricks SQL and explain differences.

## Constraints
- Do not modify anything under the source folders; all output goes to `target/`, `tests/`, `docs/`.
- Every generated file must be runnable/parseable on the chosen target.
- Prefer ANSI-compliant SQL where the target allows it.
