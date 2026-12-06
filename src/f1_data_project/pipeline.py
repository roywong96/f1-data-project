import logging

import duckdb

from f1_data_project.extract import main as extract_main
from f1_data_project.load import load_raw

logger = logging.getLogger(__name__)


def main():
    logging.basicConfig(
        level=logging.INFO, format="%(asctime)s [%(levelname)s] %(name)s: %(message)s"
    )
    drivers, laps = extract_main()
    with duckdb.connect("f1.duckdb") as con:
        load_raw(con, "drivers", drivers)
        load_raw(con, "laps", laps)
    logger.info("Pipeline finished")


if __name__ == "__main__":
    main()
