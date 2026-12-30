import logging
import os
from pathlib import Path

import duckdb
from dbt.cli.main import dbtRunner

from f1_data_project.extract import main as extract_main
from f1_data_project.load import load_raw

logger = logging.getLogger(__name__)


def main():
    logging.basicConfig(
        level=logging.INFO,
        format="%(asctime)s [%(levelname)s] %(name)s: %(message)s",
        force=True,
    )
    drivers, laps, car_data = extract_main()
    with duckdb.connect("f1.duckdb") as con:
        load_raw(con, "drivers", drivers)
        load_raw(con, "laps", laps)
        load_raw(con, "car_data", car_data)

    os.environ["F1_DUCKDB_PATH"] = str(Path("f1.duckdb").resolve())
    runner = dbtRunner()
    result = runner.invoke(
        ["build", "--project-dir", "f1_dbt", "--profiles-dir", "f1_dbt"]
    )
    if not result.success:
        logger.error("DBT build failed: %s", result.exception)
        raise SystemExit(1)
    logger.info("Pipeline finished")


if __name__ == "__main__":
    main()
