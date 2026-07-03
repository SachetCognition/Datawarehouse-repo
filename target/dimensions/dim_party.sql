-- dim_party.sql
-- Consolidated conformed party dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Teradata   DIM_PARTY            (10,500 — source of truth for name, DOB, address)
--   Oracle     DIM_POLICYHOLDER     (~7,875 — premium analytics copy)
--   SQL Server DIM_CLAIMANT         (~5,250 — claims & billing copy)
--   TPC-DS     DIM_PARTY            (~3,150 — commercial lines copy)
--   InsureCompare CUSTOMER_PROFILE  (15,000 — digital platform; email/phone more current)
--
-- Dedup rules (from comparison-platform-mappings.md §2):
--   PARTY_KEY       → P&C key is master
--   FIRST_NAME      → P&C master (MDM source)
--   LAST_NAME       → P&C master (MDM source)
--   DATE_OF_BIRTH   → P&C master (verified)
--   EMAIL           → InsureCompare (more current) when available
--   PHONE           → InsureCompare (more current) when available
--   POSTCODE        → P&C (structured address)
--
-- Combined unique: ~23,400 (10,500 P&C + 12,900 IC net-new).

CREATE TABLE IF NOT EXISTS dim_party (
    party_key           INT             NOT NULL,
    party_ref           VARCHAR(20)     NOT NULL,   -- Business key (AGS-NNNNNNN)
    ni_number           VARCHAR(12),                -- UK National Insurance number (P&C only)
    title               VARCHAR(10),
    first_name          VARCHAR(40)     NOT NULL,
    last_name           VARCHAR(40)     NOT NULL,
    date_of_birth       DATE            NOT NULL,
    gender              CHAR(1)         NOT NULL,
    email               VARCHAR(100),
    phone               VARCHAR(25),
    address_line_1      VARCHAR(100)    NOT NULL,
    address_line_2      VARCHAR(100),
    city                VARCHAR(40)     NOT NULL,
    county              VARCHAR(40),
    postcode            VARCHAR(10)     NOT NULL,
    country             CHAR(2)         NOT NULL DEFAULT 'GB',
    -- InsureCompare-sourced attributes (NULL for P&C-only customers)
    loyalty_tier        VARCHAR(10),                -- BRONZE / SILVER / GOLD / PLATINUM
    auth_method         VARCHAR(20),                -- EMAIL / GOOGLE / APPLE / FACEBOOK
    app_platform        VARCHAR(10),                -- IOS / ANDROID / WEB
    registration_date   DATE,                       -- InsureCompare registration
    is_pandc_match      CHAR(1)         DEFAULT 'N',-- Y if customer exists in both systems
    -- Lineage
    source_system       VARCHAR(20)     NOT NULL,   -- PANDC / INSURECOMPARE / BOTH
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    modified_ts         TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_dim_party PRIMARY KEY (party_key)
);
