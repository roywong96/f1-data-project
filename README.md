# F1 Data Pipeline

A learning project that builds a small, local data pipeline for Formula 1 data:

```
OpenF1 API  →  cache/  →  DuckDB (raw tables)  →  dbt (clean, tested tables)
```

It starts with a single 2025 race and will grow from there.

## Tech stack

| Tool | Role |
|---|---|
| [FastF1](https://docs.fastf1.dev/) | Downloads F1 timing, lap and results data, with a local cache |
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

## Project structure

```
f1-data-project/
├── src/f1_data_project/   # Python pipeline code
├── pyproject.toml         # project settings and dependencies
├── uv.lock                # exact dependency versions
├── .python-version        # pins Python 3.12
└── .gitignore             # keeps the cache, database and envs out of git
```

## Roadmap

- [x] Project setup (uv, Python 3.12, dependencies, ruff, .gitignore)
- [ ] Download one 2025 race with FastF1 (caching on)
- [ ] Explore the results and lap data
- [ ] Load raw tables into DuckDB
- [ ] Set up dbt and define sources
- [ ] Staging models
- [ ] Data tests
- [ ] Driver race summary mart
- [ ] Run the whole pipeline with one command

## Data notes

- Data comes from the public F1 live timing archive and the Jolpica-F1 API, accessed through FastF1. It is unofficial and not affiliated with Formula 1.
- No F1 data is committed to this repo. The `cache/` folder and `*.duckdb` files are git-ignored and rebuilt locally.
