-- fact_claim.sql
-- Consolidated personal-lines claim fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  SQL Server claims.CLAIM  (4,179 rows)
--
-- Column-level lineage from pandc-source-mappings.md:
--   claim_key       ← CLAIM.CLAIM_KEY        (IDENTITY PK in source)
--   claim_number    ← CLAIM.CLAIM_NUMBER      (CLM-NNNNNN business ref)
--   policy_key      ← CLAIM.POLICY_KEY        (join to POLICY_HEADER / fact_policy)
--   party_key       ← CLAIM.PARTY_KEY         (conformed policyholder key)
--   peril_code      ← CLAIM.PERIL_CODE        (FK to dim.DIM_PERIL)
--   date_of_loss    ← CLAIM.DATE_OF_LOSS
--   date_reported   ← CLAIM.DATE_REPORTED
--   claim_status    ← CLAIM.CLAIM_STATUS       (OPEN / CLOSED / REOPENED / VOID)
--   total_incurred  ← CLAIM.TOTAL_INCURRED
--   fault_status    ← CLAIM.FAULT_STATUS        (AT_FAULT / NON_FAULT / SPLIT)

CREATE TABLE IF NOT EXISTS fact_claim (
    claim_key           INT             NOT NULL,
    claim_number        VARCHAR(15)     NOT NULL,
    policy_key          INT             NOT NULL,       -- FK → fact_policy
    party_key           INT             NOT NULL,       -- FK → dim_party
    peril_code          VARCHAR(10)     NOT NULL,       -- FK → dim_peril
    date_of_loss        DATE            NOT NULL,
    date_reported       DATE            NOT NULL,
    claim_status        VARCHAR(10)     NOT NULL,       -- OPEN / CLOSED / REOPENED / VOID
    loss_description    VARCHAR(500),
    total_incurred      DECIMAL(12,2)   NOT NULL,
    fault_status        VARCHAR(10),                    -- AT_FAULT / NON_FAULT / SPLIT
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,
    modified_ts         TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_claim PRIMARY KEY (claim_key),
    CONSTRAINT fk_fc_policy FOREIGN KEY (policy_key) REFERENCES fact_policy (policy_key),
    CONSTRAINT fk_fc_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key),
    CONSTRAINT fk_fc_peril FOREIGN KEY (peril_code) REFERENCES dim_peril (peril_code)
);
