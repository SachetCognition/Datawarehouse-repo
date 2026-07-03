# P&C Source-System Mapping Matrix

## Overview

This document maps every sample table/column from the assembled source repos
to its P&C insurance entity/attribute, per division and platform dialect.
It also lists which conformed policyholders (by `PARTY_KEY`) are shared across
which divisions.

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
| `DIM_PARTY` | Conformed policyholder (all 20) | `pandc_policy_admin_ddl.bteq` | BTEQ/Teradata SQL |
| `DIM_PRODUCT_LINE` | LOB reference | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_CHANNEL` | Distribution channel reference | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_BROKER` | Broker / Affinity partner reference | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_PERIL` | Peril codes (ACC, THEFT, FIRE, etc.) | `load_pandc_policy_admin.ksh` | BTEQ embedded in ksh |
| `DIM_DATE` | Calendar dimension | `pandc_policy_admin_ddl.bteq` | BTEQ |
| `POLICY` | Policy header (25 policies) | `ML_pandc_policy.mld` | MultiLoad |
| `COVERAGE` | Policy sections / coverages | `pandc_policy_admin_ddl.bteq` | BTEQ |
| `VEHICLE` | Motor insured object | `pandc_policy_admin_ddl.bteq` | BTEQ |
| `PROPERTY` | Home insured object | `pandc_policy_admin_ddl.bteq` | BTEQ |

### Key Column Mappings

| Column | P&C Entity | Notes |
|---|---|---|
| `PARTY_KEY` | DIM_PARTY | Conformed key (integer, 100001-100020) |
| `PARTY_REF` | DIM_PARTY | Business key (`AGS-NNNNNNN`) |
| `NI_NUMBER` | DIM_PARTY | UK National Insurance number |
| `POLICY_KEY` | POLICY | Surrogate key (200001-200025) |
| `POLICY_NUMBER` | POLICY | Business key (`POL-MMYY-NNNNNN`) |
| `PRODUCT_LINE_CODE` | DIM_PRODUCT_LINE | `MOT`/`HOM`/`TRV`/`PET` |
| `CHANNEL_CODE` | DIM_CHANNEL | `BRK`/`PCW`/`DIR`/`AFF` |
| `BROKER_KEY` | DIM_BROKER | FK to broker (nullable for direct) |
| `VRN` | VEHICLE | UK Vehicle Registration Number |
| `ABI_CODE` | VEHICLE | ABI insurance group code |
| `PROPERTY_TYPE` | PROPERTY | DETACHED/SEMI/TERRACE/FLAT |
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
| `DIM_CLAIMANT` | `dim` | Conformed party (12 of 20) | T-SQL |
| `DIM_PRODUCT_LINE` | `dim` | LOB reference | T-SQL |
| `DIM_PERIL` | `dim` | Peril codes | T-SQL |
| `DIM_CHANNEL` | `dim` | Distribution channel | T-SQL |
| `DIM_DATE` | `dim` | Calendar dimension | T-SQL |
| `POLICY_HEADER` | `claims` | Policy reference copy | T-SQL |
| `CLAIM` | `claims` | Claim header (12 claims) | T-SQL |
| `CLAIM_TRANSACTION` | `claims` | Reserve / Payment / Recovery / Expense | T-SQL |
| `VW_RESERVE` | `claims` | Filtered view (reserves only) | T-SQL |
| `VW_PAYMENT` | `claims` | Filtered view (payments only) | T-SQL |
| `VW_CLAIMS_ANALYSIS` | `claims` | Reporting view with derived columns | T-SQL |
| `BILLING_ACCOUNT` | `billing` | Billing / payment plan | T-SQL |
| `INSTALMENT` | `billing` | Monthly instalment schedule | T-SQL |
| `usp_LoadClaimSeedData` | `claims` | SSIS-style full-refresh seed proc | T-SQL |
| `usp_LoadBillingSeedData` | `billing` | SSIS-style full-refresh seed proc | T-SQL |

### Key Column Mappings

| Column | P&C Entity | Notes |
|---|---|---|
| `PARTY_KEY` | DIM_CLAIMANT | Conformed cross-division key |
| `CLAIM_KEY` | CLAIM | Surrogate key (400001-400012) |
| `CLAIM_NUMBER` | CLAIM | Business key (`CLM-NNNNNN`) |
| `PERIL_CODE` | DIM_PERIL | ACC/THEFT/FIRE/FLOOD/WS/LIAB |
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
| `customer` | `DIM_PARTY` | Conformed party (8 of 20) | ANSI SQL |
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
Teradata (DIM_PARTY, all 20) ──> PARTY_MDM_STAGE
                                    │
                        ┌───────────┼───────────┐
                        ▼           ▼           ▼
               PARTY_SYNC_ORACLE  PARTY_SYNC_SQLSERVER  PARTY_SYNC_TPCDS
               (15 parties)       (12 parties)          (8 parties)
                        │           │           │
                        ▼           ▼           ▼
               Oracle           SQL Server    TPC-DS
               DIM_POLICYHOLDER DIM_CLAIMANT  DIM_PARTY
```

---

## 6. Conformed Policyholder Cross-Division Matrix

All 20 policyholders reside in Teradata (source of truth). Subsets appear in
other divisions based on their business relationships.

| PARTY_KEY | PARTY_REF | Name | Teradata | Oracle | SQL Server | TPC-DS |
|---|---|---|---|---|---|---|
| 100001 | AGS-0000001 | James Thompson | Y | Y | Y | Y |
| 100002 | AGS-0000002 | Sarah Williams | Y | Y | Y | N |
| 100003 | AGS-0000003 | David Brown | Y | Y | Y | Y |
| 100004 | AGS-0000004 | Emma Jones | Y | Y | N | N |
| 100005 | AGS-0000005 | Michael Taylor | Y | Y | Y | Y |
| 100006 | AGS-0000006 | Helen Davies | Y | Y | Y | N |
| 100007 | AGS-0000007 | Robert Wilson | Y | Y | N | N |
| 100008 | AGS-0000008 | Catherine Evans | Y | Y | Y | N |
| 100009 | AGS-0000009 | Andrew Roberts | Y | Y | Y | Y |
| 100010 | AGS-0000010 | Laura Clark | Y | Y | Y | N |
| 100011 | AGS-0000011 | Peter Lewis | Y | N | N | Y |
| 100012 | AGS-0000012 | Susan Walker | Y | Y | Y | N |
| 100013 | AGS-0000013 | Thomas Hall | Y | N | Y | N |
| 100014 | AGS-0000014 | Rachel Young | Y | N | N | Y |
| 100015 | AGS-0000015 | Daniel King | Y | Y | N | N |
| 100016 | AGS-0000016 | Fiona Wright | Y | N | N | Y |
| 100017 | AGS-0000017 | George Green | Y | Y | Y | N |
| 100018 | AGS-0000018 | Victoria Adams | Y | N | N | N |
| 100019 | AGS-0000019 | William Baker | Y | Y | N | Y |
| 100020 | AGS-0000020 | Margaret Scott | Y | Y | Y | N |
| **Totals** | | | **20** | **15** | **12** | **8** |

### Overlap Summary

- **4 policyholders** appear in ALL four divisions: Thompson, Brown, Taylor, Roberts
- **3 policyholders** appear in exactly 3 divisions
- **7 policyholders** appear in exactly 2 divisions
- **6 policyholders** appear in only Teradata (policy admin only, no analytics/claims/commercial)

---

## 7. Seed Data Files

All seed CSVs are located in `pandc-overlay/seed-data/` and distributed to
each division's `pandc-seed-data/` subfolder by `assemble.sh`.

| File | Records | Key Entity |
|---|---|---|
| `party_seed.csv` | 20 | Conformed policyholders |
| `policy_seed.csv` | 25 | Policies (Motor/Home/Travel/Pet) |
| `broker_seed.csv` | 5 | Brokers and affinity partners |
| `claim_seed.csv` | 12 | Claims across LOBs |
| `claim_transaction_seed.csv` | 30 | Reserves, payments, recoveries |
| `vehicle_seed.csv` | 10 | Motor insured objects |
| `property_seed.csv` | 8 | Home insured objects |
| `billing_seed.csv` | 12 | Billing accounts |
| `instalment_seed.csv` | 16 | Monthly instalments |
