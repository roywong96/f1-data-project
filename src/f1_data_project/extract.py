import requests
import logging
from pathlib import Path
import pandas as pd

logging.basicConfig(
    level=logging.INFO, format="%(asctime)s [%(levelname)s] %(name)s: %(message)s"
)
logger = logging.getLogger(__name__)
cache_dir = Path("cache")
cache_dir.mkdir(exist_ok=True)

BASE_URL = "https://api.openf1.org/v1"


def fetch_openf1(endpoint, params):
    url = f"{BASE_URL}/{endpoint}"
    response = requests.get(url, params=params)
    if response.status_code == 200:
        logger.info("Successfully fetched data from %s", url)
        return response.json()
    else:
        logger.error("Failed to fetch data from %s: %s", url, response.status_code)
        return None


sessions = fetch_openf1(
    "sessions",
    {"year": 2025, "country_name": "Australia", "session_name": "Race"},
)

session_key = sessions[0]["session_key"]
logger.info("Session key: %s", session_key)
