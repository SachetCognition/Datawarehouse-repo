/*
 *  insurecompare_seed_data.sql
 *
 *  Loads InsureCompare seed data from CSV files into the SQL Server
 *  operational database. Uses the same BULK INSERT + INSERT...SELECT
 *  staging pattern as the P&C claims & billing loader.
 *
 *  Run AFTER insurecompare_operational_ddl.sql.
 *
 *  Usage:
 *    sqlcmd -v SEED_DATA_DIR="C:\path\to\comparison-seed-data" \
 *           -i insurecompare_seed_data.sql
 */

USE [InsureCompare]
GO

SET NOCOUNT ON;
SET XACT_ABORT ON;

PRINT '================================================================';
PRINT ' InsureCompare — Loading seed data from CSV';
PRINT '================================================================';

-- ============================================================================
-- Staging tables
-- ============================================================================

CREATE TABLE #stg_customer (
    PARTY_KEY          INT,
    EMAIL              VARCHAR(100),
    FIRST_NAME         VARCHAR(40),
    LAST_NAME          VARCHAR(40),
    DATE_OF_BIRTH      VARCHAR(10),
    GENDER             CHAR(1),
    PHONE              VARCHAR(25),
    POSTCODE           VARCHAR(10),
    CITY               VARCHAR(40),
    AUTH_METHOD         VARCHAR(20),
    APP_PLATFORM       VARCHAR(10),
    MARKETING_CONSENT  CHAR(1),
    PUSH_ENABLED       CHAR(1),
    REGISTRATION_DATE  VARCHAR(10),
    LAST_LOGIN_DATE    VARCHAR(19),
    LOYALTY_TIER       VARCHAR(10),
    REFERRAL_CODE      VARCHAR(20),
    IS_PANDC_MATCH     CHAR(1)
);

CREATE TABLE #stg_provider (
    PROVIDER_KEY       INT,
    PROVIDER_CODE      VARCHAR(10),
    PROVIDER_NAME      VARCHAR(100),
    FCA_NUMBER         VARCHAR(15),
    PROVIDER_TYPE      VARCHAR(20),
    API_STATUS         VARCHAR(10),
    COMMISSION_RATE    DECIMAL(5,2),
    AVG_RESPONSE_MS    INT,
    PRODUCTS_OFFERED   VARCHAR(50),
    ONBOARDED_DATE     VARCHAR(10)
);

CREATE TABLE #stg_affiliate (
    AFFILIATE_KEY      INT,
    AFFILIATE_CODE     VARCHAR(20),
    AFFILIATE_NAME     VARCHAR(100),
    PARTNER_TYPE       VARCHAR(20),
    REVENUE_SHARE      DECIMAL(5,2),
    STATUS             VARCHAR(10),
    ONBOARDED_DATE     VARCHAR(10),
    WEBSITE_URL        VARCHAR(200)
);

CREATE TABLE #stg_session (
    SESSION_KEY        INT,
    CUSTOMER_IDX       INT,
    SESSION_ID         VARCHAR(36),
    SESSION_START      VARCHAR(19),
    SESSION_END        VARCHAR(19),
    DURATION_SECONDS   INT,
    DEVICE_TYPE        VARCHAR(10),
    BROWSER            VARCHAR(30),
    OS                 VARCHAR(20),
    SCREEN_RESOLUTION  VARCHAR(15),
    IP_COUNTRY         CHAR(2),
    LANDING_PAGE       VARCHAR(200),
    EXIT_PAGE          VARCHAR(200),
    PAGE_VIEWS         INT,
    EVENTS_FIRED       INT,
    QUOTE_STARTED      CHAR(1),
    QUOTE_COMPLETED    CHAR(1),
    PURCHASE_COMPLETED CHAR(1),
    UTM_SOURCE         VARCHAR(50),
    UTM_MEDIUM         VARCHAR(30),
    UTM_CAMPAIGN       VARCHAR(50)
);

CREATE TABLE #stg_quote_request (
    QUOTE_REQUEST_KEY  INT,
    CUSTOMER_IDX       INT,
    SESSION_KEY        VARCHAR(15),
    PRODUCT_LINE       VARCHAR(10),
    REQUEST_TIMESTAMP  VARCHAR(19),
    POSTCODE           VARCHAR(10),
    NUM_PROVIDERS      INT,
    NUM_QUOTES         INT,
    CHEAPEST_PREMIUM   VARCHAR(15),
    MEDIAN_PREMIUM     VARCHAR(15),
    MOST_EXPENSIVE     VARCHAR(15),
    REQUEST_STATUS     VARCHAR(15),
    DEVICE_TYPE        VARCHAR(10),
    REFERRAL_SOURCE    VARCHAR(20),
    AB_TEST_GROUP      VARCHAR(10)
);

CREATE TABLE #stg_quote (
    QUOTE_KEY          INT,
    QUOTE_REQUEST_KEY  INT,
    PROVIDER_KEY       INT,
    QUOTE_REFERENCE    VARCHAR(25),
    ANNUAL_PREMIUM     DECIMAL(10,2),
    MONTHLY_PREMIUM    DECIMAL(10,2),
    IPT_AMOUNT         DECIMAL(10,2),
    EXCESS_VOLUNTARY   DECIMAL(10,2),
    EXCESS_COMPULSORY  DECIMAL(10,2),
    COVER_LEVEL        VARCHAR(20),
    ADD_ONS            VARCHAR(200),
    PROVIDER_RANK      INT,
    RESPONSE_TIME_MS   INT,
    QUOTE_STATUS       VARCHAR(10),
    VALID_UNTIL        VARCHAR(10)
);

CREATE TABLE #stg_motor_risk (
    MOTOR_RISK_KEY     INT,
    QUOTE_REQUEST_KEY  INT,
    VRN                VARCHAR(10),
    MAKE               VARCHAR(30),
    MODEL              VARCHAR(40),
    YEAR               INT,
    ABI_GROUP          VARCHAR(10),
    FUEL_TYPE          VARCHAR(10),
    ANNUAL_MILEAGE     INT,
    OVERNIGHT_PARKING  VARCHAR(20),
    MODIFICATIONS      CHAR(1),
    NCB_YEARS          INT,
    LICENCE_TYPE       VARCHAR(20),
    CONVICTIONS        INT,
    CLAIMS_HISTORY     INT
);

CREATE TABLE #stg_home_risk (
    HOME_RISK_KEY      INT,
    QUOTE_REQUEST_KEY  INT,
    PROPERTY_TYPE      VARCHAR(20),
    YEAR_BUILT         INT,
    BEDROOMS           INT,
    REBUILD_VALUE      DECIMAL(12,2),
    CONTENTS_VALUE     DECIMAL(12,2),
    FLOOD_RISK         VARCHAR(5),
    SUBSIDENCE_HISTORY CHAR(1),
    ALARM_FITTED       CHAR(1),
    LOCKS_TYPE         VARCHAR(20),
    OCCUPANCY_TYPE     VARCHAR(20),
    CLAIMS_HISTORY     INT
);

CREATE TABLE #stg_conversion (
    CONVERSION_KEY     INT,
    QUOTE_KEY          INT,
    CUSTOMER_IDX       INT,
    PROVIDER_KEY       INT,
    CONVERSION_TS      VARCHAR(19),
    POLICY_REFERENCE   VARCHAR(25),
    ANNUAL_PREMIUM     DECIMAL(10,2),
    PAYMENT_METHOD     VARCHAR(15),
    COMMISSION_EARNED  DECIMAL(10,2),
    CASHBACK_AMOUNT    DECIMAL(10,2),
    IS_RENEWAL         CHAR(1),
    UTM_SOURCE         VARCHAR(50),
    UTM_MEDIUM         VARCHAR(30),
    UTM_CAMPAIGN       VARCHAR(50)
);

CREATE TABLE #stg_campaign (
    CAMPAIGN_KEY       INT,
    CAMPAIGN_CODE      VARCHAR(20),
    CAMPAIGN_NAME      VARCHAR(100),
    CAMPAIGN_TYPE      VARCHAR(20),
    CHANNEL            VARCHAR(20),
    START_DATE         VARCHAR(10),
    END_DATE           VARCHAR(10),
    BUDGET             DECIMAL(12,2),
    TARGET_SEGMENT     VARCHAR(30),
    STATUS             VARCHAR(10)
);

CREATE TABLE #stg_reward (
    REWARD_KEY         INT,
    CUSTOMER_IDX       INT,
    REWARD_TYPE        VARCHAR(20),
    AMOUNT             DECIMAL(10,2),
    CURRENCY           CHAR(3),
    STATUS             VARCHAR(10),
    EARNED_DATE        VARCHAR(10),
    PAID_DATE          VARCHAR(10),
    CONVERSION_KEY     VARCHAR(15),
    REFERRED_CUST_IDX  VARCHAR(15)
);

CREATE TABLE #stg_review (
    REVIEW_KEY         INT,
    CUSTOMER_IDX       INT,
    PROVIDER_KEY       INT,
    CONVERSION_KEY     INT,
    RATING             INT,
    REVIEW_TEXT        VARCHAR(1000),
    REVIEW_DATE        VARCHAR(10),
    VERIFIED_PURCHASE  CHAR(1),
    HELPFUL_VOTES      INT,
    REPORTED           CHAR(1)
);

-- ============================================================================
-- Bulk load CSVs
-- ============================================================================

PRINT 'Loading customer_seed.csv...';
BULK INSERT #stg_customer FROM '$(SEED_DATA_DIR)\customer_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading provider_seed.csv...';
BULK INSERT #stg_provider FROM '$(SEED_DATA_DIR)\provider_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading affiliate_seed.csv...';
BULK INSERT #stg_affiliate FROM '$(SEED_DATA_DIR)\affiliate_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading session_seed.csv...';
BULK INSERT #stg_session FROM '$(SEED_DATA_DIR)\session_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading quote_request_seed.csv...';
BULK INSERT #stg_quote_request FROM '$(SEED_DATA_DIR)\quote_request_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading quote_seed.csv...';
BULK INSERT #stg_quote FROM '$(SEED_DATA_DIR)\quote_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading motor_risk_seed.csv...';
BULK INSERT #stg_motor_risk FROM '$(SEED_DATA_DIR)\motor_risk_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading home_risk_seed.csv...';
BULK INSERT #stg_home_risk FROM '$(SEED_DATA_DIR)\home_risk_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading conversion_seed.csv...';
BULK INSERT #stg_conversion FROM '$(SEED_DATA_DIR)\conversion_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading campaign_seed.csv...';
BULK INSERT #stg_campaign FROM '$(SEED_DATA_DIR)\campaign_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading reward_seed.csv...';
BULK INSERT #stg_reward FROM '$(SEED_DATA_DIR)\reward_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

PRINT 'Loading review_seed.csv...';
BULK INSERT #stg_review FROM '$(SEED_DATA_DIR)\review_seed.csv'
WITH (FIRSTROW = 2, FIELDTERMINATOR = ',', ROWTERMINATOR = '\n', TABLOCK);

-- ============================================================================
-- DIM_PRODUCT_LINE — reference data
-- ============================================================================

PRINT 'Loading DIM_PRODUCT_LINE...';
INSERT INTO [dim].[DIM_PRODUCT_LINE] ([PRODUCT_LINE_CODE],[PRODUCT_LINE_DESC],[PRODUCT_CATEGORY])
VALUES
    ('MOT', 'Motor Insurance', 'PERSONAL'),
    ('HOM', 'Home Insurance', 'PERSONAL'),
    ('TRV', 'Travel Insurance', 'PERSONAL'),
    ('PET', 'Pet Insurance', 'PERSONAL');

-- ============================================================================
-- PANEL_PROVIDER
-- ============================================================================

PRINT 'Loading PANEL_PROVIDER (30 providers)...';
INSERT INTO [core].[PANEL_PROVIDER]
    ([PROVIDER_KEY],[PROVIDER_CODE],[PROVIDER_NAME],[FCA_NUMBER],[PROVIDER_TYPE],
     [API_STATUS],[COMMISSION_RATE],[AVG_RESPONSE_MS],[PRODUCTS_OFFERED],[ONBOARDED_DATE])
SELECT
    PROVIDER_KEY, PROVIDER_CODE, PROVIDER_NAME, FCA_NUMBER, PROVIDER_TYPE,
    API_STATUS, COMMISSION_RATE, AVG_RESPONSE_MS, PRODUCTS_OFFERED,
    CAST(ONBOARDED_DATE AS DATE)
FROM #stg_provider;

-- ============================================================================
-- AFFILIATE_PARTNER
-- ============================================================================

PRINT 'Loading AFFILIATE_PARTNER (25 affiliates)...';
INSERT INTO [core].[AFFILIATE_PARTNER]
    ([AFFILIATE_KEY],[AFFILIATE_CODE],[AFFILIATE_NAME],[PARTNER_TYPE],
     [REVENUE_SHARE],[STATUS],[ONBOARDED_DATE],[WEBSITE_URL])
SELECT
    AFFILIATE_KEY, AFFILIATE_CODE, AFFILIATE_NAME, PARTNER_TYPE,
    REVENUE_SHARE, STATUS, CAST(ONBOARDED_DATE AS DATE), WEBSITE_URL
FROM #stg_affiliate;

-- ============================================================================
-- CUSTOMER_PROFILE (15,000 customers — IDENTITY INSERT)
-- ============================================================================

PRINT 'Loading CUSTOMER_PROFILE (15,000 customers)...';
SET IDENTITY_INSERT [core].[CUSTOMER_PROFILE] ON;

INSERT INTO [core].[CUSTOMER_PROFILE]
    ([CUSTOMER_KEY],[PARTY_KEY],[EMAIL],[FIRST_NAME],[LAST_NAME],[DATE_OF_BIRTH],
     [GENDER],[PHONE],[POSTCODE],[CITY],[AUTH_METHOD],[APP_PLATFORM],
     [MARKETING_CONSENT],[PUSH_ENABLED],[REGISTRATION_DATE],[LAST_LOGIN_DATE],
     [LOYALTY_TIER],[REFERRAL_CODE],[IS_PANDC_MATCH])
SELECT
    ROW_NUMBER() OVER (ORDER BY PARTY_KEY),
    PARTY_KEY, EMAIL, FIRST_NAME, LAST_NAME,
    CAST(DATE_OF_BIRTH AS DATE), GENDER, PHONE, POSTCODE, CITY,
    AUTH_METHOD, APP_PLATFORM, MARKETING_CONSENT, PUSH_ENABLED,
    CAST(REGISTRATION_DATE AS DATE),
    CAST(NULLIF(LAST_LOGIN_DATE, '') AS DATETIME),
    LOYALTY_TIER, REFERRAL_CODE, IS_PANDC_MATCH
FROM #stg_customer;

SET IDENTITY_INSERT [core].[CUSTOMER_PROFILE] OFF;

-- ============================================================================
-- CAMPAIGN
-- ============================================================================

PRINT 'Loading CAMPAIGN (40 campaigns)...';
INSERT INTO [campaign].[CAMPAIGN]
    ([CAMPAIGN_KEY],[CAMPAIGN_CODE],[CAMPAIGN_NAME],[CAMPAIGN_TYPE],
     [CHANNEL],[START_DATE],[END_DATE],[BUDGET],[TARGET_SEGMENT],[STATUS])
SELECT
    CAMPAIGN_KEY, CAMPAIGN_CODE, CAMPAIGN_NAME, CAMPAIGN_TYPE,
    CHANNEL, CAST(START_DATE AS DATE), CAST(END_DATE AS DATE),
    BUDGET, TARGET_SEGMENT, STATUS
FROM #stg_campaign;

-- ============================================================================
-- DIGITAL_SESSION (50,000 sessions)
-- ============================================================================

PRINT 'Loading DIGITAL_SESSION (50,000 sessions)...';
SET IDENTITY_INSERT [digital].[DIGITAL_SESSION] ON;

INSERT INTO [digital].[DIGITAL_SESSION]
    ([SESSION_KEY],[CUSTOMER_KEY],[SESSION_ID],[SESSION_START],[SESSION_END],
     [DURATION_SECONDS],[DEVICE_TYPE],[BROWSER],[OS],[SCREEN_RESOLUTION],
     [IP_COUNTRY],[LANDING_PAGE],[EXIT_PAGE],[PAGE_VIEWS],[EVENTS_FIRED],
     [QUOTE_STARTED],[QUOTE_COMPLETED],[PURCHASE_COMPLETED],
     [UTM_SOURCE],[UTM_MEDIUM],[UTM_CAMPAIGN])
SELECT
    s.SESSION_KEY,
    cp.CUSTOMER_KEY,
    s.SESSION_ID,
    CAST(s.SESSION_START AS DATETIME),
    CAST(s.SESSION_END AS DATETIME),
    s.DURATION_SECONDS, s.DEVICE_TYPE, s.BROWSER, s.OS, s.SCREEN_RESOLUTION,
    s.IP_COUNTRY, s.LANDING_PAGE, s.EXIT_PAGE, s.PAGE_VIEWS, s.EVENTS_FIRED,
    s.QUOTE_STARTED, s.QUOTE_COMPLETED, s.PURCHASE_COMPLETED,
    s.UTM_SOURCE, s.UTM_MEDIUM, s.UTM_CAMPAIGN
FROM #stg_session s
LEFT JOIN [core].[CUSTOMER_PROFILE] cp ON cp.CUSTOMER_KEY = s.CUSTOMER_IDX + 1;

SET IDENTITY_INSERT [digital].[DIGITAL_SESSION] OFF;

-- ============================================================================
-- QUOTE_REQUEST (45,000+ requests)
-- ============================================================================

PRINT 'Loading QUOTE_REQUEST...';
SET IDENTITY_INSERT [quote].[QUOTE_REQUEST] ON;

INSERT INTO [quote].[QUOTE_REQUEST]
    ([QUOTE_REQUEST_KEY],[CUSTOMER_KEY],[SESSION_KEY],[PRODUCT_LINE],
     [REQUEST_TIMESTAMP],[POSTCODE],[NUM_PROVIDERS_CALLED],[NUM_QUOTES_RETURNED],
     [CHEAPEST_PREMIUM],[MEDIAN_PREMIUM],[MOST_EXPENSIVE],
     [REQUEST_STATUS],[DEVICE_TYPE],[REFERRAL_SOURCE],[AB_TEST_GROUP])
SELECT
    qr.QUOTE_REQUEST_KEY,
    cp.CUSTOMER_KEY,
    CASE WHEN qr.SESSION_KEY = '' THEN NULL
         ELSE CAST(qr.SESSION_KEY AS INT) END,
    qr.PRODUCT_LINE,
    CAST(qr.REQUEST_TIMESTAMP AS DATETIME),
    qr.POSTCODE,
    qr.NUM_PROVIDERS, qr.NUM_QUOTES,
    CASE WHEN qr.CHEAPEST_PREMIUM = '' THEN NULL
         ELSE CAST(qr.CHEAPEST_PREMIUM AS DECIMAL(10,2)) END,
    CASE WHEN qr.MEDIAN_PREMIUM = '' THEN NULL
         ELSE CAST(qr.MEDIAN_PREMIUM AS DECIMAL(10,2)) END,
    CASE WHEN qr.MOST_EXPENSIVE = '' THEN NULL
         ELSE CAST(qr.MOST_EXPENSIVE AS DECIMAL(10,2)) END,
    qr.REQUEST_STATUS, qr.DEVICE_TYPE, qr.REFERRAL_SOURCE, qr.AB_TEST_GROUP
FROM #stg_quote_request qr
LEFT JOIN [core].[CUSTOMER_PROFILE] cp ON cp.CUSTOMER_KEY = qr.CUSTOMER_IDX + 1;

SET IDENTITY_INSERT [quote].[QUOTE_REQUEST] OFF;

-- ============================================================================
-- QUOTE (200,000 individual quotes)
-- ============================================================================

PRINT 'Loading QUOTE (200,000 quotes)...';
SET IDENTITY_INSERT [quote].[QUOTE] ON;

INSERT INTO [quote].[QUOTE]
    ([QUOTE_KEY],[QUOTE_REQUEST_KEY],[PROVIDER_KEY],[QUOTE_REFERENCE],
     [ANNUAL_PREMIUM],[MONTHLY_PREMIUM],[IPT_AMOUNT],[EXCESS_VOLUNTARY],
     [EXCESS_COMPULSORY],[COVER_LEVEL],[ADD_ONS],[PROVIDER_RANK],
     [RESPONSE_TIME_MS],[QUOTE_STATUS],[VALID_UNTIL])
SELECT
    QUOTE_KEY, QUOTE_REQUEST_KEY, PROVIDER_KEY, QUOTE_REFERENCE,
    ANNUAL_PREMIUM, MONTHLY_PREMIUM, IPT_AMOUNT, EXCESS_VOLUNTARY,
    EXCESS_COMPULSORY, COVER_LEVEL, ADD_ONS, PROVIDER_RANK,
    RESPONSE_TIME_MS, QUOTE_STATUS, CAST(VALID_UNTIL AS DATE)
FROM #stg_quote;

SET IDENTITY_INSERT [quote].[QUOTE] OFF;

-- ============================================================================
-- MOTOR_RISK
-- ============================================================================

PRINT 'Loading MOTOR_RISK (20,000+ risks)...';
SET IDENTITY_INSERT [quote].[MOTOR_RISK] ON;

INSERT INTO [quote].[MOTOR_RISK]
    ([MOTOR_RISK_KEY],[QUOTE_REQUEST_KEY],[VRN],[MAKE],[MODEL],[YEAR],
     [ABI_GROUP],[FUEL_TYPE],[ANNUAL_MILEAGE],[OVERNIGHT_PARKING],
     [MODIFICATIONS],[NCB_YEARS],[LICENCE_TYPE],[CONVICTIONS],[CLAIMS_HISTORY])
SELECT
    MOTOR_RISK_KEY, QUOTE_REQUEST_KEY, VRN, MAKE, MODEL, YEAR,
    ABI_GROUP, FUEL_TYPE, ANNUAL_MILEAGE, OVERNIGHT_PARKING,
    MODIFICATIONS, NCB_YEARS, LICENCE_TYPE, CONVICTIONS, CLAIMS_HISTORY
FROM #stg_motor_risk;

SET IDENTITY_INSERT [quote].[MOTOR_RISK] OFF;

-- ============================================================================
-- HOME_RISK
-- ============================================================================

PRINT 'Loading HOME_RISK (13,000+ risks)...';
SET IDENTITY_INSERT [quote].[HOME_RISK] ON;

INSERT INTO [quote].[HOME_RISK]
    ([HOME_RISK_KEY],[QUOTE_REQUEST_KEY],[PROPERTY_TYPE],[YEAR_BUILT],
     [BEDROOMS],[REBUILD_VALUE],[CONTENTS_VALUE],[FLOOD_RISK],
     [SUBSIDENCE_HISTORY],[ALARM_FITTED],[LOCKS_TYPE],[OCCUPANCY_TYPE],
     [CLAIMS_HISTORY])
SELECT
    HOME_RISK_KEY, QUOTE_REQUEST_KEY, PROPERTY_TYPE, YEAR_BUILT,
    BEDROOMS, REBUILD_VALUE, CONTENTS_VALUE, FLOOD_RISK,
    SUBSIDENCE_HISTORY, ALARM_FITTED, LOCKS_TYPE, OCCUPANCY_TYPE,
    CLAIMS_HISTORY
FROM #stg_home_risk;

SET IDENTITY_INSERT [quote].[HOME_RISK] OFF;

-- ============================================================================
-- CONVERSION
-- ============================================================================

PRINT 'Loading CONVERSION (2,000+ conversions)...';
SET IDENTITY_INSERT [convert].[CONVERSION] ON;

INSERT INTO [convert].[CONVERSION]
    ([CONVERSION_KEY],[QUOTE_KEY],[CUSTOMER_KEY],[PROVIDER_KEY],
     [CONVERSION_TIMESTAMP],[POLICY_REFERENCE],[ANNUAL_PREMIUM],
     [PAYMENT_METHOD],[COMMISSION_EARNED],[CASHBACK_AMOUNT],
     [IS_RENEWAL],[UTM_SOURCE],[UTM_MEDIUM],[UTM_CAMPAIGN])
SELECT
    c.CONVERSION_KEY,
    c.QUOTE_KEY,
    cp.CUSTOMER_KEY,
    c.PROVIDER_KEY,
    CAST(c.CONVERSION_TS AS DATETIME),
    c.POLICY_REFERENCE,
    c.ANNUAL_PREMIUM,
    c.PAYMENT_METHOD,
    c.COMMISSION_EARNED,
    c.CASHBACK_AMOUNT,
    c.IS_RENEWAL,
    c.UTM_SOURCE, c.UTM_MEDIUM, c.UTM_CAMPAIGN
FROM #stg_conversion c
LEFT JOIN [core].[CUSTOMER_PROFILE] cp ON cp.CUSTOMER_KEY = c.CUSTOMER_IDX + 1;

SET IDENTITY_INSERT [convert].[CONVERSION] OFF;

-- ============================================================================
-- REWARD
-- ============================================================================

PRINT 'Loading REWARD (4,500+ rewards)...';
SET IDENTITY_INSERT [convert].[REWARD] ON;

INSERT INTO [convert].[REWARD]
    ([REWARD_KEY],[CUSTOMER_KEY],[REWARD_TYPE],[AMOUNT],[CURRENCY],
     [STATUS],[EARNED_DATE],[PAID_DATE],[CONVERSION_KEY])
SELECT
    r.REWARD_KEY,
    cp.CUSTOMER_KEY,
    r.REWARD_TYPE, r.AMOUNT, r.CURRENCY, r.STATUS,
    CAST(r.EARNED_DATE AS DATE),
    CAST(NULLIF(r.PAID_DATE, '') AS DATE),
    CASE WHEN r.CONVERSION_KEY = '' THEN NULL
         ELSE CAST(r.CONVERSION_KEY AS INT) END
FROM #stg_reward r
LEFT JOIN [core].[CUSTOMER_PROFILE] cp ON cp.CUSTOMER_KEY = r.CUSTOMER_IDX + 1;

SET IDENTITY_INSERT [convert].[REWARD] OFF;

-- ============================================================================
-- CUSTOMER_REVIEW
-- ============================================================================

PRINT 'Loading CUSTOMER_REVIEW (2,000+ reviews)...';
SET IDENTITY_INSERT [convert].[CUSTOMER_REVIEW] ON;

INSERT INTO [convert].[CUSTOMER_REVIEW]
    ([REVIEW_KEY],[CUSTOMER_KEY],[PROVIDER_KEY],[CONVERSION_KEY],
     [RATING],[REVIEW_TEXT],[REVIEW_DATE],[VERIFIED_PURCHASE],
     [HELPFUL_VOTES],[REPORTED])
SELECT
    rv.REVIEW_KEY,
    cp.CUSTOMER_KEY,
    rv.PROVIDER_KEY,
    rv.CONVERSION_KEY,
    rv.RATING, rv.REVIEW_TEXT,
    CAST(rv.REVIEW_DATE AS DATE),
    rv.VERIFIED_PURCHASE, rv.HELPFUL_VOTES, rv.REPORTED
FROM #stg_review rv
LEFT JOIN [core].[CUSTOMER_PROFILE] cp ON cp.CUSTOMER_KEY = rv.CUSTOMER_IDX + 1;

SET IDENTITY_INSERT [convert].[CUSTOMER_REVIEW] OFF;

-- ============================================================================
-- Clean up
-- ============================================================================

DROP TABLE #stg_customer;
DROP TABLE #stg_provider;
DROP TABLE #stg_affiliate;
DROP TABLE #stg_session;
DROP TABLE #stg_quote_request;
DROP TABLE #stg_quote;
DROP TABLE #stg_motor_risk;
DROP TABLE #stg_home_risk;
DROP TABLE #stg_conversion;
DROP TABLE #stg_campaign;
DROP TABLE #stg_reward;
DROP TABLE #stg_review;

PRINT '================================================================';
PRINT ' InsureCompare seed data loaded successfully.';
PRINT '  Customers:       15,000 (2,100 P&C overlap)';
PRINT '  Panel providers: 30';
PRINT '  Affiliates:      25';
PRINT '  Sessions:        50,000';
PRINT '  Quote requests:  45,000+';
PRINT '  Quotes:          200,000';
PRINT '  Conversions:     2,000+';
PRINT '  Rewards:         4,500+';
PRINT '  Reviews:         2,000+';
PRINT '================================================================';
GO
