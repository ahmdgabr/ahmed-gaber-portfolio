from pathlib import Path
from collections import defaultdict
import argparse
import pandas as pd
import pyarrow.parquet as pq

def main():
    parser = argparse.ArgumentParser(description="Profile Parquet columns in memory-efficient Arrow batches.")
    parser.add_argument("--raw-dir", required=True, type=Path)
    parser.add_argument("--output-dir", required=True, type=Path)
    parser.add_argument("--batch-size", type=int, default=25000)
    args = parser.parse_args()
    args.output_dir.mkdir(parents=True, exist_ok=True)
    files = sorted(args.raw_dir.glob("*.parquet"))
    if not files:
        raise SystemExit(f"No Parquet files found in {args.raw_dir}")
    metadata = []
    for file_path in files:
        parquet = pq.ParquetFile(file_path)
        names = parquet.schema_arrow.names
        nulls = defaultdict(int)
        rows = 0
        for batch in parquet.iter_batches(batch_size=args.batch_size):
            rows += batch.num_rows
            for index, name in enumerate(names):
                nulls[name] += batch.column(index).null_count
        profile = pd.DataFrame({
            "column_name": names,
            "data_type": [str(parquet.schema_arrow.field(name).type) for name in names],
            "missing_count": [nulls[name] for name in names],
            "missing_pct": [round(nulls[name] / rows * 100, 2) if rows else 0 for name in names],
        }).sort_values("missing_pct", ascending=False)
        dataset = file_path.stem.rsplit("_", 2)[0]
        profile.to_csv(args.output_dir / f"{dataset}_column_profile.csv", index=False, encoding="utf-8-sig")
        metadata.append({
            "file": file_path.name, "rows": rows, "columns": len(names),
            "row_groups": parquet.metadata.num_row_groups,
            "size_mb": round(file_path.stat().st_size / 1048576, 2)
        })
        print(f"{dataset}: {rows:,} rows, {len(names)} columns")
        print(profile.head(8).to_string(index=False))
    pd.DataFrame(metadata).to_csv(args.output_dir / "parquet_file_metadata.csv", index=False, encoding="utf-8-sig")
    print(f"Saved profiling outputs to {args.output_dir}")

if __name__ == "__main__":
    main()
