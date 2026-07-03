-- dim_date.sql
-- Consolidated calendar / date dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates 6 independent copies:
--   Teradata        DIM_DATE  (DATE PK, bank holiday, underwriting year)
--   Oracle          DIM_DATE  (DATE PK, fiscal week, calendar month desc)
--   SQL Server P&C  DIM_DATE  (DATE PK)
--   TPC-DS          DIM_DATE  (INTEGER PK YYYYMMDD, date_value column)
--   InsureCompare SQL Server  DIM_DATE  (INT PK, IS_WEEKEND, IS_UK_HOLIDAY)
--   InsureCompare Snowflake   DIM_DATE  (INT PK, BOOLEAN flags, fiscal quarter)
--
-- Target uses INTEGER PK (YYYYMMDD) with a CALENDAR_DATE column for compatibility
-- with both legacy DATE-keyed and integer-keyed systems.

CREATE TABLE IF NOT EXISTS dim_date (
    date_key                INT             NOT NULL,   -- YYYYMMDD integer key
    calendar_date           DATE            NOT NULL,
    day_name                VARCHAR(9)      NOT NULL,
    day_of_week             SMALLINT        NOT NULL,
    day_of_month            SMALLINT        NOT NULL,
    calendar_week           SMALLINT        NOT NULL,
    calendar_month          SMALLINT        NOT NULL,
    calendar_month_name     VARCHAR(9)      NOT NULL,
    calendar_quarter        SMALLINT        NOT NULL,
    calendar_year           SMALLINT        NOT NULL,
    fiscal_year             SMALLINT        NOT NULL,
    fiscal_quarter          SMALLINT,
    underwriting_year       SMALLINT,                   -- Teradata / Oracle / TPC-DS
    is_weekend              CHAR(1)         DEFAULT 'N',
    is_bank_holiday         CHAR(1)         DEFAULT 'N',-- P&C: IS_BANK_HOLIDAY; Snowflake: IS_UK_HOLIDAY

    CONSTRAINT pk_dim_date PRIMARY KEY (date_key)
);
