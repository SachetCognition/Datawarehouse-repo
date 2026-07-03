-- fact_digital_funnel.sql
-- Consolidated daily digital-funnel metrics fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  InsureCompare Snowflake ANALYTICS.FACT_DAILY_FUNNEL  (~10,000 rows)
--
-- Column-level lineage:
--   funnel_key          ← FACT_DAILY_FUNNEL.FUNNEL_KEY          (IDENTITY PK)
--   date_key            ← FACT_DAILY_FUNNEL.DATE_KEY            (FK to DIM_DATE)
--   product_line        ← FACT_DAILY_FUNNEL.PRODUCT_LINE        (MOT / HOM / TRV / PET)
--   device_type         ← FACT_DAILY_FUNNEL.DEVICE_TYPE         (DESKTOP / MOBILE / TABLET)
--   total_sessions      ← FACT_DAILY_FUNNEL.TOTAL_SESSIONS
--   unique_visitors     ← FACT_DAILY_FUNNEL.UNIQUE_VISITORS
--   quotes_started      ← FACT_DAILY_FUNNEL.QUOTES_STARTED
--   quotes_completed    ← FACT_DAILY_FUNNEL.QUOTES_COMPLETED
--   purchases           ← FACT_DAILY_FUNNEL.PURCHASES
--   bounce_rate         ← FACT_DAILY_FUNNEL.BOUNCE_RATE
--   avg_session_secs    ← FACT_DAILY_FUNNEL.AVG_SESSION_SECONDS
--   total_premium_bound ← FACT_DAILY_FUNNEL.TOTAL_PREMIUM_BOUND
--   total_commission    ← FACT_DAILY_FUNNEL.TOTAL_COMMISSION

CREATE TABLE IF NOT EXISTS fact_digital_funnel (
    funnel_key          INT             NOT NULL,
    date_key            INT             NOT NULL,       -- FK → dim_date
    product_line_code   VARCHAR(10)     NOT NULL,       -- FK → dim_product_line
    device_type         VARCHAR(10)     NOT NULL,       -- DESKTOP / MOBILE / TABLET
    total_sessions      INT             NOT NULL,
    unique_visitors     INT             NOT NULL,
    quotes_started      INT             DEFAULT 0,
    quotes_completed    INT             DEFAULT 0,
    purchases           INT             DEFAULT 0,
    bounce_rate         DECIMAL(5,4),
    avg_session_secs    INT,
    total_premium_bound DECIMAL(12,2),
    total_commission    DECIMAL(12,2),

    CONSTRAINT pk_fact_digital_funnel PRIMARY KEY (funnel_key),
    CONSTRAINT fk_fdf_date FOREIGN KEY (date_key) REFERENCES dim_date (date_key),
    CONSTRAINT fk_fdf_product FOREIGN KEY (product_line_code) REFERENCES dim_product_line (product_line_code)
);
