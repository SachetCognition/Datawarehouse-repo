-- dim_vehicle.sql
-- Consolidated motor insured-object dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Teradata        VEHICLE       (5,705 motor insured objects — policy-admin master)
--   InsureCompare   MOTOR_RISK    (20,317 quote-level motor risk records)
--
-- VRN is the cross-estate match key between P&C vehicles and InsureCompare motor risks.
-- P&C master provides ENGINE_CC, ESTIMATED_VALUE, KEEPER_PARTY_KEY.
-- InsureCompare provides ANNUAL_MILEAGE, NCB_YEARS, LICENCE_TYPE, CONVICTIONS, CLAIMS_HISTORY.

CREATE TABLE IF NOT EXISTS dim_vehicle (
    vehicle_key         INT             NOT NULL,
    policy_key          INT,                        -- FK → fact_policy (NULL for IC-only risks)
    quote_request_key   INT,                        -- FK → fact_quote_request (NULL for P&C-only)
    vrn                 VARCHAR(15)     NOT NULL,   -- UK Vehicle Registration — cross-estate match key
    make                VARCHAR(30)     NOT NULL,
    model               VARCHAR(40)     NOT NULL,
    year_of_manufacture INT             NOT NULL,
    abi_code            VARCHAR(10),                -- Teradata ABI_CODE / InsureCompare ABI_GROUP
    engine_cc           INT,                        -- P&C only (Teradata VEHICLE.ENGINE_CC)
    fuel_type           VARCHAR(10),                -- PETROL / DIESEL / ELECTRIC / HYBRID
    estimated_value     DECIMAL(10,2),              -- P&C only (Teradata VEHICLE.ESTIMATED_VALUE)
    keeper_party_key    INT,                        -- FK → dim_party (P&C registered keeper)
    -- InsureCompare risk-assessment attributes
    annual_mileage      INT,
    ncb_years           INT,                        -- No-claims bonus years
    licence_type        VARCHAR(20),                -- FULL_UK / PROVISIONAL / EU / INTERNATIONAL
    convictions         INT,                        -- Driving convictions in last 5 years
    claims_history      INT,                        -- Claims in last 5 years
    overnight_parking   VARCHAR(20),                -- GARAGE / DRIVE / STREET
    modifications       CHAR(1)         DEFAULT 'N',
    -- Lineage
    source_system       VARCHAR(20),                -- PANDC / INSURECOMPARE / BOTH

    CONSTRAINT pk_dim_vehicle PRIMARY KEY (vehicle_key)
);
