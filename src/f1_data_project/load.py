import logging

import duckdb
import pandas as pd

logger = logging.getLogger(__name__)


def load_raw(con: duckdb.DuckDBPyConnection, table_name, records):
    con.sql("CREATE SCHEMA IF NOT EXISTS raw")
    df = pd.DataFrame(records)
    con.sql(f"CREATE OR REPLACE TABLE raw.{table_name} AS SELECT * FROM df")
    logger.info("Wrote %s rows to raw.%s", len(df), table_name)
