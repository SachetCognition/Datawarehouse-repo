-- fact_commercial_premium.sql
-- Consolidated commercial-lines premium fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  TPC-DS FACT_COMMERCIAL_PREMIUM  (~500 rows)
--   Re-cast of TPC-DS store_sales with P&C column aliases:
--     gross_premium   ← ss_sales_price → gross_premium
--     net_premium     ← ss_net_paid    → net_premium
--     ipt_amount      ← ss_ext_tax    → ipt_amount
--     commission_amount← ss_net_profit → commission_amount
--
-- TPC-DS legacy surrogate columns (ss_sold_date_sk, ss_item_sk, etc.) are not
-- carried forward; all references resolved via conformed dimension keys.

CREATE TABLE IF NOT EXISTS fact_commercial_premium (
    premium_key         INT             NOT NULL,
    party_key           INT             NOT NULL,       -- FK → dim_party
    product_line_code   VARCHAR(10)     NOT NULL,       -- FK → dim_product_line (LIA/EMP)
    provider_key        INT,                            -- FK → dim_provider (from DIM_AFFINITY_PARTNER)
    date_key            INT             NOT NULL,       -- FK → dim_date
    channel_code        VARCHAR(10),                    -- FK → dim_channel
    peril_code          VARCHAR(10),                    -- FK → dim_peril (EL/PI)
    gross_premium       DECIMAL(12,2)   NOT NULL,
    net_premium         DECIMAL(12,2),
    ipt_amount          DECIMAL(10,2),
    commission_amount   DECIMAL(10,2),
    policy_ref          VARCHAR(20),                    -- Cross-ref to commercial policy
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_comm_prem PRIMARY KEY (premium_key),
    CONSTRAINT fk_fcp_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key),
    CONSTRAINT fk_fcp_product FOREIGN KEY (product_line_code) REFERENCES dim_product_line (product_line_code),
    CONSTRAINT fk_fcp_provider FOREIGN KEY (provider_key) REFERENCES dim_provider (provider_key),
    CONSTRAINT fk_fcp_date FOREIGN KEY (date_key) REFERENCES dim_date (date_key),
    CONSTRAINT fk_fcp_channel FOREIGN KEY (channel_code) REFERENCES dim_channel (channel_code),
    CONSTRAINT fk_fcp_peril FOREIGN KEY (peril_code) REFERENCES dim_peril (peril_code)
);
