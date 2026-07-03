-- dim_channel.sql
-- Consolidated distribution channel dimension.
-- ANSI / Databricks SQL — portable DDL.
--
-- Consolidates:
--   Teradata        DIM_CHANNEL       (BRK/PCW/DIR/AFF)
--   Oracle          DIM_DISTRIBUTION  (channel part: channel_code, channel_desc, channel_class)
--   SQL Server P&C  DIM_CHANNEL       (same codes)
--   TPC-DS          DIM_CHANNEL       (BRK/AFF/DIR/MGA — adds MGA for commercial)
--
-- InsureCompare uses different channel granularity (ORGANIC/GOOGLE/SOCIAL/etc.)
-- mapped via referral_source on quote requests rather than a shared dimension.

CREATE TABLE IF NOT EXISTS dim_channel (
    channel_code        VARCHAR(10)     NOT NULL,   -- BRK / PCW / DIR / AFF / MGA
    channel_desc        VARCHAR(50)     NOT NULL,
    channel_class       VARCHAR(20)     NOT NULL,   -- INTERMEDIATED / DIRECT

    CONSTRAINT pk_dim_channel PRIMARY KEY (channel_code)
);
