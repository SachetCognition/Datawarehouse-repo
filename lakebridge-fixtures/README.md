# Lakebridge dialect fixtures

resources/ is the test corpus from databrickslabs/lakebridge: thousands of small SQL files
organized by source dialect (teradata, tsql, oracle, snowflake, presto, ...), many paired with
the expected Databricks SQL translation.

Two uses here:
1. Extra raw source material to bulk up any division's estate.
2. A grading rubric — compare your (or your AI engineer's) translations against Lakebridge's
   expected outputs.
