/*
 *  insurecompare_seed_analytics.sql
 *
 *  Seeds the Snowflake analytics warehouse with aggregated data derived
 *  from the InsureCompare operational seed data. In production these
 *  would be populated by dbt models or Snowflake tasks; here we load
 *  pre-computed aggregates from CSV via Snowflake stages.
 *
 *  Run AFTER insurecompare_analytics_ddl.sql.
 *
 *  Usage:
 *    -- Create stage pointing to seed data location:
 *    CREATE OR REPLACE STAGE INSURECOMPARE_ANALYTICS.RAW.SEED_STAGE
 *      URL = 's3://bucket/comparison-seed-data/'  -- or local @~ stage
 *      FILE_FORMAT = (TYPE = 'CSV' SKIP_HEADER = 1 FIELD_OPTIONALLY_ENCLOSED_BY = '"');
 *
 *    -- Then run this script:
 *    !source insurecompare_seed_analytics.sql
 */

USE DATABASE INSURECOMPARE_ANALYTICS;
USE SCHEMA ANALYTICS;

-- ============================================================================
-- DIM_DATE — generate 3 years of calendar dates (2022-2024)
-- ============================================================================

INSERT INTO DIM_DATE
SELECT
    TO_NUMBER(TO_CHAR(d.CALENDAR_DATE, 'YYYYMMDD'))      AS DATE_KEY,
    d.CALENDAR_DATE,
    DAYNAME(d.CALENDAR_DATE)                               AS DAY_OF_WEEK,
    DAY(d.CALENDAR_DATE)                                   AS DAY_OF_MONTH,
    WEEKOFYEAR(d.CALENDAR_DATE)                            AS WEEK_OF_YEAR,
    MONTH(d.CALENDAR_DATE)                                 AS MONTH_NUM,
    MONTHNAME(d.CALENDAR_DATE)                             AS MONTH_NAME,
    QUARTER(d.CALENDAR_DATE)                               AS QUARTER,
    YEAR(d.CALENDAR_DATE)                                  AS YEAR,
    CASE WHEN DAYOFWEEK(d.CALENDAR_DATE) IN (0, 6) THEN TRUE ELSE FALSE END AS IS_WEEKEND,
    FALSE                                                  AS IS_UK_HOLIDAY,
    CASE WHEN MONTH(d.CALENDAR_DATE) >= 4
         THEN YEAR(d.CALENDAR_DATE)
         ELSE YEAR(d.CALENDAR_DATE) - 1 END                AS FISCAL_YEAR,
    CASE WHEN MONTH(d.CALENDAR_DATE) >= 4
         THEN CEIL((MONTH(d.CALENDAR_DATE) - 3) / 3.0)
         ELSE CEIL((MONTH(d.CALENDAR_DATE) + 9) / 3.0) END AS FISCAL_QUARTER
FROM (
    SELECT DATEADD(DAY, SEQ4(), '2022-01-01'::DATE) AS CALENDAR_DATE
    FROM TABLE(GENERATOR(ROWCOUNT => 1096))
) d
WHERE d.CALENDAR_DATE <= '2024-12-31';

-- ============================================================================
-- DIM_PROVIDER — initial load (SCD Type 2, all current)
-- ============================================================================

-- In production, loaded from SQL Server CDC or Fivetran sync.
-- Here we seed from the provider_seed.csv via file format.

CREATE OR REPLACE FILE FORMAT INSURECOMPARE_ANALYTICS.RAW.CSV_FORMAT
    TYPE = 'CSV'
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    NULL_IF = ('');

/*
-- To load from stage:
COPY INTO ANALYTICS.DIM_PROVIDER (
    PROVIDER_DIM_KEY, PROVIDER_KEY, PROVIDER_CODE, PROVIDER_NAME,
    PROVIDER_TYPE, FCA_NUMBER, API_STATUS, COMMISSION_RATE,
    PRODUCTS_OFFERED, EFF_FROM, EFF_TO, IS_CURRENT
)
FROM (
    SELECT
        $1,  -- provider_key used as dim key initially
        $1, $2, $3, $5, $4, $6, $7, $9,
        $10::DATE, NULL, TRUE
    FROM @RAW.SEED_STAGE/provider_seed.csv
    (FILE_FORMAT => RAW.CSV_FORMAT)
);
*/

-- Inline seed for 30 providers (small enough to inline)
-- In production this would come from the stage COPY above.

INSERT INTO DIM_PROVIDER (PROVIDER_DIM_KEY, PROVIDER_KEY, PROVIDER_CODE,
    PROVIDER_NAME, PROVIDER_TYPE, FCA_NUMBER, API_STATUS, COMMISSION_RATE,
    PRODUCTS_OFFERED, EFF_FROM, EFF_TO, IS_CURRENT)
SELECT
    ROW_NUMBER() OVER (ORDER BY $1),
    $1, $2, $3, $5, $4, $6, $7, $9, $10::DATE, NULL, TRUE
FROM VALUES
    (500001,'PRV-001','Aviva Insurance','FCA-500011','INSURER','LIVE',7.50,450,'HOM,MOT','2020-03-15'),
    (500002,'PRV-002','Direct Line Group','FCA-500034','INSURER','LIVE',8.20,320,'HOM,MOT,PET','2020-01-22'),
    (500003,'PRV-003','Admiral Group','FCA-500057','INSURER','LIVE',9.10,280,'HOM,MOT,TRV','2020-06-08'),
    (500004,'PRV-004','AXA UK','FCA-500080','INSURER','LIVE',6.80,510,'HOM,MOT','2020-09-14'),
    (500005,'PRV-005','Zurich Insurance UK','FCA-500103','INSURER','LIVE',7.90,400,'MOT,TRV','2020-12-01'),
    (500006,'PRV-006','Allianz UK','FCA-500126','INSURER','LIVE',10.30,380,'HOM,MOT,PET,TRV','2021-02-15'),
    (500007,'PRV-007','RSA Insurance','FCA-500149','INSURER','LIVE',8.50,290,'HOM,MOT','2021-05-20'),
    (500008,'PRV-008','LV= Insurance','FCA-500172','INSURER','LIVE',7.20,350,'HOM,MOT,TRV','2021-07-10'),
    (500009,'PRV-009','esure Group','FCA-500195','MGA','LIVE',11.40,240,'MOT','2020-04-30'),
    (500010,'PRV-010','Hastings Direct','FCA-500218','INSURER','LIVE',9.80,310,'HOM,MOT','2020-08-12'),
    (500011,'PRV-011','Privilege Insurance','FCA-500241','INSURER','LIVE',8.00,370,'MOT,PET','2021-01-05'),
    (500012,'PRV-012','1st Central','FCA-500264','MGA','LIVE',12.50,220,'MOT','2021-04-18'),
    (500013,'PRV-013','Markerstudy Group','FCA-500287','INSURER','LIVE',10.00,260,'HOM,MOT','2020-11-25'),
    (500014,'PRV-014','Sabre Insurance','FCA-500310','INSURER','LIVE',13.20,300,'MOT','2021-06-30'),
    (500015,'PRV-015','ERS Insurance','FCA-500333','INSURER','LIVE',9.50,340,'HOM,MOT,TRV','2020-02-08'),
    (500016,'PRV-016','NFU Mutual','FCA-500356','INSURER','LIVE',6.50,480,'HOM,MOT,PET','2020-07-22'),
    (500017,'PRV-017','Ecclesiastical Insurance','FCA-500379','INSURER','LIVE',7.80,420,'HOM','2021-03-14'),
    (500018,'PRV-018','Hiscox UK','FCA-500402','INSURER','LIVE',8.90,360,'HOM','2020-10-05'),
    (500019,'PRV-019','Chubb UK','FCA-500425','LLOYD_SYNDICATE','LIVE',6.20,550,'HOM,MOT','2021-08-20'),
    (500020,'PRV-020','Markel UK','FCA-500448','MGA','LIVE',11.80,270,'HOM,PET','2020-05-16'),
    (500021,'PRV-021','Tokio Marine Kiln','FCA-500471','LLOYD_SYNDICATE','STAGING',5.80,600,'HOM','2022-01-10'),
    (500022,'PRV-022','QBE Insurance','FCA-500494','INSURER','LIVE',9.30,330,'HOM,MOT','2021-09-28'),
    (500023,'PRV-023','Covea Insurance','FCA-500517','INSURER','LIVE',8.10,305,'MOT,TRV','2020-03-02'),
    (500024,'PRV-024','Ageas UK','FCA-500540','INSURER','LIVE',7.60,390,'HOM,MOT,PET,TRV','2021-11-15'),
    (500025,'PRV-025','AA Insurance','FCA-500563','INSURER','LIVE',10.50,250,'MOT','2020-06-28'),
    (500026,'PRV-026','RAC Insurance','FCA-500586','INSURER','LIVE',10.80,280,'MOT','2021-02-20'),
    (500027,'PRV-027','Saga Insurance','FCA-500609','INSURER','LIVE',7.00,410,'HOM,MOT,TRV','2020-09-05'),
    (500028,'PRV-028','Staysure','FCA-500632','MGA','SUSPENDED',14.00,200,'TRV','2021-05-12'),
    (500029,'PRV-029','AllClear Insurance','FCA-500655','INSURER','LIVE',11.20,230,'TRV','2021-07-25'),
    (500030,'PRV-030','By Miles','FCA-500678','MGA','LIVE',12.80,180,'MOT','2022-03-01')
AS t(c1,c2,c3,c4,c5,c6,c7,c8,c9,c10);

-- ============================================================================
-- DIM_CUSTOMER_SEGMENT — ML-derived segments
-- ============================================================================

INSERT INTO DIM_CUSTOMER_SEGMENT VALUES
    (1, 'DIGITAL_NATIVE', 'Digital Natives', 'Under-30 mobile-first users', 85.50, 0.1800, 3.2, 'LOW'),
    (2, 'PRICE_HUNTER', 'Price Hunters', 'Compare heavily, convert on cheapest', 42.30, 0.2200, 5.8, 'HIGH'),
    (3, 'LOYAL_RENEWER', 'Loyal Renewers', 'Auto-renew with minimal comparison', 120.80, 0.0900, 1.5, 'LOW'),
    (4, 'MULTI_POLICY', 'Multi-Policy Holders', 'Hold 2+ product lines', 195.60, 0.1500, 4.1, 'LOW'),
    (5, 'LAPSED', 'Lapsed Customers', 'No activity in 6+ months', 15.20, 0.0300, 0.8, 'HIGH'),
    (6, 'HIGH_VALUE', 'High Value', 'Top 10% by commission', 350.00, 0.2500, 2.9, 'LOW'),
    (7, 'NEW_PROSPECT', 'New Prospects', 'Registered < 30 days, no conversion yet', 0.00, 0.0800, 2.1, 'MEDIUM'),
    (8, 'REFERRER', 'Active Referrers', 'Referred 2+ customers', 180.40, 0.1200, 3.5, 'LOW'),
    (9, 'PANDC_OVERLAP', 'P&C Cross-Sell', 'Also exist in P&C insurer estate', 95.70, 0.1600, 2.7, 'LOW'),
    (10, 'YOUNG_DRIVER', 'Young Drivers', '17-25 motor-only, high premiums', 65.30, 0.1400, 4.5, 'MEDIUM');

-- ============================================================================
-- FACT_DAILY_FUNNEL — sample daily metrics
-- ============================================================================

-- Generate 365 days of funnel data for 2024 (simplified)
INSERT INTO FACT_DAILY_FUNNEL
SELECT
    ROW_NUMBER() OVER (ORDER BY dd.DATE_KEY, pl.PRODUCT_LINE),
    dd.DATE_KEY,
    pl.PRODUCT_LINE,
    dt.DEVICE_TYPE,
    src.UTM_SOURCE,
    -- Realistic volume distribution
    FLOOR(UNIFORM(200, 800, RANDOM()) *
        CASE pl.PRODUCT_LINE WHEN 'MOT' THEN 1.0 WHEN 'HOM' THEN 0.65
             WHEN 'TRV' THEN 0.35 WHEN 'PET' THEN 0.20 END *
        CASE dt.DEVICE_TYPE WHEN 'MOBILE' THEN 0.55 WHEN 'DESKTOP' THEN 0.35
             ELSE 0.10 END)                                         AS TOTAL_SESSIONS,
    FLOOR(UNIFORM(150, 600, RANDOM()) *
        CASE pl.PRODUCT_LINE WHEN 'MOT' THEN 1.0 WHEN 'HOM' THEN 0.65
             WHEN 'TRV' THEN 0.35 WHEN 'PET' THEN 0.20 END)        AS UNIQUE_VISITORS,
    FLOOR(UNIFORM(40, 200, RANDOM()) *
        CASE pl.PRODUCT_LINE WHEN 'MOT' THEN 1.0 WHEN 'HOM' THEN 0.65
             WHEN 'TRV' THEN 0.35 WHEN 'PET' THEN 0.20 END)        AS QUOTES_STARTED,
    FLOOR(UNIFORM(25, 140, RANDOM()) *
        CASE pl.PRODUCT_LINE WHEN 'MOT' THEN 1.0 WHEN 'HOM' THEN 0.65
             WHEN 'TRV' THEN 0.35 WHEN 'PET' THEN 0.20 END)        AS QUOTES_COMPLETED,
    FLOOR(UNIFORM(3, 20, RANDOM()) *
        CASE pl.PRODUCT_LINE WHEN 'MOT' THEN 1.0 WHEN 'HOM' THEN 0.65
             WHEN 'TRV' THEN 0.35 WHEN 'PET' THEN 0.20 END)        AS PURCHASES,
    ROUND(UNIFORM(5000, 25000, RANDOM()) *
        CASE pl.PRODUCT_LINE WHEN 'MOT' THEN 1.0 WHEN 'HOM' THEN 0.60
             WHEN 'TRV' THEN 0.15 WHEN 'PET' THEN 0.10 END, 2)     AS TOTAL_PREMIUM_BOUND,
    ROUND(UNIFORM(500, 3000, RANDOM()) *
        CASE pl.PRODUCT_LINE WHEN 'MOT' THEN 1.0 WHEN 'HOM' THEN 0.60
             WHEN 'TRV' THEN 0.15 WHEN 'PET' THEN 0.10 END, 2)     AS TOTAL_COMMISSION,
    ROUND(UNIFORM(60, 480, RANDOM()), 2)                             AS AVG_SESSION_DURATION,
    ROUND(UNIFORM(0.30, 0.65, RANDOM()), 4)                         AS BOUNCE_RATE,
    ROUND(UNIFORM(0.55, 0.80, RANDOM()), 4)                         AS START_TO_COMPLETE_RATE,
    ROUND(UNIFORM(0.08, 0.18, RANDOM()), 4)                         AS COMPLETE_TO_BUY_RATE
FROM DIM_DATE dd
CROSS JOIN (SELECT 'MOT' AS PRODUCT_LINE UNION ALL SELECT 'HOM'
            UNION ALL SELECT 'TRV' UNION ALL SELECT 'PET') pl
CROSS JOIN (SELECT 'MOBILE' AS DEVICE_TYPE UNION ALL SELECT 'DESKTOP'
            UNION ALL SELECT 'TABLET') dt
CROSS JOIN (SELECT 'google' AS UTM_SOURCE UNION ALL SELECT 'direct'
            UNION ALL SELECT 'social' UNION ALL SELECT 'email') src
WHERE dd.YEAR = 2024
  AND dd.CALENDAR_DATE <= '2024-06-30'
LIMIT 10000;

-- ============================================================================
-- AGG_QUOTE_PRICE_INDEX — regional price trends
-- ============================================================================

INSERT INTO AGG_QUOTE_PRICE_INDEX
SELECT
    ROW_NUMBER() OVER (ORDER BY dd.DATE_KEY, area.POSTCODE_AREA),
    dd.DATE_KEY,
    pl.PRODUCT_LINE,
    area.POSTCODE_AREA,
    area.REGION,
    FLOOR(UNIFORM(50, 500, RANDOM()))                      AS QUOTE_COUNT,
    ROUND(CASE pl.PRODUCT_LINE
        WHEN 'MOT' THEN UNIFORM(280, 650, RANDOM())
        WHEN 'HOM' THEN UNIFORM(120, 450, RANDOM())
        WHEN 'TRV' THEN UNIFORM(30, 150, RANDOM())
        WHEN 'PET' THEN UNIFORM(60, 250, RANDOM())
    END, 2)                                                 AS AVG_CHEAPEST_PREMIUM,
    ROUND(CASE pl.PRODUCT_LINE
        WHEN 'MOT' THEN UNIFORM(400, 900, RANDOM())
        WHEN 'HOM' THEN UNIFORM(200, 600, RANDOM())
        WHEN 'TRV' THEN UNIFORM(50, 200, RANDOM())
        WHEN 'PET' THEN UNIFORM(100, 350, RANDOM())
    END, 2)                                                 AS AVG_MEDIAN_PREMIUM,
    ROUND(CASE pl.PRODUCT_LINE
        WHEN 'MOT' THEN UNIFORM(800, 2500, RANDOM())
        WHEN 'HOM' THEN UNIFORM(400, 900, RANDOM())
        WHEN 'TRV' THEN UNIFORM(120, 400, RANDOM())
        WHEN 'PET' THEN UNIFORM(200, 600, RANDOM())
    END, 2)                                                 AS AVG_MOST_EXPENSIVE,
    ROUND(UNIFORM(-8.0, 12.0, RANDOM()), 2)               AS YOY_CHANGE_PCT,
    ROUND(UNIFORM(-3.0, 5.0, RANDOM()), 2)                AS MOM_CHANGE_PCT
FROM DIM_DATE dd
CROSS JOIN (SELECT 'MOT' AS PRODUCT_LINE UNION ALL SELECT 'HOM'
            UNION ALL SELECT 'TRV' UNION ALL SELECT 'PET') pl
CROSS JOIN (
    SELECT 'EC' AS POSTCODE_AREA, 'SE' AS REGION UNION ALL
    SELECT 'SW', 'SE' UNION ALL SELECT 'M', 'NW' UNION ALL
    SELECT 'B', 'WM' UNION ALL SELECT 'LS', 'YH' UNION ALL
    SELECT 'G', 'SC' UNION ALL SELECT 'EH', 'SC' UNION ALL
    SELECT 'CF', 'WA' UNION ALL SELECT 'BS', 'SW' UNION ALL
    SELECT 'L', 'NW' UNION ALL SELECT 'NE', 'NE' UNION ALL
    SELECT 'BN', 'SE' UNION ALL SELECT 'BT', 'NI'
) area
WHERE dd.MONTH_NUM = 1 AND dd.DAY_OF_MONTH = 1
  AND dd.YEAR BETWEEN 2022 AND 2024
LIMIT 2000;

-- ============================================================================
-- ML_FEATURES — sample feature store entries
-- ============================================================================

USE SCHEMA ML_FEATURES;

-- Seed ML_FEATURES_CONVERSION with sample features
-- In production, these would be computed by a dbt model or Snowpark job.
-- Omitted here to keep seed script focused on analytics layer.

-- ============================================================================
-- Summary
-- ============================================================================

SELECT 'ANALYTICS.DIM_DATE' AS TABLE_NAME, COUNT(*) AS ROW_COUNT
    FROM ANALYTICS.DIM_DATE
UNION ALL
SELECT 'ANALYTICS.DIM_PROVIDER', COUNT(*) FROM ANALYTICS.DIM_PROVIDER
UNION ALL
SELECT 'ANALYTICS.DIM_CUSTOMER_SEGMENT', COUNT(*)
    FROM ANALYTICS.DIM_CUSTOMER_SEGMENT
UNION ALL
SELECT 'ANALYTICS.FACT_DAILY_FUNNEL', COUNT(*)
    FROM ANALYTICS.FACT_DAILY_FUNNEL
UNION ALL
SELECT 'ANALYTICS.AGG_QUOTE_PRICE_INDEX', COUNT(*)
    FROM ANALYTICS.AGG_QUOTE_PRICE_INDEX;
