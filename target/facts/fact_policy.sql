-- fact_policy.sql
-- Consolidated policy fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  Teradata POLICY                (15,662 rows — policy administration master)
-- Cross-ref:       SQL Server POLICY_HEADER       (same policy set, claims-billing perspective)
-- Enrichment:      InsureCompare CONVERSION       (2,084 rows — quotes bound via comparison site)
--
-- POLICY_KEY and POLICY_NUMBER join across Teradata POLICY ↔ SQL Server POLICY_HEADER.
-- InsureCompare conversions link via PARTY_KEY overlap (~2,100 customers).

CREATE TABLE IF NOT EXISTS fact_policy (
    policy_key          INT             NOT NULL,
    policy_number       VARCHAR(20)     NOT NULL,
    party_key           INT             NOT NULL,       -- FK → dim_party
    product_line_code   VARCHAR(10)     NOT NULL,       -- FK → dim_product_line
    inception_date      DATE            NOT NULL,
    expiry_date         DATE            NOT NULL,
    renewal_count       INT             DEFAULT 0,
    status              VARCHAR(10)     NOT NULL,       -- ACTIVE / LAPSED / CANCELLED / NTU
    channel_code        VARCHAR(10)     NOT NULL,       -- FK → dim_channel
    provider_key        INT,                            -- FK → dim_provider (resolved from BROKER_KEY)
    annual_premium      DECIMAL(10,2)   NOT NULL,
    ipt_amount          DECIMAL(10,2),                  -- Insurance Premium Tax
    underwriting_year   SMALLINT,
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    modified_ts         TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_policy PRIMARY KEY (policy_key),
    CONSTRAINT fk_fp_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key),
    CONSTRAINT fk_fp_product FOREIGN KEY (product_line_code) REFERENCES dim_product_line (product_line_code),
    CONSTRAINT fk_fp_channel FOREIGN KEY (channel_code) REFERENCES dim_channel (channel_code),
    CONSTRAINT fk_fp_provider FOREIGN KEY (provider_key) REFERENCES dim_provider (provider_key)
);
