/*
 *  pandc_seed_reference_data.sql
 *
 *  Seed reference/dimension data for the P&C Claims & Billing division.
 *  Loads DIM_CLAIMANT (12 of 20 conformed policyholders who have claims),
 *  DIM_PRODUCT_LINE, DIM_PERIL, DIM_CHANNEL, and POLICY_HEADER.
 *  PARTY_KEY is the conformed key linking to all other divisions.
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
    ('ACC',   'Accidental Damage',        'MOT,HOM'),
    ('THEFT', 'Theft',                    'MOT,HOM'),
    ('FIRE',  'Fire',                     'HOM'),
    ('FLOOD', 'Flood / Water Damage',     'HOM'),
    ('WS',    'Windscreen / Storm',       'MOT,HOM'),
    ('LIAB',  'Third Party Liability',    'MOT');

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
-- DIM_CLAIMANT (12 policyholders with claims in this division)
-- ============================================================================

INSERT INTO [dim].[DIM_CLAIMANT]
    ([CLAIMANT_KEY],[PARTY_KEY],[PARTY_REF],[NI_NUMBER],[TITLE],[FIRST_NAME],[LAST_NAME],[DATE_OF_BIRTH],[GENDER],[EMAIL],[PHONE],[ADDRESS_LINE_1],[ADDRESS_LINE_2],[CITY],[COUNTY],[POSTCODE],[COUNTRY])
VALUES
    (1, 100001,'AGS-0000001','AB123456C','Mr','James','Thompson','1978-03-15','M','j.thompson@example.co.uk','07700 900100','14 Elm Close',NULL,'Bristol','Avon','BS1 4DJ','GB'),
    (2, 100002,'AGS-0000002','CD234567D','Mrs','Sarah','Williams','1985-07-22','F','s.williams@example.co.uk','07700 900101','27 Oak Avenue',NULL,'Manchester','Greater Manchester','M1 2AB','GB'),
    (3, 100003,'AGS-0000003','EF345678E','Mr','David','Brown','1972-11-03','M','d.brown@example.co.uk','07700 900102','8 Maple Drive',NULL,'Birmingham','West Midlands','B2 5QR','GB'),
    (4, 100005,'AGS-0000005','IJ567890G','Mr','Michael','Taylor','1968-09-10','M','m.taylor@example.co.uk','07700 900104','3 Birch Road',NULL,'Glasgow','Strathclyde','G1 1AA','GB'),
    (5, 100006,'AGS-0000006','KL678901H','Mrs','Helen','Davies','1982-04-17','F','h.davies@example.co.uk','07700 900105','91 Pine Street',NULL,'Cardiff','South Glamorgan','CF10 2FE','GB'),
    (6, 100008,'AGS-0000008','OP890123J','Mrs','Catherine','Evans','1988-06-30','F','c.evans@example.co.uk','07700 900107','44 Willow Way',NULL,'Liverpool','Merseyside','L1 8JQ','GB'),
    (7, 100009,'AGS-0000009','QR901234K','Mr','Andrew','Roberts','1965-02-14','M','a.roberts@example.co.uk','07700 900108','7 Hazel Grove',NULL,'Nottingham','Nottinghamshire','NG1 5FT','GB'),
    (8, 100010,'AGS-0000010','ST012345L','Ms','Laura','Clark','1993-08-21','F','l.clark@example.co.uk','07700 900109','33 Beech Crescent',NULL,'Southampton','Hampshire','SO14 7FL','GB'),
    (9, 100012,'AGS-0000012','WX234567N','Mrs','Susan','Walker','1980-10-12','F','s.walker@example.co.uk','07700 900111','19 Rowan Place',NULL,'Sheffield','South Yorkshire','S1 2EL','GB'),
    (10,100013,'AGS-0000013','YZ345678O','Mr','Thomas','Hall','1987-03-26','M','t.hall@example.co.uk','07700 900112','75 Larch Lane',NULL,'Brighton','East Sussex','BN1 1AE','GB'),
    (11,100017,'AGS-0000017','GH789012S','Mr','George','Green','1969-06-27','M','g.green@example.co.uk','07700 900116','10 Holly Terrace',NULL,'Exeter','Devon','EX1 1HN','GB'),
    (12,100020,'AGS-0000020','MN012345V','Mrs','Margaret','Scott','1966-11-16','F','m.scott@example.co.uk','07700 900119','84 Yew Lane',NULL,'Chester','Cheshire','CH1 2AN','GB');

-- ============================================================================
-- POLICY_HEADER (reference copy — policies that have claims or billing)
-- ============================================================================

INSERT INTO [claims].[POLICY_HEADER]
    ([POLICY_KEY],[POLICY_NUMBER],[PARTY_KEY],[PRODUCT_LINE_CODE],[INCEPTION_DATE],[EXPIRY_DATE],[STATUS],[ANNUAL_PREMIUM])
VALUES
    (200001,'POL-0123-000001',100001,'MOT','2023-01-15','2024-01-14','ACTIVE',485.50),
    (200002,'POL-0123-000002',100002,'HOM','2023-02-01','2024-01-31','ACTIVE',320.00),
    (200003,'POL-0123-000003',100003,'MOT','2023-03-10','2024-03-09','ACTIVE',612.75),
    (200005,'POL-0123-000005',100005,'MOT','2023-01-20','2024-01-19','ACTIVE',398.00),
    (200006,'POL-0123-000006',100006,'HOM','2023-05-12','2024-05-11','ACTIVE',455.25),
    (200008,'POL-0123-000008',100008,'MOT','2023-02-28','2024-02-27','ACTIVE',725.30),
    (200009,'POL-0123-000009',100009,'HOM','2023-07-15','2024-07-14','ACTIVE',289.50),
    (200010,'POL-0123-000010',100010,'MOT','2023-03-22','2024-03-21','ACTIVE',542.60),
    (200012,'POL-0123-000012',100012,'HOM','2023-09-10','2024-09-09','ACTIVE',375.80),
    (200013,'POL-0123-000013',100013,'MOT','2023-04-18','2024-04-17','CANCELLED',690.00),
    (200017,'POL-0123-000017',100017,'MOT','2023-06-14','2024-06-13','ACTIVE',355.90),
    (200020,'POL-0123-000020',100020,'MOT','2023-08-05','2024-08-04','ACTIVE',582.40);

-- ============================================================================
-- Execute seed data procedures
-- ============================================================================

EXEC [claims].[usp_LoadClaimSeedData];
EXEC [billing].[usp_LoadBillingSeedData];

PRINT 'All P&C Claims & Billing seed data loaded successfully.'
GO
