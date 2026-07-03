# Teradata — Retail Banking division

- utilities/ — standalone BTEQ, FastLoad, MultiLoad, FastExport scripts
- embedded-shell-scripts/ — shell scripts with BTEQ/MLOAD heredocs embedded inside them
  (the pattern that makes real Teradata estates painful), plus Python extractors that pull
  the SQL snippets out of the shells

Migration notes: BTEQ macros, QUALIFY, join indexes, and SET/MULTISET semantics all need
dialect-specific handling on Snowflake/Databricks.
