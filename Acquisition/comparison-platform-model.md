# InsureCompare Digital Platform — Domain Model

## Overview

**InsureCompare** is a digital-first insurance comparison and aggregation platform
acquired by the P&C insurer group. It operates as a price-comparison website (PCW)
and mobile app, allowing consumers to compare insurance quotes from a panel of
providers, bind coverage online, and manage policies through a digital portal.

The platform targets **modern, digitally-native consumers** (millennials and Gen Z)
with features like instant quotes, cashback rewards, social login, push
notifications, and behavioural analytics.

### Acquisition Context

InsureCompare was acquired as a growth channel. Post-acquisition, its customer
base partially overlaps with the P&C insurer's existing policyholders:

- **~2,100** of InsureCompare's 15,000 customers also exist in the P&C estate
  (matched by `PARTY_KEY`). These represent cross-sell / dedup targets.
- The remaining **~12,900** are net-new customers brought by the acquisition.

### Technology Stack

| Layer | Platform | Role |
|---|---|---|
| **Operational** | SQL Server 2019 | Quote journeys, customer profiles, provider panels, conversions |
| **Analytics** | Snowflake | Digital analytics, funnel metrics, ML features, cohort analysis |

---

## Entity Catalogue

### 1. CUSTOMER_PROFILE

Digital-native customer record. Uses `PARTY_KEY` as the conformed key for
cross-estate dedup with the P&C insurer's existing policyholder base.

| Attribute | Type | Description |
|---|---|---|
| `CUSTOMER_KEY` | INT | Local surrogate |
| `PARTY_KEY` | INT | Conformed key (100001+ for P&C overlap, 200001+ for net-new) |
| `EMAIL` | VARCHAR(100) | Primary login identifier |
| `FIRST_NAME` | VARCHAR(40) | |
| `LAST_NAME` | VARCHAR(40) | |
| `DATE_OF_BIRTH` | DATE | |
| `GENDER` | CHAR(1) | |
| `PHONE` | VARCHAR(25) | |
| `POSTCODE` | VARCHAR(10) | UK postcode |
| `CITY` | VARCHAR(40) | |
| `AUTH_METHOD` | VARCHAR(20) | EMAIL / GOOGLE / APPLE / FACEBOOK |
| `APP_PLATFORM` | VARCHAR(10) | IOS / ANDROID / WEB |
| `MARKETING_CONSENT` | CHAR(1) | Y / N |
| `PUSH_ENABLED` | CHAR(1) | Y / N |
| `REGISTRATION_DATE` | DATE | |
| `LAST_LOGIN_DATE` | DATETIME | |
| `LOYALTY_TIER` | VARCHAR(10) | BRONZE / SILVER / GOLD / PLATINUM |
| `REFERRAL_CODE` | VARCHAR(20) | Unique referral code for refer-a-friend |
| `IS_PANDC_MATCH` | CHAR(1) | Y if matched to P&C estate PARTY_KEY |

### 2. PANEL_PROVIDER

Insurance companies on the comparison panel.

| Attribute | Type | Description |
|---|---|---|
| `PROVIDER_KEY` | INT | Surrogate |
| `PROVIDER_CODE` | VARCHAR(10) | Short code (e.g. AVV, DLN, ADM) |
| `PROVIDER_NAME` | VARCHAR(100) | Full name |
| `FCA_NUMBER` | VARCHAR(15) | FCA registration |
| `PROVIDER_TYPE` | VARCHAR(20) | INSURER / MGA / LLOYD_SYNDICATE |
| `API_STATUS` | VARCHAR(10) | LIVE / STAGING / SUSPENDED |
| `COMMISSION_RATE` | DECIMAL(5,2) | % commission per bind |
| `AVG_RESPONSE_MS` | INT | Average API response time |
| `PRODUCTS_OFFERED` | VARCHAR(50) | Comma-separated: MOT,HOM,TRV,PET |
| `ONBOARDED_DATE` | DATE | |

### 3. QUOTE_REQUEST

A customer's request for quotes (triggers API calls to panel providers).

| Attribute | Type | Description |
|---|---|---|
| `QUOTE_REQUEST_KEY` | INT | Surrogate |
| `CUSTOMER_KEY` | INT | FK → CUSTOMER_PROFILE |
| `SESSION_KEY` | INT | FK → DIGITAL_SESSION |
| `PRODUCT_LINE` | VARCHAR(10) | MOT / HOM / TRV / PET |
| `REQUEST_TIMESTAMP` | DATETIME | When the request was submitted |
| `POSTCODE` | VARCHAR(10) | Risk postcode |
| `NUM_PROVIDERS_CALLED` | INT | How many panel APIs were invoked |
| `NUM_QUOTES_RETURNED` | INT | How many returned a price |
| `CHEAPEST_PREMIUM` | DECIMAL(10,2) | Lowest quote returned |
| `MEDIAN_PREMIUM` | DECIMAL(10,2) | Median quote |
| `MOST_EXPENSIVE` | DECIMAL(10,2) | Highest quote |
| `REQUEST_STATUS` | VARCHAR(15) | COMPLETED / PARTIAL / TIMEOUT / ERROR |
| `DEVICE_TYPE` | VARCHAR(10) | MOBILE / TABLET / DESKTOP |
| `REFERRAL_SOURCE` | VARCHAR(20) | ORGANIC / GOOGLE_ADS / SOCIAL / EMAIL / AFFILIATE |
| `AB_TEST_GROUP` | VARCHAR(10) | Control group for UX experiments |

### 4. QUOTE

An individual quote from a single provider for a quote request.

| Attribute | Type | Description |
|---|---|---|
| `QUOTE_KEY` | INT | Surrogate |
| `QUOTE_REQUEST_KEY` | INT | FK → QUOTE_REQUEST |
| `PROVIDER_KEY` | INT | FK → PANEL_PROVIDER |
| `QUOTE_REFERENCE` | VARCHAR(25) | Provider's quote reference |
| `ANNUAL_PREMIUM` | DECIMAL(10,2) | Annual premium offered |
| `MONTHLY_PREMIUM` | DECIMAL(10,2) | Monthly equivalent |
| `IPT_AMOUNT` | DECIMAL(10,2) | Insurance Premium Tax |
| `EXCESS_VOLUNTARY` | DECIMAL(10,2) | Voluntary excess selected |
| `EXCESS_COMPULSORY` | DECIMAL(10,2) | Compulsory excess |
| `COVER_LEVEL` | VARCHAR(20) | THIRD_PARTY / TP_FIRE_THEFT / COMPREHENSIVE |
| `ADD_ONS` | VARCHAR(200) | Comma-separated add-on codes |
| `PROVIDER_RANK` | INT | Rank by price (1 = cheapest) |
| `RESPONSE_TIME_MS` | INT | Provider API response time |
| `QUOTE_STATUS` | VARCHAR(10) | QUOTED / DECLINED / ERROR / REFERRED |
| `VALID_UNTIL` | DATE | Quote expiry |

### 5. CONVERSION

When a customer binds (purchases) a policy through the platform.

| Attribute | Type | Description |
|---|---|---|
| `CONVERSION_KEY` | INT | Surrogate |
| `QUOTE_KEY` | INT | FK → QUOTE (the quote they accepted) |
| `CUSTOMER_KEY` | INT | FK → CUSTOMER_PROFILE |
| `PROVIDER_KEY` | INT | FK → PANEL_PROVIDER |
| `CONVERSION_TIMESTAMP` | DATETIME | |
| `POLICY_REFERENCE` | VARCHAR(25) | Provider's policy reference |
| `ANNUAL_PREMIUM` | DECIMAL(10,2) | Final bound premium |
| `PAYMENT_METHOD` | VARCHAR(15) | CARD / DD_MONTHLY / PAYPAL / APPLE_PAY |
| `COMMISSION_EARNED` | DECIMAL(10,2) | Platform commission |
| `CASHBACK_AMOUNT` | DECIMAL(10,2) | Cashback given to customer |
| `IS_RENEWAL` | CHAR(1) | Y if auto-renewal |
| `UTM_SOURCE` | VARCHAR(50) | Marketing attribution |
| `UTM_MEDIUM` | VARCHAR(30) | |
| `UTM_CAMPAIGN` | VARCHAR(50) | |

### 6. DIGITAL_SESSION

Web/app session tracking for funnel analytics.

| Attribute | Type | Description |
|---|---|---|
| `SESSION_KEY` | INT | Surrogate |
| `CUSTOMER_KEY` | INT | FK → CUSTOMER_PROFILE (nullable for anonymous) |
| `SESSION_ID` | VARCHAR(36) | UUID |
| `SESSION_START` | DATETIME | |
| `SESSION_END` | DATETIME | |
| `DURATION_SECONDS` | INT | |
| `DEVICE_TYPE` | VARCHAR(10) | MOBILE / TABLET / DESKTOP |
| `BROWSER` | VARCHAR(30) | Chrome / Safari / Firefox / App |
| `OS` | VARCHAR(20) | iOS / Android / Windows / macOS |
| `SCREEN_RESOLUTION` | VARCHAR(15) | e.g. 1920x1080 |
| `IP_COUNTRY` | CHAR(2) | GB |
| `LANDING_PAGE` | VARCHAR(200) | Entry URL path |
| `EXIT_PAGE` | VARCHAR(200) | Last page before exit |
| `PAGE_VIEWS` | INT | Total pages visited |
| `EVENTS_FIRED` | INT | Total analytics events |
| `QUOTE_STARTED` | CHAR(1) | Y/N |
| `QUOTE_COMPLETED` | CHAR(1) | Y/N |
| `PURCHASE_COMPLETED` | CHAR(1) | Y/N |
| `UTM_SOURCE` | VARCHAR(50) | |
| `UTM_MEDIUM` | VARCHAR(30) | |
| `UTM_CAMPAIGN` | VARCHAR(50) | |

### 7. PAGE_EVENT

Granular page-level and click-level event tracking.

| Attribute | Type | Description |
|---|---|---|
| `EVENT_KEY` | BIGINT | Surrogate |
| `SESSION_KEY` | INT | FK → DIGITAL_SESSION |
| `EVENT_TIMESTAMP` | DATETIME | |
| `EVENT_TYPE` | VARCHAR(30) | PAGE_VIEW / CLICK / SCROLL / FORM_SUBMIT / CTA_CLICK |
| `PAGE_PATH` | VARCHAR(200) | URL path |
| `ELEMENT_ID` | VARCHAR(50) | DOM element clicked |
| `EVENT_DATA` | VARCHAR(500) | JSON payload (e.g. filter selections) |

### 8. REWARD

Cashback, refer-a-friend, and loyalty rewards.

| Attribute | Type | Description |
|---|---|---|
| `REWARD_KEY` | INT | Surrogate |
| `CUSTOMER_KEY` | INT | FK → CUSTOMER_PROFILE |
| `REWARD_TYPE` | VARCHAR(20) | CASHBACK / REFERRAL_BONUS / LOYALTY_CREDIT / WELCOME |
| `AMOUNT` | DECIMAL(10,2) | Reward value |
| `CURRENCY` | CHAR(3) | GBP |
| `STATUS` | VARCHAR(10) | PENDING / APPROVED / PAID / EXPIRED |
| `EARNED_DATE` | DATE | |
| `PAID_DATE` | DATE | |
| `CONVERSION_KEY` | INT | FK → CONVERSION (nullable) |
| `REFERRED_CUSTOMER_KEY` | INT | FK → CUSTOMER_PROFILE (for referrals) |

### 9. CAMPAIGN

Marketing campaigns and communications.

| Attribute | Type | Description |
|---|---|---|
| `CAMPAIGN_KEY` | INT | Surrogate |
| `CAMPAIGN_CODE` | VARCHAR(20) | |
| `CAMPAIGN_NAME` | VARCHAR(100) | |
| `CAMPAIGN_TYPE` | VARCHAR(20) | EMAIL / PUSH / SMS / IN_APP / SOCIAL |
| `CHANNEL` | VARCHAR(20) | GOOGLE / FACEBOOK / INSTAGRAM / TIKTOK / EMAIL / PUSH |
| `START_DATE` | DATE | |
| `END_DATE` | DATE | |
| `BUDGET` | DECIMAL(12,2) | |
| `TARGET_SEGMENT` | VARCHAR(30) | MILLENNIALS / GENZ / RENEWAL / LAPSED / CROSS_SELL |
| `STATUS` | VARCHAR(10) | DRAFT / ACTIVE / PAUSED / COMPLETED |

### 10. CAMPAIGN_RESPONSE

Individual customer responses to campaigns.

| Attribute | Type | Description |
|---|---|---|
| `RESPONSE_KEY` | INT | Surrogate |
| `CAMPAIGN_KEY` | INT | FK → CAMPAIGN |
| `CUSTOMER_KEY` | INT | FK → CUSTOMER_PROFILE |
| `SENT_TIMESTAMP` | DATETIME | |
| `DELIVERED` | CHAR(1) | Y/N |
| `OPENED` | CHAR(1) | Y/N |
| `CLICKED` | CHAR(1) | Y/N |
| `CONVERTED` | CHAR(1) | Y/N — led to a quote or purchase |
| `UNSUBSCRIBED` | CHAR(1) | Y/N |
| `DEVICE_TYPE` | VARCHAR(10) | |

### 11. CUSTOMER_REVIEW

Customer reviews and ratings of providers.

| Attribute | Type | Description |
|---|---|---|
| `REVIEW_KEY` | INT | Surrogate |
| `CUSTOMER_KEY` | INT | FK → CUSTOMER_PROFILE |
| `PROVIDER_KEY` | INT | FK → PANEL_PROVIDER |
| `CONVERSION_KEY` | INT | FK → CONVERSION |
| `RATING` | INT | 1-5 stars |
| `REVIEW_TEXT` | VARCHAR(1000) | Free text |
| `REVIEW_DATE` | DATE | |
| `VERIFIED_PURCHASE` | CHAR(1) | Y if linked to a conversion |
| `HELPFUL_VOTES` | INT | |
| `REPORTED` | CHAR(1) | Y if flagged |

### 12. AFFILIATE_PARTNER

External affiliates driving traffic to the platform.

| Attribute | Type | Description |
|---|---|---|
| `AFFILIATE_KEY` | INT | Surrogate |
| `AFFILIATE_CODE` | VARCHAR(20) | |
| `AFFILIATE_NAME` | VARCHAR(100) | |
| `PARTNER_TYPE` | VARCHAR(20) | BLOG / COMPARISON / CASHBACK / INFLUENCER / FINTECH |
| `REVENUE_SHARE` | DECIMAL(5,2) | % of commission shared |
| `STATUS` | VARCHAR(10) | ACTIVE / SUSPENDED / TERMINATED |
| `ONBOARDED_DATE` | DATE | |
| `WEBSITE_URL` | VARCHAR(200) | |

### 13. MOTOR_RISK (Quote-level motor risk data)

| Attribute | Type | Description |
|---|---|---|
| `MOTOR_RISK_KEY` | INT | Surrogate |
| `QUOTE_REQUEST_KEY` | INT | FK → QUOTE_REQUEST |
| `VRN` | VARCHAR(10) | UK Vehicle Registration |
| `MAKE` | VARCHAR(30) | |
| `MODEL` | VARCHAR(40) | |
| `YEAR` | INT | |
| `ABI_GROUP` | VARCHAR(10) | |
| `FUEL_TYPE` | VARCHAR(10) | |
| `ANNUAL_MILEAGE` | INT | |
| `OVERNIGHT_PARKING` | VARCHAR(20) | GARAGE / DRIVE / STREET |
| `MODIFICATIONS` | CHAR(1) | Y/N |
| `NCB_YEARS` | INT | No-claims bonus years |
| `LICENCE_TYPE` | VARCHAR(20) | FULL_UK / PROVISIONAL / EU / INTERNATIONAL |
| `CONVICTIONS` | INT | Driving convictions in last 5 years |
| `CLAIMS_HISTORY` | INT | Claims in last 5 years |

### 14. HOME_RISK (Quote-level home risk data)

| Attribute | Type | Description |
|---|---|---|
| `HOME_RISK_KEY` | INT | Surrogate |
| `QUOTE_REQUEST_KEY` | INT | FK → QUOTE_REQUEST |
| `PROPERTY_TYPE` | VARCHAR(20) | DETACHED / SEMI / TERRACE / FLAT / BUNGALOW |
| `YEAR_BUILT` | INT | |
| `BEDROOMS` | INT | |
| `REBUILD_VALUE` | DECIMAL(12,2) | |
| `CONTENTS_VALUE` | DECIMAL(12,2) | |
| `FLOOD_RISK` | VARCHAR(5) | LOW / MED / HIGH |
| `SUBSIDENCE_HISTORY` | CHAR(1) | Y/N |
| `ALARM_FITTED` | CHAR(1) | Y/N |
| `LOCKS_TYPE` | VARCHAR(20) | STANDARD / BS3621 / SMART |
| `OCCUPANCY_TYPE` | VARCHAR(20) | OWNER / TENANT / LANDLORD |
| `CLAIMS_HISTORY` | INT | Claims in last 5 years |

---

## Cross-Estate Dedup

### PARTY_KEY Mapping

The conformed `PARTY_KEY` links InsureCompare customers to the P&C estate:

| Key Range | Source | Count |
|---|---|---|
| 100001–110500 | P&C estate (existing policyholders) | 10,500 |
| 200001–212900 | InsureCompare only (net-new customers) | 12,900 |
| 100001–110500 (subset) | Overlap — exist in both systems | ~2,100 |

The `CUSTOMER_PROFILE.IS_PANDC_MATCH` flag identifies which InsureCompare
customers are also P&C policyholders. Post-acquisition dedup would merge these
into a unified customer master.

### Shared Reference Data

| Entity | P&C | InsureCompare | Dedup Strategy |
|---|---|---|---|
| Product lines | MOT/HOM/TRV/PET | MOT/HOM/TRV/PET | Identical codes |
| Peril codes | ACC/THEFT/etc. | Not used (risk data only) | N/A |
| Channels | BRK/PCW/DIR/AFF | ORGANIC/GOOGLE/SOCIAL/etc. | Different granularity |
| Brokers | 50 brokers | 30 panel providers | Some overlap by FCA number |
| Geography | UK regions | UK postcodes | Postcode-level in InsureCompare |

---

## Snowflake Analytics Layer

The Snowflake warehouse contains aggregated and derived tables for analytics:

| Table | Purpose | Refresh |
|---|---|---|
| `FACT_DAILY_FUNNEL` | Daily conversion funnel metrics | Daily |
| `FACT_PROVIDER_PERFORMANCE` | Provider quote/bind/decline rates | Daily |
| `FACT_CAMPAIGN_ATTRIBUTION` | Marketing spend vs. conversion | Daily |
| `DIM_CUSTOMER_SEGMENT` | ML-derived customer segments | Weekly |
| `DIM_DATE` | Calendar dimension | Static |
| `DIM_PROVIDER` | Provider dimension (SCD Type 2) | Daily |
| `AGG_MONTHLY_COHORT` | Monthly cohort retention analysis | Monthly |
| `AGG_QUOTE_PRICE_INDEX` | Average premiums by product/region | Daily |
| `ML_FEATURES_CONVERSION` | Feature store for conversion prediction | Daily |
| `ML_FEATURES_CHURN` | Feature store for churn prediction | Weekly |
