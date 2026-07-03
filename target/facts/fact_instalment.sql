-- fact_instalment.sql
-- Consolidated instalment / payment-schedule fact table.
-- ANSI / Databricks SQL — portable DDL.
--
-- Primary source:  SQL Server billing.INSTALMENT  (113,135 rows)
--
-- Column-level lineage:
--   instalment_key      ← INSTALMENT.INSTALMENT_KEY        (IDENTITY PK)
--   billing_account_key ← INSTALMENT.BILLING_ACCOUNT_KEY   (FK to BILLING_ACCOUNT)
--   instalment_number   ← INSTALMENT.INSTALMENT_NUMBER     (1..12 for monthly)
--   due_date            ← INSTALMENT.DUE_DATE
--   amount_due          ← INSTALMENT.AMOUNT_DUE
--   amount_paid         ← INSTALMENT.AMOUNT_PAID
--   paid_date           ← INSTALMENT.PAID_DATE
--   status              ← INSTALMENT.STATUS                (SCHEDULED / PAID / OVERDUE / FAILED / WAIVED)
--   payment_ref         ← INSTALMENT.PAYMENT_REF

CREATE TABLE IF NOT EXISTS fact_instalment (
    instalment_key      INT             NOT NULL,
    billing_account_key INT             NOT NULL,       -- FK → fact_billing
    instalment_number   SMALLINT        NOT NULL,
    due_date            DATE            NOT NULL,
    amount_due          DECIMAL(10,2)   NOT NULL,
    amount_paid         DECIMAL(10,2),
    paid_date           DATE,
    status              VARCHAR(10)     NOT NULL,       -- SCHEDULED / PAID / OVERDUE / FAILED / WAIVED
    payment_ref         VARCHAR(30),
    created_ts          TIMESTAMP       DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_fact_instalment PRIMARY KEY (instalment_key),
    CONSTRAINT fk_fi_billing FOREIGN KEY (billing_account_key) REFERENCES fact_billing (billing_account_key)
);
