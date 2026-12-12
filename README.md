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

Run from the project root:

```bash
uv run python -m f1_data_project.pipeline   # API → cache/openf1/ → f1.duckdb (raw.drivers, raw.laps)
```

- **Extract:** downloads one race from OpenF1 and saves each response as JSON in `cache/openf1/`. On later runs it reads from the cache instead of calling the API.
- **Load:** writes the records into `f1.duckdb` as `raw.drivers` (20 rows) and `raw.laps` (928 rows). Tables are rebuilt with `CREATE OR REPLACE`, so running it again is safe and never duplicates rows.

Then build the dbt models (run from the `f1_dbt/` folder):

```bash
cd f1_dbt
uv run dbt debug                            # check the connection: should show path: ../f1.duckdb
uv run dbt run                              # build all models in f1.duckdb
uv run dbt test                             # run all data tests
uv run dbt build                            # run + test together, in dependency order
uv run dbt show --select stg_openf1__laps   # preview a model's first rows
```

- **Sources:** `models/sources.yml` declares the raw tables as source `openf1` (schema `raw`). Models refer to them with `{{ source('openf1', 'laps') }}` rather than hard-coding `raw.laps`.
- **Staging:** one model per raw table, with light cleaning only (choose columns, fix types, rename). No filtering and no joins.
  - `stg_openf1__laps`: 1 row per driver per lap (928 rows). `date_start` is cast from text to a timestamp (`lap_start_time`), and durations are in seconds (`_s`).
  - `stg_openf1__drivers`: 1 row per driver per session (20 rows), with name, team and team colour.
  - Both keep `session_key` and `driver_number`, the columns used to join laps to drivers.
- **Data tests:** a test passes when its query finds 0 bad rows.
  - Column tests in `models/staging/_stg_openf1__models.yml` (`not_null`, `unique` on keys), next to a description of every column.
  - A grain test in `tests/assert_laps_unique_per_session_driver_lap.sql` checks that each session + driver + lap appears only once.

## Project structure

```
f1-data-project/
├── src/f1_data_project/   # Python pipeline code
│   ├── extract.py         #   OpenF1 API → records (with JSON cache)
│   ├── load.py            #   records → raw.<table> in DuckDB
│   └── pipeline.py        #   entry point: runs extract, then load
├── f1_dbt/                # dbt project (SQL transformations and tests)
│   ├── dbt_project.yml    #   project settings
│   ├── profiles.yml       #   connection: DuckDB at ../f1.duckdb (no secrets)
│   ├── models/
│   │   ├── sources.yml    #   declares the raw tables as dbt sources
│   │   ├── staging/       #   stg_openf1__laps, stg_openf1__drivers (views) + tests and docs
│   │   └── marts/         #   driver race summary (in progress)
│   └── tests/             #   custom SQL tests (laps grain)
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
- [x] Load raw tables into DuckDB (`raw.drivers`, `raw.laps`) with `load.py`, run end to end by `pipeline.py`
- [x] Set up dbt and define sources (`openf1` → `raw.drivers`, `raw.laps`)
- [x] Staging models (`stg_openf1__laps`, `stg_openf1__drivers`)
- [x] Data tests (`not_null`, `unique`, laps grain test)
- [ ] Driver race summary mart (in progress)
- [ ] Run the whole pipeline with one command
- [ ] Add car telemetry (`car_data`)
- [ ] Extras: tyre stints, pit stops, positions, weather

## Data notes

- Data comes from the [OpenF1 API](https://openf1.org/). Past sessions are free and need no API key. It is unofficial and not affiliated with Formula 1.
- Why not FastF1? The project started with FastF1, but its lap and telemetry data comes from F1's live timing service, which now requires an F1TV login (requests returned `401 Unauthorized`). OpenF1 provides the same kind of data without an account.
- No F1 data is committed to this repo. The `cache/` folder and `*.duckdb` files are git-ignored and rebuilt locally.
