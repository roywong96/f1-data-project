import json
import logging
from pathlib import Path

import requests

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s [%(levelname)s] %(name)s: %(message)s"
)
logger = logging.getLogger(__name__)

# Create cache directory if it doesn't exist
cache_dir = Path("cache")
cache_dir.mkdir(exist_ok=True)
openf1_cache_dir = cache_dir / "openf1"
openf1_cache_dir.mkdir(parents=True, exist_ok=True)

BASE_URL = "https://api.openf1.org/v1"


# Function to generate cache file path based on endpoint and parameters
def cache_path(endpoint, params):
    param_part = "_".join(f"{key}-{value}" for key, value in sorted(params.items()))
    return openf1_cache_dir / f"{endpoint}_{param_part}.json"


# Function to fetch data from OpenF1 API with caching
def fetch_openf1(endpoint, params):
    path = cache_path(endpoint, params)
    if path.exists():
        logger.info("Loading %s data from cache", path)
        return json.loads(path.read_text())

    url = f"{BASE_URL}/{endpoint}"
    response = requests.get(url, params=params, timeout=30)
    response.raise_for_status()
    data = response.json()
    logger.info("Fetched %d records from %s", len(data), url)

    path.write_text(json.dumps(data))
    logger.info("Saved %s data to cache", path)
    return data


def main():

    sessions = fetch_openf1(
        "sessions",
        {"year": 2025, "country_name": "Australia", "session_name": "Race"},
    )
    session_key = sessions[0]["session_key"]
    logger.info("Fetched session key: %s", session_key)

    drivers = fetch_openf1("drivers", {"session_key": session_key})

    laps = fetch_openf1("laps", {"session_key": session_key})
    return drivers, laps


if __name__ == "__main__":
    main()
