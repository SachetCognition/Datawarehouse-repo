# P&C Insurance Estate — Consolidation Blueprint

> **Scope override notice:**
> `docs/DEVIN_TASK.md` (lines 49-65) states that Phases 2-4 (target design /
> consolidated model / migration) are future and not-in-scope, and that no `target/`
> folder should be created. This deliverable intentionally overrides that constraint because
> the user explicitly requested the consolidated model and scaffolded DDL as part of this work.

---

## Contents

1. [Inventory & Lineage](#1-inventory--lineage)
2. [Overlap & Redundancy](#2-overlap--redundancy)
3. [Target Consolidated Model](#3-target-consolidated-model)
4. [Migration & Dialect Mapping](#4-migration--dialect-mapping)
5. [Cost & Synergy Assessment](#5-cost--synergy-assessment)

---

## 1. Inventory & Lineage

The estate comprises **seven source divisions** across five platforms, grown through
organic build-out and the InsureCompare acquisition. Every division is threaded by a conformed
`PARTY_KEY` maintained via Informatica MDM.

### 1.1 Teradata — Personal Lines Policy Administration

| Object | Type | Dialect | Overlay Script | Approx Rows |
|---|---|---|---|---|
| `DIM_PARTY` | SET Table | Teradata SQL / BTEQ | `pandc_policy_admin_ddl.bteq` | 10,500 |
| `DIM_PRODUCT_LINE` | SET Table | BTEQ in ksh | `load_pandc_policy_admin.ksh` | 4 |
| `DIM_CHANNEL` | SET Table | BTEQ in ksh | `load_pandc_policy_admin.ksh` | 4 |
| `DIM_BROKER` | SET Table | BTEQ in ksh | `load_pandc_policy_admin.ksh` | 50 |
| `DIM_PERIL` | SET Table | BTEQ | `pandc_policy_admin_ddl.bteq` | 10 |
| `DIM_DATE` | SET Table | BTEQ | `pandc_policy_admin_ddl.bteq` | ~1,096 |
| `POLICY` | SET Table | MultiLoad | `ML_pandc_policy.mld` | 15,662 |
| `COVERAGE` | SET Table | BTEQ | `pandc_policy_admin_ddl.bteq` | ~24,000 |
| `VEHICLE` | SET Table | BTEQ | `pandc_policy_admin_ddl.bteq` | 5,705 |
| `PROPERTY` | SET Table | BTEQ | `pandc_policy_admin_ddl.bteq` | 4,675 |

**Load patterns:** `FL_pandc_party.fload` (FastLoad for DIM_PARTY bulk load),
`ML_pandc_policy.mld` (MultiLoad with `.LAYOUT/.FIELD/.DML/.IMPORT`),
`load_pandc_policy_admin.ksh` (embedded BTEQ in shell for reference dims + seed data).

### 1.2 Oracle — Premium & Renewals Analytics

| Object | Type | Dialect | Overlay Script | Approx Rows |
|---|---|---|---|---|
| `DIM_GEOGRAPHY` | Table | PL/SQL | `pandc_premium_analytics_create.sql` | 11 |
| `DIM_POLICYHOLDER` | Table | PL/SQL | `pandc_premium_analytics_create.sql` | ~7,875 |
| `DIM_PRODUCT_LINE` | Table | PL/SQL | `pandc_premium_analytics_create.sql` | 4 |
| `DIM_DISTRIBUTION` | Table | PL/SQL | `pandc_premium_analytics_create.sql` | 7 |
| `DIM_AFFINITY_CAMPAIGN` | Table | PL/SQL | `pandc_premium_analytics_create.sql` | 6 |
| `DIM_DATE` | Table | PL/SQL | `pandc_premium_analytics_create.sql` | ~1,096 |
| `FACT_PREMIUM_BOOKING` | Partitioned Table | PL/SQL | `pandc_premium_analytics_create.sql` | ~12,000 |
| `FACT_PREMIUM_COST` | Partitioned Table | PL/SQL | `pandc_premium_analytics_create.sql` | ~3,000 |
| `VW_PREMIUM_PROFITABILITY` | View | PL/SQL | `pandc_premium_analytics_create.sql` | — |
| `MV_MONTHLY_PREMIUM_SUMMARY` | Materialized View | PL/SQL | `pandc_premium_analytics_create.sql` | — |
| `MV_CHANNEL_LOB_PREMIUM` | Materialized View | PL/SQL | `pandc_premium_analytics_create.sql` | — |

**SH schema mapping:** SALES→FACT_PREMIUM_BOOKING, CUSTOMERS→DIM_POLICYHOLDER,
PRODUCTS→DIM_PRODUCT_LINE, CHANNELS→DIM_DISTRIBUTION, PROMOTIONS→DIM_AFFINITY_CAMPAIGN,
TIMES→DIM_DATE, COUNTRIES→DIM_GEOGRAPHY.

### 1.3 SQL Server — Claims & Billing

| Object | Schema | Type | Dialect | Overlay Script | Approx Rows |
|---|---|---|---|---|---|
| `DIM_CLAIMANT` | `dim` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | ~5,250 |
| `DIM_PRODUCT_LINE` | `dim` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 4 |
| `DIM_PERIL` | `dim` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 10 |
| `DIM_CHANNEL` | `dim` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 4 |
| `DIM_DATE` | `dim` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | ~1,096 |
| `POLICY_HEADER` | `claims` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 15,662 |
| `CLAIM` | `claims` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 4,179 |
| `CLAIM_TRANSACTION` | `claims` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 11,331 |
| `BILLING_ACCOUNT` | `billing` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 15,662 |
| `INSTALMENT` | `billing` | Table | T-SQL | `pandc_claims_billing_ddl.sql` | 113,135 |
| `VW_RESERVE` | `claims` | View | T-SQL | `pandc_claims_billing_ddl.sql` | — |
| `VW_PAYMENT` | `claims` | View | T-SQL | `pandc_claims_billing_ddl.sql` | — |
| `VW_CLAIMS_ANALYSIS` | `claims` | View | T-SQL | `pandc_claims_billing_ddl.sql` | — |
| `usp_LoadClaimSeedData` | `claims` | Stored Proc | T-SQL | `pandc_claims_billing_ddl.sql` | — |
| `usp_LoadBillingSeedData` | `billing` | Stored Proc | T-SQL | `pandc_claims_billing_ddl.sql` | — |

### 1.4 TPC-DS / Netezza — Commercial Lines & Affinity

| Object | Type | Dialect | Overlay Script | Approx Rows |
|---|---|---|---|---|
| `DIM_PARTY` | Table | ANSI SQL | `pandc_commercial_lines.sql` | ~3,150 |
| `DIM_PRODUCT_LINE` | Table | ANSI SQL | `pandc_commercial_lines.sql` | 6 |
| `DIM_AFFINITY_PARTNER` | Table | ANSI SQL | `pandc_commercial_lines.sql` | 4 |
| `DIM_CAMPAIGN` | Table | ANSI SQL | `pandc_commercial_lines.sql` | ~10 |
| `DIM_CLAIMS_CENTRE` | Table | ANSI SQL | `pandc_commercial_lines.sql` | 2 |
| `DIM_DATE` | Table | ANSI SQL | `pandc_commercial_lines.sql` | ~1,096 |
| `DIM_CHANNEL` | Table | ANSI SQL | `pandc_commercial_lines.sql` | 4 |
| `DIM_PERIL` | Table | ANSI SQL | `pandc_commercial_lines.sql` | 8 |
| `FACT_COMMERCIAL_PREMIUM` | Table | ANSI SQL | `pandc_commercial_lines.sql` | ~500 |
| `FACT_COMMERCIAL_CLAIM` | Table | ANSI SQL | `pandc_commercial_lines.sql` | ~150 |

**TPC-DS mapping:** store_sales→FACT_COMMERCIAL_PREMIUM, store_returns→FACT_COMMERCIAL_CLAIM,
customer→DIM_PARTY, item→DIM_PRODUCT_LINE, store→DIM_AFFINITY_PARTNER, promotion→DIM_CAMPAIGN,
call_center→DIM_CLAIMS_CENTRE, date_dim→DIM_DATE.

### 1.5 Informatica — MDM & Party Synchronisation

| Object | Type | Dialect | Overlay Script | Approx Rows |
|---|---|---|---|---|
| `PARTY_DIVISION_MAP` | SET Table | BTEQ | `pandc_party_mdm_sync.bteq` | 10,500 |
| `PARTY_MDM_STAGE` | MULTISET Table (CTAS) | BTEQ | `pandc_party_mdm_sync.bteq` | 10,500 |
| `PARTY_SYNC_ORACLE` | MULTISET Table (CTAS) | BTEQ | `pandc_party_mdm_sync.bteq` | ~7,875 |
| `PARTY_SYNC_SQLSERVER` | MULTISET Table (CTAS) | BTEQ | `pandc_party_mdm_sync.bteq` | ~5,250 |
| `PARTY_SYNC_TPCDS` | MULTISET Table (CTAS) | BTEQ | `pandc_party_mdm_sync.bteq` | ~3,150 |

#### MDM Lineage Flow

```mermaid
graph TD
    A["Teradata DIM_PARTY<br/>(10,500 — source of truth)"] --> B["PARTY_MDM_STAGE"]
    B --> C["PARTY_SYNC_ORACLE<br/>(~7,875)"]
    B --> D["PARTY_SYNC_SQLSERVER<br/>(~5,250)"]
    B --> E["PARTY_SYNC_TPCDS<br/>(~3,150)"]
    C --> F["Oracle DIM_POLICYHOLDER"]
    D --> G["SQL Server DIM_CLAIMANT"]
    E --> H["TPC-DS DIM_PARTY"]
```

Division membership is driven by `division_distribution.csv` (10,500 rows), loaded into
`PARTY_DIVISION_MAP`. The MDM sync script joins against this map and produces per-division
sync extracts. In production, Informatica Command Task triggers the BTEQ script via a
Secure Agent; downstream Informatica mappings push to Oracle and SQL Server via JDBC.

### 1.6 InsureCompare — SQL Server Operational

| Object | Schema | Type | Dialect | Overlay Script | Approx Rows |
|---|---|---|---|---|---|
| `CUSTOMER_PROFILE` | `core` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 15,000 |
| `PANEL_PROVIDER` | `core` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 30 |
| `AFFILIATE_PARTNER` | `core` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 25 |
| `DIGITAL_SESSION` | `digital` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 50,000 |
| `PAGE_EVENT` | `digital` | Table | T-SQL | `insurecompare_operational_ddl.sql` | ~250,000 |
| `QUOTE_REQUEST` | `quote` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 45,034 |
| `QUOTE` | `quote` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 200,000 |
| `MOTOR_RISK` | `quote` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 20,317 |
| `HOME_RISK` | `quote` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 13,466 |
| `CONVERSION` | `convert` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 2,084 |
| `REWARD` | `convert` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 4,592 |
| `CUSTOMER_REVIEW` | `convert` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 2,084 |
| `CAMPAIGN` | `campaign` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 40 |
| `CAMPAIGN_RESPONSE` | `campaign` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 80,001 |
| `DIM_PRODUCT_LINE` | `dim` | Table | T-SQL | `insurecompare_operational_ddl.sql` | 4 |
| `DIM_DATE` | `dim` | Table | T-SQL | `insurecompare_operational_ddl.sql` | ~1,096 |

### 1.7 InsureCompare — Snowflake Analytics

| Object | Schema | Type | Dialect | Overlay Script | Approx Rows |
|---|---|---|---|---|---|
| `DIM_DATE` | `ANALYTICS` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | 1,096 |
| `DIM_PROVIDER` | `ANALYTICS` | Table (SCD2) | Snowflake SQL | `insurecompare_analytics_ddl.sql` | 30 |
| `DIM_CUSTOMER_SEGMENT` | `ANALYTICS` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | 10 |
| `FACT_DAILY_FUNNEL` | `ANALYTICS` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | ~10,000 |
| `FACT_PROVIDER_PERFORMANCE` | `ANALYTICS` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | ~3,000 |
| `FACT_CAMPAIGN_ATTRIBUTION` | `ANALYTICS` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | ~1,500 |
| `AGG_MONTHLY_COHORT` | `ANALYTICS` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | ~500 |
| `AGG_QUOTE_PRICE_INDEX` | `ANALYTICS` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | ~2,000 |
| `ML_FEATURES_CONVERSION` | `ML_FEATURES` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | ~45,000 |
| `ML_FEATURES_CHURN` | `ML_FEATURES` | Table | Snowflake SQL | `insurecompare_analytics_ddl.sql` | ~15,000 |
| RAW tables (6) | `RAW` | Landing Zone | Snowflake SQL | `insurecompare_analytics_ddl.sql` | — |
| Staging views | `STAGING` | Views | Snowflake SQL | `insurecompare_analytics_ddl.sql` | — |

### 1.8 Lakebridge Fixtures — Dialect Translation

The `lakebridge-fixtures/` folder contains the Databricks Lakebridge test corpus —
thousands of small dialect-tagged SQL files organised by source dialect (Teradata, T-SQL,
Oracle, Snowflake, Presto), many paired with expected Databricks SQL translations.
Used as a grading rubric for dialect rewriting during migration.

---

## 2. Overlap & Redundancy

### 2.1 Conformed Dimension Collapse Matrix

Each target conformed dimension absorbs redundant per-platform copies:

| Target Dimension | Teradata | Oracle | SQL Server (P&C) | TPC-DS | IC SQL Server | IC Snowflake |
|---|---|---|---|---|---|---|
| **`DIM_PARTY`** | `DIM_PARTY` | `DIM_POLICYHOLDER` | `DIM_CLAIMANT` | `DIM_PARTY` | `CUSTOMER_PROFILE` | — |
| **`DIM_PRODUCT_LINE`** | `DIM_PRODUCT_LINE` | `DIM_PRODUCT_LINE` | `DIM_PRODUCT_LINE` | `DIM_PRODUCT_LINE` | `DIM_PRODUCT_LINE` | — |
| **`DIM_DATE`** | `DIM_DATE` | `DIM_DATE` | `DIM_DATE` | `DIM_DATE` | `DIM_DATE` | `DIM_DATE` |
| **`DIM_PERIL`** | `DIM_PERIL` | — | `DIM_PERIL` | `DIM_PERIL` | — | — |
| **`DIM_CHANNEL`** | `DIM_CHANNEL` | `DIM_DISTRIBUTION` (channel) | `DIM_CHANNEL` | `DIM_CHANNEL` | — | — |
| **`DIM_PROVIDER`** | `DIM_BROKER` | `DIM_DISTRIBUTION` (broker) | — | `DIM_AFFINITY_PARTNER` | `PANEL_PROVIDER` | `DIM_PROVIDER` |
| **`DIM_GEOGRAPHY`** | — | `DIM_GEOGRAPHY` | — | — | — | — |
| **`DIM_VEHICLE`** | `VEHICLE` | — | — | — | `MOTOR_RISK` | — |
| **`DIM_PROPERTY`** | `PROPERTY` | — | — | — | `HOME_RISK` | — |
| **`DIM_CUSTOMER_SEGMENT`** | — | — | — | — | — | `DIM_CUSTOMER_SEGMENT` |

**Collapse summary:** 6 independent DIM_DATE copies → 1. 5 party/policyholder/claimant tables → 1.
5 DIM_PRODUCT_LINE copies → 1. 4 DIM_CHANNEL copies → 1. 3 DIM_PERIL copies → 1.
4 broker/provider/partner tables → 1 `DIM_PROVIDER`.

### 2.2 Party Overlap Distribution (P&C Estate)

| Division | Policyholders | % of Total |
|---|---|---|
| Teradata (Policy Admin — source of truth) | 10,500 | 100% |
| Oracle (Premium Analytics) | ~7,875 | ~75% |
| SQL Server (Claims & Billing) | ~5,250 | ~50% |
| TPC-DS (Commercial Lines) | ~3,150 | ~30% |

| Overlap Band | Count | Description |
|---|---|---|
| All 4 divisions | ~1,186 | Appear in Teradata + Oracle + SQL Server + TPC-DS |
| Exactly 3 divisions | ~4,319 | Appear in 3 of the 4 platforms |
| Exactly 2 divisions | ~4,079 | Appear in 2 of the 4 platforms |
| Teradata only | ~916 | Policy admin only — no analytics/claims/commercial |

### 2.3 InsureCompare Dedup

| System | Customers | Shared (PARTY_KEY overlap) |
|---|---|---|
| P&C Insurer Estate | 10,500 | 2,100 |
| InsureCompare | 15,000 | 2,100 |
| **Combined unique** | **~23,400** | **2,100 dedup** |

Key ranges: P&C estate 100001–110500; InsureCompare net-new 200001–212900;
overlap subset ~2,100 within 100001–110500 (flagged by `IS_PANDC_MATCH = 'Y'`).

#### Overlap by P&C Division (of ~2,100 overlap customers)

| P&C Division | Overlap Count | Notes |
|---|---|---|
| Teradata (Policy Admin) | ~2,100 | All overlap customers have policies |
| Oracle (Premium Analytics) | ~1,575 | ~75% also have premium bookings |
| SQL Server (Claims & Billing) | ~1,050 | ~50% also have claims/billing |
| TPC-DS (Commercial Lines) | ~630 | ~30% also have commercial activity |

#### Provider / Broker FCA Overlap

| InsureCompare Provider | P&C Broker | FCA Number |
|---|---|---|
| Aviva Insurance | Aviva Broker Services | FCA-500011 |
| Direct Line Group | Direct Line for Business | FCA-500034 |
| Admiral Group | Admiral Broker Div | FCA-500057 |
| AXA UK | AXA Commercial | FCA-500080 |

---

## 3. Target Consolidated Model

The unified star schema collapses all redundant dimensions into a single set of conformed
dimensions, with fact tables retaining full column-level lineage to their source objects.

See `target/` for the complete DDL scaffolding.

### 3.1 Target Schema Overview

```mermaid
erDiagram
    DIM_PARTY ||--o{ FACT_POLICY : "party_key"
    DIM_PARTY ||--o{ FACT_PREMIUM : "party_key"
    DIM_PARTY ||--o{ FACT_CLAIM : "party_key"
    DIM_PARTY ||--o{ FACT_BILLING : "party_key"
    DIM_PARTY ||--o{ FACT_QUOTE_REQUEST : "party_key"
    DIM_PARTY ||--o{ FACT_CONVERSION : "party_key"
    DIM_PARTY ||--o{ FACT_COMMERCIAL_PREMIUM : "party_key"
    DIM_PRODUCT_LINE ||--o{ FACT_POLICY : "product_line_code"
    DIM_PRODUCT_LINE ||--o{ FACT_PREMIUM : "product_line_code"
    DIM_PRODUCT_LINE ||--o{ FACT_QUOTE_REQUEST : "product_line_code"
    DIM_PRODUCT_LINE ||--o{ FACT_DIGITAL_FUNNEL : "product_line_code"
    DIM_DATE ||--o{ FACT_PREMIUM : "date_key"
    DIM_DATE ||--o{ FACT_DIGITAL_FUNNEL : "date_key"
    DIM_DATE ||--o{ FACT_COMMERCIAL_PREMIUM : "date_key"
    DIM_PERIL ||--o{ FACT_CLAIM : "peril_code"
    DIM_PERIL ||--o{ FACT_COMMERCIAL_CLAIM : "peril_code"
    DIM_CHANNEL ||--o{ FACT_POLICY : "channel_code"
    DIM_CHANNEL ||--o{ FACT_PREMIUM : "channel_code"
    DIM_PROVIDER ||--o{ FACT_POLICY : "provider_key"
    DIM_PROVIDER ||--o{ FACT_QUOTE : "provider_key"
    DIM_PROVIDER ||--o{ FACT_CONVERSION : "provider_key"
    DIM_PROVIDER ||--o{ FACT_COMMERCIAL_PREMIUM : "provider_key"
    DIM_GEOGRAPHY ||--o{ FACT_PREMIUM : "geography_key"
    FACT_POLICY ||--o{ FACT_CLAIM : "policy_key"
    FACT_POLICY ||--o{ FACT_BILLING : "policy_key"
    FACT_CLAIM ||--o{ FACT_CLAIM_TXN : "claim_key"
    FACT_BILLING ||--o{ FACT_INSTALMENT : "billing_account_key"
    FACT_QUOTE_REQUEST ||--o{ FACT_QUOTE : "quote_request_key"
    FACT_QUOTE ||--o{ FACT_CONVERSION : "quote_key"
```

### 3.2 Conformed Dimensions — Column-Level Source Mappings

#### DIM_PARTY

| Target Column | Source(s) |
|---|---|
| `PARTY_KEY` (PK) | Teradata `DIM_PARTY.PARTY_KEY` (master); Oracle `DIM_POLICYHOLDER.PARTY_KEY`; SQL Server `DIM_CLAIMANT.PARTY_KEY`; TPC-DS `DIM_PARTY.PARTY_KEY`; InsureCompare `CUSTOMER_PROFILE.PARTY_KEY` |
| `PARTY_REF` | Teradata `DIM_PARTY.PARTY_REF` (master) |
| `NI_NUMBER` | Teradata `DIM_PARTY.NI_NUMBER` |
| `TITLE` | Teradata `DIM_PARTY.TITLE` |
| `FIRST_NAME` | Teradata `DIM_PARTY.FIRST_NAME` (P&C master); InsureCompare `CUSTOMER_PROFILE.FIRST_NAME` |
| `LAST_NAME` | Teradata `DIM_PARTY.LAST_NAME` (P&C master); InsureCompare `CUSTOMER_PROFILE.LAST_NAME` |
| `DATE_OF_BIRTH` | Teradata `DIM_PARTY.DATE_OF_BIRTH` |
| `GENDER` | Teradata `DIM_PARTY.GENDER` |
| `EMAIL` | InsureCompare `CUSTOMER_PROFILE.EMAIL` (more current) / Teradata `DIM_PARTY.EMAIL` |
| `PHONE` | InsureCompare `CUSTOMER_PROFILE.PHONE` (more current) / Teradata `DIM_PARTY.PHONE` |
| `ADDRESS_LINE_1` | Teradata `DIM_PARTY.ADDRESS_LINE_1` (structured) |
| `ADDRESS_LINE_2` | Teradata `DIM_PARTY.ADDRESS_LINE_2` |
| `CITY` | Teradata `DIM_PARTY.CITY` |
| `COUNTY` | Teradata `DIM_PARTY.COUNTY` |
| `POSTCODE` | Teradata `DIM_PARTY.POSTCODE` |
| `COUNTRY` | Teradata `DIM_PARTY.COUNTRY` (default `GB`) |
| `LOYALTY_TIER` | InsureCompare `CUSTOMER_PROFILE.LOYALTY_TIER` |
| `IS_PANDC_MATCH` | InsureCompare `CUSTOMER_PROFILE.IS_PANDC_MATCH` |
| `AUTH_METHOD` | InsureCompare `CUSTOMER_PROFILE.AUTH_METHOD` |
| `REGISTRATION_DATE` | InsureCompare `CUSTOMER_PROFILE.REGISTRATION_DATE` |
| `SOURCE_SYSTEM` | Derived: `PANDC` / `INSURECOMPARE` / `BOTH` |

#### DIM_PRODUCT_LINE

| Target Column | Source(s) |
|---|---|
| `PRODUCT_LINE_CODE` (PK) | All divisions (identical codes: MOT/HOM/TRV/PET); TPC-DS adds LIA/EMP |
| `PRODUCT_LINE_DESC` | Teradata `DIM_PRODUCT_LINE.PRODUCT_LINE_DESC` |
| `PRODUCT_CATEGORY` | Teradata `DIM_PRODUCT_LINE.PRODUCT_CATEGORY` (PERSONAL/COMMERCIAL) |
| `PRODUCT_SUBCATEGORY` | Oracle `DIM_PRODUCT_LINE.product_subcategory`; TPC-DS `DIM_PRODUCT_LINE.product_subcategory` |
| `REGULATORY_CLASS` | Teradata `DIM_PRODUCT_LINE.REGULATORY_CLASS` |

#### DIM_DATE

| Target Column | Source(s) |
|---|---|
| `DATE_KEY` (PK) | All divisions |
| `CALENDAR_DATE` | Snowflake `DIM_DATE.CALENDAR_DATE`; TPC-DS `DIM_DATE.date_value` |
| `DAY_NAME` | All divisions |
| `DAY_OF_WEEK` | All divisions |
| `DAY_OF_MONTH` | All divisions |
| `CALENDAR_WEEK` | Teradata/SQL Server `CALENDAR_WEEK`; Snowflake `WEEK_OF_YEAR` |
| `CALENDAR_MONTH` | All divisions |
| `CALENDAR_MONTH_NAME` | All divisions |
| `CALENDAR_QUARTER` | All divisions |
| `CALENDAR_YEAR` | All divisions |
| `FISCAL_YEAR` | All divisions |
| `UNDERWRITING_YEAR` | Teradata/Oracle/TPC-DS `DIM_DATE.UNDERWRITING_YEAR` |
| `IS_BANK_HOLIDAY` | All P&C divisions; Snowflake `IS_UK_HOLIDAY` |

#### DIM_PERIL

| Target Column | Source(s) |
|---|---|
| `PERIL_CODE` (PK) | Teradata/SQL Server/TPC-DS (union: ACC, THEFT, FIRE, FLOOD, WS, LIAB, SUBSID, ESCAPE, STORM, IMPACT, EL, PI) |
| `PERIL_DESC` | All sources |
| `LOB_APPLICABLE` | All sources |

#### DIM_CHANNEL

| Target Column | Source(s) |
|---|---|
| `CHANNEL_CODE` (PK) | Teradata/SQL Server/TPC-DS (BRK/PCW/DIR/AFF); TPC-DS adds MGA |
| `CHANNEL_DESC` | All sources |
| `CHANNEL_CLASS` | All sources (INTERMEDIATED/DIRECT) |

#### DIM_PROVIDER

| Target Column | Source(s) |
|---|---|
| `PROVIDER_KEY` (PK) | Consolidated surrogate |
| `PROVIDER_CODE` | Teradata `DIM_BROKER.BROKER_CODE`; TPC-DS `partner_code`; InsureCompare `PROVIDER_CODE` |
| `PROVIDER_NAME` | All broker/provider tables |
| `PROVIDER_TYPE` | Teradata `BROKER_TYPE`; InsureCompare `PROVIDER_TYPE`; TPC-DS `partner_type` |
| `FCA_NUMBER` | All sources (dedup key for cross-estate matching) |
| `COMMISSION_RATE` | All sources |
| `API_STATUS` | InsureCompare `PANEL_PROVIDER.API_STATUS` |
| `PRODUCTS_OFFERED` | InsureCompare `PANEL_PROVIDER.PRODUCTS_OFFERED` |
| `EFF_FROM / EFF_TO / IS_CURRENT` | Snowflake `DIM_PROVIDER` SCD Type 2 columns |
| `SOURCE_SYSTEM` | Derived |

#### DIM_GEOGRAPHY

| Target Column | Source(s) |
|---|---|
| `GEOGRAPHY_KEY` (PK) | Oracle `DIM_GEOGRAPHY.geography_key` |
| `REGION_CODE` | Oracle `DIM_GEOGRAPHY.region_code` |
| `REGION_NAME` | Oracle `DIM_GEOGRAPHY.region_name`; Snowflake `AGG_QUOTE_PRICE_INDEX.REGION` |
| `COUNTRY_CODE` | Oracle `DIM_GEOGRAPHY.country_code` |
| `POSTCODE_AREA` | Snowflake `AGG_QUOTE_PRICE_INDEX.POSTCODE_AREA`; derived from party postcodes |

#### DIM_VEHICLE

| Target Column | Source(s) |
|---|---|
| `VEHICLE_KEY` (PK) | Teradata `VEHICLE.VEHICLE_KEY` |
| `POLICY_KEY` | Teradata `VEHICLE.POLICY_KEY` |
| `VRN` | Teradata `VEHICLE.VRN`; InsureCompare `MOTOR_RISK.VRN` (match key) |
| `MAKE` | Both sources |
| `MODEL` | Both sources |
| `YEAR_OF_MANUFACTURE` | Teradata `VEHICLE.YEAR_OF_MANUFACTURE`; InsureCompare `MOTOR_RISK.YEAR` |
| `ABI_CODE` | Teradata `VEHICLE.ABI_CODE`; InsureCompare `MOTOR_RISK.ABI_GROUP` |
| `ENGINE_CC` | Teradata `VEHICLE.ENGINE_CC` |
| `FUEL_TYPE` | Both sources |
| `ESTIMATED_VALUE` | Teradata `VEHICLE.ESTIMATED_VALUE` |
| `ANNUAL_MILEAGE` | InsureCompare `MOTOR_RISK.ANNUAL_MILEAGE` |
| `NCB_YEARS` | InsureCompare `MOTOR_RISK.NCB_YEARS` |

#### DIM_PROPERTY

| Target Column | Source(s) |
|---|---|
| `PROPERTY_KEY` (PK) | Teradata `PROPERTY.PROPERTY_KEY` |
| `POLICY_KEY` | Teradata `PROPERTY.POLICY_KEY` |
| `ADDRESS_LINE_1` | Teradata `PROPERTY.ADDRESS_LINE_1` |
| `POSTCODE` | Both sources |
| `PROPERTY_TYPE` | Both sources |
| `YEAR_BUILT` | Both sources |
| `NUM_BEDROOMS` | Teradata `PROPERTY.NUM_BEDROOMS`; InsureCompare `HOME_RISK.BEDROOMS` |
| `REBUILD_VALUE` | Both sources |
| `CONTENTS_VALUE` | Both sources |
| `FLOOD_RISK_BAND` | Teradata `PROPERTY.FLOOD_RISK_BAND`; InsureCompare `HOME_RISK.FLOOD_RISK` |

#### DIM_CUSTOMER_SEGMENT

| Target Column | Source(s) |
|---|---|
| `SEGMENT_KEY` (PK) | Snowflake `DIM_CUSTOMER_SEGMENT.SEGMENT_KEY` |
| `SEGMENT_CODE` | Snowflake `DIM_CUSTOMER_SEGMENT.SEGMENT_CODE` |
| `SEGMENT_NAME` | Snowflake `DIM_CUSTOMER_SEGMENT.SEGMENT_NAME` |
| `SEGMENT_DESCRIPTION` | Snowflake `DIM_CUSTOMER_SEGMENT.SEGMENT_DESCRIPTION` |
| `AVG_LIFETIME_VALUE` | Snowflake `DIM_CUSTOMER_SEGMENT.AVG_LIFETIME_VALUE` |
| `AVG_CONVERSION_RATE` | Snowflake `DIM_CUSTOMER_SEGMENT.AVG_CONVERSION_RATE` |
| `CHURN_RISK` | Snowflake `DIM_CUSTOMER_SEGMENT.CHURN_RISK` |

### 3.3 Fact Tables — Column-Level Source Mappings

See `target/facts/` for full DDL. Each fact table's source lineage is documented in the DDL comments and in the HTML version of this blueprint (`docs/consolidation-blueprint.html`).

Key fact tables:

| Fact Table | Primary Source | Row Count |
|---|---|---|
| `FACT_POLICY` | Teradata `POLICY` + SQL Server `POLICY_HEADER` | 15,662 |
| `FACT_PREMIUM` | Oracle `FACT_PREMIUM_BOOKING` + `FACT_PREMIUM_COST` | ~12,000 |
| `FACT_CLAIM` | SQL Server `CLAIM` | 4,179 |
| `FACT_CLAIM_TXN` | SQL Server `CLAIM_TRANSACTION` | 11,331 |
| `FACT_BILLING` | SQL Server `BILLING_ACCOUNT` | 15,662 |
| `FACT_INSTALMENT` | SQL Server `INSTALMENT` | 113,135 |
| `FACT_COMMERCIAL_PREMIUM` | TPC-DS `FACT_COMMERCIAL_PREMIUM` | ~500 |
| `FACT_COMMERCIAL_CLAIM` | TPC-DS `FACT_COMMERCIAL_CLAIM` | ~150 |
| `FACT_QUOTE` | InsureCompare `QUOTE` | 200,000 |
| `FACT_QUOTE_REQUEST` | InsureCompare `QUOTE_REQUEST` | 45,034 |
| `FACT_CONVERSION` | InsureCompare `CONVERSION` | 2,084 |
| `FACT_DIGITAL_FUNNEL` | Snowflake `FACT_DAILY_FUNNEL` | ~10,000 |

---

## 4. Migration & Dialect Mapping

### 4.1 Dialect Rewrite Table

Each source dialect requires specific rewrites to reach the target ANSI/Databricks SQL.
`lakebridge-fixtures/` provides the translation rubric.

| Source Dialect | Platform | Key Constructs to Rewrite | Target Equivalent |
|---|---|---|---|
| **Teradata BTEQ** | Teradata | `.LOGON/.LOGOFF`, `.IF ERRORCODE`, `.GOTO`, `SET TABLE / FALLBACK`, `UNIQUE PRIMARY INDEX`, `DATE FORMAT` | Remove session commands; standard `CREATE TABLE`; `PRIMARY KEY`; standard `DATE` |
| **Teradata MultiLoad** | Teradata | `.LAYOUT`, `.FIELD`, `.DML LABEL`, `.IMPORT`, `.BEGIN MLOAD` | `COPY INTO` or bulk `INSERT`; staging + merge |
| **Teradata FastLoad** | Teradata | `DEFINE`, `BEGIN LOADING`/`END LOADING`, `CAST(:field AS DATE)` | `COPY INTO` or file-based bulk load |
| **Oracle PL/SQL** | Oracle | `NUMBER`/`VARCHAR2`, range partitioning, `MATERIALIZED VIEW`, `NVL()`, `COMMENT ON`, `TO_DATE()` with NLS | `INT`/`VARCHAR`; standard partitioning; views; `COALESCE()`; `COMMENT`; `CAST(… AS DATE)` |
| **T-SQL** | SQL Server | `IDENTITY(1,1)`, `[brackets]`, `GETDATE()`, `DATETIME2`, `GO`, `CREATE OR ALTER`, `NONCLUSTERED INDEX`, `DATEDIFF()` | `GENERATED ALWAYS AS IDENTITY`; remove brackets; `CURRENT_TIMESTAMP`; `TIMESTAMP`; remove `GO`; `CREATE OR REPLACE`; standard index |
| **ANSI SQL** | TPC-DS / Netezza | Mostly standard; legacy TPC-DS column refs (`i_item_sk`, `s_store_sk`) | Drop legacy columns or retain as nullable |
| **Snowflake SQL** | Snowflake | `VARIANT`, `TIMESTAMP_NTZ`, `BOOLEAN`, Snowpipe, streams/tasks | `STRING`/`JSON`; `TIMESTAMP`; `BOOLEAN`; Auto Loader; Delta Live Tables |

### 4.2 ETL / Orchestration Replacement

| Current Component | Platform | Target Replacement |
|---|---|---|
| Informatica IICS Command Task → BTEQ MDM sync | Informatica + Teradata | Single ELT: `MERGE INTO dim_party` from staging, orchestrated by Workflows or dbt |
| SSIS packages (`usp_Load*` procs) | SQL Server + SSIS | dbt models or notebooks; incremental `MERGE` |
| Oracle Materialized Views | Oracle | dbt incremental models or Delta Live Tables |
| Snowflake Snowpipe + streams/tasks | Snowflake | Auto Loader + Delta Live Tables |
| Shell-embedded BTEQ (`load_pandc_policy_admin.ksh`) | Teradata + bash | Databricks notebook or dbt seed |
| Per-division `PARTY_SYNC_*` tables (CTAS) | Teradata (MDM) | Eliminated — single `DIM_PARTY` |

### 4.3 Lakebridge Translation Rubric

The `lakebridge-fixtures/resources/functional/` directory contains dialect-specific test cases:
- `teradata/` — BTEQ constructs, `QUALIFY`, `CASESPECIFIC`, `SAMPLE`, date arithmetic
- `tsql/` — `TOP`, `CROSS APPLY`, `IIF`, `STRING_AGG`, `DATEADD`/`DATEDIFF`
- `oracle/` — `ROWNUM`, `CONNECT BY`, `NVL2`, `DECODE`, hierarchical queries
- `snowflake/` — `FLATTEN`, `OBJECT_CONSTRUCT`, `LATERAL`, `QUALIFY`

---

## 5. Cost & Synergy Assessment

### 5.1 Redundancy Elimination

#### Platform Retirement

| Action | Platforms Affected | Objects Retired | Impact |
|---|---|---|---|
| Consolidate to single lakehouse | Teradata, Oracle, SQL Server (×2), Netezza/TPC-DS, Snowflake | 6 platforms → 1 | Eliminate 5 platform licences; single operational team |
| Retire Informatica MDM sync | Informatica IICS | 5 MDM tables + orchestration | Single DIM_PARTY eliminates cross-platform sync |
| Retire SSIS ETL | SQL Server / SSIS | Stored procs + SSIS packages | Replaced by dbt/ELT |

#### Party Dedup

| Dedup Category | Records Before | Records After | Reduction |
|---|---|---|---|
| P&C cross-division party copies | ~26,775 | 10,500 | ~16,275 duplicates eliminated |
| InsureCompare overlap | 25,500 total | ~23,400 unique | ~2,100 identities merged |
| **Combined** | **~41,775 party rows** | **~23,400 unique** | **~44% reduction** |

#### Dimension Collapse

| Dimension | Copies Before | Copies After | Tables Eliminated |
|---|---|---|---|
| DIM_DATE | 6 | 1 | 5 |
| DIM_PRODUCT_LINE | 5 | 1 | 4 |
| DIM_CHANNEL | 4 | 1 | 3 |
| DIM_PERIL | 3 | 1 | 2 |
| DIM_BROKER/PROVIDER | 4 | 1 | 4 |
| Party/Policyholder/Claimant | 5 | 1 | 4 |
| **Total** | | | **22** |

### 5.2 Synergies

#### Single-Customer 360

With all ~23,400 unique customers in a single `DIM_PARTY`, the business gains:
- **Unified customer view** — policies, premiums, claims, billing, quotes, sessions, conversions
- **Cross-system analytics** — e.g. InsureCompare quote-to-bind customers with open P&C claims
- **Consistent golden record** — dedup rules produce a single trusted profile

#### Cross-Sell on Overlap + Net-New

| Segment | Size | Opportunity |
|---|---|---|
| P&C policyholders also in InsureCompare | ~2,100 | Retention risk — target with loyalty rewards, competitive renewal offers |
| InsureCompare-only (net-new) | ~12,900 | Convert to full P&C policyholders via direct underwriting |
| P&C only (no InsureCompare) | ~8,400 | Drive to InsureCompare for renewal quoting; add digital engagement |

#### Provider / Broker FCA Consolidation

4 confirmed FCA-number matches (Aviva, Direct Line, Admiral, AXA). Consolidating into
`DIM_PROVIDER` enables unified commission reporting, combined volume discounts,
and single-view provider performance.

#### Premium Benchmarking

InsureCompare `AGG_QUOTE_PRICE_INDEX` vs P&C `FACT_PREMIUM_BOOKING`:
- Competitive positioning — booked vs. market median premiums
- Regional pricing — postcode-level index overlaid with geography-level GWP
- Product strategy — our pricing vs. 30 panel providers
- Conversion efficiency — conversion rates correlated with claim frequency

### 5.3 Quantified Benefits Summary

| Benefit Category | Metric | Value |
|---|---|---|
| Platform retirement | Database platforms eliminated | 5 of 6 (retain 1 lakehouse) |
| Party dedup | Duplicate party rows eliminated | ~18,375 (~44%) |
| Dimension collapse | Redundant dimension tables eliminated | 22 |
| ETL simplification | ETL tools retired | 2 (Informatica, SSIS) → single ELT |
| MDM retirement | Cross-platform sync objects eliminated | 5 tables + 1 script |
| Customer 360 | Unified customer base | ~23,400 unique |
| Cross-sell addressable | Overlap + net-new segments | ~2,100 + ~12,900 |
| Provider consolidation | Confirmed FCA matches | 4 groups |
