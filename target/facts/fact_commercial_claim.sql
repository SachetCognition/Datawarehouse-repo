-- fact_commercial_claim.sql
-- Consolidated commercial-lines claim fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  TPC-DS FACT_COMMERCIAL_CLAIM  (~150 rows)
--   Re-cast of TPC-DS store_returns with P&C column aliases:
--     incurred_amount ← sr_return_amt    → incurred_amount
--     paid_amount     ← sr_return_amt_inc_tax → paid_amount
--     reserve_amount  ← sr_net_loss       → reserve_amount
--
-- TPC-DS legacy surrogate columns (sr_returned_date_sk, sr_item_sk) resolved
-- via conformed dimension keys and not carried forward.

CREATE TABLE IF NOT EXISTS fact_commercial_claim (
    claim_key           INT             NOT NULL,
    claim_number        VARCHAR(20),                    -- Business reference
    party_key           INT             NOT NULL,       -- FK → dim_party
    peril_code          VARCHAR(10)     NOT NULL,       -- FK → dim_peril (EL/PI)
    date_of_loss_key    INT             NOT NULL,       -- FK → dim_date
    claim_status        VARCHAR(10)     NOT NULL,       -- OPEN / CLOSED / REOPENED
    incurred_amount     DECIMAL(12,2)   NOT NULL,
    paid_amount         DECIMAL(12,2),
    reserve_amount      DECIMAL(12,2),
    claims_centre_key   INT,                            -- Source: TPC-DS DIM_CLAIMS_CENTRE
    handler_id          VARCHAR(20),
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_comm_claim PRIMARY KEY (claim_key),
    CONSTRAINT fk_fcc_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key),
    CONSTRAINT fk_fcc_peril FOREIGN KEY (peril_code) REFERENCES dim_peril (peril_code),
    CONSTRAINT fk_fcc_date FOREIGN KEY (date_of_loss_key) REFERENCES dim_date (date_key)
);
