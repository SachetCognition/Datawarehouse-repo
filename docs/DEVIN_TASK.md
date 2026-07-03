# Task Brief — P&C Insurance Source Estate

## Background

The data estate has been **re-cast as a Property & Casualty insurer** modelled
as a UK personal-lines insurer writing Motor, Home, Travel, and Pet, distributed
through brokers, affinity partners, and price-comparison websites (PCWs).

This is a **source-only** estate. Each division folder represents a distinct
operational source system with platform-native DDL, scripts, and seed data.
There is no target/migration layer.

## Constraint Note

> **Original constraint relaxed:** The previous version of this document stated
> "Do not modify anything under the source folders." That constraint has been
> relaxed because the objective is to reshape the source folders into P&C
> insurance domain objects. Source folders are now **in scope** for P&C DDL,
> scripts, and seed data additions.
>
> Original sample objects from the assembled repos are **retained alongside**
> the new P&C objects — they have not been deleted.

## Current State — Phase 1 (Source Estate)

### Division Layout

| Division | Platform | Folder | P&C Role |
|---|---|---|---|
| Personal Lines Policy Admin | Teradata | `teradata/` | Policy, Coverage, Vehicle, Property, Party |
| Premium & Renewals Analytics | Oracle | `oracle/` | Premium bookings star schema |
| Claims & Billing | SQL Server 2019 | `sqlserver/` | Claim, ClaimTransaction, Billing, Instalment |
| Commercial Lines & Affinity | TPC-DS/Netezza | `tpcds-kit/` | Commercial premium/claims facts |
| MDM & Party Sync | Informatica | `informatica/` | Conformed PARTY synchronisation |
| InsureCompare Operational | SQL Server 2019 | `Acquisition/comparison-sqlserver/` | Quote journeys, conversions, sessions, rewards |
| InsureCompare Analytics | Snowflake | `Acquisition/comparison-snowflake/` | Funnel metrics, provider perf, ML features |

### Conformed Policyholder

A deterministic set of 10,500 UK policyholders (stable `PARTY_KEY` 100001-110500)
threads across all divisions. See `docs/pandc-source-mappings.md` §6 for the
cross-division distribution and `pandc-overlay/seed-data/division_distribution.csv`
for per-party membership flags.

### InsureCompare Acquisition

The estate also includes **InsureCompare**, a digital-first insurance comparison
platform acquired by the P&C insurer group. It runs on SQL Server (operational) +
Snowflake (analytics) and brings 15,000 customers, of which ~2,100 overlap with
existing P&C policyholders (matched via conformed `PARTY_KEY`).

### Key Documents

- `docs/pandc-model.md` — canonical P&C domain model
- `docs/pandc-source-mappings.md` — cross-system mapping matrix
- `Acquisition/comparison-platform-model.md` — InsureCompare domain model
- `Acquisition/comparison-platform-mappings.md` — cross-estate dedup mapping
- `docs/ESTATE_INVENTORY.md` — original estate inventory

## Phases 2-4 (Future — Not In Scope)

> **Note:** Phases 2, 3, and 4 below are retained for reference only.
> They are **not in scope** for the current P&C source re-cast.
> No `target/` folder or consolidated model should be created.

### Phase 2 — Target Design

1. Design a unified dimensional model consolidating all divisions.
2. Define ETL architecture for the target platform.
3. Create a migration runbook.

### Phase 3 — Migration Execution

1. Translate SQL dialects (lakebridge fixtures as reference).
2. Convert ETL workflows (SSIS/Informatica → target).
3. Validate using TPC-DS queries as cross-platform benchmark.

### Phase 4 — Validation

1. Data reconciliation between source and target.
2. Performance benchmarking.
3. UAT sign-off.

## Deliverables (Phase 1 — Source Estate)

- [x] Updated `README.md` with P&C division table
- [x] Updated `docs/DEVIN_TASK.md` (this file) — constraint relaxed
- [x] `docs/pandc-model.md` — canonical P&C domain model
- [x] `docs/pandc-source-mappings.md` — cross-system mapping matrix
- [x] P&C DDL/scripts in each division folder (via `pandc-overlay/`)
- [x] Deterministic seed data (`pandc-overlay/seed-data/`)
- [x] Updated `assemble.sh` to apply P&C overlay after cloning
- [x] Updated `informatica/` with Party MDM sync flow
- [x] InsureCompare comparison platform (SQL Server + Snowflake)
- [x] InsureCompare seed data (15,000 customers, 200k quotes, 50k sessions)
- [x] Cross-estate dedup mapping (`Acquisition/comparison-platform-mappings.md`)

## Reference Materials

- `docs/ESTATE_INVENTORY.md` — Pre-built inventory of the assembled estate
- `lakebridge-fixtures/` — Dialect translation examples and expected outputs
- `tpcds-kit/` — Cross-platform benchmark queries
