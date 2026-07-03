# Legacy Data Warehouse Estate — Migration Playground

A synthetic "enterprise data estate" assembled from public open-source repos, designed as a
realistic playground for **multi-warehouse consolidation and migration** to modern platforms
(Snowflake, Databricks, etc.).

## The scenario

Fictional company **Meridian Financial Group** has grown by acquisition. It now runs
**three divisions on three different warehouse stacks**, plus two ETL tools:

| Division | Platform | ETL / Orchestration | Folder |
|---|---|---|---|
| Retail Banking (acquired 2009) | Teradata | BTEQ / MLOAD / FLOAD embedded in shell scripts | `teradata/` |
| Wealth Management (acquired 2014) | Oracle | PL/SQL packages, star-schema DW (Sales History) | `oracle/` |
| Insurance (organic) | SQL Server 2019 | SSIS packages + T-SQL stored procedures | `sqlserver/` |
| Consumer Lending (acquired 2021) | Netezza-style (TPC-DS) | 99 analytical queries, multi-dialect templates | `tpcds-kit/` |
| Shared services | Informatica | PowerCenter / IICS mappings | `informatica/` |

**The mission:** assess the estate, design a unified target dimensional model, and migrate
everything to a single modern platform — consolidating the three warehouses into one.

## Getting started

```bash
./assemble.sh          # clones all source repos and populates the folders
```

Requires: `git` (2.25+ for sparse checkout), `bash`. Run time: ~2-5 min depending on connection.

After assembly, see `docs/DEVIN_TASK.md` for a ready-to-use task brief you can hand to an
AI software engineer (or a human one).

## What lands where

- `teradata/` — BTEQ/FastLoad/MultiLoad utility scripts, shell scripts with embedded BTEQ/MLOAD
  (the messy real-world pattern), plus extraction helper tooling
- `oracle/` — Oracle's official Sales History (SH) sample schema: a proper star-schema DW with
  DDL, constraints, and PL/SQL
- `sqlserver/` — Microsoft's "This Old Data Warehouse" hack assets (WideWorldImportersDW +
  SSIS + stored procedures), the official WideWorldImporters and AdventureWorks samples,
  an extra SSIS project, and the large real-world CEDS education data warehouse
- `tpcds-kit/` — the TPC-DS schema, data generator, and 99 queries with per-dialect
  templates (Netezza, Oracle, SQL Server, ANSI) — the "fourth acquired division"
- `informatica/` — sample Informatica/IICS + BTEQ orchestration project
- `lakebridge-fixtures/` — Databricks Lakebridge test fixtures: thousands of small dialect-tagged
  SQL files (Teradata, T-SQL, Oracle, Snowflake, Presto, ...) with expected Databricks SQL
  translations — useful as both extra source material and a grading rubric
- `docs/` — estate inventory, task brief, and migration notes

## Source repos (all public)

| Repo | License check | Used for |
|---|---|---|
| [databrickslabs/lakebridge](https://github.com/databrickslabs/lakebridge) | Databricks Labs license | dialect fixtures |
| [microsoft/WhatTheHack](https://github.com/microsoft/WhatTheHack) (hack 019) | MIT | SQL Server + SSIS estate |
| [oracle-samples/db-sample-schemas](https://github.com/oracle-samples/db-sample-schemas) | UPL | Oracle SH schema |
| [ptripa0/teradata_utilities_sample_scripts](https://github.com/ptripa0/teradata_utilities_sample_scripts) | (check repo) | BTEQ/FLOAD/MLOAD samples |
| [Snowflake-Labs/SC.TeradataExportScripts](https://github.com/Snowflake-Labs/SC.TeradataExportScripts) | Apache-2.0 | embedded-BTEQ shell patterns + extractors |
| [HiraShahbaz/teradata-bteq-informatica-cloud-data-migration](https://github.com/HiraShahbaz/teradata-bteq-informatica-cloud-data-migration) | (check repo) | Informatica + BTEQ orchestration |
| [RanaGaballah/DataWareHouse_SSIS](https://github.com/RanaGaballah/DataWareHouse_SSIS) | (check repo) | additional SSIS project |
| [microsoft/sql-server-samples](https://github.com/microsoft/sql-server-samples) | MIT | WideWorldImporters + AdventureWorks |
| [CEDStandards/CEDS-Data-Warehouse](https://github.com/CEDStandards/CEDS-Data-Warehouse) | Apache-2.0 | large real-world T-SQL DW |
| [gregrahn/tpcds-kit](https://github.com/gregrahn/tpcds-kit) | TPC EULA (benchmark kit) | multi-dialect schema + 99 queries |

> Note: this is for internal demo/experimentation. If you plan to publish the assembled repo
> publicly, verify each source repo's license terms first.
