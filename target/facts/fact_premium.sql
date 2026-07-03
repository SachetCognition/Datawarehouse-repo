-- fact_premium.sql
-- Consolidated premium booking / cost fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  Oracle FACT_PREMIUM_BOOKING  (~12,000 rows — GWP, net premium, IPT, commission)
-- Enrichment:      Oracle FACT_PREMIUM_COST     (~3,000 rows — acquisition cost, expected loss ratio)
--
-- Column-level lineage from pandc-source-mappings.md:
--   booking_key        ← FACT_PREMIUM_BOOKING.booking_key
--   gross_premium      ← FACT_PREMIUM_BOOKING.gross_premium        (SH.SALES.amount_sold → GWP)
--   net_premium        ← FACT_PREMIUM_BOOKING.net_premium
--   ipt_amount         ← FACT_PREMIUM_BOOKING.ipt_amount
--   commission_amount  ← FACT_PREMIUM_BOOKING.commission_amount    (SH.SALES.quantity_sold → commission)
--   acquisition_cost   ← FACT_PREMIUM_COST.acquisition_cost
--   expected_loss_ratio← FACT_PREMIUM_COST.expected_loss_ratio
--
-- Oracle range-partitioned by booking_date; target uses no physical partitioning (Delta handles it).

CREATE TABLE IF NOT EXISTS fact_premium (
    booking_key         INT             NOT NULL,
    party_key           INT             NOT NULL,       -- FK → dim_party
    product_line_code   VARCHAR(10)     NOT NULL,       -- FK → dim_product_line
    date_key            INT             NOT NULL,       -- FK → dim_date
    channel_code        VARCHAR(10),                    -- FK → dim_channel (from DIM_DISTRIBUTION)
    geography_key       INT,                            -- FK → dim_geography
    provider_key        INT,                            -- FK → dim_provider (from DIM_DISTRIBUTION broker)
    campaign_key        INT,                            -- Source: DIM_AFFINITY_CAMPAIGN
    gross_premium       DECIMAL(12,2)   NOT NULL,       -- Gross Written Premium
    net_premium         DECIMAL(12,2),
    ipt_amount          DECIMAL(10,2),                  -- Insurance Premium Tax
    commission_amount   DECIMAL(10,2),
    acquisition_cost    DECIMAL(10,2),                  -- From FACT_PREMIUM_COST
    expected_loss_ratio DECIMAL(5,4),                   -- From FACT_PREMIUM_COST
    booking_type        VARCHAR(10),                    -- NEW / RENEWAL / MTA
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_premium PRIMARY KEY (booking_key),
    CONSTRAINT fk_fprem_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key),
    CONSTRAINT fk_fprem_product FOREIGN KEY (product_line_code) REFERENCES dim_product_line (product_line_code),
    CONSTRAINT fk_fprem_date FOREIGN KEY (date_key) REFERENCES dim_date (date_key),
    CONSTRAINT fk_fprem_channel FOREIGN KEY (channel_code) REFERENCES dim_channel (channel_code),
    CONSTRAINT fk_fprem_geo FOREIGN KEY (geography_key) REFERENCES dim_geography (geography_key),
    CONSTRAINT fk_fprem_provider FOREIGN KEY (provider_key) REFERENCES dim_provider (provider_key)
);
