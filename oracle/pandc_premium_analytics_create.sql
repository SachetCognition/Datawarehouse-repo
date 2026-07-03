rem
rem  pandc_premium_analytics_create.sql
rem
rem  P&C Insurance Premium & Renewals Analytics — Star Schema
rem  Division: Oracle (Premium Analytics)
rem  Modelled on: UK personal lines insurer
rem
rem  Maps from Oracle SH sample schema:
rem    SALES        -> FACT_PREMIUM_BOOKING
rem    CUSTOMERS    -> DIM_POLICYHOLDER
rem    PRODUCTS     -> DIM_PRODUCT_LINE
rem    CHANNELS     -> DIM_DISTRIBUTION
rem    PROMOTIONS   -> DIM_AFFINITY_CAMPAIGN
rem    TIMES        -> DIM_DATE
rem    COUNTRIES    -> DIM_GEOGRAPHY
rem
rem  The original SH objects are preserved alongside these P&C tables.
rem  PARTY_KEY is the conformed key linking to all other divisions.
rem

SET FEEDBACK 1
SET NUMWIDTH 10
SET LINESIZE 120
SET TAB OFF
SET PAGESIZE 100
SET ECHO OFF

rem ============================================================================
rem  DIM_GEOGRAPHY — UK regions (re-cast of COUNTRIES)
rem ============================================================================

Prompt ******  Creating DIM_GEOGRAPHY table ....

CREATE TABLE dim_geography
(
   geography_key          NUMBER         NOT NULL,
   region_code            VARCHAR2(10)   NOT NULL,
   region_name            VARCHAR2(40)   NOT NULL,
   country_code           CHAR(2)        DEFAULT 'GB' NOT NULL,
   country_name           VARCHAR2(40)   DEFAULT 'United Kingdom' NOT NULL,
   CONSTRAINT dim_geography_pk
      PRIMARY KEY (geography_key)
);

COMMENT ON TABLE dim_geography
IS 'UK geographic regions for premium analytics (re-cast of SH.COUNTRIES)';

rem ============================================================================
rem  DIM_POLICYHOLDER — Conformed party (re-cast of CUSTOMERS)
rem ============================================================================

Prompt ******  Creating DIM_POLICYHOLDER table ....

CREATE TABLE dim_policyholder
(
   policyholder_key       NUMBER         NOT NULL,
   party_key              NUMBER         NOT NULL,
   party_ref              VARCHAR2(20)   NOT NULL,
   ni_number              VARCHAR2(12),
   title                  VARCHAR2(10),
   first_name             VARCHAR2(40)   NOT NULL,
   last_name              VARCHAR2(40)   NOT NULL,
   date_of_birth          DATE           NOT NULL,
   gender                 CHAR(1)        NOT NULL,
   email                  VARCHAR2(100),
   phone                  VARCHAR2(25),
   address_line_1         VARCHAR2(100)  NOT NULL,
   address_line_2         VARCHAR2(100),
   city                   VARCHAR2(40)   NOT NULL,
   county                 VARCHAR2(40),
   postcode               VARCHAR2(10)   NOT NULL,
   country                CHAR(2)        DEFAULT 'GB' NOT NULL,
   geography_key          NUMBER,
   income_level           VARCHAR2(30),
   credit_limit           NUMBER,
   eff_from               DATE,
   eff_to                 DATE,
   current_flag            VARCHAR2(1)   DEFAULT 'Y',
   CONSTRAINT dim_policyholder_pk
      PRIMARY KEY (policyholder_key),
   CONSTRAINT dim_policyholder_geo_fk
      FOREIGN KEY (geography_key) REFERENCES dim_geography (geography_key)
);

COMMENT ON TABLE dim_policyholder
IS 'Conformed policyholder dimension (re-cast of SH.CUSTOMERS). PARTY_KEY threads across all divisions.';

rem ============================================================================
rem  DIM_PRODUCT_LINE — Motor / Home / Travel / Pet (re-cast of PRODUCTS)
rem ============================================================================

Prompt ******  Creating DIM_PRODUCT_LINE table ....

CREATE TABLE dim_product_line
(
   product_line_key       NUMBER(6)      NOT NULL,
   product_line_code      VARCHAR2(10)   NOT NULL,
   product_line_desc      VARCHAR2(50)   NOT NULL,
   product_category       VARCHAR2(30)   NOT NULL,
   product_subcategory    VARCHAR2(50),
   regulatory_class       VARCHAR2(20),
   prod_status            VARCHAR2(20)   DEFAULT 'ACTIVE' NOT NULL,
   prod_list_price        NUMBER(8,2),
   prod_min_price         NUMBER(8,2),
   prod_eff_from          DATE,
   prod_eff_to            DATE,
   prod_valid             VARCHAR2(1)    DEFAULT 'Y',
   CONSTRAINT dim_product_line_pk
      PRIMARY KEY (product_line_key)
);

COMMENT ON TABLE dim_product_line
IS 'Insurance product lines: Motor, Home, Travel, Pet (re-cast of SH.PRODUCTS)';

rem ============================================================================
rem  DIM_DISTRIBUTION — Broker / PCW / Direct / Affinity (re-cast of CHANNELS)
rem ============================================================================

Prompt ******  Creating DIM_DISTRIBUTION table ....

CREATE TABLE dim_distribution
(
   distribution_key       NUMBER         NOT NULL,
   channel_code           VARCHAR2(10)   NOT NULL,
   channel_desc           VARCHAR2(50)   NOT NULL,
   channel_class          VARCHAR2(20)   NOT NULL,
   broker_key             NUMBER,
   broker_code            VARCHAR2(10),
   broker_name            VARCHAR2(100),
   broker_type            VARCHAR2(20),
   fca_number             VARCHAR2(15),
   commission_rate        NUMBER(5,2),
   CONSTRAINT dim_distribution_pk
      PRIMARY KEY (distribution_key)
);

COMMENT ON TABLE dim_distribution
IS 'Distribution channel dimension: broker, PCW, direct, affinity (re-cast of SH.CHANNELS)';

rem ============================================================================
rem  DIM_AFFINITY_CAMPAIGN — Affinity / promo campaigns (re-cast of PROMOTIONS)
rem ============================================================================

Prompt ******  Creating DIM_AFFINITY_CAMPAIGN table ....

CREATE TABLE dim_affinity_campaign
(
   campaign_key           NUMBER(6)      NOT NULL,
   campaign_name          VARCHAR2(60)   NOT NULL,
   campaign_type          VARCHAR2(30)   NOT NULL,
   campaign_subtype       VARCHAR2(30),
   partner_name           VARCHAR2(60),
   campaign_cost          NUMBER(10,2),
   campaign_begin_date    DATE           NOT NULL,
   campaign_end_date      DATE           NOT NULL,
   lob_applicable         VARCHAR2(30),
   CONSTRAINT dim_affinity_campaign_pk
      PRIMARY KEY (campaign_key)
);

COMMENT ON TABLE dim_affinity_campaign
IS 'Affinity partner and PCW campaigns (re-cast of SH.PROMOTIONS)';

rem ============================================================================
rem  DIM_DATE — Calendar dimension (re-cast of TIMES)
rem ============================================================================

Prompt ******  Creating DIM_DATE table ....

CREATE TABLE dim_date
(
   date_key                  DATE          NOT NULL,
   day_name                  VARCHAR2(9)   NOT NULL,
   day_number_in_week        NUMBER(1)     NOT NULL,
   day_number_in_month       NUMBER(2)     NOT NULL,
   calendar_week_number      NUMBER(2)     NOT NULL,
   fiscal_week_number        NUMBER(2)     NOT NULL,
   week_ending_day           DATE          NOT NULL,
   calendar_month_number     NUMBER(2)     NOT NULL,
   fiscal_month_number       NUMBER(2)     NOT NULL,
   calendar_month_desc       VARCHAR2(8)   NOT NULL,
   calendar_month_name       VARCHAR2(9)   NOT NULL,
   calendar_quarter_desc     CHAR(7)       NOT NULL,
   calendar_quarter_number   NUMBER(1)     NOT NULL,
   fiscal_quarter_desc       CHAR(7)       NOT NULL,
   fiscal_quarter_number     NUMBER(1)     NOT NULL,
   calendar_year             NUMBER(4)     NOT NULL,
   fiscal_year               NUMBER(4)     NOT NULL,
   underwriting_year         NUMBER(4),
   is_bank_holiday           CHAR(1)       DEFAULT 'N',
   CONSTRAINT dim_date_pk
      PRIMARY KEY (date_key)
);

COMMENT ON TABLE dim_date
IS 'Calendar/date dimension for premium analytics (re-cast of SH.TIMES)';

rem ============================================================================
rem  FACT_PREMIUM_BOOKING — Premium fact table (re-cast of SALES)
rem ============================================================================

Prompt ******  Creating FACT_PREMIUM_BOOKING table ....

CREATE TABLE fact_premium_booking
(
   booking_key         NUMBER         NOT NULL,
   product_line_key    NUMBER(6)      NOT NULL,
   policyholder_key    NUMBER         NOT NULL,
   party_key           NUMBER         NOT NULL,
   date_key            DATE           NOT NULL,
   distribution_key    NUMBER         NOT NULL,
   campaign_key        NUMBER(6)      NOT NULL,
   geography_key       NUMBER         NOT NULL,
   policy_number       VARCHAR2(20),
   transaction_type    VARCHAR2(15)   NOT NULL,
   gross_premium       NUMBER(10,2)   NOT NULL,
   ipt_amount          NUMBER(10,2)   NOT NULL,
   net_premium         NUMBER(10,2)   NOT NULL,
   commission_amount   NUMBER(10,2),
   instalment_count    NUMBER(3),
   CONSTRAINT fact_premium_booking_pk
      PRIMARY KEY (booking_key),
   CONSTRAINT fpb_product_fk
      FOREIGN KEY (product_line_key) REFERENCES dim_product_line (product_line_key),
   CONSTRAINT fpb_policyholder_fk
      FOREIGN KEY (policyholder_key) REFERENCES dim_policyholder (policyholder_key),
   CONSTRAINT fpb_date_fk
      FOREIGN KEY (date_key) REFERENCES dim_date (date_key),
   CONSTRAINT fpb_distribution_fk
      FOREIGN KEY (distribution_key) REFERENCES dim_distribution (distribution_key),
   CONSTRAINT fpb_campaign_fk
      FOREIGN KEY (campaign_key) REFERENCES dim_affinity_campaign (campaign_key),
   CONSTRAINT fpb_geography_fk
      FOREIGN KEY (geography_key) REFERENCES dim_geography (geography_key)
)
 PARTITION BY RANGE (date_key)
 (
    PARTITION PREM_2022 VALUES LESS THAN
       (TO_DATE('2023-01-01','YYYY-MM-DD','NLS_DATE_LANGUAGE = American')),
    PARTITION PREM_H1_2023 VALUES LESS THAN
       (TO_DATE('2023-07-01','YYYY-MM-DD','NLS_DATE_LANGUAGE = American')),
    PARTITION PREM_H2_2023 VALUES LESS THAN
       (TO_DATE('2024-01-01','YYYY-MM-DD','NLS_DATE_LANGUAGE = American')),
    PARTITION PREM_H1_2024 VALUES LESS THAN
       (TO_DATE('2024-07-01','YYYY-MM-DD','NLS_DATE_LANGUAGE = American'))
 )
;

COMMENT ON TABLE fact_premium_booking
IS 'Premium booking fact table (re-cast of SH.SALES). Grain: one row per premium transaction.';

rem ============================================================================
rem  FACT_PREMIUM_COST — Acquisition cost fact (re-cast of COSTS)
rem ============================================================================

Prompt ******  Creating FACT_PREMIUM_COST table ....

CREATE TABLE fact_premium_cost
(
   product_line_key    NUMBER         NOT NULL,
   date_key            DATE           NOT NULL,
   campaign_key        NUMBER         NOT NULL,
   distribution_key    NUMBER         NOT NULL,
   acquisition_cost    NUMBER(10,2)   NOT NULL,
   expected_loss_ratio NUMBER(5,4),
   CONSTRAINT fpc_product_fk
      FOREIGN KEY (product_line_key) REFERENCES dim_product_line (product_line_key),
   CONSTRAINT fpc_date_fk
      FOREIGN KEY (date_key)         REFERENCES dim_date (date_key),
   CONSTRAINT fpc_campaign_fk
      FOREIGN KEY (campaign_key)     REFERENCES dim_affinity_campaign (campaign_key),
   CONSTRAINT fpc_distribution_fk
      FOREIGN KEY (distribution_key) REFERENCES dim_distribution (distribution_key)
)
 PARTITION BY RANGE (date_key)
 (
    PARTITION COST_2022 VALUES LESS THAN
       (TO_DATE('2023-01-01','YYYY-MM-DD','NLS_CALENDAR=GREGORIAN')) COMPRESS,
    PARTITION COST_H1_2023 VALUES LESS THAN
       (TO_DATE('2023-07-01','YYYY-MM-DD','NLS_CALENDAR=GREGORIAN')) COMPRESS,
    PARTITION COST_H2_2023 VALUES LESS THAN
       (TO_DATE('2024-01-01','YYYY-MM-DD','NLS_CALENDAR=GREGORIAN')) COMPRESS,
    PARTITION COST_H1_2024 VALUES LESS THAN
       (TO_DATE('2024-07-01','YYYY-MM-DD','NLS_CALENDAR=GREGORIAN'))
 )
;

COMMENT ON TABLE fact_premium_cost
IS 'Acquisition cost fact (re-cast of SH.COSTS). Grain: product/date/campaign/channel.';

rem ============================================================================
rem  Analytical views (re-cast of SH PROFITS view)
rem ============================================================================

Prompt ******  Creating views ....

CREATE OR REPLACE VIEW vw_premium_profitability
 AS SELECT
  f.distribution_key,
  f.policyholder_key,
  f.party_key,
  f.product_line_key,
  f.campaign_key,
  f.date_key,
  c.acquisition_cost,
  f.gross_premium,
  f.net_premium,
  f.commission_amount,
  f.gross_premium - NVL(c.acquisition_cost, 0) - NVL(f.commission_amount, 0) AS underwriting_margin
 FROM
  fact_premium_cost c, fact_premium_booking f
 WHERE c.product_line_key = f.product_line_key
   AND c.date_key = f.date_key
   AND c.distribution_key = f.distribution_key
   AND c.campaign_key = f.campaign_key;

Prompt ******  Creating materialized views ....

CREATE MATERIALIZED VIEW mv_monthly_premium_summary
   ENABLE QUERY REWRITE
   AS
   SELECT   d.calendar_month_desc,
            pl.product_line_code,
            pl.product_line_desc,
            SUM(f.gross_premium)     AS total_gwp,
            SUM(f.net_premium)       AS total_nwp,
            SUM(f.ipt_amount)        AS total_ipt,
            SUM(f.commission_amount) AS total_commission,
            COUNT(*)                 AS booking_count
   FROM     fact_premium_booking f,
            dim_date d,
            dim_product_line pl
   WHERE    f.date_key = d.date_key
      AND   f.product_line_key = pl.product_line_key
   GROUP BY d.calendar_month_desc, pl.product_line_code, pl.product_line_desc;

CREATE MATERIALIZED VIEW mv_channel_lob_premium
   ENABLE QUERY REWRITE
   AS
   SELECT   d.week_ending_day,
            pl.product_line_code,
            dist.channel_desc,
            SUM(f.gross_premium)     AS weekly_gwp,
            f.distribution_key,
            f.campaign_key
   FROM     fact_premium_booking f,
            dim_date d,
            dim_product_line pl,
            dim_distribution dist
   WHERE    f.date_key = d.date_key
      AND   f.product_line_key = pl.product_line_key
      AND   f.distribution_key = dist.distribution_key
   GROUP BY d.week_ending_day,
            pl.product_line_code,
            dist.channel_desc,
            f.distribution_key,
            f.campaign_key;

rem ============================================================================
rem  Seed reference data
rem ============================================================================

Prompt ******  Inserting DIM_GEOGRAPHY seed data ....

INSERT INTO dim_geography VALUES (1, 'SOUTH_WEST', 'South West England', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (2, 'NORTH_WEST', 'North West England', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (3, 'WEST_MIDS', 'West Midlands', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (4, 'YORKSHIRE', 'Yorkshire and the Humber', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (5, 'SCOTLAND', 'Scotland', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (6, 'WALES', 'Wales', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (7, 'EAST_MIDS', 'East Midlands', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (8, 'SOUTH_EAST', 'South East England', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (9, 'NORTH_EAST', 'North East England', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (10, 'EAST', 'East of England', 'GB', 'United Kingdom');
INSERT INTO dim_geography VALUES (11, 'LONDON', 'London', 'GB', 'United Kingdom');

Prompt ******  Inserting DIM_PRODUCT_LINE seed data ....

INSERT INTO dim_product_line VALUES (1, 'MOT', 'Motor Insurance', 'PERSONAL', 'Private Car', 'GENERAL_INSURANCE', 'ACTIVE', 485.00, 250.00, DATE '2020-01-01', NULL, 'Y');
INSERT INTO dim_product_line VALUES (2, 'HOM', 'Home Insurance', 'PERSONAL', 'Buildings & Contents', 'GENERAL_INSURANCE', 'ACTIVE', 380.00, 180.00, DATE '2020-01-01', NULL, 'Y');
INSERT INTO dim_product_line VALUES (3, 'TRV', 'Travel Insurance', 'PERSONAL', 'Annual Multi-Trip', 'GENERAL_INSURANCE', 'ACTIVE', 120.00, 45.00, DATE '2020-01-01', NULL, 'Y');
INSERT INTO dim_product_line VALUES (4, 'PET', 'Pet Insurance', 'PERSONAL', 'Lifetime Cover', 'GENERAL_INSURANCE', 'ACTIVE', 210.00, 95.00, DATE '2020-01-01', NULL, 'Y');

Prompt ******  Inserting DIM_DISTRIBUTION seed data ....

INSERT INTO dim_distribution VALUES (1, 'BRK', 'Insurance Broker', 'INTERMEDIATED', 300001, 'BRK-001', 'Hastings Direct Broking', 'BROKER', 'FCA-311492', 12.50);
INSERT INTO dim_distribution VALUES (2, 'PCW', 'Price Comparison Website', 'INTERMEDIATED', NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO dim_distribution VALUES (3, 'DIR', 'Direct (Phone/Web)', 'DIRECT', NULL, NULL, NULL, NULL, NULL, NULL);
INSERT INTO dim_distribution VALUES (4, 'AFF', 'Affinity Partner', 'INTERMEDIATED', 300003, 'BRK-003', 'Tesco Underwriting (Affinity)', 'AFFINITY', 'FCA-313250', 10.00);
INSERT INTO dim_distribution VALUES (5, 'BRK', 'Insurance Broker', 'INTERMEDIATED', 300002, 'BRK-002', 'Swinton Group', 'BROKER', 'FCA-308958', 15.00);
INSERT INTO dim_distribution VALUES (6, 'BRK', 'Insurance Broker', 'INTERMEDIATED', 300004, 'BRK-004', 'Endsleigh Insurance Services', 'BROKER', 'FCA-304107', 14.00);
INSERT INTO dim_distribution VALUES (7, 'AFF', 'Affinity Partner', 'INTERMEDIATED', 300005, 'BRK-005', 'AA Insurance Services', 'AFFINITY', 'FCA-310120', 11.50);

Prompt ******  Inserting DIM_AFFINITY_CAMPAIGN seed data ....

INSERT INTO dim_affinity_campaign VALUES (1, 'No Campaign', 'NONE', NULL, NULL, 0, DATE '2020-01-01', DATE '2099-12-31', NULL);
INSERT INTO dim_affinity_campaign VALUES (2, 'Tesco Clubcard Motor 2023', 'AFFINITY', 'CLUBCARD', 'Tesco Bank', 25000.00, DATE '2023-01-01', DATE '2023-12-31', 'MOT');
INSERT INTO dim_affinity_campaign VALUES (3, 'AA Home Starter 2023', 'AFFINITY', 'MEMBERSHIP', 'AA', 15000.00, DATE '2023-03-01', DATE '2023-09-30', 'HOM');
INSERT INTO dim_affinity_campaign VALUES (4, 'CompareTheMarket Motor Q1', 'PCW', 'SPONSORSHIP', 'Compare The Market', 50000.00, DATE '2023-01-01', DATE '2023-03-31', 'MOT');
INSERT INTO dim_affinity_campaign VALUES (5, 'GoCompare Home Spring', 'PCW', 'SPONSORSHIP', 'GoCompare', 35000.00, DATE '2023-04-01', DATE '2023-06-30', 'HOM');
INSERT INTO dim_affinity_campaign VALUES (6, 'MoneySupermarket Travel Summer', 'PCW', 'BANNER', 'MoneySupermarket', 20000.00, DATE '2023-06-01', DATE '2023-08-31', 'TRV');

COMMIT;

Prompt ******  Oracle P&C Premium Analytics schema created successfully.
