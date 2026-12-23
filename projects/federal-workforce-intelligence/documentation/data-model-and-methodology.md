# Data model and methodology

## Source grain
| Dataset | Grain | Time field | Use |
|---|---|---|---|
| Employment | One published employment record in the October 2026 snapshot | `snapshot_yyyymm` | Workforce composition and pay/service profile |
| Accessions | One published accession/personnel-action record | `personnel_action_effective_date_yyyymm` | Hiring and transfer-in analysis |
| Separations | One published separation/personnel-action record | `personnel_action_effective_date_yyyymm` | Separation categories, DRP, and tenure analysis |

## Model
- Staging tables: `stg.Employment`, `stg.Accessions`, `stg.Separations`.
- Fact-like analytical views: `hr.vw_FactEmploymentSnapshot`, `hr.vw_FactAccessions`, `hr.vw_FactSeparations`.
- Dimensions: Agency, Occupational Category, Occupational Group, Occupational Series, and Month.
- Reporting views: Employment Profile, Accessions, Separations, Monthly Movement Comparison, and agency/category aggregates.
- Fact-like datasets are analyzed independently. No direct fact-to-fact join is used.

## ETL and data quality
- Raw Parquet files remain unchanged.
- Python and PyArrow inspect and stream records in batches.
- Only dashboard-relevant columns are loaded to SQL Server staging.
- Row count, null count, and `SUM(count)` are checked after loading.
- The `count` field was validated as 1 for every row in these exact extracts.
- Raw values and quality states are preserved; REDACTED and NULL are not converted to zero.

## Time windows
- Employment: October 2026 snapshot only.
- Accessions: November 2024–October 2026 (24 months).
- Separations source file: October 2024–October 2026 (25 months).
- Aligned movement comparison: November 2024–October 2026. The October 2024 separation record is excluded from direct comparison.

## Key measure definitions
- Employment snapshot records = `SUM(count)` for snapshot 202610.
- Accession records = `SUM(count)` for effective month 202411–202610.
- Separation records = `SUM(count)` for effective month 202411–202610.
- Action-record difference = accession records minus separation records.
- New-hire share = new-hire accession records divided by all accession records.
- Pay average = average of valid numeric annualized adjusted basic pay values.
- Pay reporting coverage = valid numeric pay records divided by all Employment records.

## Critical limitations
No stable employee identifier is published; no individual can be tracked across files or months. Exact-looking duplicates are not automatically removed. Pay averages cover only valid numeric values. A single Employment snapshot cannot support a turnover rate or a historical headcount trend. The action-record difference is not workforce growth.
