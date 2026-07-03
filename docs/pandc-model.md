# P&C Insurance Domain Model — UK Personal Lines

## Overview

This document defines the canonical Property & Casualty (P&C) insurance domain
model used across all source divisions. The model is based on a personal-lines
UK personal-lines insurer writing **Motor, Home, Travel, and Pet**
products, distributed through **brokers, affinity partners, and
price-comparison websites (PCWs)**.

## Conformed Party / Policyholder

The master `PARTY_KEY` is a **deterministic, seeded identifier** that threads
across every division. All systems reference the same set of policyholders so
that cross-system joins are meaningful.

| Attribute | Description | Example |
|---|---|---|
| `PARTY_KEY` | Stable surrogate key (integer, seeded) | `100001` |
| `PARTY_REF` | Natural business key (`AGS-NNNNNNN`) | `AGS-0000001` |
| `NI_NUMBER` | UK National Insurance number | `AB123456C` |
| `TITLE` | Mr / Mrs / Ms / Dr | `Mr` |
| `FIRST_NAME` | Given name | `James` |
| `LAST_NAME` | Surname | `Thompson` |
| `DATE_OF_BIRTH` | ISO date | `1978-03-15` |
| `GENDER` | M / F | `M` |
| `EMAIL` | Contact email | `j.thompson@example.co.uk` |
| `PHONE` | UK phone | `07700 900100` |
| `ADDRESS_LINE_1` | Street address | `14 Elm Close` |
| `ADDRESS_LINE_2` | Optional | `` |
| `CITY` | Town / city | `Bristol` |
| `COUNTY` | UK county | `Avon` |
| `POSTCODE` | UK postcode | `BS1 4DJ` |
| `COUNTRY` | Always `GB` for personal lines | `GB` |

### Cross-Division Presence

Each seeded policyholder is assigned to one or more divisions so that
the same person appears in multiple source systems:

- **All 10,500 policyholders** appear in the Teradata Policy Admin system
- **~7,875** (~75%) have premium bookings in Oracle
- **~5,250** (~50%) have claims/billing records in SQL Server
- **~3,150** (~30%) appear in the TPC-DS Commercial Lines affinity system
- The Informatica MDM feed synchronises the full set of 10,500

Division membership is recorded in `pandc-overlay/seed-data/division_distribution.csv`
and is deterministic (seeded random assignment, reproducible across runs).

---

## Entity Catalogue

### 1. PARTY (Policyholder / Insured Person)

See conformed definition above. Every division carries a local copy with
`PARTY_KEY` as the join column.

### 2. POLICY

| Attribute | Type | Description |
|---|---|---|
| `POLICY_KEY` | INTEGER | Surrogate key |
| `POLICY_NUMBER` | VARCHAR(20) | Business key (`POL-MMYY-NNNNNN`) |
| `PARTY_KEY` | INTEGER | FK → PARTY |
| `PRODUCT_LINE_CODE` | VARCHAR(10) | `MOT` / `HOM` / `TRV` / `PET` |
| `INCEPTION_DATE` | DATE | Policy start |
| `EXPIRY_DATE` | DATE | Policy end (usually inception + 1yr) |
| `RENEWAL_COUNT` | INTEGER | 0 = new business |
| `STATUS` | VARCHAR(10) | `ACTIVE` / `LAPSED` / `CANCELLED` / `NTU` |
| `CHANNEL_CODE` | VARCHAR(10) | FK → DISTRIBUTION_CHANNEL |
| `BROKER_KEY` | INTEGER | FK → BROKER (nullable for direct) |
| `ANNUAL_PREMIUM` | DECIMAL(12,2) | Total annual premium |
| `IPT_AMOUNT` | DECIMAL(10,2) | Insurance Premium Tax |
| `UNDERWRITING_YEAR` | INTEGER | Year of inception |

### 3. COVERAGE / SECTION

| Attribute | Type | Description |
|---|---|---|
| `COVERAGE_KEY` | INTEGER | Surrogate key |
| `POLICY_KEY` | INTEGER | FK → POLICY |
| `SECTION_CODE` | VARCHAR(20) | e.g. `COMP`, `TPFT`, `TPO`, `BLDG`, `CONT` |
| `SECTION_DESC` | VARCHAR(100) | Human-readable description |
| `COVER_START_DATE` | DATE | |
| `COVER_END_DATE` | DATE | |
| `SUM_INSURED` | DECIMAL(14,2) | |
| `EXCESS_AMOUNT` | DECIMAL(10,2) | Policyholder excess |
| `SECTION_PREMIUM` | DECIMAL(10,2) | Premium for this section |

### 4. PERIL

| Attribute | Type | Description |
|---|---|---|
| `PERIL_CODE` | VARCHAR(10) | PK — `FIRE`, `THEFT`, `FLOOD`, `ACC`, `WS`, `LIAB` |
| `PERIL_DESC` | VARCHAR(100) | e.g. "Accidental Damage" |
| `LOB_APPLICABLE` | VARCHAR(30) | Comma-list of LOBs where peril applies |

### 5. INSURED_OBJECT — Vehicle (Motor)

| Attribute | Type | Description |
|---|---|---|
| `VEHICLE_KEY` | INTEGER | Surrogate key |
| `POLICY_KEY` | INTEGER | FK → POLICY |
| `VRN` | VARCHAR(15) | Vehicle Registration Number |
| `MAKE` | VARCHAR(30) | e.g. `Ford` |
| `MODEL` | VARCHAR(30) | e.g. `Focus` |
| `YEAR_OF_MANUFACTURE` | INTEGER | |
| `ABI_CODE` | VARCHAR(10) | ABI group code |
| `ENGINE_CC` | INTEGER | Engine capacity |
| `FUEL_TYPE` | VARCHAR(10) | `PETROL` / `DIESEL` / `ELECTRIC` / `HYBRID` |
| `ESTIMATED_VALUE` | DECIMAL(10,2) | |
| `KEEPER_PARTY_KEY` | INTEGER | FK → PARTY (registered keeper) |

### 6. INSURED_OBJECT — Property (Home)

| Attribute | Type | Description |
|---|---|---|
| `PROPERTY_KEY` | INTEGER | Surrogate key |
| `POLICY_KEY` | INTEGER | FK → POLICY |
| `ADDRESS_LINE_1` | VARCHAR(100) | |
| `POSTCODE` | VARCHAR(10) | |
| `PROPERTY_TYPE` | VARCHAR(20) | `DETACHED` / `SEMI` / `TERRACE` / `FLAT` |
| `YEAR_BUILT` | INTEGER | |
| `NUM_BEDROOMS` | INTEGER | |
| `REBUILD_VALUE` | DECIMAL(12,2) | Buildings sum insured |
| `CONTENTS_VALUE` | DECIMAL(12,2) | Contents sum insured |
| `FLOOD_RISK_BAND` | VARCHAR(5) | `LOW` / `MED` / `HIGH` |

### 7. CLAIM

| Attribute | Type | Description |
|---|---|---|
| `CLAIM_KEY` | INTEGER | Surrogate key |
| `CLAIM_NUMBER` | VARCHAR(20) | Business key (`CLM-NNNNNN`) |
| `POLICY_KEY` | INTEGER | FK → POLICY |
| `PARTY_KEY` | INTEGER | FK → PARTY (claimant) |
| `PERIL_CODE` | VARCHAR(10) | FK → PERIL |
| `DATE_OF_LOSS` | DATE | |
| `DATE_REPORTED` | DATE | |
| `CLAIM_STATUS` | VARCHAR(15) | `OPEN` / `CLOSED` / `REOPENED` / `VOID` |
| `LOSS_DESCRIPTION` | VARCHAR(500) | Free-text |
| `TOTAL_INCURRED` | DECIMAL(12,2) | Reserve + paid |
| `FAULT_STATUS` | VARCHAR(10) | `AT_FAULT` / `NON_FAULT` / `SPLIT` |

### 8. CLAIM_TRANSACTION

| Attribute | Type | Description |
|---|---|---|
| `TXN_KEY` | INTEGER | Surrogate key |
| `CLAIM_KEY` | INTEGER | FK → CLAIM |
| `TXN_TYPE` | VARCHAR(15) | `RESERVE` / `PAYMENT` / `RECOVERY` / `EXPENSE` |
| `TXN_DATE` | DATE | |
| `TXN_AMOUNT` | DECIMAL(12,2) | Signed amount |
| `PAYEE_NAME` | VARCHAR(100) | |
| `PAYMENT_METHOD` | VARCHAR(20) | `BACS` / `CHEQUE` / `DIRECT` |

### 9. PREMIUM / INSTALMENT / BILLING

| Attribute | Type | Description |
|---|---|---|
| `BILLING_ACCOUNT_KEY` | INTEGER | Surrogate key |
| `POLICY_KEY` | INTEGER | FK → POLICY |
| `PARTY_KEY` | INTEGER | FK → PARTY |
| `PAYMENT_PLAN` | VARCHAR(10) | `ANNUAL` / `MONTHLY` |
| `TOTAL_PREMIUM` | DECIMAL(12,2) | Including IPT |
| `DEPOSIT_AMOUNT` | DECIMAL(10,2) | |
| `INSTALMENT_AMOUNT` | DECIMAL(10,2) | Monthly instalment |
| `NUM_INSTALMENTS` | INTEGER | 1 or 10/11/12 |
| `BILLING_STATUS` | VARCHAR(15) | `CURRENT` / `ARREARS` / `PAID_UP` / `DEFAULT` |
| `DD_MANDATE_REF` | VARCHAR(20) | Direct Debit reference |

#### INSTALMENT (child of BILLING_ACCOUNT)

| Attribute | Type | Description |
|---|---|---|
| `INSTALMENT_KEY` | INTEGER | Surrogate key |
| `BILLING_ACCOUNT_KEY` | INTEGER | FK → BILLING_ACCOUNT |
| `INSTALMENT_NUMBER` | INTEGER | 1..N |
| `DUE_DATE` | DATE | |
| `AMOUNT_DUE` | DECIMAL(10,2) | |
| `AMOUNT_PAID` | DECIMAL(10,2) | |
| `PAID_DATE` | DATE | Nullable |
| `STATUS` | VARCHAR(10) | `PENDING` / `PAID` / `MISSED` / `REVERSED` |

### 10. BROKER / INTERMEDIARY / AFFINITY PARTNER

| Attribute | Type | Description |
|---|---|---|
| `BROKER_KEY` | INTEGER | Surrogate key |
| `BROKER_CODE` | VARCHAR(10) | Business key |
| `BROKER_NAME` | VARCHAR(100) | |
| `BROKER_TYPE` | VARCHAR(20) | `BROKER` / `AFFINITY` / `MGA` |
| `FCA_NUMBER` | VARCHAR(15) | FCA registration |
| `COMMISSION_RATE` | DECIMAL(5,2) | Percentage |
| `ACTIVE_FLAG` | CHAR(1) | `Y` / `N` |

### 11. DISTRIBUTION_CHANNEL

| Attribute | Type | Description |
|---|---|---|
| `CHANNEL_CODE` | VARCHAR(10) | PK — `BRK`, `PCW`, `DIR`, `AFF` |
| `CHANNEL_DESC` | VARCHAR(50) | e.g. "Price Comparison Website" |
| `CHANNEL_CLASS` | VARCHAR(20) | `INTERMEDIATED` / `DIRECT` |

### 12. PRODUCT / LINE OF BUSINESS

| Attribute | Type | Description |
|---|---|---|
| `PRODUCT_LINE_CODE` | VARCHAR(10) | PK — `MOT`, `HOM`, `TRV`, `PET` |
| `PRODUCT_LINE_DESC` | VARCHAR(50) | e.g. "Motor Insurance" |
| `PRODUCT_CATEGORY` | VARCHAR(30) | `PERSONAL` / `COMMERCIAL` |
| `REGULATORY_CLASS` | VARCHAR(20) | FCA classification |

---

## Division-to-Entity Mapping Summary

| Entity | Teradata (Policy Admin) | Oracle (Premium Analytics) | SQL Server (Claims+Billing) | TPC-DS (Commercial/Affinity) |
|---|---|---|---|---|
| PARTY | `DIM_PARTY` | `DIM_POLICYHOLDER` | `DIM_CLAIMANT` | `DIM_PARTY` |
| POLICY | `POLICY`, `COVERAGE` | — (via FACT join) | `POLICY_HEADER` | `DIM_COMMERCIAL_POLICY` |
| VEHICLE | `VEHICLE` | — | — | — |
| PROPERTY | `PROPERTY` | — | — | — |
| CLAIM | — | — | `CLAIM`, `CLAIM_TRANSACTION` | `FACT_COMMERCIAL_CLAIM` |
| PREMIUM | — | `FACT_PREMIUM_BOOKING` | — | `FACT_COMMERCIAL_PREMIUM` |
| BILLING | — | — | `BILLING_ACCOUNT`, `INSTALMENT` | — |
| BROKER | `DIM_BROKER` | `DIM_DISTRIBUTION` | — | `DIM_AFFINITY_PARTNER` |
| PRODUCT | `DIM_PRODUCT_LINE` | `DIM_PRODUCT_LINE` | `DIM_PRODUCT_LINE` | `DIM_PRODUCT_LINE` |
| CHANNEL | `DIM_CHANNEL` | `DIM_DISTRIBUTION` | `DIM_CHANNEL` | `DIM_CHANNEL` |
| DATE | `DIM_DATE` | `DIM_DATE` | `DIM_DATE` | `DIM_DATE` |
| GEOGRAPHY | — | `DIM_GEOGRAPHY` | — | — |
| PERIL | `DIM_PERIL` | — | `DIM_PERIL` | `DIM_PERIL` |
| AFFINITY_CAMPAIGN | — | `DIM_AFFINITY_CAMPAIGN` | — | `DIM_AFFINITY_PARTNER` |
