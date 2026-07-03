# P&C Insurance Estate Inventory — Ageas UK Model

## Division Overview

| Division | Platform | Folder | P&C Role | Key Assets |
|---|---|---|---|---|
| Personal Lines Policy Admin | Teradata | `teradata/` | Policy, Coverage, Vehicle, Property | BTEQ DDL, MLOAD, FLOAD, shell scripts + P&C overlay |
| Premium & Renewals Analytics | Oracle | `oracle/` | Premium bookings star schema | SH schema + P&C star-schema overlay |
| Claims & Billing | SQL Server 2019 | `sqlserver/` | Claim, Billing, Instalment | SSIS, T-SQL + P&C DDL/procedures |
| Commercial Lines & Affinity | Netezza (TPC-DS) | `tpcds-kit/` | Commercial premium/claims | 99 queries + P&C facts/dims |

## Shared Services

| Tool | Folder | Purpose |
|---|---|---|
| Informatica IICS | `informatica/` | MDM Party synchronisation across divisions |
| Lakebridge Fixtures | `lakebridge-fixtures/` | Dialect translation validation |

## Conformed Policyholder

20 deterministic UK policyholders (`PARTY_KEY` 100001-100020) are shared:
- All 20 in Teradata, 15 in Oracle, 12 in SQL Server, 8 in TPC-DS
- See `docs/pandc-source-mappings.md` §6 for the full matrix

## Teradata — Personal Lines Policy Admin

**Source repos:**
- `ptripa0/teradata_utilities_sample_scripts` — BTEQ, FastLoad, MultiLoad utility scripts
- `Snowflake-Labs/SC.TeradataExportScripts` — Shell scripts with embedded BTEQ/MLOAD

**P&C overlay scripts:**
- `pandc_policy_admin_ddl.bteq` — DDL for DIM_PARTY, POLICY, COVERAGE, VEHICLE, PROPERTY, reference dims
- `ML_pandc_policy.mld` — MultiLoad script for POLICY table
- `FL_pandc_party.fload` — FastLoad script for DIM_PARTY
- `load_pandc_policy_admin.ksh` — Shell wrapper with embedded BTEQ for reference data + party seeds

**Key patterns:**
- Embedded SQL in shell scripts (messy real-world pattern)
- BTEQ `.logon`/`.logoff` blocks with error handling
- MultiLoad with `.LAYOUT`/`.FIELD`/`.DML`/`.IMPORT`
- FastLoad with `DEFINE`/`BEGIN LOADING`/`END LOADING`

## Oracle — Premium & Renewals Analytics

**Source repo:** `oracle-samples/db-sample-schemas` (SH schema)

**P&C overlay scripts:**
- `pandc_premium_analytics_create.sql` — DDL + seed data for star schema:
  DIM_GEOGRAPHY, DIM_POLICYHOLDER, DIM_PRODUCT_LINE, DIM_DISTRIBUTION,
  DIM_AFFINITY_CAMPAIGN, DIM_DATE, FACT_PREMIUM_BOOKING, FACT_PREMIUM_COST
- `pandc_seed_policyholders.sql` — 15 conformed policyholders

**Key patterns:**
- Star-schema with range partitioning
- Materialized views for premium aggregation
- PL/SQL-style DDL with COMMENT ON

## SQL Server — Claims & Billing

**Source repos:**
- `microsoft/WhatTheHack` (hack 019) — SSIS + T-SQL patterns
- `microsoft/sql-server-samples` — WideWorldImporters + AdventureWorks
- `RanaGaballah/DataWareHouse_SSIS` — Additional SSIS project
- `CEDStandards/CEDS-Data-Warehouse` — Large real-world T-SQL DW

**P&C overlay scripts:**
- `pandc_claims_billing_ddl.sql` — DDL for CLAIM, CLAIM_TRANSACTION,
  BILLING_ACCOUNT, INSTALMENT, dimensions, views, stored procedures
- `pandc_seed_reference_data.sql` — Reference data + seed data load

**Key patterns:**
- Schema separation (`claims`, `billing`, `dim`)
- T-SQL stored procedures for SSIS-style full-refresh loads
- Filtered views (VW_RESERVE, VW_PAYMENT)
- Analysis view with derived columns (CLAIM_SIZE_BAND, REPORTING_LAG_DAYS)

## TPC-DS — Commercial Lines & Affinity

**Source repo:** `gregrahn/tpcds-kit`

**P&C overlay scripts:**
- `pandc_commercial_lines.sql` — DDL for FACT_COMMERCIAL_PREMIUM,
  FACT_COMMERCIAL_CLAIM, DIM_PARTY, DIM_PRODUCT_LINE, DIM_AFFINITY_PARTNER,
  DIM_CAMPAIGN, DIM_CLAIMS_CENTRE, DIM_DATE, DIM_CHANNEL, DIM_PERIL

**Key patterns:**
- Multi-dialect templates (ANSI SQL base)
- Retained legacy TPC-DS column references for compatibility
- Commercial-specific products (Fleet, Public Liability, Employers' Liability)

## Informatica — MDM & Party Sync

**Source repo:** `HiraShahbaz/teradata-bteq-informatica-cloud-data-migration`

**P&C overlay scripts:**
- `pandc_party_mdm_sync.bteq` — MDM sync: stages all 20 parties, generates
  per-division sync manifests, validates counts, produces cross-division report

**Key patterns:**
- BTEQ orchestration triggered by Informatica Command Task
- CREATE TABLE AS SELECT for staging
- Cross-division overlap reporting

## Lakebridge Fixtures — Dialect Translation

**Source repo:** `databrickslabs/lakebridge`

**Key assets:**
- Thousands of small dialect-tagged SQL files
- Source dialects: Teradata, T-SQL, Oracle, Snowflake, Presto
- Expected Databricks SQL translations
- Useful for future migration validation
