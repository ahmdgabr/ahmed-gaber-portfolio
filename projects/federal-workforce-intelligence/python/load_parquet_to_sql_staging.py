from __future__ import annotations

import argparse
import os
import time
from pathlib import Path

import pyarrow.parquet as pq
import pyodbc

PROJECT_ROOT = Path(__file__).resolve().parents[1]
RAW_DIR = Path(os.environ.get("OPM_RAW_DIR", PROJECT_ROOT / "data" / "raw"))
SQL_SERVER = os.environ.get("SQL_SERVER", "localhost")
SQL_DATABASE = os.environ.get("SQL_DATABASE", "FederalWorkforceAnalytics")
SQL_DRIVER = os.environ.get("SQL_DRIVER", "ODBC Driver 18 for SQL Server")

CONNECTION_STRING = (
    f"DRIVER={{{SQL_DRIVER}}};"
    f"SERVER={SQL_SERVER};"
    f"DATABASE={SQL_DATABASE};"
    "Trusted_Connection=yes;"
    "TrustServerCertificate=yes;"
)

# The complete Parquet files remain the authoritative raw source.
# Only dashboard-relevant source columns are persisted in SQL staging.
DATASETS = {
    "employment": {
        "table": "Employment",
        "file": "employment_202610_1.parquet",
        "columns": [
            "age_bracket", "agency", "agency_code",
            "annualized_adjusted_basic_pay", "appointment_type", "count",
            "department", "department_code", "duty_station_country",
            "duty_station_state", "education_level", "grade",
            "length_of_service_years", "occupational_category", "occupational_category_code",
            "occupational_group", "occupational_group_code",
            "occupational_series", "occupational_series_code", "pay_plan",
            "pay_plan_code", "snapshot_yyyymm", "supervisory_status",
            "tenure", "veteran_indicator", "work_schedule",
        ],
    },
    "accessions": {
        "table": "Accessions",
        "file": "accessions_202610_1.parquet",
        "columns": [
            "accession_category", "accession_category_code", "age_bracket",
            "agency", "agency_code", "agency_subelement",
            "agency_subelement_code", "annualized_adjusted_basic_pay",
            "appointment_type", "count", "department", "department_code",
            "education_level", "grade", "length_of_service_years",
            "occupational_category", "occupational_category_code",
            "occupational_group", "occupational_group_code",
            "occupational_series", "occupational_series_code", "pay_basis",
            "pay_plan", "pay_plan_code",
            "personnel_action_effective_date_yyyymm",
            "supervisory_status", "tenure", "work_schedule",
        ],
    },
    "separations": {
        "table": "Separations",
        "file": "separations_202610_1.parquet",
        "columns": [
            "age_bracket", "agency", "agency_code", "agency_subelement",
            "agency_subelement_code", "annualized_adjusted_basic_pay",
            "appointment_type", "count", "department", "department_code",
            "drp_indicator", "education_level", "grade",
            "length_of_service_years", "occupational_category",
            "occupational_category_code", "occupational_group",
            "occupational_group_code", "occupational_series",
            "occupational_series_code", "pay_basis", "pay_plan",
            "pay_plan_code", "personnel_action_effective_date_yyyymm",
            "separation_category", "separation_category_code",
            "supervisory_status", "tenure", "work_schedule",
        ],
    },
}

COMPRESS_INTERVAL = 250_000


def log(message: str) -> None:
    print(message, flush=True)


def compress_delta_rowgroups(cursor: pyodbc.Cursor, connection: pyodbc.Connection, table_name: str) -> None:
    log(f"[{table_name}] Compressing current columnstore delta rowgroups...")
    cursor.execute(
        f"ALTER INDEX [CCI_stg_{table_name}] ON stg.[{table_name}] "
        "REORGANIZE WITH (COMPRESS_ALL_ROW_GROUPS = ON)"
    )
    connection.commit()


def load_dataset(
    connection: pyodbc.Connection,
    key: str,
    config: dict,
    batch_size: int,
    replace: bool,
) -> None:
    table_name = config["table"]
    filename = config["file"]
    columns = config["columns"]
    source_path = RAW_DIR / filename

    if not source_path.exists():
        raise FileNotFoundError(source_path)

    parquet = pq.ParquetFile(source_path)
    missing = sorted(set(columns) - set(parquet.schema_arrow.names))
    if missing:
        raise ValueError(f"{filename}: required source columns missing: {missing}")

    cursor = connection.cursor()
    cursor.execute(f"SELECT COUNT_BIG(*) FROM stg.[{table_name}]")
    existing_rows = int(cursor.fetchone()[0])

    if existing_rows and not replace:
        raise RuntimeError(
            f"stg.{table_name} already contains {existing_rows:,} rows. "
            "Use --replace to intentionally reload this dataset."
        )

    if replace:
        log(f"[{key}] Truncating stg.{table_name} for a clean reload...")
        cursor.execute(f"TRUNCATE TABLE stg.[{table_name}]")
        connection.commit()

    insert_columns = columns + ["SourceFileName"]
    quoted_columns = ", ".join(f"[{c}]" for c in insert_columns)
    placeholders = ", ".join("?" for _ in insert_columns)
    insert_sql = (
        f"INSERT INTO stg.[{table_name}] ({quoted_columns}) "
        f"VALUES ({placeholders})"
    )

    expected_rows = parquet.metadata.num_rows
    loaded = 0
    next_compress_at = COMPRESS_INTERVAL
    started = time.time()
    cursor.fast_executemany = True

    log(
        f"[{key}] Loading {filename}: {expected_rows:,} rows, "
        f"{len(columns)} selected columns, batch_size={batch_size:,}"
    )

    for batch in parquet.iter_batches(batch_size=batch_size, columns=columns):
        records = batch.to_pylist()
        payload = [
            tuple(record.get(column) for column in columns) + (filename,)
            for record in records
        ]

        cursor.executemany(insert_sql, payload)
        connection.commit()
        loaded += len(payload)
        del payload, records

        if loaded % 100_000 < batch.num_rows or loaded == expected_rows:
            elapsed = max(time.time() - started, 0.001)
            log(
                f"[{key}] Inserted {loaded:,}/{expected_rows:,} "
                f"({loaded / expected_rows:.1%}) | "
                f"{loaded / elapsed:,.0f} rows/sec"
            )

        if loaded >= next_compress_at and loaded < expected_rows:
            cursor.fast_executemany = False
            compress_delta_rowgroups(cursor, connection, table_name)
            cursor.fast_executemany = True
            while next_compress_at <= loaded:
                next_compress_at += COMPRESS_INTERVAL

    cursor.fast_executemany = False
    compress_delta_rowgroups(cursor, connection, table_name)

    cursor.execute(
        f"""
        SELECT
            COUNT_BIG(*) AS actual_rows,
            SUM(CASE WHEN TRY_CONVERT(bigint, [count]) IS NULL THEN 1 ELSE 0 END) AS invalid_count_rows,
            SUM(CASE WHEN TRY_CONVERT(bigint, [count]) <> 1 THEN 1 ELSE 0 END) AS count_not_one_rows,
            SUM(TRY_CONVERT(bigint, [count])) AS sum_source_count
        FROM stg.[{table_name}]
        WHERE SourceFileName = ?
        """,
        filename,
    )
    actual_rows, invalid_rows, not_one_rows, sum_count = cursor.fetchone()
    actual_rows = int(actual_rows or 0)
    invalid_rows = int(invalid_rows or 0)
    not_one_rows = int(not_one_rows or 0)
    sum_count = int(sum_count or 0)

    log(
        f"[{key}] VERIFY rows={actual_rows:,}; "
        f"invalid_count={invalid_rows:,}; count_not_1={not_one_rows:,}; "
        f"SUM(count)={sum_count:,}"
    )

    if actual_rows != expected_rows:
        raise RuntimeError(
            f"{key}: source/SQL row-count mismatch "
            f"({expected_rows:,} vs {actual_rows:,})"
        )
    if invalid_rows or not_one_rows or sum_count != expected_rows:
        raise RuntimeError(f"{key}: source count validation failed")

    log(f"[{key}] SUCCESS in {time.time() - started:.1f} seconds")


def main() -> int:
    parser = argparse.ArgumentParser(
        description="Load selected OPM Parquet fields into SQL Server staging tables."
    )
    parser.add_argument(
        "--dataset",
        choices=["all", *DATASETS.keys()],
        default="all",
    )
    parser.add_argument("--batch-size", type=int, default=10_000)
    parser.add_argument(
        "--replace",
        action="store_true",
        help="Truncate each selected staging table before reloading it.",
    )
    args = parser.parse_args()

    if args.batch_size < 100 or args.batch_size > 50_000:
        parser.error("--batch-size must be between 100 and 50000")

    selected = list(DATASETS) if args.dataset == "all" else [args.dataset]

    log(f"Connecting to {SQL_SERVER} / {SQL_DATABASE} ...")
    connection = pyodbc.connect(CONNECTION_STRING, autocommit=False, timeout=15)
    try:
        log("SQL connection successful.")
        for key in selected:
            load_dataset(
                connection=connection,
                key=key,
                config=DATASETS[key],
                batch_size=args.batch_size,
                replace=args.replace,
            )
        log("ALL SELECTED DATASETS LOADED AND VERIFIED.")
    finally:
        connection.close()

    return 0


if __name__ == "__main__":
    try:
        raise SystemExit(main())
    except Exception as exc:
        log(f"ERROR: {type(exc).__name__}: {exc}")
        raise
