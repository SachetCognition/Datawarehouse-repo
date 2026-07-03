/*
 *  pandc_claims_billing_ddl.sql
 *
 *  P&C Insurance Claims & Billing — T-SQL DDL
 *  Division: SQL Server (Claims + Billing)
 *  Modelled on: UK personal lines insurer
 *
 *  Re-casts WideWorldImporters / CEDS objects as:
 *    CLAIM, CLAIM_TRANSACTION, RESERVE, PAYMENT
 *    BILLING_ACCOUNT, INSTALMENT
 *    DIM_CLAIMANT, DIM_PRODUCT_LINE, DIM_PERIL, DIM_CHANNEL, DIM_DATE
 *    POLICY_HEADER (reference copy from Policy Admin)
 *
 *  PARTY_KEY is the conformed key linking to all other divisions.
 */

USE [PandC_ClaimsBilling]
GO

-- ============================================================================
-- Schema
-- ============================================================================

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'claims')
    EXEC('CREATE SCHEMA [claims]')
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'billing')
    EXEC('CREATE SCHEMA [billing]')
GO

IF NOT EXISTS (SELECT * FROM sys.schemas WHERE name = 'dim')
    EXEC('CREATE SCHEMA [dim]')
GO

-- ============================================================================
-- Dimensions
-- ============================================================================

-- DIM_CLAIMANT (conformed policyholder)
CREATE TABLE [dim].[DIM_CLAIMANT] (
    [CLAIMANT_KEY]      INT             NOT NULL,
    [PARTY_KEY]         INT             NOT NULL,
    [PARTY_REF]         VARCHAR(20)     NOT NULL,
    [NI_NUMBER]         VARCHAR(12)     NULL,
    [TITLE]             VARCHAR(10)     NULL,
    [FIRST_NAME]        VARCHAR(40)     NOT NULL,
    [LAST_NAME]         VARCHAR(40)     NOT NULL,
    [DATE_OF_BIRTH]     DATE            NOT NULL,
    [GENDER]            CHAR(1)         NOT NULL,
    [EMAIL]             VARCHAR(100)    NULL,
    [PHONE]             VARCHAR(25)     NULL,
    [ADDRESS_LINE_1]    VARCHAR(100)    NOT NULL,
    [ADDRESS_LINE_2]    VARCHAR(100)    NULL,
    [CITY]              VARCHAR(40)     NOT NULL,
    [COUNTY]            VARCHAR(40)     NULL,
    [POSTCODE]          VARCHAR(10)     NOT NULL,
    [COUNTRY]           CHAR(2)         NOT NULL DEFAULT 'GB',
    CONSTRAINT [PK_DIM_CLAIMANT] PRIMARY KEY CLUSTERED ([CLAIMANT_KEY])
)
GO

CREATE NONCLUSTERED INDEX [IX_DIM_CLAIMANT_PARTY_KEY]
    ON [dim].[DIM_CLAIMANT] ([PARTY_KEY])
GO

-- DIM_PRODUCT_LINE
CREATE TABLE [dim].[DIM_PRODUCT_LINE] (
    [PRODUCT_LINE_CODE]  VARCHAR(10)    NOT NULL,
    [PRODUCT_LINE_DESC]  VARCHAR(50)    NOT NULL,
    [PRODUCT_CATEGORY]   VARCHAR(30)    NOT NULL,
    [REGULATORY_CLASS]   VARCHAR(20)    NULL,
    CONSTRAINT [PK_DIM_PRODUCT_LINE] PRIMARY KEY CLUSTERED ([PRODUCT_LINE_CODE])
)
GO

-- DIM_PERIL
CREATE TABLE [dim].[DIM_PERIL] (
    [PERIL_CODE]        VARCHAR(10)     NOT NULL,
    [PERIL_DESC]        VARCHAR(100)    NOT NULL,
    [LOB_APPLICABLE]    VARCHAR(30)     NULL,
    CONSTRAINT [PK_DIM_PERIL] PRIMARY KEY CLUSTERED ([PERIL_CODE])
)
GO

-- DIM_CHANNEL
CREATE TABLE [dim].[DIM_CHANNEL] (
    [CHANNEL_CODE]      VARCHAR(10)     NOT NULL,
    [CHANNEL_DESC]      VARCHAR(50)     NOT NULL,
    [CHANNEL_CLASS]     VARCHAR(20)     NOT NULL,
    CONSTRAINT [PK_DIM_CHANNEL] PRIMARY KEY CLUSTERED ([CHANNEL_CODE])
)
GO

-- DIM_DATE
CREATE TABLE [dim].[DIM_DATE] (
    [DATE_KEY]              DATE        NOT NULL,
    [DAY_NAME]              VARCHAR(9)  NOT NULL,
    [DAY_OF_WEEK]           TINYINT     NOT NULL,
    [DAY_OF_MONTH]          TINYINT     NOT NULL,
    [CALENDAR_WEEK]         TINYINT     NOT NULL,
    [CALENDAR_MONTH]        TINYINT     NOT NULL,
    [CALENDAR_MONTH_NAME]   VARCHAR(9)  NOT NULL,
    [CALENDAR_QUARTER]      TINYINT     NOT NULL,
    [CALENDAR_YEAR]         SMALLINT    NOT NULL,
    [FISCAL_YEAR]           SMALLINT    NOT NULL,
    [IS_BANK_HOLIDAY]       CHAR(1)     NOT NULL DEFAULT 'N',
    CONSTRAINT [PK_DIM_DATE] PRIMARY KEY CLUSTERED ([DATE_KEY])
)
GO

-- ============================================================================
-- Policy reference header (copied from Policy Admin for claim linkage)
-- ============================================================================

CREATE TABLE [claims].[POLICY_HEADER] (
    [POLICY_KEY]            INT             NOT NULL,
    [POLICY_NUMBER]         VARCHAR(20)     NOT NULL,
    [PARTY_KEY]             INT             NOT NULL,
    [PRODUCT_LINE_CODE]     VARCHAR(10)     NOT NULL,
    [INCEPTION_DATE]        DATE            NOT NULL,
    [EXPIRY_DATE]           DATE            NOT NULL,
    [STATUS]                VARCHAR(10)     NOT NULL,
    [ANNUAL_PREMIUM]        DECIMAL(12,2)   NOT NULL,
    CONSTRAINT [PK_POLICY_HEADER] PRIMARY KEY CLUSTERED ([POLICY_KEY])
)
GO

-- ============================================================================
-- Claims tables
-- ============================================================================

CREATE TABLE [claims].[CLAIM] (
    [CLAIM_KEY]             INT             NOT NULL,
    [CLAIM_NUMBER]          VARCHAR(20)     NOT NULL,
    [POLICY_KEY]            INT             NOT NULL,
    [PARTY_KEY]             INT             NOT NULL,
    [PERIL_CODE]            VARCHAR(10)     NOT NULL,
    [DATE_OF_LOSS]          DATE            NOT NULL,
    [DATE_REPORTED]         DATE            NOT NULL,
    [CLAIM_STATUS]          VARCHAR(15)     NOT NULL,
    [LOSS_DESCRIPTION]      VARCHAR(500)    NULL,
    [TOTAL_INCURRED]        DECIMAL(12,2)   NOT NULL DEFAULT 0,
    [FAULT_STATUS]          VARCHAR(10)     NULL,
    [CREATED_DATE]          DATETIME2       NOT NULL DEFAULT GETDATE(),
    [MODIFIED_DATE]         DATETIME2       NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_CLAIM] PRIMARY KEY CLUSTERED ([CLAIM_KEY]),
    CONSTRAINT [FK_CLAIM_POLICY] FOREIGN KEY ([POLICY_KEY])
        REFERENCES [claims].[POLICY_HEADER] ([POLICY_KEY]),
    CONSTRAINT [FK_CLAIM_PERIL] FOREIGN KEY ([PERIL_CODE])
        REFERENCES [dim].[DIM_PERIL] ([PERIL_CODE])
)
GO

CREATE NONCLUSTERED INDEX [IX_CLAIM_PARTY_KEY]
    ON [claims].[CLAIM] ([PARTY_KEY])
GO

CREATE NONCLUSTERED INDEX [IX_CLAIM_POLICY_KEY]
    ON [claims].[CLAIM] ([POLICY_KEY])
GO

CREATE TABLE [claims].[CLAIM_TRANSACTION] (
    [TXN_KEY]               INT             NOT NULL,
    [CLAIM_KEY]             INT             NOT NULL,
    [TXN_TYPE]              VARCHAR(15)     NOT NULL,
    [TXN_DATE]              DATE            NOT NULL,
    [TXN_AMOUNT]            DECIMAL(12,2)   NOT NULL,
    [PAYEE_NAME]            VARCHAR(100)    NULL,
    [PAYMENT_METHOD]        VARCHAR(20)     NULL,
    [CREATED_DATE]          DATETIME2       NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_CLAIM_TRANSACTION] PRIMARY KEY CLUSTERED ([TXN_KEY]),
    CONSTRAINT [FK_CLAIMTXN_CLAIM] FOREIGN KEY ([CLAIM_KEY])
        REFERENCES [claims].[CLAIM] ([CLAIM_KEY])
)
GO

-- RESERVE view (filtered view on CLAIM_TRANSACTION)
CREATE OR ALTER VIEW [claims].[VW_RESERVE]
AS
SELECT
    ct.[TXN_KEY],
    ct.[CLAIM_KEY],
    ct.[TXN_DATE]       AS [RESERVE_DATE],
    ct.[TXN_AMOUNT]     AS [RESERVE_AMOUNT],
    c.[CLAIM_NUMBER],
    c.[PERIL_CODE],
    c.[POLICY_KEY]
FROM [claims].[CLAIM_TRANSACTION] ct
INNER JOIN [claims].[CLAIM] c ON ct.[CLAIM_KEY] = c.[CLAIM_KEY]
WHERE ct.[TXN_TYPE] = 'RESERVE'
GO

-- PAYMENT view (filtered view on CLAIM_TRANSACTION)
CREATE OR ALTER VIEW [claims].[VW_PAYMENT]
AS
SELECT
    ct.[TXN_KEY],
    ct.[CLAIM_KEY],
    ct.[TXN_DATE]       AS [PAYMENT_DATE],
    ct.[TXN_AMOUNT]     AS [PAYMENT_AMOUNT],
    ct.[PAYEE_NAME],
    ct.[PAYMENT_METHOD],
    c.[CLAIM_NUMBER],
    c.[POLICY_KEY]
FROM [claims].[CLAIM_TRANSACTION] ct
INNER JOIN [claims].[CLAIM] c ON ct.[CLAIM_KEY] = c.[CLAIM_KEY]
WHERE ct.[TXN_TYPE] = 'PAYMENT'
GO

-- ============================================================================
-- Billing tables
-- ============================================================================

CREATE TABLE [billing].[BILLING_ACCOUNT] (
    [BILLING_ACCOUNT_KEY]   INT             NOT NULL,
    [POLICY_KEY]            INT             NOT NULL,
    [PARTY_KEY]             INT             NOT NULL,
    [PAYMENT_PLAN]          VARCHAR(10)     NOT NULL,
    [TOTAL_PREMIUM]         DECIMAL(12,2)   NOT NULL,
    [DEPOSIT_AMOUNT]        DECIMAL(10,2)   NULL,
    [INSTALMENT_AMOUNT]     DECIMAL(10,2)   NULL,
    [NUM_INSTALMENTS]       INT             NOT NULL DEFAULT 1,
    [BILLING_STATUS]        VARCHAR(15)     NOT NULL,
    [DD_MANDATE_REF]        VARCHAR(20)     NULL,
    [CREATED_DATE]          DATETIME2       NOT NULL DEFAULT GETDATE(),
    CONSTRAINT [PK_BILLING_ACCOUNT] PRIMARY KEY CLUSTERED ([BILLING_ACCOUNT_KEY]),
    CONSTRAINT [FK_BILLING_POLICY] FOREIGN KEY ([POLICY_KEY])
        REFERENCES [claims].[POLICY_HEADER] ([POLICY_KEY])
)
GO

CREATE NONCLUSTERED INDEX [IX_BILLING_PARTY_KEY]
    ON [billing].[BILLING_ACCOUNT] ([PARTY_KEY])
GO

CREATE TABLE [billing].[INSTALMENT] (
    [INSTALMENT_KEY]        INT             NOT NULL,
    [BILLING_ACCOUNT_KEY]   INT             NOT NULL,
    [INSTALMENT_NUMBER]     INT             NOT NULL,
    [DUE_DATE]              DATE            NOT NULL,
    [AMOUNT_DUE]            DECIMAL(10,2)   NOT NULL,
    [AMOUNT_PAID]           DECIMAL(10,2)   NULL DEFAULT 0,
    [PAID_DATE]             DATE            NULL,
    [STATUS]                VARCHAR(10)     NOT NULL,
    CONSTRAINT [PK_INSTALMENT] PRIMARY KEY CLUSTERED ([INSTALMENT_KEY]),
    CONSTRAINT [FK_INSTALMENT_BILLING] FOREIGN KEY ([BILLING_ACCOUNT_KEY])
        REFERENCES [billing].[BILLING_ACCOUNT] ([BILLING_ACCOUNT_KEY])
)
GO

-- ============================================================================
-- Stored procedures (SSIS-style patterns)
-- ============================================================================

-- NOTE: usp_LoadClaimSeedData and usp_LoadBillingSeedData are retained as
-- empty stubs for SSIS pattern compatibility. At scale (10k+), claims,
-- transactions, billing, and instalments are loaded directly from CSV
-- in pandc_seed_reference_data.sql via BULK INSERT + INSERT...SELECT.

CREATE OR ALTER PROCEDURE [claims].[usp_LoadClaimSeedData]
AS
BEGIN
    SET NOCOUNT ON;
    PRINT 'DEPRECATED: Claims seed data is now loaded from CSV by pandc_seed_reference_data.sql';
END
GO

CREATE OR ALTER PROCEDURE [billing].[usp_LoadBillingSeedData]
AS
BEGIN
    SET NOCOUNT ON;
    PRINT 'DEPRECATED: Billing seed data is now loaded from CSV by pandc_seed_reference_data.sql';
END
GO

-- ============================================================================
-- Claims analysis view (typical SSIS/reporting pattern)
-- ============================================================================

CREATE OR ALTER VIEW [claims].[VW_CLAIMS_ANALYSIS]
AS
SELECT
    c.[CLAIM_KEY],
    c.[CLAIM_NUMBER],
    c.[DATE_OF_LOSS],
    c.[DATE_REPORTED],
    c.[CLAIM_STATUS],
    c.[FAULT_STATUS],
    c.[TOTAL_INCURRED],
    p.[POLICY_NUMBER],
    p.[PRODUCT_LINE_CODE],
    p.[ANNUAL_PREMIUM],
    dc.[FIRST_NAME] + ' ' + dc.[LAST_NAME]  AS [CLAIMANT_NAME],
    dc.[PARTY_KEY],
    dc.[POSTCODE],
    dp.[PERIL_DESC],
    DATEDIFF(DAY, c.[DATE_OF_LOSS], c.[DATE_REPORTED]) AS [REPORTING_LAG_DAYS],
    CASE
        WHEN c.[TOTAL_INCURRED] > 10000 THEN 'LARGE'
        WHEN c.[TOTAL_INCURRED] > 5000  THEN 'MEDIUM'
        ELSE 'SMALL'
    END AS [CLAIM_SIZE_BAND]
FROM [claims].[CLAIM] c
INNER JOIN [claims].[POLICY_HEADER] p   ON c.[POLICY_KEY] = p.[POLICY_KEY]
INNER JOIN [dim].[DIM_CLAIMANT] dc      ON c.[PARTY_KEY]  = dc.[PARTY_KEY]
INNER JOIN [dim].[DIM_PERIL] dp         ON c.[PERIL_CODE] = dp.[PERIL_CODE]
GO

PRINT 'P&C Claims & Billing DDL created successfully.'
GO
