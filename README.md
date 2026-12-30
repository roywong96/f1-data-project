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

One command runs everything. Run it from the project root:

```bash
uv run python -m f1_data_project.pipeline   # extract → load → dbt build (models + tests)
```

1. **Extract:** downloads one race from OpenF1 and saves each response as JSON in `cache/openf1/`. On later runs it reads from the cache instead of calling the API.
2. **Load:** writes the records into `f1.duckdb` as `raw.drivers` (20 rows), `raw.laps` (928 rows) and `raw.car_data` (38,421 rows). Telemetry covers one driver for now: Max Verstappen, set by `DRIVER_NUMBER` in `extract.py`. Tables are rebuilt with `CREATE OR REPLACE`, so running it again is safe and never duplicates rows.
3. **Transform + test:** runs `dbt build` from Python (dbt's `dbtRunner`). This builds all models and runs all tests in dependency order.
   - If any model or test fails, the pipeline logs an error and exits with code 1. Downstream models are skipped, so bad data doesn't reach the mart.
   - The pipeline sets the `F1_DUCKDB_PATH` environment variable to the full path of `f1.duckdb`, so dbt uses the same database however it is started.

You can also run dbt on its own (from the `f1_dbt/` folder). `profiles.yml` then falls back to `../f1.duckdb`:

```bash
cd f1_dbt
uv run dbt debug                            # check the connection: should show path: ../f1.duckdb
uv run dbt build                            # run + test all models, in dependency order
uv run dbt run --select driver_race_summary # build one model
uv run dbt show --select driver_race_summary --limit 20   # preview a model's rows
```

- **Sources:** `models/sources.yml` declares the raw tables as source `openf1` (schema `raw`). Models refer to them with `{{ source('openf1', 'laps') }}` rather than hard-coding `raw.laps`.
- **Staging:** one model per raw table, with light cleaning only (choose columns, fix types, rename). No filtering and no joins.
  - `stg_openf1__laps`: 1 row per driver per lap (928 rows). `date_start` is cast from text to a timestamp (`lap_start_time`), and durations are in seconds (`_s`).
  - `stg_openf1__drivers`: 1 row per driver per session (20 rows), with name, team and team colour.
  - `stg_openf1__car_data`: 1 row per driver per telemetry reading (38,421 rows, about 3.7 per second). `date` is cast to a timestamp (`sample_time`), and speed is in km/h (`speed_kmh`). `drs` stays as status codes, because it is not a true/false value.
  - All three keep `session_key` and `driver_number`, the columns used for joins.
- **Mart `driver_race_summary`:** a table with 1 row per driver per session (20 rows). It joins laps to drivers and aggregates:
  - `lap_count`, `fastest_lap_duration_s`, `fastest_lap_number` (via `arg_min`), `avg_lap_duration_s`
  - `pit_stops_count`, which counts laps flagged as pit-out laps by OpenF1. This is approximate, because some non-stop laps are flagged too.
  - Drivers who retired on lap 1 have NULL lap times.
- **Mart `driver_telemetry_summary`:** a table with 1 row per driver per session (1 row for now). It joins telemetry to laps and drivers and aggregates:
  - `sample_count`, `top_speed_kmh`, `avg_speed_kmh`, `full_throttle_pct`, `braking_pct`
  - Only readings between the driver's first lap start and last lap end are counted (22,830 of 38,421). Invalid readings (`brake` = 104) are excluded.
  - The percentages are shares of readings, which is close to share of time because readings are roughly evenly spaced.
- **Data tests:** a test passes when its query finds 0 bad rows.
  - Column tests (`not_null`, `unique` on keys) next to column descriptions, in `models/staging/_stg_openf1__models.yml` and `models/marts/_marts__models.yml`.
  - Grain tests in `tests/` check that each combination appears only once:
    - `assert_laps_unique_per_session_driver_lap.sql`: session + driver + lap
    - `assert_car_data_unique_per_session_driver_time.sql`: session + driver + reading time
    - `assert_telemetry_summary_unique_per_session_driver.sql`: session + driver

## Project structure

```
f1-data-project/
├── src/f1_data_project/   # Python pipeline code
│   ├── extract.py         #   OpenF1 API → records (with JSON cache)
│   ├── load.py            #   records → raw.<table> in DuckDB
│   └── pipeline.py        #   entry point: extract, load, then dbt build
├── f1_dbt/                # dbt project (SQL transformations and tests)
│   ├── dbt_project.yml    #   project settings
│   ├── profiles.yml       #   connection: DuckDB at $F1_DUCKDB_PATH or ../f1.duckdb (no secrets)
│   ├── models/
│   │   ├── sources.yml    #   declares the raw tables as dbt sources
│   │   ├── staging/       #   stg_openf1__laps, __drivers, __car_data (views) + tests and docs
│   │   └── marts/         #   driver_race_summary, driver_telemetry_summary (tables) + tests and docs
│   └── tests/             #   custom SQL tests (grain of laps, car_data and the telemetry mart)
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
- [x] Driver race summary mart (`driver_race_summary`)
- [x] Run the whole pipeline with one command (`pipeline.py` → `dbt build`)
- [x] Add car telemetry for one driver (`raw.car_data` → `stg_openf1__car_data` → `driver_telemetry_summary`)
- [ ] Extras: tyre stints, pit stops, positions, weather

## Data notes

- Data comes from the [OpenF1 API](https://openf1.org/). Past sessions are free and need no API key. It is unofficial and not affiliated with Formula 1.
- Why not FastF1? The project started with FastF1, but its lap and telemetry data comes from F1's live timing service, which now requires an F1TV login (requests returned `401 Unauthorized`). OpenF1 provides the same kind of data without an account.
- No F1 data is committed to this repo. The `cache/` folder and `*.duckdb` files are git-ignored and rebuilt locally.
