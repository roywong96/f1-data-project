import logging
from pathlib import Path

import fastf1

logging.basicConfig(
    level = logging.INFO,
    format = "%(asctime)s [%(levelname)s] %(name)s: %(message)s"
)
logger = logging.getLogger(__name__)
cache_dir = Path("cache")
cache_dir.mkdir(exist_ok=True)

fastf1.Cache.configure(cache_dir = cache_dir)
logger.info("FastF1 cache enabled at %s", cache_dir.resolve())


# Get Session
session = fastf1.get_session(2025, 1, 'R')
logger.info("Loading session: %s", session)
session.load()
logger.info("Loaded %s laps", len(session.laps))