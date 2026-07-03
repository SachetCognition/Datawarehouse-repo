# SQL Server — Insurance division

- this-old-data-warehouse/ — Microsoft WhatTheHack #019: a legacy SQL Server 2019 warehouse
  built on WideWorldImportersDW, with SSIS package (Daily ETL), T-SQL stored procedures,
  Master Create scripts, and a Power BI report. Designed as a migration exercise.
- ssis-dwh-project/ — an additional standalone SSIS ETL project (SCD handling, JSON sources).
- wide-world-importers/ — official Microsoft WWI sample: full OLTP + DW databases with
  DDL scripts, SSIS ETL (daily load), and sample workloads.
- adventureworks/ — official AdventureWorks OLTP/DW sample databases and scripts.
- ceds-data-warehouse/ — CEDS education data warehouse: a large, real-world star-schema
  T-SQL codebase (hundreds of dimension/fact tables) — good for scale testing.

Migration notes: SSIS control/data flows must be re-platformed (e.g., to Workflows/Tasks or
dbt); T-SQL procs use IDENTITY, MERGE, temp tables, and TRY/CATCH patterns.
