/*
 *  insurecompare_operational_ddl.sql
 *
 *  SQL Server 2019 operational database for InsureCompare — the digital
 *  insurance comparison platform acquired by the P&C insurer group.
 *
 *  Schemas:
 *    [core]     — customer profiles, panel providers, affiliates
 *    [quote]    — quote requests, individual quotes, motor/home risk data
 *    [convert]  — conversions (policy binds), rewards, reviews
 *    [digital]  — sessions, page events, campaign responses
 *    [campaign] — marketing campaigns
 *    [dim]      — shared dimensions (product line, date)
 */

USE [InsureCompare]
GO

-- ============================================================================
-- Schema creation
-- ============================================================================

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'core')     EXEC('CREATE SCHEMA [core]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'quote')    EXEC('CREATE SCHEMA [quote]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'convert')  EXEC('CREATE SCHEMA [convert]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'digital')  EXEC('CREATE SCHEMA [digital]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'campaign') EXEC('CREATE SCHEMA [campaign]');
IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dim')      EXEC('CREATE SCHEMA [dim]');
GO

-- ============================================================================
-- DIM_PRODUCT_LINE (shared with P&C estate — same codes)
-- ============================================================================

CREATE TABLE [dim].[DIM_PRODUCT_LINE] (
    [PRODUCT_LINE_CODE]   VARCHAR(10)   NOT NULL,
    [PRODUCT_LINE_DESC]   VARCHAR(50)   NOT NULL,
    [PRODUCT_CATEGORY]    VARCHAR(20)   NOT NULL,
    CONSTRAINT [PK_DIM_PRODUCT_LINE] PRIMARY KEY CLUSTERED ([PRODUCT_LINE_CODE])
)
GO

-- ============================================================================
-- DIM_DATE
-- ============================================================================

CREATE TABLE [dim].[DIM_DATE] (
    [DATE_KEY]       INT          NOT NULL,
    [CALENDAR_DATE]  DATE         NOT NULL,
    [DAY_OF_WEEK]    VARCHAR(10)  NOT NULL,
    [DAY_OF_MONTH]   INT          NOT NULL,
    [MONTH_NUM]      INT          NOT NULL,
    [MONTH_NAME]     VARCHAR(15)  NOT NULL,
    [QUARTER]        INT          NOT NULL,
    [YEAR]           INT          NOT NULL,
    [IS_WEEKEND]     CHAR(1)      NOT NULL DEFAULT 'N',
    [IS_UK_HOLIDAY]  CHAR(1)      NOT NULL DEFAULT 'N',
    CONSTRAINT [PK_DIM_DATE] PRIMARY KEY CLUSTERED ([DATE_KEY])
)
GO

-- ============================================================================
-- CORE schema — customers, providers, affiliates
-- ============================================================================

CREATE TABLE [core].[CUSTOMER_PROFILE] (
    [CUSTOMER_KEY]        INT           NOT NULL IDENTITY(1,1),
    [PARTY_KEY]           INT           NOT NULL,
    [EMAIL]               VARCHAR(100)  NOT NULL,
    [FIRST_NAME]          VARCHAR(40)   NOT NULL,
    [LAST_NAME]           VARCHAR(40)   NOT NULL,
    [DATE_OF_BIRTH]       DATE          NOT NULL,
    [GENDER]              CHAR(1)       NULL,
    [PHONE]               VARCHAR(25)   NULL,
    [POSTCODE]            VARCHAR(10)   NOT NULL,
    [CITY]                VARCHAR(40)   NULL,
    [AUTH_METHOD]          VARCHAR(20)   NOT NULL DEFAULT 'EMAIL',
    [APP_PLATFORM]        VARCHAR(10)   NOT NULL DEFAULT 'WEB',
    [MARKETING_CONSENT]   CHAR(1)       NOT NULL DEFAULT 'Y',
    [PUSH_ENABLED]        CHAR(1)       NOT NULL DEFAULT 'N',
    [REGISTRATION_DATE]   DATE          NOT NULL,
    [LAST_LOGIN_DATE]     DATETIME      NULL,
    [LOYALTY_TIER]        VARCHAR(10)   NOT NULL DEFAULT 'BRONZE',
    [REFERRAL_CODE]       VARCHAR(20)   NULL,
    [IS_PANDC_MATCH]      CHAR(1)       NOT NULL DEFAULT 'N',
    CONSTRAINT [PK_CUSTOMER_PROFILE] PRIMARY KEY CLUSTERED ([CUSTOMER_KEY]),
    CONSTRAINT [UQ_CUSTOMER_PARTY_KEY] UNIQUE ([PARTY_KEY]),
    CONSTRAINT [UQ_CUSTOMER_EMAIL] UNIQUE ([EMAIL])
)
GO

CREATE TABLE [core].[PANEL_PROVIDER] (
    [PROVIDER_KEY]        INT           NOT NULL,
    [PROVIDER_CODE]       VARCHAR(10)   NOT NULL,
    [PROVIDER_NAME]       VARCHAR(100)  NOT NULL,
    [FCA_NUMBER]          VARCHAR(15)   NOT NULL,
    [PROVIDER_TYPE]       VARCHAR(20)   NOT NULL,
    [API_STATUS]          VARCHAR(10)   NOT NULL DEFAULT 'LIVE',
    [COMMISSION_RATE]     DECIMAL(5,2)  NOT NULL,
    [AVG_RESPONSE_MS]     INT           NULL,
    [PRODUCTS_OFFERED]    VARCHAR(50)   NOT NULL,
    [ONBOARDED_DATE]      DATE          NOT NULL,
    CONSTRAINT [PK_PANEL_PROVIDER] PRIMARY KEY CLUSTERED ([PROVIDER_KEY])
)
GO

CREATE TABLE [core].[AFFILIATE_PARTNER] (
    [AFFILIATE_KEY]       INT           NOT NULL,
    [AFFILIATE_CODE]      VARCHAR(20)   NOT NULL,
    [AFFILIATE_NAME]      VARCHAR(100)  NOT NULL,
    [PARTNER_TYPE]        VARCHAR(20)   NOT NULL,
    [REVENUE_SHARE]       DECIMAL(5,2)  NOT NULL,
    [STATUS]              VARCHAR(10)   NOT NULL DEFAULT 'ACTIVE',
    [ONBOARDED_DATE]      DATE          NOT NULL,
    [WEBSITE_URL]         VARCHAR(200)  NULL,
    CONSTRAINT [PK_AFFILIATE_PARTNER] PRIMARY KEY CLUSTERED ([AFFILIATE_KEY])
)
GO

-- ============================================================================
-- DIGITAL schema — sessions and events
-- ============================================================================

CREATE TABLE [digital].[DIGITAL_SESSION] (
    [SESSION_KEY]          INT           NOT NULL IDENTITY(1,1),
    [CUSTOMER_KEY]         INT           NULL,
    [SESSION_ID]           VARCHAR(36)   NOT NULL,
    [SESSION_START]        DATETIME      NOT NULL,
    [SESSION_END]          DATETIME      NULL,
    [DURATION_SECONDS]     INT           NULL,
    [DEVICE_TYPE]          VARCHAR(10)   NOT NULL,
    [BROWSER]              VARCHAR(30)   NULL,
    [OS]                   VARCHAR(20)   NULL,
    [SCREEN_RESOLUTION]    VARCHAR(15)   NULL,
    [IP_COUNTRY]           CHAR(2)       NOT NULL DEFAULT 'GB',
    [LANDING_PAGE]         VARCHAR(200)  NULL,
    [EXIT_PAGE]            VARCHAR(200)  NULL,
    [PAGE_VIEWS]           INT           NOT NULL DEFAULT 0,
    [EVENTS_FIRED]         INT           NOT NULL DEFAULT 0,
    [QUOTE_STARTED]        CHAR(1)       NOT NULL DEFAULT 'N',
    [QUOTE_COMPLETED]      CHAR(1)       NOT NULL DEFAULT 'N',
    [PURCHASE_COMPLETED]   CHAR(1)       NOT NULL DEFAULT 'N',
    [UTM_SOURCE]           VARCHAR(50)   NULL,
    [UTM_MEDIUM]           VARCHAR(30)   NULL,
    [UTM_CAMPAIGN]         VARCHAR(50)   NULL,
    CONSTRAINT [PK_DIGITAL_SESSION] PRIMARY KEY CLUSTERED ([SESSION_KEY]),
    CONSTRAINT [FK_SESSION_CUSTOMER] FOREIGN KEY ([CUSTOMER_KEY])
        REFERENCES [core].[CUSTOMER_PROFILE] ([CUSTOMER_KEY])
)
GO

CREATE TABLE [digital].[PAGE_EVENT] (
    [EVENT_KEY]            BIGINT        NOT NULL IDENTITY(1,1),
    [SESSION_KEY]          INT           NOT NULL,
    [EVENT_TIMESTAMP]      DATETIME      NOT NULL,
    [EVENT_TYPE]           VARCHAR(30)   NOT NULL,
    [PAGE_PATH]            VARCHAR(200)  NULL,
    [ELEMENT_ID]           VARCHAR(50)   NULL,
    [EVENT_DATA]           VARCHAR(500)  NULL,
    CONSTRAINT [PK_PAGE_EVENT] PRIMARY KEY CLUSTERED ([EVENT_KEY]),
    CONSTRAINT [FK_EVENT_SESSION] FOREIGN KEY ([SESSION_KEY])
        REFERENCES [digital].[DIGITAL_SESSION] ([SESSION_KEY])
)
GO

-- ============================================================================
-- QUOTE schema — quote requests, individual quotes, risk data
-- ============================================================================

CREATE TABLE [quote].[QUOTE_REQUEST] (
    [QUOTE_REQUEST_KEY]     INT           NOT NULL IDENTITY(1,1),
    [CUSTOMER_KEY]          INT           NOT NULL,
    [SESSION_KEY]           INT           NULL,
    [PRODUCT_LINE]          VARCHAR(10)   NOT NULL,
    [REQUEST_TIMESTAMP]     DATETIME      NOT NULL,
    [POSTCODE]              VARCHAR(10)   NOT NULL,
    [NUM_PROVIDERS_CALLED]  INT           NOT NULL DEFAULT 0,
    [NUM_QUOTES_RETURNED]   INT           NOT NULL DEFAULT 0,
    [CHEAPEST_PREMIUM]      DECIMAL(10,2) NULL,
    [MEDIAN_PREMIUM]        DECIMAL(10,2) NULL,
    [MOST_EXPENSIVE]        DECIMAL(10,2) NULL,
    [REQUEST_STATUS]        VARCHAR(15)   NOT NULL DEFAULT 'COMPLETED',
    [DEVICE_TYPE]           VARCHAR(10)   NULL,
    [REFERRAL_SOURCE]       VARCHAR(20)   NULL,
    [AB_TEST_GROUP]         VARCHAR(10)   NULL,
    CONSTRAINT [PK_QUOTE_REQUEST] PRIMARY KEY CLUSTERED ([QUOTE_REQUEST_KEY]),
    CONSTRAINT [FK_QREQ_CUSTOMER] FOREIGN KEY ([CUSTOMER_KEY])
        REFERENCES [core].[CUSTOMER_PROFILE] ([CUSTOMER_KEY]),
    CONSTRAINT [FK_QREQ_SESSION] FOREIGN KEY ([SESSION_KEY])
        REFERENCES [digital].[DIGITAL_SESSION] ([SESSION_KEY])
)
GO

CREATE TABLE [quote].[QUOTE] (
    [QUOTE_KEY]             INT           NOT NULL IDENTITY(1,1),
    [QUOTE_REQUEST_KEY]     INT           NOT NULL,
    [PROVIDER_KEY]          INT           NOT NULL,
    [QUOTE_REFERENCE]       VARCHAR(25)   NULL,
    [ANNUAL_PREMIUM]        DECIMAL(10,2) NULL,
    [MONTHLY_PREMIUM]       DECIMAL(10,2) NULL,
    [IPT_AMOUNT]            DECIMAL(10,2) NULL,
    [EXCESS_VOLUNTARY]      DECIMAL(10,2) NULL DEFAULT 0,
    [EXCESS_COMPULSORY]     DECIMAL(10,2) NULL,
    [COVER_LEVEL]           VARCHAR(20)   NULL,
    [ADD_ONS]               VARCHAR(200)  NULL,
    [PROVIDER_RANK]         INT           NULL,
    [RESPONSE_TIME_MS]      INT           NULL,
    [QUOTE_STATUS]          VARCHAR(10)   NOT NULL DEFAULT 'QUOTED',
    [VALID_UNTIL]           DATE          NULL,
    CONSTRAINT [PK_QUOTE] PRIMARY KEY CLUSTERED ([QUOTE_KEY]),
    CONSTRAINT [FK_QUOTE_REQUEST] FOREIGN KEY ([QUOTE_REQUEST_KEY])
        REFERENCES [quote].[QUOTE_REQUEST] ([QUOTE_REQUEST_KEY]),
    CONSTRAINT [FK_QUOTE_PROVIDER] FOREIGN KEY ([PROVIDER_KEY])
        REFERENCES [core].[PANEL_PROVIDER] ([PROVIDER_KEY])
)
GO

CREATE TABLE [quote].[MOTOR_RISK] (
    [MOTOR_RISK_KEY]       INT           NOT NULL IDENTITY(1,1),
    [QUOTE_REQUEST_KEY]    INT           NOT NULL,
    [VRN]                  VARCHAR(10)   NULL,
    [MAKE]                 VARCHAR(30)   NULL,
    [MODEL]                VARCHAR(40)   NULL,
    [YEAR]                 INT           NULL,
    [ABI_GROUP]            VARCHAR(10)   NULL,
    [FUEL_TYPE]            VARCHAR(10)   NULL,
    [ANNUAL_MILEAGE]       INT           NULL,
    [OVERNIGHT_PARKING]    VARCHAR(20)   NULL,
    [MODIFICATIONS]        CHAR(1)       NOT NULL DEFAULT 'N',
    [NCB_YEARS]            INT           NOT NULL DEFAULT 0,
    [LICENCE_TYPE]         VARCHAR(20)   NOT NULL DEFAULT 'FULL_UK',
    [CONVICTIONS]          INT           NOT NULL DEFAULT 0,
    [CLAIMS_HISTORY]       INT           NOT NULL DEFAULT 0,
    CONSTRAINT [PK_MOTOR_RISK] PRIMARY KEY CLUSTERED ([MOTOR_RISK_KEY]),
    CONSTRAINT [FK_MRISK_QREQ] FOREIGN KEY ([QUOTE_REQUEST_KEY])
        REFERENCES [quote].[QUOTE_REQUEST] ([QUOTE_REQUEST_KEY])
)
GO

CREATE TABLE [quote].[HOME_RISK] (
    [HOME_RISK_KEY]        INT           NOT NULL IDENTITY(1,1),
    [QUOTE_REQUEST_KEY]    INT           NOT NULL,
    [PROPERTY_TYPE]        VARCHAR(20)   NULL,
    [YEAR_BUILT]           INT           NULL,
    [BEDROOMS]             INT           NULL,
    [REBUILD_VALUE]        DECIMAL(12,2) NULL,
    [CONTENTS_VALUE]       DECIMAL(12,2) NULL,
    [FLOOD_RISK]           VARCHAR(5)    NULL,
    [SUBSIDENCE_HISTORY]   CHAR(1)       NOT NULL DEFAULT 'N',
    [ALARM_FITTED]         CHAR(1)       NOT NULL DEFAULT 'N',
    [LOCKS_TYPE]           VARCHAR(20)   NOT NULL DEFAULT 'STANDARD',
    [OCCUPANCY_TYPE]       VARCHAR(20)   NOT NULL DEFAULT 'OWNER',
    [CLAIMS_HISTORY]       INT           NOT NULL DEFAULT 0,
    CONSTRAINT [PK_HOME_RISK] PRIMARY KEY CLUSTERED ([HOME_RISK_KEY]),
    CONSTRAINT [FK_HRISK_QREQ] FOREIGN KEY ([QUOTE_REQUEST_KEY])
        REFERENCES [quote].[QUOTE_REQUEST] ([QUOTE_REQUEST_KEY])
)
GO

-- ============================================================================
-- CONVERT schema — conversions, rewards, reviews
-- ============================================================================

CREATE TABLE [convert].[CONVERSION] (
    [CONVERSION_KEY]       INT           NOT NULL IDENTITY(1,1),
    [QUOTE_KEY]            INT           NOT NULL,
    [CUSTOMER_KEY]         INT           NOT NULL,
    [PROVIDER_KEY]         INT           NOT NULL,
    [CONVERSION_TIMESTAMP] DATETIME      NOT NULL,
    [POLICY_REFERENCE]     VARCHAR(25)   NULL,
    [ANNUAL_PREMIUM]       DECIMAL(10,2) NOT NULL,
    [PAYMENT_METHOD]       VARCHAR(15)   NOT NULL,
    [COMMISSION_EARNED]    DECIMAL(10,2) NOT NULL DEFAULT 0,
    [CASHBACK_AMOUNT]      DECIMAL(10,2) NOT NULL DEFAULT 0,
    [IS_RENEWAL]           CHAR(1)       NOT NULL DEFAULT 'N',
    [UTM_SOURCE]           VARCHAR(50)   NULL,
    [UTM_MEDIUM]           VARCHAR(30)   NULL,
    [UTM_CAMPAIGN]         VARCHAR(50)   NULL,
    CONSTRAINT [PK_CONVERSION] PRIMARY KEY CLUSTERED ([CONVERSION_KEY]),
    CONSTRAINT [FK_CONV_QUOTE] FOREIGN KEY ([QUOTE_KEY])
        REFERENCES [quote].[QUOTE] ([QUOTE_KEY]),
    CONSTRAINT [FK_CONV_CUSTOMER] FOREIGN KEY ([CUSTOMER_KEY])
        REFERENCES [core].[CUSTOMER_PROFILE] ([CUSTOMER_KEY]),
    CONSTRAINT [FK_CONV_PROVIDER] FOREIGN KEY ([PROVIDER_KEY])
        REFERENCES [core].[PANEL_PROVIDER] ([PROVIDER_KEY])
)
GO

CREATE TABLE [convert].[REWARD] (
    [REWARD_KEY]            INT           NOT NULL IDENTITY(1,1),
    [CUSTOMER_KEY]          INT           NOT NULL,
    [REWARD_TYPE]           VARCHAR(20)   NOT NULL,
    [AMOUNT]                DECIMAL(10,2) NOT NULL,
    [CURRENCY]              CHAR(3)       NOT NULL DEFAULT 'GBP',
    [STATUS]                VARCHAR(10)   NOT NULL DEFAULT 'PENDING',
    [EARNED_DATE]           DATE          NOT NULL,
    [PAID_DATE]             DATE          NULL,
    [CONVERSION_KEY]        INT           NULL,
    [REFERRED_CUSTOMER_KEY] INT           NULL,
    CONSTRAINT [PK_REWARD] PRIMARY KEY CLUSTERED ([REWARD_KEY]),
    CONSTRAINT [FK_REWARD_CUSTOMER] FOREIGN KEY ([CUSTOMER_KEY])
        REFERENCES [core].[CUSTOMER_PROFILE] ([CUSTOMER_KEY]),
    CONSTRAINT [FK_REWARD_CONVERSION] FOREIGN KEY ([CONVERSION_KEY])
        REFERENCES [convert].[CONVERSION] ([CONVERSION_KEY])
)
GO

CREATE TABLE [convert].[CUSTOMER_REVIEW] (
    [REVIEW_KEY]           INT            NOT NULL IDENTITY(1,1),
    [CUSTOMER_KEY]         INT            NOT NULL,
    [PROVIDER_KEY]         INT            NOT NULL,
    [CONVERSION_KEY]       INT            NULL,
    [RATING]               INT            NOT NULL,
    [REVIEW_TEXT]          VARCHAR(1000)  NULL,
    [REVIEW_DATE]          DATE           NOT NULL,
    [VERIFIED_PURCHASE]    CHAR(1)        NOT NULL DEFAULT 'N',
    [HELPFUL_VOTES]        INT            NOT NULL DEFAULT 0,
    [REPORTED]             CHAR(1)        NOT NULL DEFAULT 'N',
    CONSTRAINT [PK_CUSTOMER_REVIEW] PRIMARY KEY CLUSTERED ([REVIEW_KEY]),
    CONSTRAINT [FK_REVIEW_CUSTOMER] FOREIGN KEY ([CUSTOMER_KEY])
        REFERENCES [core].[CUSTOMER_PROFILE] ([CUSTOMER_KEY]),
    CONSTRAINT [FK_REVIEW_PROVIDER] FOREIGN KEY ([PROVIDER_KEY])
        REFERENCES [core].[PANEL_PROVIDER] ([PROVIDER_KEY]),
    CONSTRAINT [CK_REVIEW_RATING] CHECK ([RATING] BETWEEN 1 AND 5)
)
GO

-- ============================================================================
-- CAMPAIGN schema — marketing campaigns and responses
-- ============================================================================

CREATE TABLE [campaign].[CAMPAIGN] (
    [CAMPAIGN_KEY]         INT           NOT NULL,
    [CAMPAIGN_CODE]        VARCHAR(20)   NOT NULL,
    [CAMPAIGN_NAME]        VARCHAR(100)  NOT NULL,
    [CAMPAIGN_TYPE]        VARCHAR(20)   NOT NULL,
    [CHANNEL]              VARCHAR(20)   NOT NULL,
    [START_DATE]           DATE          NOT NULL,
    [END_DATE]             DATE          NULL,
    [BUDGET]               DECIMAL(12,2) NULL,
    [TARGET_SEGMENT]       VARCHAR(30)   NULL,
    [STATUS]               VARCHAR(10)   NOT NULL DEFAULT 'ACTIVE',
    CONSTRAINT [PK_CAMPAIGN] PRIMARY KEY CLUSTERED ([CAMPAIGN_KEY])
)
GO

CREATE TABLE [campaign].[CAMPAIGN_RESPONSE] (
    [RESPONSE_KEY]         INT           NOT NULL IDENTITY(1,1),
    [CAMPAIGN_KEY]         INT           NOT NULL,
    [CUSTOMER_KEY]         INT           NOT NULL,
    [SENT_TIMESTAMP]       DATETIME      NOT NULL,
    [DELIVERED]            CHAR(1)       NOT NULL DEFAULT 'N',
    [OPENED]               CHAR(1)       NOT NULL DEFAULT 'N',
    [CLICKED]              CHAR(1)       NOT NULL DEFAULT 'N',
    [CONVERTED]            CHAR(1)       NOT NULL DEFAULT 'N',
    [UNSUBSCRIBED]         CHAR(1)       NOT NULL DEFAULT 'N',
    [DEVICE_TYPE]          VARCHAR(10)   NULL,
    CONSTRAINT [PK_CAMPAIGN_RESPONSE] PRIMARY KEY CLUSTERED ([RESPONSE_KEY]),
    CONSTRAINT [FK_RESP_CAMPAIGN] FOREIGN KEY ([CAMPAIGN_KEY])
        REFERENCES [campaign].[CAMPAIGN] ([CAMPAIGN_KEY]),
    CONSTRAINT [FK_RESP_CUSTOMER] FOREIGN KEY ([CUSTOMER_KEY])
        REFERENCES [core].[CUSTOMER_PROFILE] ([CUSTOMER_KEY])
)
GO

-- ============================================================================
-- Views — funnel analysis, provider performance
-- ============================================================================

CREATE OR ALTER VIEW [digital].[VW_CONVERSION_FUNNEL]
AS
SELECT
    CAST(s.[SESSION_START] AS DATE)    AS [SESSION_DATE],
    s.[DEVICE_TYPE],
    s.[UTM_SOURCE],
    COUNT(*)                           AS [TOTAL_SESSIONS],
    SUM(CASE WHEN s.[QUOTE_STARTED] = 'Y' THEN 1 ELSE 0 END)    AS [QUOTES_STARTED],
    SUM(CASE WHEN s.[QUOTE_COMPLETED] = 'Y' THEN 1 ELSE 0 END)  AS [QUOTES_COMPLETED],
    SUM(CASE WHEN s.[PURCHASE_COMPLETED] = 'Y' THEN 1 ELSE 0 END) AS [PURCHASES]
FROM [digital].[DIGITAL_SESSION] s
GROUP BY CAST(s.[SESSION_START] AS DATE), s.[DEVICE_TYPE], s.[UTM_SOURCE]
GO

CREATE OR ALTER VIEW [quote].[VW_PROVIDER_PERFORMANCE]
AS
SELECT
    pp.[PROVIDER_NAME],
    pp.[PROVIDER_CODE],
    q.[QUOTE_STATUS],
    COUNT(*)                       AS [QUOTE_COUNT],
    AVG(q.[ANNUAL_PREMIUM])       AS [AVG_PREMIUM],
    AVG(q.[RESPONSE_TIME_MS])     AS [AVG_RESPONSE_MS],
    SUM(CASE WHEN c.[CONVERSION_KEY] IS NOT NULL THEN 1 ELSE 0 END) AS [CONVERSIONS]
FROM [quote].[QUOTE] q
INNER JOIN [core].[PANEL_PROVIDER] pp ON q.[PROVIDER_KEY] = pp.[PROVIDER_KEY]
LEFT JOIN [convert].[CONVERSION] c ON q.[QUOTE_KEY] = c.[QUOTE_KEY]
GROUP BY pp.[PROVIDER_NAME], pp.[PROVIDER_CODE], q.[QUOTE_STATUS]
GO

CREATE OR ALTER VIEW [core].[VW_PANDC_OVERLAP]
AS
SELECT
    cp.[CUSTOMER_KEY],
    cp.[PARTY_KEY],
    cp.[EMAIL],
    cp.[FIRST_NAME],
    cp.[LAST_NAME],
    cp.[REGISTRATION_DATE],
    cp.[LOYALTY_TIER],
    cp.[IS_PANDC_MATCH],
    COUNT(DISTINCT qr.[QUOTE_REQUEST_KEY]) AS [TOTAL_QUOTE_REQUESTS],
    COUNT(DISTINCT cv.[CONVERSION_KEY])    AS [TOTAL_CONVERSIONS]
FROM [core].[CUSTOMER_PROFILE] cp
LEFT JOIN [quote].[QUOTE_REQUEST] qr ON cp.[CUSTOMER_KEY] = qr.[CUSTOMER_KEY]
LEFT JOIN [convert].[CONVERSION] cv ON cp.[CUSTOMER_KEY] = cv.[CUSTOMER_KEY]
WHERE cp.[IS_PANDC_MATCH] = 'Y'
GROUP BY cp.[CUSTOMER_KEY], cp.[PARTY_KEY], cp.[EMAIL], cp.[FIRST_NAME],
         cp.[LAST_NAME], cp.[REGISTRATION_DATE], cp.[LOYALTY_TIER], cp.[IS_PANDC_MATCH]
GO

PRINT 'InsureCompare operational DDL created successfully.'
GO
