-- fact_quote.sql
-- Consolidated insurance quote fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  InsureCompare SQL Server quote.QUOTE  (200,000 rows)
--
-- Column-level lineage:
--   quote_key           ← QUOTE.QUOTE_KEY           (IDENTITY PK)
--   quote_request_key   ← QUOTE.QUOTE_REQUEST_KEY   (FK to QUOTE_REQUEST)
--   provider_key        ← QUOTE.PROVIDER_KEY         (FK to PANEL_PROVIDER → dim_provider)
--   annual_premium      ← QUOTE.ANNUAL_PREMIUM
--   monthly_premium     ← QUOTE.MONTHLY_PREMIUM
--   ipt_amount          ← QUOTE.IPT_AMOUNT
--   excess_voluntary    ← QUOTE.EXCESS_VOLUNTARY
--   excess_compulsory   ← QUOTE.EXCESS_COMPULSORY
--   cover_level         ← QUOTE.COVER_LEVEL          (COMP / TPFT / TPO for motor)
--   provider_rank       ← QUOTE.PROVIDER_RANK        (1..N ranking by price)
--   quote_status        ← QUOTE.QUOTE_STATUS          (RETURNED / DECLINED / REFERRED / ERROR)
--   response_time_ms    ← QUOTE.RESPONSE_TIME_MS
--   created_at          ← QUOTE.CREATED_AT

CREATE TABLE IF NOT EXISTS fact_quote (
    quote_key           INT             NOT NULL,
    quote_request_key   INT             NOT NULL,       -- FK → fact_quote_request
    provider_key        INT             NOT NULL,       -- FK → dim_provider
    annual_premium      DECIMAL(10,2)   NOT NULL,
    monthly_premium     DECIMAL(10,2),
    ipt_amount          DECIMAL(10,2),
    excess_voluntary    DECIMAL(10,2),
    excess_compulsory   DECIMAL(10,2),
    cover_level         VARCHAR(10),                    -- COMP / TPFT / TPO
    provider_rank       SMALLINT,
    quote_status        VARCHAR(10)     NOT NULL,       -- RETURNED / DECLINED / REFERRED / ERROR
    response_time_ms    INT,
    created_at          TIMESTAMP       NOT NULL,

    CONSTRAINT pk_fact_quote PRIMARY KEY (quote_key),
    CONSTRAINT fk_fq_request FOREIGN KEY (quote_request_key) REFERENCES fact_quote_request (quote_request_key),
    CONSTRAINT fk_fq_provider FOREIGN KEY (provider_key) REFERENCES dim_provider (provider_key)
);
