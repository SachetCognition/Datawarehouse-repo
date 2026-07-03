# P&C Source-System Mapping Matrix

## Overview

This document maps every sample table/column from the assembled source repos
to its P&C insurance entity/attribute, per division and platform dialect.
It also documents the cross-division distribution of 10,500 conformed
policyholders (by `PARTY_KEY`) and the seed data volumes.

---

## 1. Oracle — Premium & Renewals Analytics

### Table Mappings (SH Schema → P&C)

| Original SH Table | P&C Table | P&C Role | Dialect |
|---|---|---|---|
| `SALES` | `FACT_PREMIUM_BOOKING` | Premium booking fact (GWP, NWP, IPT, commission) | PL/SQL |
| `COSTS` | `FACT_PREMIUM_COST` | Acquisition cost / expected loss ratio | PL/SQL |
| `CUSTOMERS` | `DIM_POLICYHOLDER` | Conformed party dimension (PARTY_KEY) | PL/SQL |
| `PRODUCTS` | `DIM_PRODUCT_LINE` | LOB: Motor / Home / Travel / Pet | PL/SQL |
| `CHANNELS` | `DIM_DISTRIBUTION` | Broker / PCW / Direct / Affinity | PL/SQL |
| `PROMOTIONS` | `DIM_AFFINITY_CAMPAIGN` | Affinity partner / PCW campaigns | PL/SQL |
| `TIMES` | `DIM_DATE` | Calendar dimension | PL/SQL |
| `COUNTRIES` | `DIM_GEOGRAPHY` | UK regions | PL/SQL |
| `SUPPLEMENTARY_DEMOGRAPHICS` | — | Not re-cast (retained as-is) | PL/SQL |
| `PROFITS` (view) | `VW_PREMIUM_PROFITABILITY` | Underwriting margin analysis | PL/SQL |
| `CAL_MONTH_SALES_MV` | `MV_MONTHLY_PREMIUM_SUMMARY` | Monthly GWP/NWP by LOB | PL/SQL |
| `FWEEK_PSCAT_SALES_MV` | `MV_CHANNEL_LOB_PREMIUM` | Weekly GWP by channel/LOB | PL/SQL |

### Key Column Mappings

| SH Column | P&C Column | P&C Entity | Notes |
|---|---|---|---|
| `CUST_ID` | `POLICYHOLDER_KEY` | DIM_POLICYHOLDER | Local surrogate |
| — | `PARTY_KEY` | DIM_POLICYHOLDER | Conformed cross-division key |
| — | `PARTY_REF` | DIM_POLICYHOLDER | Business key (`AGS-NNNNNNN`) |
| `CUST_FIRST_NAME` | `FIRST_NAME` | DIM_POLICYHOLDER | |
| `CUST_LAST_NAME` | `LAST_NAME` | DIM_POLICYHOLDER | |
| `PROD_ID` | `PRODUCT_LINE_KEY` | DIM_PRODUCT_LINE | |
| `PROD_NAME` | `PRODUCT_LINE_DESC` | DIM_PRODUCT_LINE | Motor/Home/Travel/Pet |
| `PROD_CATEGORY` | `PRODUCT_CATEGORY` | DIM_PRODUCT_LINE | PERSONAL / COMMERCIAL |
| `CHANNEL_ID` | `DISTRIBUTION_KEY` | DIM_DISTRIBUTION | |
| `CHANNEL_DESC` | `CHANNEL_DESC` | DIM_DISTRIBUTION | Broker/PCW/Direct/Affinity |
| `PROMO_ID` | `CAMPAIGN_KEY` | DIM_AFFINITY_CAMPAIGN | |
| `PROMO_NAME` | `CAMPAIGN_NAME` | DIM_AFFINITY_CAMPAIGN | |
| `TIME_ID` | `DATE_KEY` | DIM_DATE | |
| `COUNTRY_ID` | `GEOGRAPHY_KEY` | DIM_GEOGRAPHY | UK regions |
| `AMOUNT_SOLD` | `GROSS_PREMIUM` | FACT_PREMIUM_BOOKING | GWP |
| `QUANTITY_SOLD` | `INSTALMENT_COUNT` | FACT_PREMIUM_BOOKING | |
| `UNIT_COST` | `ACQUISITION_COST` | FACT_PREMIUM_COST | |
| `UNIT_PRICE` | `EXPECTED_LOSS_RATIO` | FACT_PREMIUM_COST | |

---

## 2. Teradata — Personal Lines Policy Administration

### Table Mappings

| P&C Table | P&C Role | Source Script | Dialect |
|---|---|---|---|
| `DIM_PARTY` | Conformed policyholder (all 10,500) | `pandc_policy_admin_ddl.bteq` | BTEQ/Teradata SQL |
| `DIM_PRODUCT_LINE` | LOB reference | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_CHANNEL` | Distribution channel reference | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_BROKER` | Broker / Affinity partner reference (50) | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_PERIL` | Peril codes (ACC, THEFT, FIRE, etc.) | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_DATE` | Calendar dimension | `pandc_policy_admin_ddl.bteq` | BTEQ |
| `POLICY` | Policy header (15,662 policies) | `ML_pandc_policy.mld` | MultiLoad |
| `COVERAGE` | Policy sections / coverages | `pandc_policy_admin_ddl.bteq` | BTEQ |
| `VEHICLE` | Motor insured object (5,705) | `pandc_policy_admin_ddl.bteq` | BTEQ |
| `PROPERTY` | Home insured object (4,675) | `pandc_policy_admin_ddl.bteq` | BTEQ |

### Key Column Mappings

| Column | P&C Entity | Notes |
|---|---|---|
| `PARTY_KEY` | DIM_PARTY | Conformed key (integer, 100001-110500) |
| `PARTY_REF` | DIM_PARTY | Business key (`AGS-NNNNNNN`) |
| `NI_NUMBER` | DIM_PARTY | UK National Insurance number |
| `POLICY_KEY` | POLICY | Surrogate key (200001-215662) |
| `POLICY_NUMBER` | POLICY | Business key (`POL-MMYY-NNNNNN`) |
| `PRODUCT_LINE_CODE` | DIM_PRODUCT_LINE | `MOT`/`HOM`/`TRV`/`PET` |
| `CHANNEL_CODE` | DIM_CHANNEL | `BRK`/`PCW`/`DIR`/`AFF` |
| `BROKER_KEY` | DIM_BROKER | FK to broker (nullable for direct) |
| `VRN` | VEHICLE | UK Vehicle Registration Number |
| `ABI_CODE` | VEHICLE | ABI insurance group code |
| `PROPERTY_TYPE` | PROPERTY | DETACHED/SEMI/TERRACE/FLAT/BUNGALOW |
| `FLOOD_RISK_BAND` | PROPERTY | LOW/MED/HIGH |

### Existing Teradata Scripts (Retained)

| Original Script | Original Purpose | Retained Pattern |
|---|---|---|
| `bteq_create_table.bteq` | BTEQ DDL with error handling | `.LOGON` / `.IF ERRORCODE` / `.GOTO` pattern |
| `ML_education_employee.mld` | MultiLoad with layout/fields | `.LAYOUT` / `.FIELD` / `.DML` / `.IMPORT` pattern |
| `fload_sample_script_date.fload` | FastLoad with date casting | `CAST(:field AS DATE)` pattern |
| `Script1.ksh` / `Script2.sh` | Embedded BTEQ in shell | Here-doc BTEQ in shell pattern |

---

## 3. SQL Server — Claims & Billing

### Table Mappings

| P&C Table | Schema | P&C Role | Dialect |
|---|---|---|---|
| `DIM_CLAIMANT` | `dim` | Conformed party (~5,250 of 10,500) | T-SQL |
| `DIM_PRODUCT_LINE` | `dim` | LOB reference | T-SQL |
| `DIM_PERIL` | `dim` | Peril codes | T-SQL |
| `DIM_CHANNEL` | `dim` | Distribution channel | T-SQL |
| `DIM_DATE` | `dim` | Calendar dimension | T-SQL |
| `POLICY_HEADER` | `claims` | Policy reference copy | T-SQL |
| `CLAIM` | `claims` | Claim header (4,179 claims) | T-SQL |
| `CLAIM_TRANSACTION` | `claims` | Reserve / Payment / Recovery / Expense (11,331) | T-SQL |
| `VW_RESERVE` | `claims` | Filtered view (reserves only) | T-SQL |
| `VW_PAYMENT` | `claims` | Filtered view (payments only) | T-SQL |
| `VW_CLAIMS_ANALYSIS` | `claims` | Reporting view with derived columns | T-SQL |
| `BILLING_ACCOUNT` | `billing` | Billing / payment plan (15,662) | T-SQL |
| `INSTALMENT` | `billing` | Monthly instalment schedule (113,135) | T-SQL |
| `usp_LoadClaimSeedData` | `claims` | SSIS-style full-refresh seed proc | T-SQL |
| `usp_LoadBillingSeedData` | `billing` | SSIS-style full-refresh seed proc | T-SQL |

### Key Column Mappings

| Column | P&C Entity | Notes |
|---|---|---|
| `PARTY_KEY` | DIM_CLAIMANT | Conformed cross-division key |
| `CLAIM_KEY` | CLAIM | Surrogate key (400001-404179) |
| `CLAIM_NUMBER` | CLAIM | Business key (`CLM-NNNNNN`) |
| `PERIL_CODE` | DIM_PERIL | ACC/THEFT/FIRE/FLOOD/WS/LIAB/SUBSID/ESCAPE/STORM/IMPACT |
| `FAULT_STATUS` | CLAIM | AT_FAULT / NON_FAULT / SPLIT |
| `TXN_TYPE` | CLAIM_TRANSACTION | RESERVE / PAYMENT / RECOVERY / EXPENSE |
| `BILLING_STATUS` | BILLING_ACCOUNT | CURRENT / ARREARS / PAID_UP / DEFAULT |
| `DD_MANDATE_REF` | BILLING_ACCOUNT | Direct Debit mandate reference |
| `CLAIM_SIZE_BAND` | VW_CLAIMS_ANALYSIS | Derived: SMALL / MEDIUM / LARGE |

### Existing SQL Server Assets (Retained)

| Original Asset | Retained Purpose |
|---|---|
| WideWorldImportersDW | SSIS package patterns, stored procedures |
| CEDS Data Warehouse | Large real-world T-SQL DW patterns |
| AdventureWorks | Sample OLTP/DW schema patterns |
| SSIS Project | XML-based ETL pipeline structure |

---

## 4. TPC-DS — Commercial Lines & Affinity Partnerships

### Table Mappings (TPC-DS → P&C)

| TPC-DS Table | P&C Table | P&C Role | Dialect |
|---|---|---|---|
| `store_sales` | `FACT_COMMERCIAL_PREMIUM` | Commercial premium bookings | ANSI SQL |
| `store_returns` | `FACT_COMMERCIAL_CLAIM` | Commercial claims | ANSI SQL |
| `customer` | `DIM_PARTY` | Conformed party (~3,150 of 10,500) | ANSI SQL |
| `item` | `DIM_PRODUCT_LINE` | Commercial products (Fleet, Property, Liability) | ANSI SQL |
| `store` | `DIM_AFFINITY_PARTNER` | Affinity partners / MGAs / brokers | ANSI SQL |
| `promotion` | `DIM_CAMPAIGN` | Marketing campaigns | ANSI SQL |
| `call_center` | `DIM_CLAIMS_CENTRE` | Claims handling centres | ANSI SQL |
| `date_dim` | `DIM_DATE` | Calendar dimension | ANSI SQL |
| — | `DIM_CHANNEL` | Commercial distribution | ANSI SQL |
| — | `DIM_PERIL` | Commercial perils (incl. EL, PI) | ANSI SQL |

### Key Column Mappings

| TPC-DS Column | P&C Column | Notes |
|---|---|---|
| `c_customer_sk` | `PARTY_KEY` | Conformed key |
| `i_item_sk` | `PRODUCT_LINE_KEY` | Retained for compatibility |
| `s_store_sk` | `PARTNER_KEY` (via `s_store_sk`) | Retained for compatibility |
| `ss_sales_price` | `GROSS_PREMIUM` | Commercial GWP |
| `sr_return_amt` | `INCURRED_AMOUNT` | Claim incurred |

---

## 5. Informatica — MDM & Party Synchronisation

### Scripts

| Script | Role | Dialect |
|---|---|---|
| `pandc_party_mdm_sync.bteq` | MDM party sync orchestration | BTEQ |
| `sample_code.bteq` | Original BTEQ orchestration pattern (retained) | BTEQ |

### MDM Flow

```
Teradata (DIM_PARTY, all 10,500) ──> PARTY_MDM_STAGE
                                         │
                         ┌───────────────┼───────────────┐
                         ▼               ▼               ▼
                PARTY_SYNC_ORACLE  PARTY_SYNC_SQLSERVER  PARTY_SYNC_TPCDS
                (~7,875 parties)   (~5,250 parties)      (~3,150 parties)
                         │               │               │
                         ▼               ▼               ▼
                Oracle             SQL Server           TPC-DS
                DIM_POLICYHOLDER   DIM_CLAIMANT         DIM_PARTY
```

Division membership is driven by `division_distribution.csv`, loaded into the
`PARTY_DIVISION_MAP` table. The MDM sync script joins against this map rather
than hardcoding PARTY_KEY lists, so it scales automatically with the seed data.

---

## 6. Conformed Policyholder Cross-Division Distribution

10,500 policyholders reside in Teradata (source of truth). Subsets appear in
other divisions based on probabilistic assignment (seeded, deterministic):

| Division | Policyholders | % of Total |
|---|---|---|
| **Teradata** (Policy Admin — source of truth) | **10,500** | 100% |
| **Oracle** (Premium Analytics) | **~7,875** | ~75% |
| **SQL Server** (Claims & Billing) | **~5,250** | ~50% |
| **TPC-DS** (Commercial Lines) | **~3,150** | ~30% |

### Overlap Summary

| Overlap Band | Count | Description |
|---|---|---|
| All 4 divisions | ~1,186 | Appear in Teradata + Oracle + SQL Server + TPC-DS |
| Exactly 3 divisions | ~4,319 | Appear in 3 of 4 platforms |
| Exactly 2 divisions | ~4,079 | Appear in 2 of 4 platforms |
| Teradata only | ~916 | Policy admin only, no analytics/claims/commercial |

The full per-party distribution is recorded in
`pandc-overlay/seed-data/division_distribution.csv` (10,500 rows), which is
used by the Informatica MDM sync, Oracle external table loader, and SQL Server
BULK INSERT scripts to filter each division's subset at load time.

---

## 7. Seed Data Files

All seed CSVs are located in `pandc-overlay/seed-data/` and distributed to
each division's `pandc-seed-data/` subfolder by `assemble.sh`.

| File | Records | Key Entity |
|---|---|---|
| `party_seed.csv` | 10,500 | Conformed policyholders |
| `policy_seed.csv` | 15,662 | Policies (Motor/Home/Travel/Pet) |
| `broker_seed.csv` | 50 | Brokers and affinity partners |
| `claim_seed.csv` | 4,179 | Claims across LOBs |
| `claim_transaction_seed.csv` | 11,331 | Reserves, payments, recoveries, expenses |
| `vehicle_seed.csv` | 5,705 | Motor insured objects |
| `property_seed.csv` | 4,675 | Home insured objects |
| `billing_seed.csv` | 15,662 | Billing accounts |
| `instalment_seed.csv` | 113,135 | Monthly instalments |
| `division_distribution.csv` | 10,500 | Per-party division membership flags |

### Data Generation

Seed data is generated deterministically by `scripts/generate_seed_data.py`
(seeded random, reproducible). To regenerate:

```bash
python3 scripts/generate_seed_data.py
```

Key generation parameters:
- 10,500 policyholders with realistic UK names, addresses, postcodes, NI numbers
- ~1.5 policies per policyholder (60% have 1, 30% have 2, 10% have 3)
- Product mix: Motor 40%, Home 30%, Travel 15%, Pet 15%
- Channel mix: Broker 35%, PCW 30%, Direct 20%, Affinity 15%
- 30% claim rate on non-cancelled policies
- ~2.7 transactions per claim (reserve + 1-3 payments + optional expense/recovery)
- 65% monthly / 35% annual payment plans
- 50 brokers (BROKER, AFFINITY, MGA types)
