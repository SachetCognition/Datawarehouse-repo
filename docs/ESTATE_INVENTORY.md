# Meridian Financial Group — Estate Inventory

## Division Overview

| Division | Platform | Folder | Acquired | Key Assets |
|---|---|---|---|---|
| Retail Banking | Teradata | `teradata/` | 2009 | BTEQ, MLOAD, FLOAD scripts |
| Wealth Management | Oracle | `oracle/` | 2014 | SH star-schema, PL/SQL |
| Insurance | SQL Server 2019 | `sqlserver/` | Organic | SSIS, T-SQL procedures |
| Consumer Lending | Netezza (TPC-DS) | `tpcds-kit/` | 2021 | 99 analytical queries |

## Shared Services

| Tool | Folder | Purpose |
|---|---|---|
| Informatica PowerCenter / IICS | `informatica/` | ETL orchestration |
| Lakebridge Fixtures | `lakebridge-fixtures/` | Dialect translation validation |

## Teradata — Retail Banking

**Source repos:**
- `ptripa0/teradata_utilities_sample_scripts` — BTEQ, FastLoad, MultiLoad utility scripts
- `Snowflake-Labs/SC.TeradataExportScripts` — Shell scripts with embedded BTEQ/MLOAD

**Key patterns:**
- Embedded SQL in shell scripts (the messy real-world pattern)
- Batch processing via BTEQ `.logon` / `.logoff` blocks
- High-volume ingestion via MLOAD and FLOAD

## Oracle — Wealth Management

**Source repo:** `oracle-samples/db-sample-schemas` (SH schema)

**Key assets:**
- Star-schema dimensional model (Sales History)
- DDL with constraints, indexes, and materialized views
- PL/SQL packages for data loading

## SQL Server — Insurance

**Source repos:**
- `microsoft/WhatTheHack` (hack 019) — "This Old Data Warehouse" challenge
- `microsoft/sql-server-samples` — WideWorldImporters + AdventureWorks
- `RanaGaballah/DataWareHouse_SSIS` — Additional SSIS project
- `CEDStandards/CEDS-Data-Warehouse` — Large real-world education DW

**Key assets:**
- SSIS packages (XML-based ETL)
- T-SQL stored procedures and views
- Multiple schema patterns (star, snowflake, OLTP)

## TPC-DS — Consumer Lending

**Source repo:** `gregrahn/tpcds-kit`

**Key assets:**
- 24-table schema definition
- Data generator (dsdgen)
- 99 queries with per-dialect templates (Netezza, Oracle, SQL Server, ANSI)

## Informatica — Shared Services

**Source repo:** `HiraShahbaz/teradata-bteq-informatica-cloud-data-migration`

**Key assets:**
- Informatica PowerCenter / IICS mappings
- BTEQ orchestration scripts
- Cloud data migration workflows

## Lakebridge Fixtures — Migration Grading Rubric

**Source repo:** `databrickslabs/lakebridge`

**Key assets:**
- Thousands of small dialect-tagged SQL files
- Source dialects: Teradata, T-SQL, Oracle, Snowflake, Presto
- Expected Databricks SQL translations
- Useful as both source material and validation rubric
