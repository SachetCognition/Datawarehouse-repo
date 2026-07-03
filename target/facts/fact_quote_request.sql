-- fact_quote_request.sql
-- Consolidated quote-request fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  InsureCompare SQL Server quote.QUOTE_REQUEST  (45,034 rows)
--
-- Column-level lineage:
--   quote_request_key  ← QUOTE_REQUEST.QUOTE_REQUEST_KEY  (IDENTITY PK)
--   customer_key       ← QUOTE_REQUEST.CUSTOMER_KEY        (FK to CUSTOMER_PROFILE)
--   party_key          ← resolved via CUSTOMER_PROFILE.PARTY_KEY → dim_party
--   product_line       ← QUOTE_REQUEST.PRODUCT_LINE         (MOT / HOM)
--   request_timestamp  ← QUOTE_REQUEST.REQUEST_TIMESTAMP
--   postcode           ← QUOTE_REQUEST.POSTCODE
--   num_quotes_returned← QUOTE_REQUEST.NUM_QUOTES_RETURNED
--   cheapest_premium   ← QUOTE_REQUEST.CHEAPEST_PREMIUM
--   median_premium     ← QUOTE_REQUEST.MEDIAN_PREMIUM
--   device_type        ← QUOTE_REQUEST.DEVICE_TYPE           (DESKTOP / MOBILE / TABLET)
--   referral_source    ← QUOTE_REQUEST.REFERRAL_SOURCE       (ORGANIC / GOOGLE / SOCIAL / EMAIL / AFFILIATE)
--   session_key        ← QUOTE_REQUEST.SESSION_KEY            (FK to DIGITAL_SESSION)
--   ab_test_variant    ← QUOTE_REQUEST.AB_TEST_VARIANT

CREATE TABLE IF NOT EXISTS fact_quote_request (
    quote_request_key   INT             NOT NULL,
    party_key           INT             NOT NULL,       -- FK → dim_party (resolved via CUSTOMER_PROFILE)
    product_line_code   VARCHAR(10)     NOT NULL,       -- FK → dim_product_line (MOT / HOM)
    request_timestamp   TIMESTAMP       NOT NULL,
    postcode            VARCHAR(10),
    num_quotes_returned INT             DEFAULT 0,
    cheapest_premium    DECIMAL(10,2),
    median_premium      DECIMAL(10,2),
    device_type         VARCHAR(10),                    -- DESKTOP / MOBILE / TABLET
    referral_source     VARCHAR(20),                    -- ORGANIC / GOOGLE / SOCIAL / EMAIL / AFFILIATE
    session_key         INT,                            -- Source: DIGITAL_SESSION FK
    ab_test_variant     VARCHAR(10),
    created_at          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_quote_request PRIMARY KEY (quote_request_key),
    CONSTRAINT fk_fqr_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key),
    CONSTRAINT fk_fqr_product FOREIGN KEY (product_line_code) REFERENCES dim_product_line (product_line_code)
);
