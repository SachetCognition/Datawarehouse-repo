/*
 *  pandc_seed_reference_data.sql
 *
 *  Seed reference/dimension data for the P&C Claims & Billing division.
 *  Loads DIM_CLAIMANT (~5,250 of 10,500 conformed policyholders),
 *  DIM_PRODUCT_LINE, DIM_PERIL, DIM_CHANNEL, and POLICY_HEADER from CSV.
 *  PARTY_KEY is the conformed key linking to all other divisions.
 *
 *  At scale (10k+), uses BULK INSERT from CSV seed files and
 *  division_distribution.csv to filter the SQL Server subset.
 */

USE [PandC_ClaimsBilling]
GO

SET NOCOUNT ON;

-- ============================================================================
-- DIM_PRODUCT_LINE
-- ============================================================================

INSERT INTO [dim].[DIM_PRODUCT_LINE] ([PRODUCT_LINE_CODE],[PRODUCT_LINE_DESC],[PRODUCT_CATEGORY],[REGULATORY_CLASS])
VALUES
    ('MOT', 'Motor Insurance',  'PERSONAL', 'GENERAL_INSURANCE'),
    ('HOM', 'Home Insurance',   'PERSONAL', 'GENERAL_INSURANCE'),
    ('TRV', 'Travel Insurance', 'PERSONAL', 'GENERAL_INSURANCE'),
    ('PET', 'Pet Insurance',    'PERSONAL', 'GENERAL_INSURANCE');

-- ============================================================================
-- DIM_PERIL
-- ============================================================================

INSERT INTO [dim].[DIM_PERIL] ([PERIL_CODE],[PERIL_DESC],[LOB_APPLICABLE])
VALUES
    ('ACC',    'Accidental Damage',        'MOT,HOM'),
    ('THEFT',  'Theft',                    'MOT,HOM'),
    ('FIRE',   'Fire',                     'HOM'),
    ('FLOOD',  'Flood / Water Damage',     'HOM'),
    ('WS',     'Windscreen / Storm',       'MOT,HOM'),
    ('LIAB',   'Third Party Liability',    'MOT'),
    ('SUBSID', 'Subsidence',               'HOM'),
    ('ESCAPE', 'Escape of Water',          'HOM'),
    ('STORM',  'Storm Damage',             'HOM'),
    ('IMPACT', 'Impact Damage',            'MOT,HOM');

-- ============================================================================
-- DIM_CHANNEL
-- ============================================================================

INSERT INTO [dim].[DIM_CHANNEL] ([CHANNEL_CODE],[CHANNEL_DESC],[CHANNEL_CLASS])
VALUES
    ('BRK', 'Insurance Broker',             'INTERMEDIATED'),
    ('PCW', 'Price Comparison Website',     'INTERMEDIATED'),
    ('DIR', 'Direct (Phone/Web)',           'DIRECT'),
    ('AFF', 'Affinity Partner',             'INTERMEDIATED');

-- ============================================================================
-- Staging tables for CSV bulk load
-- ============================================================================

CREATE TABLE #party_staging (
    PARTY_KEY          INT,
    PARTY_REF          VARCHAR(20),
    NI_NUMBER          VARCHAR(12),
    TITLE              VARCHAR(10),
    FIRST_NAME         VARCHAR(40),
    LAST_NAME          VARCHAR(40),
    DATE_OF_BIRTH      VARCHAR(10),
    GENDER             CHAR(1),
    EMAIL              VARCHAR(100),
    PHONE              VARCHAR(25),
    ADDRESS_LINE_1     VARCHAR(100),
    ADDRESS_LINE_2     VARCHAR(100),
    CITY               VARCHAR(40),
    COUNTY             VARCHAR(40),
    POSTCODE           VARCHAR(10),
    COUNTRY            CHAR(2)
);

CREATE TABLE #division_dist (
    PARTY_KEY   INT,
    TERADATA    CHAR(1),
    ORACLE      CHAR(1),
    SQLSERVER   CHAR(1),
    TPCDS       CHAR(1)
);

CREATE TABLE #policy_staging (
    POLICY_KEY         INT,
    POLICY_NUMBER      VARCHAR(25),
    PARTY_KEY          INT,
    PRODUCT_LINE_CODE  VARCHAR(10),
    INCEPTION_DATE     VARCHAR(10),
    EXPIRY_DATE        VARCHAR(10),
    RENEWAL_COUNT      INT,
    STATUS             VARCHAR(15),
    CHANNEL_CODE       VARCHAR(10),
    BROKER_KEY         VARCHAR(10),
    ANNUAL_PREMIUM     DECIMAL(10,2),
    IPT_AMOUNT         DECIMAL(10,2),
    UNDERWRITING_YEAR  INT
);

CREATE TABLE #claim_staging (
    CLAIM_KEY          INT,
    CLAIM_NUMBER       VARCHAR(15),
    POLICY_KEY         INT,
    PARTY_KEY          INT,
    PERIL_CODE         VARCHAR(10),
    DATE_OF_LOSS       VARCHAR(10),
    DATE_REPORTED      VARCHAR(10),
    CLAIM_STATUS       VARCHAR(10),
    LOSS_DESCRIPTION   VARCHAR(200),
    TOTAL_INCURRED     DECIMAL(12,2),
    FAULT_STATUS       VARCHAR(15)
);

-- ============================================================================
-- BULK INSERT from CSV seed files
-- ============================================================================

PRINT 'Loading party_seed.csv into staging...';
BULK INSERT #party_staging
FROM '$(SEED_DATA_DIR)\party_seed.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK,
    ERRORFILE = '$(SEED_DATA_DIR)\party_bulk_errors.log',
    MAXERRORS = 100
);

PRINT 'Loading division_distribution.csv into staging...';
BULK INSERT #division_dist
FROM '$(SEED_DATA_DIR)\division_distribution.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);

PRINT 'Loading policy_seed.csv into staging...';
BULK INSERT #policy_staging
FROM '$(SEED_DATA_DIR)\policy_seed.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);

PRINT 'Loading claim_seed.csv into staging...';
BULK INSERT #claim_staging
FROM '$(SEED_DATA_DIR)\claim_seed.csv'
WITH (
    FIRSTROW = 2,
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    TABLOCK
);

-- ============================================================================
-- DIM_CLAIMANT (~5,250 policyholders in SQL Server division)
-- ============================================================================

PRINT 'Loading DIM_CLAIMANT (~5,250 policyholders)...';

INSERT INTO [dim].[DIM_CLAIMANT]
    ([CLAIMANT_KEY],[PARTY_KEY],[PARTY_REF],[NI_NUMBER],[TITLE],[FIRST_NAME],
     [LAST_NAME],[DATE_OF_BIRTH],[GENDER],[EMAIL],[PHONE],
     [ADDRESS_LINE_1],[ADDRESS_LINE_2],[CITY],[COUNTY],[POSTCODE],[COUNTRY])
SELECT
    ROW_NUMBER() OVER (ORDER BY p.PARTY_KEY),
    p.PARTY_KEY,
    p.PARTY_REF,
    p.NI_NUMBER,
    p.TITLE,
    p.FIRST_NAME,
    p.LAST_NAME,
    CAST(p.DATE_OF_BIRTH AS DATE),
    p.GENDER,
    p.EMAIL,
    p.PHONE,
    p.ADDRESS_LINE_1,
    p.ADDRESS_LINE_2,
    p.CITY,
    p.COUNTY,
    p.POSTCODE,
    p.COUNTRY
FROM
    #party_staging p
    INNER JOIN #division_dist d ON p.PARTY_KEY = d.PARTY_KEY
WHERE
    d.SQLSERVER = 'Y';

-- ============================================================================
-- POLICY_HEADER (policies belonging to SQL Server policyholders)
-- ============================================================================

PRINT 'Loading POLICY_HEADER (policies for SQL Server policyholders)...';

INSERT INTO [claims].[POLICY_HEADER]
    ([POLICY_KEY],[POLICY_NUMBER],[PARTY_KEY],[PRODUCT_LINE_CODE],
     [INCEPTION_DATE],[EXPIRY_DATE],[STATUS],[ANNUAL_PREMIUM])
SELECT
    ps.POLICY_KEY,
    ps.POLICY_NUMBER,
    ps.PARTY_KEY,
    ps.PRODUCT_LINE_CODE,
    CAST(ps.INCEPTION_DATE AS DATE),
    CAST(ps.EXPIRY_DATE AS DATE),
    ps.STATUS,
    ps.ANNUAL_PREMIUM
FROM
    #policy_staging ps
    INNER JOIN #division_dist d ON ps.PARTY_KEY = d.PARTY_KEY
WHERE
    d.SQLSERVER = 'Y';

-- ============================================================================
-- Clean up staging tables
-- ============================================================================

DROP TABLE #party_staging;
DROP TABLE #division_dist;
DROP TABLE #policy_staging;
DROP TABLE #claim_staging;

-- ============================================================================
-- Execute seed data procedures
-- ============================================================================

EXEC [claims].[usp_LoadClaimSeedData];
EXEC [billing].[usp_LoadBillingSeedData];

PRINT 'All P&C Claims & Billing seed data loaded successfully.'
PRINT 'Policyholders (DIM_CLAIMANT): ~5,250'
PRINT 'Policies (POLICY_HEADER): filtered to SQL Server subset'
GO
