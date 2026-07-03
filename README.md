# P&C Insurance Source Data Estate

A synthetic **Property & Casualty insurance source-system landscape** assembled
from public open-source repos, re-cast to represent a UK personal-lines insurer
writing Motor, Home, Travel, and Pet products, distributed through brokers,
affinity partners, and price-comparison websites.

Includes **InsureCompare**, a digital-first insurance comparison platform
(acquisition) running on SQL Server + Snowflake — representing the modern,
digitally-native arm of the group with quote comparison, conversion funnels,
and marketing analytics.

> **Source-only estate.** This repo models the messy reality of a multi-platform
> insurer's source systems. There is no target/migration layer — each division
> folder represents a distinct operational system with its own platform dialect.

## The scenario

A fictional **UK P&C insurer** operates on multiple legacy platforms
acquired through growth and M&A. A **conformed policyholder** (`PARTY_KEY`)
threads across all divisions so the same person can appear as a policyholder
in one system, a claimant in another, and a premium record in a third.

| Division | Platform | P&C Role | Folder |
|---|---|---|---|
| Personal Lines Policy Admin | Teradata | Policy, Coverage, Vehicle, Property, Party | `teradata/` |
| Premium & Renewals Analytics | Oracle | Premium bookings star schema (SH re-cast) | `oracle/` |
| Claims & Billing | SQL Server 2019 | Claim, ClaimTransaction, BillingAccount, Instalment | `sqlserver/` |
| Commercial Lines & Affinity | Netezza-style (TPC-DS) | Commercial premium/claims facts | `tpcds-kit/` |
| MDM & Party Synchronisation | Informatica | Conformed PARTY sync across divisions | `informatica/` |
| **InsureCompare Operational** | **SQL Server 2019** | **Quote journeys, conversions, digital sessions, rewards** | **`Acquisition/comparison-sqlserver/`** |
| **InsureCompare Analytics** | **Snowflake** | **Funnel metrics, provider performance, ML features** | **`Acquisition/comparison-snowflake/`** |

## Getting started

```bash
./assemble.sh          # clones source repos + applies P&C overlay
```

Requires: `git` (2.25+ for sparse checkout), `bash`. Run time: ~2-5 min.

After assembly each division folder contains the original sample objects
**plus** P&C-shaped DDL, scripts, and seed data in the platform-native dialect.

## Domain documentation

- `docs/pandc-model.md` — P&C canonical domain model (Party, Policy, Coverage, Claim, etc.)
- `docs/pandc-source-mappings.md` — P&C cross-system mapping matrix + conformed policyholder overlap
- `Acquisition/comparison-platform-model.md` — InsureCompare domain model (Customers, Quotes, Conversions, Sessions)
- `Acquisition/comparison-platform-mappings.md` — cross-estate dedup mapping between P&C and InsureCompare
- `docs/pandc-source-brief.md` — task brief and constraint notes
- `docs/ESTATE_INVENTORY.md` — original estate inventory

## What lands where

- `teradata/` — BTEQ/FastLoad/MultiLoad scripts (original patterns retained) **plus**
  P&C Policy Admin DDL (`pandc_policy_admin_ddl.bteq`), MultiLoad policy loader
  (`ML_pandc_policy.mld`), FastLoad party loader (`FL_pandc_party.fload`),
  and shell-embedded BTEQ seed script (`load_pandc_policy_admin.ksh`)
- `oracle/` — Oracle SH sample schema (retained) **plus** P&C star-schema DDL
  (`pandc_premium_analytics_create.sql`) mapping SALES→FACT_PREMIUM_BOOKING,
  CUSTOMERS→DIM_POLICYHOLDER, etc., with seed data inserts
- `sqlserver/` — WideWorldImporters, CEDS, SSIS packages (retained) **plus**
  P&C Claims & Billing DDL (`pandc_claims_billing_ddl.sql`) with T-SQL stored
  procedures, views, and seed data (`pandc_seed_reference_data.sql`)
- `tpcds-kit/` — TPC-DS schema, generator, 99 queries (retained) **plus**
  P&C Commercial Lines schema (`pandc_commercial_lines.sql`) re-casting
  store_sales→FACT_COMMERCIAL_PREMIUM, store_returns→FACT_COMMERCIAL_CLAIM
- `informatica/` — Informatica/BTEQ orchestration (retained) **plus** P&C
  Party MDM sync script (`pandc_party_mdm_sync.bteq`) that synchronises
  conformed PARTY_KEY across all divisions
- `pandc-overlay/` — **source of truth** for all P&C scripts and seed data.
  `assemble.sh` copies these into division folders after cloning the sample repos.
  Edit P&C content here, not in the division folders (overlay overwrites on re-run)
- `Acquisition/` — **InsureCompare** digital comparison platform (acquisition):
  - `comparison-sqlserver/` — operational database (SQL Server 2019):
    DDL (`insurecompare_operational_ddl.sql`) with 6 schemas (core, quote, convert,
    digital, campaign, dim), seed loader (`insurecompare_seed_data.sql`), and
    15,000 customers / 200k quotes / 50k sessions
  - `comparison-snowflake/` — analytics warehouse (Snowflake):
    DDL (`insurecompare_analytics_ddl.sql`) with fact tables, ML feature store,
    raw/staging ELT layers, and seed analytics (`insurecompare_seed_analytics.sql`)
  - `seed-data/` — InsureCompare seed CSVs (source of truth)
  - `overlay-sqlserver/`, `overlay-snowflake/` — overlay scripts
  - `generate_comparison_seed_data.py` — deterministic seed generator (SEED=43)
  - `comparison-platform-model.md`, `comparison-platform-mappings.md` — domain docs
- `lakebridge-fixtures/` — Databricks Lakebridge dialect translation fixtures
- `docs/` — domain model, mapping matrix, task briefs

## Conformed policyholder

10,500 deterministic, seeded UK policyholders are shared across P&C divisions:

- **All 10,500** in Teradata (Policy Admin — source of truth)
- **~7,875** in Oracle (Premium Analytics)
- **~5,250** in SQL Server (Claims & Billing)
- **~3,150** in TPC-DS (Commercial Lines)
- **~2,100** also appear in InsureCompare (acquisition overlap)

Overlap breakdown (P&C estate):

- **~1,186** appear in all four P&C divisions
- **~4,319** appear in exactly 3 divisions
- **~4,079** appear in exactly 2 divisions
- **~916** appear in Teradata only (policy admin, no analytics/claims/commercial)

See `docs/pandc-source-mappings.md` §6 for the full cross-division distribution
and `pandc-overlay/seed-data/division_distribution.csv` for per-party membership.

## InsureCompare acquisition overlap

InsureCompare brings 15,000 digital customers. Of these, **~2,100** are also
existing P&C policyholders (matched by `PARTY_KEY`). The remaining **~12,900**
are net-new customers acquired through the comparison platform.

Combined unique customers across the entire estate: **~23,400**.

See `Acquisition/comparison-platform-mappings.md` for the full dedup matrix and
`Acquisition/seed-data/dedup_mapping.csv` for the explicit mapping.

## Seed data volumes

### P&C Insurer Estate

| Entity | Records |
|---|---|
| Policyholders | 10,500 |
| Policies | 15,662 |
| Brokers | 50 |
| Claims | 4,179 |
| Claim transactions | 11,331 |
| Vehicles (Motor) | 5,705 |
| Properties (Home) | 4,675 |
| Billing accounts | 15,662 |
| Instalments | 113,135 |

### InsureCompare (Acquisition)

| Entity | Records |
|---|---|
| Customers | 15,000 (2,100 P&C overlap) |
| Panel providers | 30 |
| Affiliates | 25 |
| Campaigns | 40 |
| Digital sessions | 50,000 |
| Quote requests | 45,034 |
| Individual quotes | 200,000 |
| Motor risks | 20,317 |
| Home risks | 13,466 |
| Conversions | 2,084 |
| Rewards | 4,592 |
| Customer reviews | 2,084 |
| Campaign responses | 80,001 |

Seed data is generated deterministically:
- P&C: `scripts/generate_seed_data.py` (SEED=42)
- InsureCompare: `Acquisition/generate_comparison_seed_data.py` (SEED=43)

## Source repos (all public)

| Repo | License | Used for |
|---|---|---|
| [oracle-samples/db-sample-schemas](https://github.com/oracle-samples/db-sample-schemas) | UPL | Oracle SH schema |
| [ptripa0/teradata_utilities_sample_scripts](https://github.com/ptripa0/teradata_utilities_sample_scripts) | (check repo) | BTEQ/FLOAD/MLOAD samples |
| [Snowflake-Labs/SC.TeradataExportScripts](https://github.com/Snowflake-Labs/SC.TeradataExportScripts) | Apache-2.0 | Embedded-BTEQ shell patterns |
| [HiraShahbaz/teradata-bteq-informatica-cloud-data-migration](https://github.com/HiraShahbaz/teradata-bteq-informatica-cloud-data-migration) | (check repo) | Informatica + BTEQ orchestration |
| [microsoft/WhatTheHack](https://github.com/microsoft/WhatTheHack) (hack 019) | MIT | SQL Server + SSIS estate |
| [microsoft/sql-server-samples](https://github.com/microsoft/sql-server-samples) | MIT | WideWorldImporters + AdventureWorks |
| [RanaGaballah/DataWareHouse_SSIS](https://github.com/RanaGaballah/DataWareHouse_SSIS) | (check repo) | Additional SSIS project |
| [CEDStandards/CEDS-Data-Warehouse](https://github.com/CEDStandards/CEDS-Data-Warehouse) | Apache-2.0 | Large real-world T-SQL DW |
| [gregrahn/tpcds-kit](https://github.com/gregrahn/tpcds-kit) | TPC EULA | Multi-dialect schema + 99 queries |
| [databrickslabs/lakebridge](https://github.com/databrickslabs/lakebridge) | Databricks Labs | Dialect translation fixtures |

> Note: for internal demo/experimentation. Verify each source repo's license
> terms before publishing the assembled repo.
