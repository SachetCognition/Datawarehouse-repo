-- dim_peril.sql
-- Consolidated peril / cause-of-loss dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Teradata        DIM_PERIL   (ACC, THEFT, FIRE, FLOOD, WS, LIAB, SUBSID, ESCAPE, STORM, IMPACT)
--   SQL Server P&C  DIM_PERIL   (same personal-lines codes)
--   TPC-DS          DIM_PERIL   (adds EL — Employers Liability, PI — Professional Indemnity)
--
-- Union of all peril codes across personal and commercial lines.

CREATE TABLE IF NOT EXISTS dim_peril (
    peril_code          VARCHAR(10)     NOT NULL,   -- ACC / THEFT / FIRE / FLOOD / WS / LIAB /
                                                    -- SUBSID / ESCAPE / STORM / IMPACT / EL / PI
    peril_desc          VARCHAR(100)    NOT NULL,
    lob_applicable      VARCHAR(30),                -- Comma-separated LOBs: MOT,HOM / EMP / LIA

    CONSTRAINT pk_dim_peril PRIMARY KEY (peril_code)
);
