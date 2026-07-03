-- dim_geography.sql
-- Consolidated geography / UK region dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Oracle          DIM_GEOGRAPHY           (11 UK regions — re-cast of SH.COUNTRIES)
--   Snowflake       AGG_QUOTE_PRICE_INDEX   (POSTCODE_AREA, REGION — finer granularity)
--   Teradata        DIM_PARTY addresses     (party-level postcode / city / county)
--
-- Enriched with postcode-area level from InsureCompare analytics for premium benchmarking.

CREATE TABLE IF NOT EXISTS dim_geography (
    geography_key       INT             NOT NULL,
    region_code         VARCHAR(10)     NOT NULL,
    region_name         VARCHAR(40)     NOT NULL,
    country_code        CHAR(2)         NOT NULL DEFAULT 'GB',
    country_name        VARCHAR(40)     NOT NULL DEFAULT 'United Kingdom',
    postcode_area       VARCHAR(4),                 -- e.g. BS, SW, M — from Snowflake price index

    CONSTRAINT pk_dim_geography PRIMARY KEY (geography_key)
);
