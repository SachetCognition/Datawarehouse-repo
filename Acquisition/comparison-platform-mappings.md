# InsureCompare — Cross-Estate Mapping & Dedup Matrix

## 1. Acquisition Context

The P&C insurer group acquired **InsureCompare**, a digital insurance comparison
platform. This document maps the cross-estate relationships, shared entities,
and dedup strategy between the two systems.

| System | Platform | Customer Count | Shared (PARTY_KEY overlap) |
|---|---|---|---|
| P&C Insurer Estate | Teradata / Oracle / SQL Server / TPC-DS | 10,500 | 2,100 |
| InsureCompare | SQL Server + Snowflake | 15,000 | 2,100 |
| **Combined** | | **23,400 unique** | **2,100 dedup** |

---

## 2. PARTY_KEY Dedup Mapping

### Key Ranges

| Range | Owner | Description |
|---|---|---|
| 100001 – 110500 | P&C Estate | Existing policyholders |
| 200001 – 212900 | InsureCompare | Net-new digital customers |
| 100001 – 110500 (subset ~2,100) | Both | Overlap — same person in both systems |

### Dedup Rules

| Field | P&C Source | InsureCompare Source | Resolution |
|---|---|---|---|
| `PARTY_KEY` | `party_seed.csv` | `customer_seed.csv` | P&C key is master |
| `FIRST_NAME` | P&C party record | InsureCompare profile | P&C master (MDM source) |
| `LAST_NAME` | P&C party record | InsureCompare profile | P&C master (MDM source) |
| `EMAIL` | P&C party record | InsureCompare profile | InsureCompare (more current) |
| `PHONE` | P&C party record | InsureCompare profile | InsureCompare (more current) |
| `DATE_OF_BIRTH` | P&C party record | InsureCompare profile | P&C master (verified) |
| `POSTCODE` | P&C ADDRESS_LINE fields | InsureCompare single field | P&C (structured address) |

The file `comparison-seed-data/dedup_mapping.csv` contains the explicit mapping:
- `party_key`: conformed identifier
- `is_pandc_match`: Y = overlap customer, N = net-new
- Identifying fields for fuzzy matching validation

### Overlap by P&C Division

Of the ~2,100 overlap customers, their distribution across P&C divisions:

| P&C Division | Overlap Count (approx) | Description |
|---|---|---|
| Teradata (Policy Admin) | ~2,100 | All overlap customers have policies |
| Oracle (Premium Analytics) | ~1,575 | ~75% also have premium bookings |
| SQL Server (Claims & Billing) | ~1,050 | ~50% also have claims/billing |
| TPC-DS (Commercial Lines) | ~630 | ~30% also have commercial activity |

---

## 3. Shared Reference Data

### Product Lines

| Code | P&C Description | InsureCompare Description | Dedup Status |
|---|---|---|---|
| `MOT` | Motor Insurance | Motor Insurance | Identical |
| `HOM` | Home Insurance | Home Insurance | Identical |
| `TRV` | Travel Insurance | Travel Insurance | Identical |
| `PET` | Pet Insurance | Pet Insurance | Identical |

### Distribution / Channel Mapping

| P&C Channel | InsureCompare Equivalent | Mapping |
|---|---|---|
| `BRK` (Broker) | Panel Provider | Some brokers overlap with panel providers |
| `PCW` (Price Comparison) | InsureCompare itself | Self-referential |
| `DIR` (Direct) | `ORGANIC` referral source | Direct website visits |
| `AFF` (Affinity) | `AFFILIATE` referral source | Affiliate partners |

### Provider / Broker Overlap

The P&C estate has 50 brokers; InsureCompare has 30 panel providers.
Some represent the same company in different roles:

| InsureCompare Provider | P&C Broker | FCA Number | Notes |
|---|---|---|---|
| Aviva Insurance | Aviva Broker Services | FCA-500011 | Same group, different entity |
| Direct Line Group | Direct Line for Business | FCA-500034 | Same group |
| Admiral Group | Admiral Broker Div | FCA-500057 | Same group |
| AXA UK | AXA Commercial | FCA-500080 | Same group |

---

## 4. Table-Level Cross-Estate Mapping

### SQL Server — InsureCompare Operational

| InsureCompare Table | Schema | P&C Equivalent | Dedup Relationship |
|---|---|---|---|
| `CUSTOMER_PROFILE` | `[core]` | `DIM_CLAIMANT` (P&C SQL Server) | `PARTY_KEY` join |
| `PANEL_PROVIDER` | `[core]` | `DIM_BROKER` (Teradata) | FCA number match |
| `AFFILIATE_PARTNER` | `[core]` | — | Net-new entity |
| `DIGITAL_SESSION` | `[digital]` | — | Net-new entity |
| `PAGE_EVENT` | `[digital]` | — | Net-new entity |
| `QUOTE_REQUEST` | `[quote]` | — | Net-new entity |
| `QUOTE` | `[quote]` | — | Net-new entity |
| `MOTOR_RISK` | `[quote]` | `DIM_VEHICLE` (Teradata) | VRN match possible |
| `HOME_RISK` | `[quote]` | `DIM_PROPERTY` (Teradata) | Postcode + party match |
| `CONVERSION` | `[convert]` | `POLICY_HEADER` (P&C SQL Server) | Policy ref cross-ref |
| `REWARD` | `[convert]` | — | Net-new entity |
| `CUSTOMER_REVIEW` | `[convert]` | — | Net-new entity |
| `CAMPAIGN` | `[campaign]` | — | Net-new entity |
| `CAMPAIGN_RESPONSE` | `[campaign]` | — | Net-new entity |

### Snowflake — InsureCompare Analytics

| InsureCompare Table | Schema | P&C Equivalent | Notes |
|---|---|---|---|
| `DIM_DATE` | `ANALYTICS` | `DIM_DATE` (Oracle, SQL Server) | Standard calendar dim |
| `DIM_PROVIDER` | `ANALYTICS` | `DIM_BROKER` (Teradata) | SCD Type 2 vs Type 1 |
| `DIM_CUSTOMER_SEGMENT` | `ANALYTICS` | — | ML-derived, net-new |
| `FACT_DAILY_FUNNEL` | `ANALYTICS` | — | Digital funnel, net-new |
| `FACT_PROVIDER_PERFORMANCE` | `ANALYTICS` | — | Provider metrics, net-new |
| `FACT_CAMPAIGN_ATTRIBUTION` | `ANALYTICS` | — | Marketing metrics, net-new |
| `AGG_MONTHLY_COHORT` | `ANALYTICS` | — | Retention analysis, net-new |
| `AGG_QUOTE_PRICE_INDEX` | `ANALYTICS` | `FACT_PREMIUM_BOOKING` (Oracle) | Both track premiums |
| `ML_FEATURES_CONVERSION` | `ML_FEATURES` | — | Feature store, net-new |
| `ML_FEATURES_CHURN` | `ML_FEATURES` | — | Feature store, net-new |

---

## 5. Column-Level Mapping (Key Entities)

### CUSTOMER_PROFILE ↔ P&C DIM_CLAIMANT

| InsureCompare Column | P&C Column | Notes |
|---|---|---|
| `PARTY_KEY` | `PARTY_KEY` | Conformed key — exact match |
| `EMAIL` | `EMAIL` | May differ (IC more current) |
| `FIRST_NAME` | `FIRST_NAME` | Should match (P&C master) |
| `LAST_NAME` | `LAST_NAME` | Should match (P&C master) |
| `DATE_OF_BIRTH` | `DATE_OF_BIRTH` | Should match |
| `GENDER` | `GENDER` | Should match |
| `PHONE` | `PHONE` | May differ |
| `POSTCODE` | `POSTCODE` | May differ (IC single field) |
| `AUTH_METHOD` | — | IC only |
| `APP_PLATFORM` | — | IC only |
| `LOYALTY_TIER` | — | IC only |
| `IS_PANDC_MATCH` | — | IC flag for dedup |
| — | `NI_NUMBER` | P&C only |
| — | `TITLE` | P&C only |
| — | `COUNTY` | P&C only (structured address) |

### CONVERSION ↔ P&C POLICY_HEADER

| InsureCompare Column | P&C Column | Notes |
|---|---|---|
| `CONVERSION_KEY` | — | IC surrogate |
| `QUOTE_KEY` | — | IC only (quote journey) |
| `CUSTOMER_KEY` → `PARTY_KEY` | `PARTY_KEY` | Conformed key via join |
| `PROVIDER_KEY` | `BROKER_KEY` | Different granularity |
| `ANNUAL_PREMIUM` | `ANNUAL_PREMIUM` | Should be close for same policy |
| `POLICY_REFERENCE` | `POLICY_NUMBER` | Different reference systems |
| `PAYMENT_METHOD` | — | IC only |
| `COMMISSION_EARNED` | — | IC only (platform commission) |
| — | `PRODUCT_LINE` | P&C has, IC derives from quote request |
| — | `COVER_START_DATE` | P&C has, IC derives from conversion timestamp |

### MOTOR_RISK ↔ P&C DIM_VEHICLE

| InsureCompare Column | P&C Column | Notes |
|---|---|---|
| `VRN` | `VRN` | Potential match key |
| `MAKE` | `MAKE` | Should match |
| `MODEL` | `MODEL` | Should match |
| `YEAR` | `YEAR_OF_MANUFACTURE` | Same concept |
| `FUEL_TYPE` | `FUEL_TYPE` | Same codes |
| `ANNUAL_MILEAGE` | `ANNUAL_MILEAGE` | May differ (declared vs actual) |
| `NCB_YEARS` | — | IC only (risk factor) |
| `CONVICTIONS` | — | IC only (risk factor) |
| — | `ENGINE_CC` | P&C only |
| — | `COLOUR` | P&C only |
| — | `KEEPER_DATE` | P&C only |

---

## 6. Seed Data Volumes Summary

### InsureCompare (Acquisition)

| Entity | SQL Server (Operational) | Snowflake (Analytics) |
|---|---|---|
| Customers | 15,000 | — (derived from operational) |
| Panel Providers | 30 | 30 (SCD Type 2) |
| Affiliates | 25 | — |
| Campaigns | 40 | — |
| Digital Sessions | 50,000 | — |
| Quote Requests | 45,034 | — |
| Individual Quotes | 200,000 | — |
| Motor Risks | 20,317 | — |
| Home Risks | 13,466 | — |
| Conversions | 2,084 | — |
| Rewards | 4,592 | — |
| Customer Reviews | 2,084 | — |
| Campaign Responses | 80,001 | — |
| Daily Funnel Facts | — | ~10,000 |
| Price Index Aggregates | — | ~2,000 |
| Customer Segments | — | 10 |
| Date Dimension | — | 1,096 (3 years) |

### Combined Estate Totals

| Entity | P&C Estate | InsureCompare | Combined |
|---|---|---|---|
| Unique Customers | 10,500 | 15,000 | 23,400 |
| Policies / Conversions | 15,662 | 2,084 | 17,746 |
| Claims | 4,179 | — | 4,179 |
| Quotes | — | 200,000 | 200,000 |
| Billing / Instalments | 113,135 | — | 113,135 |
| Digital Sessions | — | 50,000 | 50,000 |
| Total Records | ~180,000+ | ~432,000+ | ~612,000+ |
