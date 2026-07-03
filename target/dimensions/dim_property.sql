-- dim_property.sql
-- Consolidated home insured-object dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Teradata        PROPERTY     (4,675 home insured objects — policy-admin master)
--   InsureCompare   HOME_RISK    (13,466 quote-level home risk records)
--
-- Postcode + PARTY_KEY is the cross-estate match key.
-- P&C master provides ADDRESS_LINE_1.
-- InsureCompare adds SUBSIDENCE_HISTORY, ALARM_FITTED, LOCKS_TYPE, OCCUPANCY_TYPE.

CREATE TABLE IF NOT EXISTS dim_property (
    property_key        INT             NOT NULL,
    policy_key          INT,                        -- FK → fact_policy (NULL for IC-only risks)
    quote_request_key   INT,                        -- FK → fact_quote_request (NULL for P&C-only)
    address_line_1      VARCHAR(100),
    postcode            VARCHAR(10)     NOT NULL,
    property_type       VARCHAR(20),                -- DETACHED / SEMI / TERRACE / FLAT / BUNGALOW
    year_built          INT,
    num_bedrooms        INT,                        -- Teradata NUM_BEDROOMS / InsureCompare BEDROOMS
    rebuild_value       DECIMAL(12,2),              -- Buildings sum insured
    contents_value      DECIMAL(12,2),              -- Contents sum insured
    flood_risk_band     VARCHAR(5),                 -- LOW / MED / HIGH
    -- InsureCompare risk-assessment attributes
    subsidence_history  CHAR(1)         DEFAULT 'N',
    alarm_fitted        CHAR(1)         DEFAULT 'N',
    locks_type          VARCHAR(20),                -- STANDARD / BS3621 / SMART
    occupancy_type      VARCHAR(20),                -- OWNER / TENANT / LANDLORD
    claims_history      INT,                        -- Claims in last 5 years
    -- Lineage
    source_system       VARCHAR(20),                -- PANDC / INSURECOMPARE / BOTH

    CONSTRAINT pk_dim_property PRIMARY KEY (property_key)
);
