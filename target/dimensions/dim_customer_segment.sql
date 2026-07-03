-- dim_customer_segment.sql
-- ML-derived customer segmentation dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Source:
--   InsureCompare Snowflake  ANALYTICS.DIM_CUSTOMER_SEGMENT  (10 segments)
--
-- Net-new entity — no P&C equivalent exists. Retained from the InsureCompare
-- analytics warehouse for customer lifetime-value and churn-risk modelling.

CREATE TABLE IF NOT EXISTS dim_customer_segment (
    segment_key             INT             NOT NULL,
    segment_code            VARCHAR(20)     NOT NULL,
    segment_name            VARCHAR(50)     NOT NULL,
    segment_description     VARCHAR(200),
    avg_lifetime_value      DECIMAL(10,2),
    avg_conversion_rate     DECIMAL(5,4),
    avg_quotes_per_visit    DECIMAL(5,2),
    churn_risk              VARCHAR(10),            -- LOW / MEDIUM / HIGH

    CONSTRAINT pk_dim_customer_segment PRIMARY KEY (segment_key)
);
