# F1 Data Pipeline

A learning project that builds a small, local data pipeline for Formula 1 data:

```
OpenF1 API  →  cache/  →  DuckDB (raw tables)  →  dbt (clean, tested tables)
```

It starts with a single race, the 2025 Australian Grand Prix, and will grow from there.

## Tech stack

| Tool | Role |
|---|---|
| [OpenF1](https://openf1.org/) | Free REST API for F1 sessions, drivers, laps and car telemetry (2023 onwards) |
| [requests](https://requests.readthedocs.io/) | Calls the OpenF1 API from Python |
| [pandas](https://pandas.pydata.org/) | Holds data as tables in Python |
| [DuckDB](https://duckdb.org/) | Single-file analytical database for storing the data |
| [dbt](https://docs.getdbt.com/) + `dbt-duckdb` | SQL transformations and data tests |
| [uv](https://docs.astral.sh/uv/) | Python version, virtual environment and dependency management |
| [ruff](https://docs.astral.sh/ruff/) | Code formatting and linting (dev only) |

## Getting started

Requires [uv](https://docs.astral.sh/uv/getting-started/installation/). uv installs the right Python (3.12) for you.

```bash
git clone https://github.com/roywong96/f1-data-project.git
cd f1-data-project
uv sync                    # creates .venv and installs exact versions from uv.lock
```

Check the setup:

```bash
uv run python --version    # Python 3.12.x
uv run dbt --version       # should list the duckdb plugin
```

## Running the pipeline

```bash
uv run python src/f1_data_project/extract.py   # downloads one race into cache/openf1/
```

Run it a second time and it loads from the cache instead of calling the API.

## Project structure

```
f1-data-project/
├── src/f1_data_project/   # Python pipeline code (extract.py: OpenF1 → cache/)
├── notebooks/             # exploration notebooks (outputs cleared before commit)
├── cache/                 # API responses as JSON (git-ignored)
├── f1.duckdb              # local database (git-ignored)
├── pyproject.toml         # project settings and dependencies
├── uv.lock                # exact dependency versions
├── .python-version        # pins Python 3.12
└── .gitignore             # keeps the cache, database and envs out of git
```

## Roadmap

- [x] Project setup (uv, Python 3.12, dependencies, ruff, .gitignore)
- [x] Explore the OpenF1 API in a notebook (sessions, drivers, laps; grain checked)
- [x] Download one 2025 race from OpenF1 into `extract.py`, with a local JSON cache
- [ ] Load raw tables into DuckDB (`raw.drivers`, `raw.laps`), prototyped in a notebook, moving into `load.py`
- [ ] Set up dbt and define sources
- [ ] Staging models
- [ ] Data tests
- [ ] Driver race summary mart
- [ ] Run the whole pipeline with one command
- [ ] Add car telemetry (`car_data`)
- [ ] Extras: tyre stints, pit stops, positions, weather

## Data notes

- Data comes from the [OpenF1 API](https://openf1.org/). Past sessions are free and need no API key. It is unofficial and not affiliated with Formula 1.
- Why not FastF1? The project started with FastF1, but its lap and telemetry data comes from F1's live timing service, which now requires an F1TV login (requests returned `401 Unauthorized`). OpenF1 provides the same kind of data without an account.
- No F1 data is committed to this repo. The `cache/` folder and `*.duckdb` files are git-ignored and rebuilt locally.
