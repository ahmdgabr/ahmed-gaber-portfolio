# Python ETL and profiling scripts

The original workflow uses Python, PyArrow, pandas, and pyodbc to inspect OPM Parquet files, profile data quality, and load selected source fields into SQL Server staging tables.

## Scripts
- `inspect_opm_structure.py`: schema inspection, sample records, candidate-column cardinality, and null profiling.
- `stream_profile_parquet.py`: batch-based column profiling and Parquet metadata export.
- `load_parquet_to_sql_staging.py`: batch load to `stg.Employment`, `stg.Accessions`, and `stg.Separations`, followed by row-count and `count` validation.

## Requirements
Python 3.10+ and:
```bash
pip install pandas pyarrow pyodbc
```
Also install the Microsoft ODBC Driver 18 for SQL Server.

## Configuration
Place the public OPM Parquet downloads in a local raw-data folder and set `OPM_RAW_DIR` to that folder, or use the loader's default `data/raw` folder. Configure the SQL target with environment variables:
- `SQL_SERVER` (default: `localhost`)
- `SQL_DATABASE` (default: `FederalWorkforceAnalytics`)
- `SQL_DRIVER` (default: `ODBC Driver 18 for SQL Server`)

The loader uses Windows Integrated Authentication. No passwords, connection credentials, source data files, or local machine paths are included in this public project.

## Safety
The loader refuses to append to a non-empty staging table unless `--replace` is explicitly supplied. That option truncates the selected staging tables before reloading; use it only in a development database after confirming the target and backing up any data that must be retained.

The raw source files are not included in this repository. Download them from the official OPM source and verify the source period before running the scripts.
