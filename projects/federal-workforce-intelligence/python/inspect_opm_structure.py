from pathlib import Path
import argparse
import json
import pyarrow.parquet as pq

CANDIDATE_COLUMNS = [
    "agency_code", "department_code", "agency_subelement_code",
    "age_bracket", "appointment_type_code", "occupational_category_code",
    "occupational_series_code", "pay_plan_code", "grade", "work_schedule_code",
    "supervisory_status_code", "veteran_indicator", "duty_station_state_abbreviation",
    "snapshot_yyyymm", "personnel_action_effective_date_yyyymm",
    "accession_category_code", "separation_category_code", "count"
]

def main():
    parser = argparse.ArgumentParser(description="Inspect OPM Federal Workforce Parquet schemas and selected values.")
    parser.add_argument("--raw-dir", required=True, type=Path, help="Folder containing the three OPM Parquet downloads.")
    parser.add_argument("--output", type=Path, default=Path("structure_inspection.json"))
    args = parser.parse_args()
    files = sorted(args.raw_dir.glob("*.parquet"))
    if not files:
        raise SystemExit(f"No Parquet files found in {args.raw_dir}")
    report = {}
    for path in files:
        pf = pq.ParquetFile(path)
        names = pf.schema_arrow.names
        wanted = [c for c in CANDIDATE_COLUMNS if c in names]
        distinct = {c: set() for c in wanted}
        nulls = {c: 0 for c in names}
        first_rows = []
        for batch in pf.iter_batches(batch_size=25000):
            data = batch.to_pydict()
            if len(first_rows) < 5:
                take = min(5 - len(first_rows), batch.num_rows)
                for i in range(take):
                    first_rows.append({k: str(v[i]) if v[i] is not None else None for k, v in data.items()})
            for col in names:
                nulls[col] += sum(v is None for v in data[col])
            for col in wanted:
                distinct[col].update(v for v in data[col] if v is not None)
        rows = pf.metadata.num_rows
        report[path.name] = {
            "rows": rows,
            "columns": len(names),
            "schema": names,
            "candidate_distinct_counts": {c: len(v) for c, v in distinct.items()},
            "top_nulls": sorted(
                [{"column": c, "nulls": n, "pct": round(n / rows * 100, 3)} for c, n in nulls.items()],
                key=lambda x: x["nulls"], reverse=True
            )[:15],
            "sample_rows": first_rows
        }
        print(f"{path.name}: {rows:,} rows × {len(names)} columns")
    args.output.parent.mkdir(parents=True, exist_ok=True)
    args.output.write_text(json.dumps(report, indent=2, ensure_ascii=False, default=str), encoding="utf-8")
    print(f"Saved: {args.output}")

if __name__ == "__main__":
    main()
