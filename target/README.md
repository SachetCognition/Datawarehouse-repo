# Target Consolidated Model

> **Scope override:** `docs/DEVIN_TASK.md` (lines 49-65) marks this work as future /
> not-in-scope. This folder was explicitly requested and intentionally overrides that constraint.

## Platform Choice

The target model is designed for a **single lakehouse** (Databricks Unity Catalog / Delta Lake
or equivalent) replacing the current six-platform estate:

| Retired Platform | Current Role |
|---|---|
| Teradata | Personal Lines Policy Administration |
| Oracle | Premium & Renewals Analytics |
| SQL Server (P&C) | Claims & Billing |
| TPC-DS / Netezza | Commercial Lines & Affinity |
| SQL Server (InsureCompare) | Comparison Platform Operational |
| Snowflake (InsureCompare) | Comparison Platform Analytics |

DDL uses **ANSI / Databricks SQL** for portability. Constructs are intentionally kept to
standard SQL (`CREATE TABLE IF NOT EXISTS`, `CONSTRAINT`, `FOREIGN KEY`) so the same files
work on Databricks, Snowflake, PostgreSQL, or any ANSI-compliant engine with minimal edits.

## ELT Approach

The current estate uses multiple ETL/orchestration tools:

- **Informatica IICS** — MDM party synchronisation (`pandc_party_mdm_sync.bteq`)
- **SSIS** — Full-refresh stored procs (`usp_LoadClaimSeedData`, `usp_LoadBillingSeedData`)
- **Oracle MVs** — Materialized views for premium summaries
- **Snowflake Snowpipe / streams / tasks** — Continuous ingestion + CDC
- **Shell-embedded BTEQ** — `load_pandc_policy_admin.ksh` for reference data

All of these are replaced by a **single ELT pipeline**:

1. **Ingestion** — Databricks Auto Loader (or `COPY INTO`) replaces Snowpipe + FastLoad + SSIS bulk loads
2. **Transformation** — dbt models or Databricks notebooks; incremental `MERGE` replaces truncate-and-reload
3. **Orchestration** — Databricks Workflows (or Airflow) replaces Informatica Command Task + SSIS packages
4. **Party MDM** — Single `MERGE INTO dim_party` from all source staging tables replaces the entire
   `PARTY_DIVISION_MAP → PARTY_MDM_STAGE → PARTY_SYNC_*` pipeline (5 intermediate tables eliminated)

## Directory Structure

```
target/
├── README.md                          ← This file
├── dimensions/
│   ├── dim_party.sql                  ← 10 conformed dimensions
│   ├── dim_product_line.sql
│   ├── dim_date.sql
│   ├── dim_provider.sql
│   ├── dim_channel.sql
│   ├── dim_peril.sql
│   ├── dim_geography.sql
│   ├── dim_vehicle.sql
│   ├── dim_property.sql
│   └── dim_customer_segment.sql
└── facts/
    ├── fact_policy.sql                ← 12 fact tables
    ├── fact_premium.sql
    ├── fact_claim.sql
    ├── fact_claim_txn.sql
    ├── fact_billing.sql
    ├── fact_instalment.sql
    ├── fact_commercial_premium.sql
    ├── fact_commercial_claim.sql
    ├── fact_quote.sql
    ├── fact_quote_request.sql
    ├── fact_conversion.sql
    └── fact_digital_funnel.sql
```

## Source Lineage

Every DDL file includes header comments citing:
- The source system(s) and table(s) consolidated
- Column-level mappings from source to target
- Row count estimates
- Dedup/resolution rules where applicable

Full cross-estate mapping detail is in:
- [`docs/consolidation-blueprint.md`](../docs/consolidation-blueprint.md) — Section 3 (Target Consolidated Model)
- [`docs/consolidation-blueprint.html`](../docs/consolidation-blueprint.html) — downloadable HTML version
- [`docs/pandc-source-mappings.md`](../docs/pandc-source-mappings.md) — P&C column-level mapping matrix
- [`Acquisition/comparison-platform-mappings.md`](../Acquisition/comparison-platform-mappings.md) — InsureCompare dedup matrix

## Key Numbers

| Metric | Value |
|---|---|
| Conformed dimensions | 10 |
| Fact tables | 12 |
| Unique customers (post-dedup) | ~23,400 |
| Redundant dimension tables eliminated | 22 |
| Platform licences retired | 5 of 6 |
| ETL tools retired | 2 (Informatica, SSIS) |
