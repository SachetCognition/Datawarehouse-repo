-- fact_billing.sql
-- Consolidated billing account fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  SQL Server billing.BILLING_ACCOUNT  (15,662 rows — one per policy)
--
-- Column-level lineage:
--   billing_account_key  ← BILLING_ACCOUNT.BILLING_ACCOUNT_KEY  (IDENTITY PK)
--   policy_key           ← BILLING_ACCOUNT.POLICY_KEY            (FK to POLICY_HEADER)
--   party_key            ← BILLING_ACCOUNT.PARTY_KEY             (conformed policyholder)
--   payment_plan         ← BILLING_ACCOUNT.PAYMENT_PLAN          (ANNUAL / MONTHLY / QUARTERLY)
--   total_premium        ← BILLING_ACCOUNT.TOTAL_PREMIUM
--   deposit_amount       ← BILLING_ACCOUNT.DEPOSIT_AMOUNT
--   billing_status       ← BILLING_ACCOUNT.BILLING_STATUS        (CURRENT / ARREARS / DEFAULTED / SETTLED)
--   dd_mandate_ref       ← BILLING_ACCOUNT.DD_MANDATE_REF
--   credit_agreement_ref ← BILLING_ACCOUNT.CREDIT_AGREEMENT_REF

CREATE TABLE IF NOT EXISTS fact_billing (
    billing_account_key INT             NOT NULL,
    policy_key          INT             NOT NULL,       -- FK → fact_policy
    party_key           INT             NOT NULL,       -- FK → dim_party
    payment_plan        VARCHAR(10)     NOT NULL,       -- ANNUAL / MONTHLY / QUARTERLY
    total_premium       DECIMAL(10,2)   NOT NULL,
    deposit_amount      DECIMAL(10,2),
    monthly_amount      DECIMAL(10,2),
    billing_status      VARCHAR(10)     NOT NULL,       -- CURRENT / ARREARS / DEFAULTED / SETTLED
    dd_mandate_ref      VARCHAR(20),                    -- Direct Debit mandate
    credit_agreement_ref VARCHAR(20),
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_billing PRIMARY KEY (billing_account_key),
    CONSTRAINT fk_fb_policy FOREIGN KEY (policy_key) REFERENCES fact_policy (policy_key),
    CONSTRAINT fk_fb_party FOREIGN KEY (party_key) REFERENCES dim_party (party_key)
);
