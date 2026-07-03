/*
 *  insurecompare_analytics_ddl.sql
 *
 *  Snowflake analytics warehouse for InsureCompare — the digital insurance
 *  comparison platform acquired by the P&C insurer group.
 *
 *  This warehouse aggregates operational data from the SQL Server transactional
 *  system and adds derived/ML feature tables for digital analytics.
 *
 *  Schemas:
 *    ANALYTICS   — aggregated facts and derived dimensions
 *    ML_FEATURES — feature store tables for ML models
 *    RAW         — raw data landing zone (ELT pattern)
 *    STAGING     — transformation layer
 */

-- ============================================================================
-- Database and schemas
-- ============================================================================

CREATE DATABASE IF NOT EXISTS INSURECOMPARE_ANALYTICS;
USE DATABASE INSURECOMPARE_ANALYTICS;

CREATE SCHEMA IF NOT EXISTS ANALYTICS;
CREATE SCHEMA IF NOT EXISTS ML_FEATURES;
CREATE SCHEMA IF NOT EXISTS RAW;
CREATE SCHEMA IF NOT EXISTS STAGING;

USE SCHEMA ANALYTICS;

-- ============================================================================
-- DIM_DATE — calendar dimension
-- ============================================================================

CREATE TABLE IF NOT EXISTS DIM_DATE (
    DATE_KEY          INTEGER       NOT NULL,
    CALENDAR_DATE     DATE          NOT NULL,
    DAY_OF_WEEK       VARCHAR(10)   NOT NULL,
    DAY_OF_MONTH      INTEGER       NOT NULL,
    WEEK_OF_YEAR      INTEGER       NOT NULL,
    MONTH_NUM         INTEGER       NOT NULL,
    MONTH_NAME        VARCHAR(15)   NOT NULL,
    QUARTER           INTEGER       NOT NULL,
    YEAR              INTEGER       NOT NULL,
    IS_WEEKEND        BOOLEAN       NOT NULL DEFAULT FALSE,
    IS_UK_HOLIDAY     BOOLEAN       NOT NULL DEFAULT FALSE,
    FISCAL_YEAR       INTEGER       NOT NULL,
    FISCAL_QUARTER    INTEGER       NOT NULL,
    PRIMARY KEY (DATE_KEY)
);

-- ============================================================================
-- DIM_PROVIDER — SCD Type 2 provider dimension
-- ============================================================================

CREATE TABLE IF NOT EXISTS DIM_PROVIDER (
    PROVIDER_DIM_KEY      INTEGER       NOT NULL,
    PROVIDER_KEY          INTEGER       NOT NULL,
    PROVIDER_CODE         VARCHAR(10)   NOT NULL,
    PROVIDER_NAME         VARCHAR(100)  NOT NULL,
    PROVIDER_TYPE         VARCHAR(20)   NOT NULL,
    FCA_NUMBER            VARCHAR(15)   NOT NULL,
    API_STATUS            VARCHAR(10)   NOT NULL,
    COMMISSION_RATE       DECIMAL(5,2)  NOT NULL,
    PRODUCTS_OFFERED      VARCHAR(50)   NOT NULL,
    EFF_FROM              DATE          NOT NULL,
    EFF_TO                DATE          NULL,
    IS_CURRENT            BOOLEAN       NOT NULL DEFAULT TRUE,
    PRIMARY KEY (PROVIDER_DIM_KEY)
);

-- ============================================================================
-- DIM_CUSTOMER_SEGMENT — ML-derived customer segments
-- ============================================================================

CREATE TABLE IF NOT EXISTS DIM_CUSTOMER_SEGMENT (
    SEGMENT_KEY           INTEGER       NOT NULL,
    SEGMENT_CODE          VARCHAR(20)   NOT NULL,
    SEGMENT_NAME          VARCHAR(50)   NOT NULL,
    SEGMENT_DESCRIPTION   VARCHAR(200)  NULL,
    AVG_LIFETIME_VALUE    DECIMAL(10,2) NULL,
    AVG_CONVERSION_RATE   DECIMAL(5,4)  NULL,
    AVG_QUOTES_PER_VISIT  DECIMAL(5,2)  NULL,
    CHURN_RISK            VARCHAR(10)   NULL,
    PRIMARY KEY (SEGMENT_KEY)
);

-- ============================================================================
-- FACT_DAILY_FUNNEL — daily conversion funnel metrics
-- ============================================================================

CREATE TABLE IF NOT EXISTS FACT_DAILY_FUNNEL (
    FUNNEL_KEY            INTEGER       NOT NULL,
    DATE_KEY              INTEGER       NOT NULL,
    PRODUCT_LINE          VARCHAR(10)   NOT NULL,
    DEVICE_TYPE           VARCHAR(10)   NOT NULL,
    UTM_SOURCE            VARCHAR(50)   NULL,
    TOTAL_SESSIONS        INTEGER       NOT NULL DEFAULT 0,
    UNIQUE_VISITORS       INTEGER       NOT NULL DEFAULT 0,
    QUOTES_STARTED        INTEGER       NOT NULL DEFAULT 0,
    QUOTES_COMPLETED      INTEGER       NOT NULL DEFAULT 0,
    PURCHASES             INTEGER       NOT NULL DEFAULT 0,
    TOTAL_PREMIUM_BOUND   DECIMAL(12,2) NOT NULL DEFAULT 0,
    TOTAL_COMMISSION      DECIMAL(10,2) NOT NULL DEFAULT 0,
    AVG_SESSION_DURATION  DECIMAL(8,2)  NULL,
    BOUNCE_RATE           DECIMAL(5,4)  NULL,
    START_TO_COMPLETE_RATE DECIMAL(5,4) NULL,
    COMPLETE_TO_BUY_RATE  DECIMAL(5,4)  NULL,
    PRIMARY KEY (FUNNEL_KEY),
    FOREIGN KEY (DATE_KEY) REFERENCES DIM_DATE (DATE_KEY)
);

-- ============================================================================
-- FACT_PROVIDER_PERFORMANCE — daily provider-level metrics
-- ============================================================================

CREATE TABLE IF NOT EXISTS FACT_PROVIDER_PERFORMANCE (
    PERF_KEY              INTEGER       NOT NULL,
    DATE_KEY              INTEGER       NOT NULL,
    PROVIDER_DIM_KEY      INTEGER       NOT NULL,
    PRODUCT_LINE          VARCHAR(10)   NOT NULL,
    QUOTES_REQUESTED      INTEGER       NOT NULL DEFAULT 0,
    QUOTES_RETURNED       INTEGER       NOT NULL DEFAULT 0,
    QUOTES_DECLINED       INTEGER       NOT NULL DEFAULT 0,
    QUOTES_ERROR          INTEGER       NOT NULL DEFAULT 0,
    CONVERSIONS           INTEGER       NOT NULL DEFAULT 0,
    AVG_PREMIUM           DECIMAL(10,2) NULL,
    MIN_PREMIUM           DECIMAL(10,2) NULL,
    MAX_PREMIUM           DECIMAL(10,2) NULL,
    AVG_RESPONSE_MS       INTEGER       NULL,
    P95_RESPONSE_MS       INTEGER       NULL,
    CHEAPEST_RATE         DECIMAL(5,4)  NULL,
    CONVERSION_RATE       DECIMAL(5,4)  NULL,
    TOTAL_COMMISSION      DECIMAL(10,2) NOT NULL DEFAULT 0,
    PRIMARY KEY (PERF_KEY),
    FOREIGN KEY (DATE_KEY) REFERENCES DIM_DATE (DATE_KEY),
    FOREIGN KEY (PROVIDER_DIM_KEY) REFERENCES DIM_PROVIDER (PROVIDER_DIM_KEY)
);

-- ============================================================================
-- FACT_CAMPAIGN_ATTRIBUTION — marketing attribution
-- ============================================================================

CREATE TABLE IF NOT EXISTS FACT_CAMPAIGN_ATTRIBUTION (
    ATTRIBUTION_KEY       INTEGER       NOT NULL,
    DATE_KEY              INTEGER       NOT NULL,
    CAMPAIGN_KEY          INTEGER       NOT NULL,
    CAMPAIGN_CODE         VARCHAR(20)   NOT NULL,
    CAMPAIGN_TYPE         VARCHAR(20)   NOT NULL,
    CHANNEL               VARCHAR(20)   NOT NULL,
    IMPRESSIONS           INTEGER       NOT NULL DEFAULT 0,
    CLICKS                INTEGER       NOT NULL DEFAULT 0,
    SENT                  INTEGER       NOT NULL DEFAULT 0,
    DELIVERED             INTEGER       NOT NULL DEFAULT 0,
    OPENED                INTEGER       NOT NULL DEFAULT 0,
    QUOTE_STARTS          INTEGER       NOT NULL DEFAULT 0,
    CONVERSIONS           INTEGER       NOT NULL DEFAULT 0,
    SPEND                 DECIMAL(10,2) NOT NULL DEFAULT 0,
    REVENUE               DECIMAL(10,2) NOT NULL DEFAULT 0,
    CPA                   DECIMAL(10,2) NULL,
    ROAS                  DECIMAL(8,4)  NULL,
    PRIMARY KEY (ATTRIBUTION_KEY),
    FOREIGN KEY (DATE_KEY) REFERENCES DIM_DATE (DATE_KEY)
);

-- ============================================================================
-- AGG_MONTHLY_COHORT — monthly cohort retention analysis
-- ============================================================================

CREATE TABLE IF NOT EXISTS AGG_MONTHLY_COHORT (
    COHORT_KEY            INTEGER       NOT NULL,
    REGISTRATION_MONTH    DATE          NOT NULL,
    MONTHS_SINCE_REG      INTEGER       NOT NULL,
    COHORT_SIZE           INTEGER       NOT NULL,
    ACTIVE_CUSTOMERS      INTEGER       NOT NULL DEFAULT 0,
    QUOTE_REQUESTS        INTEGER       NOT NULL DEFAULT 0,
    CONVERSIONS           INTEGER       NOT NULL DEFAULT 0,
    REVENUE               DECIMAL(12,2) NOT NULL DEFAULT 0,
    RETENTION_RATE        DECIMAL(5,4)  NULL,
    AVG_QUOTES_PER_ACTIVE DECIMAL(5,2)  NULL,
    PRIMARY KEY (COHORT_KEY)
);

-- ============================================================================
-- AGG_QUOTE_PRICE_INDEX — average premiums by product/region
-- ============================================================================

CREATE TABLE IF NOT EXISTS AGG_QUOTE_PRICE_INDEX (
    PRICE_INDEX_KEY       INTEGER       NOT NULL,
    DATE_KEY              INTEGER       NOT NULL,
    PRODUCT_LINE          VARCHAR(10)   NOT NULL,
    POSTCODE_AREA         VARCHAR(4)    NOT NULL,
    REGION                VARCHAR(30)   NOT NULL,
    QUOTE_COUNT           INTEGER       NOT NULL DEFAULT 0,
    AVG_CHEAPEST_PREMIUM  DECIMAL(10,2) NULL,
    AVG_MEDIAN_PREMIUM    DECIMAL(10,2) NULL,
    AVG_MOST_EXPENSIVE    DECIMAL(10,2) NULL,
    YOY_CHANGE_PCT        DECIMAL(5,2)  NULL,
    MOM_CHANGE_PCT        DECIMAL(5,2)  NULL,
    PRIMARY KEY (PRICE_INDEX_KEY),
    FOREIGN KEY (DATE_KEY) REFERENCES DIM_DATE (DATE_KEY)
);

-- ============================================================================
-- ML Feature Store
-- ============================================================================

USE SCHEMA ML_FEATURES;

-- Conversion prediction features
CREATE TABLE IF NOT EXISTS ML_FEATURES_CONVERSION (
    FEATURE_KEY             INTEGER       NOT NULL,
    CUSTOMER_KEY            INTEGER       NOT NULL,
    QUOTE_REQUEST_KEY       INTEGER       NOT NULL,
    FEATURE_DATE            DATE          NOT NULL,
    -- Customer features
    CUSTOMER_AGE            INTEGER       NULL,
    DAYS_SINCE_REGISTRATION INTEGER       NULL,
    TOTAL_PRIOR_QUOTES      INTEGER       NOT NULL DEFAULT 0,
    TOTAL_PRIOR_CONVERSIONS INTEGER       NOT NULL DEFAULT 0,
    DAYS_SINCE_LAST_QUOTE   INTEGER       NULL,
    LOYALTY_TIER_NUMERIC    INTEGER       NOT NULL DEFAULT 1,
    IS_PANDC_MATCH          BOOLEAN       NOT NULL DEFAULT FALSE,
    -- Session features
    DEVICE_TYPE             VARCHAR(10)   NULL,
    SESSION_DURATION_SEC    INTEGER       NULL,
    PAGE_VIEWS              INTEGER       NULL,
    REFERRAL_SOURCE         VARCHAR(20)   NULL,
    IS_RETURNING_VISITOR    BOOLEAN       NOT NULL DEFAULT FALSE,
    -- Quote features
    PRODUCT_LINE            VARCHAR(10)   NOT NULL,
    NUM_QUOTES_RETURNED     INTEGER       NOT NULL DEFAULT 0,
    CHEAPEST_PREMIUM        DECIMAL(10,2) NULL,
    PREMIUM_SPREAD          DECIMAL(10,2) NULL,
    MEDIAN_VS_CHEAPEST_PCT  DECIMAL(5,2)  NULL,
    -- Risk features (motor)
    VEHICLE_AGE             INTEGER       NULL,
    NCB_YEARS               INTEGER       NULL,
    ANNUAL_MILEAGE          INTEGER       NULL,
    -- Outcome
    DID_CONVERT             BOOLEAN       NOT NULL DEFAULT FALSE,
    PRIMARY KEY (FEATURE_KEY)
);

-- Churn prediction features
CREATE TABLE IF NOT EXISTS ML_FEATURES_CHURN (
    FEATURE_KEY             INTEGER       NOT NULL,
    CUSTOMER_KEY            INTEGER       NOT NULL,
    FEATURE_DATE            DATE          NOT NULL,
    -- Activity features
    DAYS_SINCE_LAST_LOGIN   INTEGER       NULL,
    DAYS_SINCE_LAST_QUOTE   INTEGER       NULL,
    LOGIN_COUNT_30D         INTEGER       NOT NULL DEFAULT 0,
    LOGIN_COUNT_90D         INTEGER       NOT NULL DEFAULT 0,
    QUOTE_COUNT_30D         INTEGER       NOT NULL DEFAULT 0,
    QUOTE_COUNT_90D         INTEGER       NOT NULL DEFAULT 0,
    -- Engagement features
    EMAIL_OPEN_RATE_90D     DECIMAL(5,4)  NULL,
    PUSH_CLICK_RATE_90D     DECIMAL(5,4)  NULL,
    AVG_SESSION_DURATION    DECIMAL(8,2)  NULL,
    UNSUBSCRIBED            BOOLEAN       NOT NULL DEFAULT FALSE,
    -- Value features
    TOTAL_CONVERSIONS       INTEGER       NOT NULL DEFAULT 0,
    TOTAL_COMMISSION_EARNED DECIMAL(10,2) NOT NULL DEFAULT 0,
    TOTAL_CASHBACK_PAID     DECIMAL(10,2) NOT NULL DEFAULT 0,
    LOYALTY_TIER_NUMERIC    INTEGER       NOT NULL DEFAULT 1,
    -- Satisfaction features
    AVG_REVIEW_RATING       DECIMAL(3,2)  NULL,
    HAS_COMPLAINED          BOOLEAN       NOT NULL DEFAULT FALSE,
    -- Outcome
    DID_CHURN               BOOLEAN       NOT NULL DEFAULT FALSE,
    PRIMARY KEY (FEATURE_KEY)
);

-- ============================================================================
-- RAW schema — landing zone for ELT ingestion
-- ============================================================================

USE SCHEMA RAW;

-- Raw tables mirror the SQL Server operational tables.
-- In production these would be loaded via Snowpipe or dbt staging.

CREATE TABLE IF NOT EXISTS RAW_CUSTOMER_PROFILE (
    RAW_LOAD_TS       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    RAW_FILE_NAME     VARCHAR(200),
    PAYLOAD           VARIANT
);

CREATE TABLE IF NOT EXISTS RAW_QUOTE_REQUEST (
    RAW_LOAD_TS       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    RAW_FILE_NAME     VARCHAR(200),
    PAYLOAD           VARIANT
);

CREATE TABLE IF NOT EXISTS RAW_QUOTE (
    RAW_LOAD_TS       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    RAW_FILE_NAME     VARCHAR(200),
    PAYLOAD           VARIANT
);

CREATE TABLE IF NOT EXISTS RAW_CONVERSION (
    RAW_LOAD_TS       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    RAW_FILE_NAME     VARCHAR(200),
    PAYLOAD           VARIANT
);

CREATE TABLE IF NOT EXISTS RAW_DIGITAL_SESSION (
    RAW_LOAD_TS       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    RAW_FILE_NAME     VARCHAR(200),
    PAYLOAD           VARIANT
);

CREATE TABLE IF NOT EXISTS RAW_PAGE_EVENT (
    RAW_LOAD_TS       TIMESTAMP_NTZ DEFAULT CURRENT_TIMESTAMP(),
    RAW_FILE_NAME     VARCHAR(200),
    PAYLOAD           VARIANT
);

-- ============================================================================
-- STAGING schema — transformation layer
-- ============================================================================

USE SCHEMA STAGING;

CREATE TABLE IF NOT EXISTS STG_CUSTOMER_PROFILE AS
SELECT * FROM ANALYTICS.DIM_CUSTOMER_SEGMENT WHERE 1=0;

-- Staging views for ELT transformation
-- In production these would be dbt models

CREATE OR REPLACE VIEW STG_DAILY_FUNNEL AS
SELECT
    TO_NUMBER(TO_CHAR(s.CALENDAR_DATE, 'YYYYMMDD')) AS DATE_KEY,
    qr.PRODUCT_LINE,
    ds.DEVICE_TYPE,
    ds.UTM_SOURCE,
    COUNT(DISTINCT ds.SESSION_KEY)   AS TOTAL_SESSIONS,
    COUNT(DISTINCT ds.CUSTOMER_KEY)  AS UNIQUE_VISITORS,
    SUM(CASE WHEN ds.QUOTE_STARTED = 'Y' THEN 1 ELSE 0 END) AS QUOTES_STARTED,
    SUM(CASE WHEN ds.QUOTE_COMPLETED = 'Y' THEN 1 ELSE 0 END) AS QUOTES_COMPLETED,
    SUM(CASE WHEN ds.PURCHASE_COMPLETED = 'Y' THEN 1 ELSE 0 END) AS PURCHASES
FROM ANALYTICS.DIM_DATE s
LEFT JOIN RAW.RAW_DIGITAL_SESSION ds ON 1=0
LEFT JOIN RAW.RAW_QUOTE_REQUEST qr ON 1=0
WHERE 1=0
GROUP BY 1, 2, 3, 4;

-- ============================================================================
-- Snowpipe definitions (pattern only — requires stage/notification setup)
-- ============================================================================

/*
-- Example Snowpipe for continuous ingestion:
CREATE OR REPLACE PIPE INSURECOMPARE_ANALYTICS.RAW.PIPE_CUSTOMER_PROFILE
    AUTO_INGEST = TRUE
    AS
    COPY INTO RAW.RAW_CUSTOMER_PROFILE (RAW_FILE_NAME, PAYLOAD)
    FROM (SELECT METADATA$FILENAME, $1 FROM @INSURECOMPARE_STAGE/customer_profile/)
    FILE_FORMAT = (TYPE = 'JSON');
*/

-- ============================================================================
-- Streams and tasks for incremental processing (pattern only)
-- ============================================================================

/*
-- Example stream + task for CDC:
CREATE OR REPLACE STREAM RAW.STREAM_CUSTOMER_PROFILE
    ON TABLE RAW.RAW_CUSTOMER_PROFILE;

CREATE OR REPLACE TASK ANALYTICS.TASK_REFRESH_DAILY_FUNNEL
    WAREHOUSE = INSURECOMPARE_WH
    SCHEDULE = 'USING CRON 0 6 * * * Europe/London'
    AS
    INSERT INTO ANALYTICS.FACT_DAILY_FUNNEL
    SELECT ... FROM STAGING.STG_DAILY_FUNNEL;
*/
