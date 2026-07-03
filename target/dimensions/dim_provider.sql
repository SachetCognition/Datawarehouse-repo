-- dim_provider.sql
-- Consolidated provider / broker / affinity partner dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Teradata        DIM_BROKER           (50 brokers; BROKER/AFFINITY/MGA types)
--   Oracle          DIM_DISTRIBUTION     (broker part — broker_key, FCA, commission)
--   TPC-DS          DIM_AFFINITY_PARTNER (4 partners; re-cast of store)
--   InsureCompare   PANEL_PROVIDER       (30 panel providers; INSURER/MGA/LLOYD_SYNDICATE)
--   Snowflake       DIM_PROVIDER         (SCD Type 2 provider dimension)
--
-- Dedup by FCA_NUMBER for cross-estate matching (4 confirmed matches:
-- Aviva FCA-500011, Direct Line FCA-500034, Admiral FCA-500057, AXA FCA-500080).
-- SCD Type 2 columns from Snowflake DIM_PROVIDER retained for history tracking.

CREATE TABLE IF NOT EXISTS dim_provider (
    provider_key        INT             NOT NULL,
    provider_code       VARCHAR(20)     NOT NULL,
    provider_name       VARCHAR(100)    NOT NULL,
    provider_type       VARCHAR(20)     NOT NULL,   -- BROKER / AFFINITY / MGA / INSURER / LLOYD_SYNDICATE
    fca_number          VARCHAR(15),                -- FCA registration — cross-estate dedup key
    commission_rate     DECIMAL(5,2),
    active_flag         CHAR(1)         DEFAULT 'Y',
    -- InsureCompare-specific attributes
    api_status          VARCHAR(10),                -- LIVE / STAGING / SUSPENDED
    avg_response_ms     INT,
    products_offered    VARCHAR(50),                -- Comma-separated: MOT,HOM,TRV,PET
    -- SCD Type 2 (from Snowflake DIM_PROVIDER)
    eff_from            DATE,
    eff_to              DATE,
    is_current          CHAR(1)         DEFAULT 'Y',
    -- Lineage
    source_system       VARCHAR(40),                -- PANDC_BROKER / PANDC_AFFINITY / INSURECOMPARE / BOTH

    CONSTRAINT pk_dim_provider PRIMARY KEY (provider_key)
);
