# TPC-DS kit — the "fourth acquired division" (Consumer Lending)

kit/ is gregrahn/tpcds-kit: the industry-standard TPC-DS retail schema with:
- tools/tpcds.sql — the full DDL (24 tables: 7 facts, 17 dimensions)
- tools/ — dsdgen data generator and dsqgen query generator (build with make)
- query_templates/ — 99 analytical query templates with dialect variants
  (netezza.tpl, oracle.tpl, sqlserver.tpl, ansi.tpl, db2.tpl)

How to use in this estate: treat one dialect (e.g. Netezza) as a fourth divisional
warehouse. Generate data with dsdgen at small scale (e.g. -scale 1) to get loadable
flat files, then migrate schema + queries + data to the consolidated target. Because
the same schema exists in multiple dialects, this is also perfect for demonstrating
"same logical warehouse, three physical dialects → one target" consolidation.
