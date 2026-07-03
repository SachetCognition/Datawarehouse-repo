-- fact_claim_txn.sql
-- Consolidated claim transaction (reserves, payments, recoveries) fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  SQL Server claims.CLAIM_TRANSACTION  (11,331 rows)
--
-- Column-level lineage:
--   txn_key         ← CLAIM_TRANSACTION.TXN_KEY       (IDENTITY PK)
--   claim_key       ← CLAIM_TRANSACTION.CLAIM_KEY     (FK to CLAIM)
--   txn_type        ← CLAIM_TRANSACTION.TXN_TYPE      (RESERVE / PAYMENT / RECOVERY / EXPENSE)
--   txn_date        ← CLAIM_TRANSACTION.TXN_DATE
--   txn_amount      ← CLAIM_TRANSACTION.TXN_AMOUNT
--   payee_name      ← CLAIM_TRANSACTION.PAYEE_NAME
--   payment_method  ← CLAIM_TRANSACTION.PAYMENT_METHOD (BACS / CHEQUE / DIRECT / INTERNAL)
--   approved_by     ← CLAIM_TRANSACTION.APPROVED_BY

CREATE TABLE IF NOT EXISTS fact_claim_txn (
    txn_key             INT             NOT NULL,
    claim_key           INT             NOT NULL,       -- FK → fact_claim
    txn_type            VARCHAR(10)     NOT NULL,       -- RESERVE / PAYMENT / RECOVERY / EXPENSE
    txn_date            DATE            NOT NULL,
    txn_amount          DECIMAL(12,2)   NOT NULL,
    payee_name          VARCHAR(100),
    payment_method      VARCHAR(10),                    -- BACS / CHEQUE / DIRECT / INTERNAL
    approved_by         VARCHAR(50),
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_claim_txn PRIMARY KEY (txn_key),
    CONSTRAINT fk_fct_claim FOREIGN KEY (claim_key) REFERENCES fact_claim (claim_key)
);
