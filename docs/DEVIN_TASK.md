# Migration Task Brief — Meridian Financial Group

## Background

Meridian Financial Group has grown by acquisition and now operates **four divisions**
on **four different data warehouse platforms**, plus two ETL orchestration tools.
The board has approved a consolidation project to migrate everything onto a single
modern cloud platform (Snowflake, Databricks, or equivalent).

## Your Mission

### Phase 1 — Assessment

1. **Inventory the estate.** Walk through each folder and catalogue:
   - Number and type of SQL objects (tables, views, stored procedures, functions)
   - ETL jobs and orchestration workflows
   - Data models (star schemas, normalized, flat files)
   - Dialect-specific SQL constructs that will need translation

2. **Identify dependencies.** Map cross-system data flows and shared dimensions.

3. **Estimate complexity.** Rate each division's migration difficulty (Low / Medium / High)
   based on volume of code, proprietary syntax, and ETL complexity.

### Phase 2 — Target Design

1. **Design a unified dimensional model** that consolidates the three main warehouses
   (Teradata, Oracle, SQL Server) into a single schema.

2. **Define the ETL architecture** for the new platform — how will data flow from
   source systems into the unified model?

3. **Create a migration runbook** with step-by-step instructions for each division.

### Phase 3 — Migration Execution

1. **Translate SQL dialects** using the lakebridge fixtures as a reference/grading rubric.
2. **Convert ETL workflows** from SSIS/Informatica to the target platform's native tools.
3. **Validate** using the TPC-DS queries as a cross-platform benchmark.

## Deliverables

- Estate inventory document (spreadsheet or markdown)
- Unified target schema DDL
- Migration runbook
- Translated SQL scripts for each division
- Validation test results

## Reference Materials

- `docs/ESTATE_INVENTORY.md` — Pre-built inventory of the assembled estate
- `lakebridge-fixtures/` — Dialect translation examples and expected outputs
- `tpcds-kit/` — Cross-platform benchmark queries
