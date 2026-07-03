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

CREATE OR ALTER PROCEDURE [claims].[usp_LoadClaimSeedData]
AS
BEGIN
    SET NOCOUNT ON;

    -- Truncate and reload (SSIS full-refresh pattern)
    TRUNCATE TABLE [claims].[CLAIM_TRANSACTION];
    TRUNCATE TABLE [claims].[CLAIM];

    -- Claims seed data (12 of 20 conformed policyholders have claims)
    INSERT INTO [claims].[CLAIM] ([CLAIM_KEY],[CLAIM_NUMBER],[POLICY_KEY],[PARTY_KEY],[PERIL_CODE],[DATE_OF_LOSS],[DATE_REPORTED],[CLAIM_STATUS],[LOSS_DESCRIPTION],[TOTAL_INCURRED],[FAULT_STATUS])
    VALUES
        (400001,'CLM-000001',200001,100001,'ACC','2023-06-12','2023-06-13','CLOSED','Rear-end collision at roundabout in Bristol city centre',3250.00,'NON_FAULT'),
        (400002,'CLM-000002',200003,100003,'THEFT','2023-08-05','2023-08-06','CLOSED','Vehicle stolen from driveway overnight',12500.00,'AT_FAULT'),
        (400003,'CLM-000003',200002,100002,'FLOOD','2023-10-20','2023-10-21','OPEN','Ground floor flooding due to Storm Babet',8750.00,'AT_FAULT'),
        (400004,'CLM-000004',200008,100008,'ACC','2023-04-15','2023-04-15','CLOSED','Multi-vehicle pile-up on M62',5200.00,'SPLIT'),
        (400005,'CLM-000005',200010,100010,'WS','2023-07-30','2023-07-31','CLOSED','Windscreen crack from stone chip on A34',285.00,'AT_FAULT'),
        (400006,'CLM-000006',200005,100005,'ACC','2023-11-22','2023-11-23','OPEN','Side impact at T-junction',4100.00,'NON_FAULT'),
        (400007,'CLM-000007',200006,100006,'FIRE','2023-09-14','2023-09-14','CLOSED','Kitchen fire caused by faulty appliance',15200.00,'AT_FAULT'),
        (400008,'CLM-000008',200012,100012,'THEFT','2023-12-01','2023-12-02','OPEN','Burglary - jewellery and electronics stolen',6800.00,'AT_FAULT'),
        (400009,'CLM-000009',200017,100017,'ACC','2023-05-08','2023-05-09','CLOSED','Reversing collision in car park',1850.00,'AT_FAULT'),
        (400010,'CLM-000010',200020,100020,'LIAB','2023-03-28','2023-03-30','CLOSED','Third-party personal injury claim from pedestrian',22000.00,'AT_FAULT'),
        (400011,'CLM-000011',200009,100009,'WS','2023-11-15','2023-11-16','OPEN','Storm damage to roof tiles and guttering',3400.00,'AT_FAULT'),
        (400012,'CLM-000012',200013,100013,'ACC','2023-04-22','2023-04-23','VOID','Claim withdrawn - no damage found on inspection',0.00,'AT_FAULT');

    -- Claim transactions
    INSERT INTO [claims].[CLAIM_TRANSACTION] ([TXN_KEY],[CLAIM_KEY],[TXN_TYPE],[TXN_DATE],[TXN_AMOUNT],[PAYEE_NAME],[PAYMENT_METHOD])
    VALUES
        (500001,400001,'RESERVE','2023-06-13',5000.00,NULL,NULL),
        (500002,400001,'PAYMENT','2023-07-10',2800.00,'Bristol Auto Repairs Ltd','BACS'),
        (500003,400001,'RECOVERY','2023-08-15',-2800.00,'Third Party Insurer','BACS'),
        (500004,400001,'PAYMENT','2023-07-15',450.00,'Enterprise Rent-A-Car','BACS'),
        (500005,400002,'RESERVE','2023-08-06',15000.00,NULL,NULL),
        (500006,400002,'PAYMENT','2023-09-01',12500.00,'James Thompson (policyholder)','BACS'),
        (500007,400003,'RESERVE','2023-10-21',12000.00,NULL,NULL),
        (500008,400003,'PAYMENT','2023-11-15',4500.00,'FloodDry Restoration Services','BACS'),
        (500009,400003,'PAYMENT','2023-12-10',3200.00,'B&Q Building Supplies','CHEQUE'),
        (500010,400003,'EXPENSE','2023-10-25',1050.00,'Loss Adjuster Services UK','BACS'),
        (500011,400004,'RESERVE','2023-04-15',8000.00,NULL,NULL),
        (500012,400004,'PAYMENT','2023-05-20',4800.00,'Merseyside Motors','BACS'),
        (500013,400004,'EXPENSE','2023-04-20',400.00,'Independent Assessors Ltd','BACS'),
        (500014,400005,'RESERVE','2023-07-31',350.00,NULL,NULL),
        (500015,400005,'PAYMENT','2023-08-05',285.00,'Autoglass Ltd','BACS'),
        (500016,400006,'RESERVE','2023-11-23',6000.00,NULL,NULL),
        (500017,400006,'PAYMENT','2023-12-15',2500.00,'Glasgow Vehicle Repairs','BACS'),
        (500018,400007,'RESERVE','2023-09-14',20000.00,NULL,NULL),
        (500019,400007,'PAYMENT','2023-10-10',12000.00,'Cardiff Fire Restoration Ltd','BACS'),
        (500020,400007,'PAYMENT','2023-11-05',3200.00,'Temporary Accommodation Services','BACS'),
        (500021,400008,'RESERVE','2023-12-02',10000.00,NULL,NULL),
        (500022,400008,'PAYMENT','2024-01-10',4500.00,'Susan Walker (policyholder)','BACS'),
        (500023,400009,'RESERVE','2023-05-09',3000.00,NULL,NULL),
        (500024,400009,'PAYMENT','2023-06-01',1850.00,'Exeter Car Care','CHEQUE'),
        (500025,400010,'RESERVE','2023-03-30',30000.00,NULL,NULL),
        (500026,400010,'PAYMENT','2023-06-15',18000.00,'Claimant Solicitors LLP','BACS'),
        (500027,400010,'EXPENSE','2023-04-10',2500.00,'Medical Experts Panel','BACS'),
        (500028,400010,'PAYMENT','2023-07-20',1500.00,'Rehabilitation Services UK','BACS'),
        (500029,400011,'RESERVE','2023-11-16',5000.00,NULL,NULL),
        (500030,400011,'PAYMENT','2023-12-20',2200.00,'RoofRight Contractors','BACS');

    PRINT 'Claims seed data loaded: 12 claims, 30 transactions';
END
GO

CREATE OR ALTER PROCEDURE [billing].[usp_LoadBillingSeedData]
AS
BEGIN
    SET NOCOUNT ON;

    TRUNCATE TABLE [billing].[INSTALMENT];
    TRUNCATE TABLE [billing].[BILLING_ACCOUNT];

    INSERT INTO [billing].[BILLING_ACCOUNT]
        ([BILLING_ACCOUNT_KEY],[POLICY_KEY],[PARTY_KEY],[PAYMENT_PLAN],[TOTAL_PREMIUM],[DEPOSIT_AMOUNT],[INSTALMENT_AMOUNT],[NUM_INSTALMENTS],[BILLING_STATUS],[DD_MANDATE_REF])
    VALUES
        (800001,200001,100001,'MONTHLY',543.76,54.38,44.49,11,'CURRENT','DDM-20230115-001'),
        (800002,200002,100002,'ANNUAL',358.40,358.40,0.00,1,'PAID_UP',NULL),
        (800003,200003,100003,'MONTHLY',686.28,68.63,56.15,11,'CURRENT','DDM-20230310-003'),
        (800004,200004,100004,'ANNUAL',100.79,100.79,0.00,1,'PAID_UP',NULL),
        (800005,200005,100005,'MONTHLY',445.76,44.58,36.47,11,'CURRENT','DDM-20230120-005'),
        (800006,200006,100006,'MONTHLY',509.88,50.99,41.72,11,'CURRENT','DDM-20230512-006'),
        (800007,200007,100007,'ANNUAL',240.80,240.80,0.00,1,'PAID_UP',NULL),
        (800008,200008,100008,'MONTHLY',812.34,81.23,66.46,11,'CURRENT','DDM-20230228-008'),
        (800009,200009,100009,'ANNUAL',324.24,324.24,0.00,1,'PAID_UP',NULL),
        (800010,200010,100010,'MONTHLY',607.71,60.77,49.72,11,'CURRENT','DDM-20230322-010'),
        (800011,200012,100012,'MONTHLY',420.90,42.09,34.44,11,'CURRENT','DDM-20230910-012'),
        (800012,200020,100020,'MONTHLY',652.29,65.23,53.37,11,'ARREARS','DDM-20230805-020');

    INSERT INTO [billing].[INSTALMENT]
        ([INSTALMENT_KEY],[BILLING_ACCOUNT_KEY],[INSTALMENT_NUMBER],[DUE_DATE],[AMOUNT_DUE],[AMOUNT_PAID],[PAID_DATE],[STATUS])
    VALUES
        (900001,800001,1,'2023-02-15',44.49,44.49,'2023-02-15','PAID'),
        (900002,800001,2,'2023-03-15',44.49,44.49,'2023-03-15','PAID'),
        (900003,800001,3,'2023-04-15',44.49,44.49,'2023-04-14','PAID'),
        (900004,800001,4,'2023-05-15',44.49,44.49,'2023-05-15','PAID'),
        (900005,800001,5,'2023-06-15',44.49,44.49,'2023-06-15','PAID'),
        (900006,800001,6,'2023-07-15',44.49,44.49,'2023-07-14','PAID'),
        (900007,800001,7,'2023-08-15',44.49,44.49,'2023-08-15','PAID'),
        (900008,800001,8,'2023-09-15',44.49,44.49,'2023-09-15','PAID'),
        (900009,800001,9,'2023-10-15',44.49,44.49,'2023-10-16','PAID'),
        (900010,800001,10,'2023-11-15',44.49,44.49,'2023-11-15','PAID'),
        (900011,800001,11,'2023-12-15',44.49,44.49,'2023-12-15','PAID'),
        (900012,800012,1,'2023-09-05',53.37,53.37,'2023-09-05','PAID'),
        (900013,800012,2,'2023-10-05',53.37,53.37,'2023-10-05','PAID'),
        (900014,800012,3,'2023-11-05',53.37,53.37,'2023-11-06','PAID'),
        (900015,800012,4,'2023-12-05',53.37,0.00,NULL,'MISSED'),
        (900016,800012,5,'2024-01-05',53.37,0.00,NULL,'PENDING');

    PRINT 'Billing seed data loaded: 12 accounts, 16 instalments';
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
