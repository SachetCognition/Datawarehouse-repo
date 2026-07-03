# Oracle — Wealth Management division

- sales-history/ — Oracle's official SH (Sales History) sample schema: fact table SALES,
  dimensions (CUSTOMERS, PRODUCTS, TIMES, CHANNELS, PROMOTIONS), partitioning, materialized
  views, and PL/SQL install scripts.

Migration notes: PL/SQL packages, sequences/triggers, partitioning clauses, and MV refresh
logic have no 1:1 equivalents and need re-architecture on the target.
