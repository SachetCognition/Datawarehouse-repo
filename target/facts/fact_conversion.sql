-- fact_conversion.sql
-- Consolidated quote-to-bind conversion fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  InsureCompare SQL Server convert.CONVERSION  (2,084 rows)
--
-- Column-level lineage:
--   conversion_key      ← CONVERSION.CONVERSION_KEY      (IDENTITY PK)
--   quote_key           ← CONVERSION.QUOTE_KEY            (FK to QUOTE → fact_quote)
--   customer_key        ← CONVERSION.CUSTOMER_KEY         (FK to CUSTOMER_PROFILE)
--   party_key           ← resolved via CUSTOMER_PROFILE.PARTY_KEY → dim_party
--   provider_key        ← CONVERSION.PROVIDER_KEY         (FK to PANEL_PROVIDER → dim_provider)
--   conversion_timestamp← CONVERSION.CONVERSION_TIMESTAMP
--   annual_premium      ← CONVERSION.ANNUAL_PREMIUM
--   payment_method      ← CONVERSION.PAYMENT_METHOD        (ANNUAL / MONTHLY)
--   commission_earned   ← CONVERSION.COMMISSION_EARNED
--   cashback_amount     ← CONVERSION.CASHBACK_AMOUNT
--   reward_eligible     ← CONVERSION.REWARD_ELIGIBLE       (Y/N)
--
-- Cross-maps to P&C estate: CONVERSION ↔ POLICY_HEADER via PARTY_KEY for overlap (~2,100).

CREATE TABLE IF NOT EXISTS fact_conversion (
    conversion_key      INT             NOT NULL,
    quote_key           INT             NOT NULL,       -- FK → fact_quote
    party_key           INT             NOT NULL,       -- FK → dim_party
    provider_key        INT             NOT NULL,       -- FK → dim_provider
    conversion_timestamp TIMESTAMP      NOT NULL,
    annual_premium      DECIMAL(10,2)   NOT NULL,
    payment_method      VARCHAR(10),                    -- ANNUAL / MONTHLY
    commission_earned   DECIMAL(10,2),
    cashback_amount     DECIMAL(10,2),
    reward_eligible     CHAR(1)         DEFAULT 'N',
    verification_status VARCHAR(10),                    -- VERIFIED / PENDING / FAILED
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_conversion PRIMARY KEY (conversion_key),
    CONSTRAINT fk_fconv_quote FOREIGN KEY (quote_key) REFERENCES fact_quote (quote_key),
    CONSTRAINT fk_fconv_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key),
    CONSTRAINT fk_fconv_provider FOREIGN KEY (provider_key) REFERENCES dim_provider (provider_key)
);
