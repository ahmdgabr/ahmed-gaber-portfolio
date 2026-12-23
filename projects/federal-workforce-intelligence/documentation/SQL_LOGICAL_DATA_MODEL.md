# SQL Logical Data Model & ETL Architecture
## Federal Workforce Intelligence & HR Analytics

**Status:** Logical design plus implementation record. Current implementation uses physical staging and conformed dimension tables, typed fact views, and reporting views. Physical fact-table definitions below remain the logical warehouse target; views are used now to avoid duplicating the large Employment dataset.
**Source:** OPM Federal Workforce Data extracts — Employment 202610, Accessions 202411–202610, Separations 202410–202610.

---

## 1. Core modeling decision

Use **three independent fact tables**, one for each source dataset:

1. `hr.FactEmploymentSnapshot`
2. `hr.FactAccessions`
3. `hr.FactSeparations`

Do not create a combined employee table. The published files do not contain Employee ID or another defensible person-level key. Do not join raw Employment, Accessions, and Separations rows to each other.

### Fact grains

| Fact table | Exactly one row represents | Time context | Measure |
|---|---|---|---|
| FactEmploymentSnapshot | One source Employment record in the 202610 snapshot | Snapshot month | Source `count` |
| FactAccessions | One source accession record | Personnel action effective month | Source `count` |
| FactSeparations | One source separation record | Personnel action effective month | Source `count` |

The ETL must retain every source row, including rows with identical visible attributes. Do not deduplicate using combinations of descriptive attributes.

---

## 2. Proposed database schemas

| Schema | Responsibility |
|---|---|
| `raw` | Source-faithful landing tables or files; retain original text values and source columns |
| `stg` | Validated staging tables, parsed values, standardized month keys, data-quality flags |
| `hr` | Analytical fact tables and any approved dimensions |
| `reporting` | Tableau-facing views and pre-aggregated outputs |

### Proposed fact table contents

#### hr.FactEmploymentSnapshot
- Source attributes: all Employment fields needed by the approved dashboard and audit trail.
- Time: `snapshot_yyyymm` (source text) and parsed `SnapshotMonth` (date).
- Measures: `SourceCount` (integer); parsed `AnnualizedAdjustedBasicPay` (decimal, nullable); parsed `LengthOfServiceYears` (decimal, nullable).
- Quality: `PayValueStatus`, `ServiceYearsValueStatus`, and load audit columns.
- No EmployeeKey and no invented employee surrogate key.

#### hr.FactAccessions
- Source attributes: all Accessions fields needed by dashboards, including `accession_category`, agency, department, occupational attributes, pay attributes and geography.
- Time: `personnel_action_effective_date_yyyymm` (source text) and parsed `EffectiveMonth` (date).
- Measures: `SourceCount` (integer); parsed numeric fields only where needed.
- Quality: parsed-value status columns and load audit columns.
- No EmployeeKey and no invented ActionKey intended to identify a unique real-world action.

#### hr.FactSeparations
- Source attributes: all Separations fields needed by dashboards, including `separation_category`, `drp_indicator`, agency, department, occupational attributes, pay attributes and geography.
- Time: `personnel_action_effective_date_yyyymm` (source text) and parsed `EffectiveMonth` (date).
- Measures: `SourceCount` (integer); parsed numeric fields only where needed.
- Quality: parsed-value status columns and load audit columns.
- No EmployeeKey and no invented ActionKey intended to identify a unique real-world action.

A technical row identifier may be added for ETL lineage (for example, a bigint identity or load-row ID). It must be documented as a warehouse row identifier only, not a source employee ID or business event ID.

---

## 3. Dimensions and relationships

### Initial recommendation: keep the first Tableau model simple

Build separate reporting views for each fact and avoid physical fact-to-fact joins. Add conformed dimensions only after checking the code-to-label relationship at the source level.

Potential shared dimensions with clean cross-file code/label consistency in the current profiling:
- Agency: `agency_code` → `agency` (64 codes shared by all three files; no cross-file label conflicts observed).
- Occupational category: `occupational_category_code` → `occupational_category` (7 shared; no conflicts).
- Occupational group: `occupational_group_code` → `occupational_group` (57 shared; no conflicts).
- Occupational series: `occupational_series_code` → `occupational_series` (392 shared; no conflicts).
- Education level: `education_level_code` → `education_level` (23 shared; no conflicts).
- Appointment type: `appointment_type_code` → `appointment_type` (18 shared; no conflicts).
- Pay basis: `pay_basis_code` → `pay_basis` (5 shared; no conflicts).
- Supervisory status: `supervisory_status_code` → `supervisory_status` (6 shared; no conflicts).
- Work schedule: `work_schedule_code` → `work_schedule` (6 shared; no conflicts).
- FLSA category: `flsa_category_code` → `flsa_category` (3 shared; no conflicts).
- Position occupied: `position_occupied_code` → `position_occupied` (5 shared; no conflicts).
- Locality pay area: `locality_pay_area_code` → `locality_pay_area` (60 shared; no conflicts).

These are **candidates**, not yet approved dimensions. Before creating a dimension with a unique code key, test that each code maps to one label within every source dataset and decide how to represent missing / placeholder codes. Preserve source labels on the facts for traceability.

### Keep dataset-specific or source-versioned until reconciled

The current profile found cross-file code/label conflicts for:
- Agency subelement: 2 conflicting shared codes (DD16, NV52).
- Pay plan: 1 (GL).
- Tenure: 3 (codes 0, 1, 2).
- Bargaining unit: 5.
- Core-based statistical area: 41.
- Consolidated statistical area: 32.

Do not create a single shared dimension that assumes one stable label per code for these fields. Initially keep the source code and source label together in each fact / reporting view. If a shared dimension is later required, use a source-aware or effective-dated mapping with documented reconciliation rules.

### Relationships (logical)

- `DimMonth` can relate independently to `FactAccessions.EffectiveMonth` and `FactSeparations.EffectiveMonth`.
- `DimMonth` may relate to `FactEmploymentSnapshot.SnapshotMonth`, but Employment currently contains only 2026-10. Do not use that relationship to imply a time series.
- Approved conformed dimensions (e.g. Agency, Occupational Category) can relate one-to-many to each fact independently, after key uniqueness validation.
- There must be **no direct relationship** between the three fact tables.
- For the monthly accessions-vs-separations chart, aggregate each fact to month first, then combine the monthly aggregates. Never join raw Accessions rows to raw Separations rows.

---

## 4. Data type policy

| Source field type | SQL storage recommendation | Reason |
|---|---|---|
| Codes (including numeric-looking codes) | `NVARCHAR` | Preserve leading zeros, letters and placeholders |
| Labels / descriptions | `NVARCHAR` sized after full profile + safety margin | Preserve original text and Unicode |
| YYYYMM month | Raw `CHAR(6)` or `NVARCHAR(6)` plus parsed `DATE` | Keep source value and enable time filtering |
| Source `count` | `INT` or `BIGINT` | Source values are numeric; validate during load |
| Pay | Raw text plus parsed `DECIMAL(18,2)` nullable | REDACTED / NULL must not become zero |
| Length of service | Raw text plus parsed `DECIMAL(9,2)` nullable | Fractional years exist |
| Grade | `NVARCHAR` | Contains numeric and alphabetic values |
| Effective dates / service computation dates | Raw text plus parsed `DATE` nullable | Preserve original and validate parse |

Observed maximum lengths in the current assessment are provisional. Final DDL lengths must be based on full profiling and a deliberate safety margin, not copied blindly from a few examples.

### Value-state handling

For each parsed numeric field, retain:
- raw source value;
- parsed numeric value (nullable);
- status such as `VALID_NUMERIC`, `REDACTED`, `SOURCE_NULL`, `BLANK`, `PLACEHOLDER`, `INVALID_FORMAT`.

Do not collapse these states into a single zero or generic NULL in the quality layer. In the analytical measure, only valid numeric values participate.

---

## 5. ETL loading sequence

1. **Acquire:** preserve original Parquet files in the Raw folder; never edit them in place.
2. **Register:** record source file name, extract type, source snapshot / date window, file size, load batch ID and load timestamp.
3. **Land:** load raw source values without destructive transformations.
4. **Profile:** validate schema, row counts, nulls, blanks, placeholders, REDACTED values, month ranges and source count values.
5. **Parse:** create typed columns and explicit quality-status flags; preserve the raw source columns.
6. **Validate:** compare loaded row counts and `SUM(count)` to source-level controls; verify the Employment snapshot and movement windows.
7. **Publish:** populate the three independent fact tables and reporting views.
8. **Reconcile:** compare headline totals with source extracts and, where feasible, OPM Table Builder.
9. **Connect Tableau:** use reporting views, not raw staging tables.

### Incremental / repeat-load policy

- Employment is a monthly snapshot dataset. A future refresh should append a new snapshot month, with the source month included in the warehouse's technical lineage. The current extract only supplies 202610.
- Accessions and Separations are rolling extracts. For repeat downloads, do not blindly append the same overlapping 24/25-month window, because that would double-load records. A defensible source record key is not yet established. Use batch-level replacement of the covered source window or retain versioned source batches until a reliable OPM identifier / update policy is confirmed.
- Never use descriptive-field hashes as proof of unique people or actions. A hash can support file-integrity / duplicate-pattern analysis, not person identity.

---

## 6. Required controls and tests

| Control | Expected result / action |
|---|---|
| Employment source row count | 2,020,602 for current 202610 file |
| Accessions source row count | 19,398 for current 202411–202610 file |
| Separations source row count | 18,830 in full 202410–202610 file; 18,829 in common window 202411–202610 |
| Source `count` validation | Current extracts have count = 1 on every row; test this on every new load |
| Month validation | Employment = 202610; Accessions = 202411–202610; Separations = 202410–202610 |
| Movement comparison window | Filter both movement datasets to 202411–202610 |
| Pay parsing | Preserve REDACTED and source NULL separately; valid numeric Employment pay count currently 1,063,870 |
| Candidate keys | Do not assume candidate combinations are unique |
| Duplicate-looking rows | Retain; do not delete based on identical attributes |
| Dimension mappings | Test code-to-label uniqueness within each source and log cross-source conflicts |
| Join fanout | Test row counts / measure totals before and after every dimension join |

---

## 7. Reporting views to build

1. `reporting.vw_EmploymentSnapshot` — Employment records and profile attributes for snapshot 202610, including pay quality and service-year values.
2. `reporting.vw_Accessions` — Accessions records with effective month and category / agency / occupational attributes.
3. `reporting.vw_Separations` — Separations records with effective month, category, DRP and profile attributes.
4. `reporting.vw_MonthlyMovementComparison` — monthly Accessions and Separations totals, aggregated independently before combining.
5. Optional aggregate views for Tableau performance: monthly category totals, agency rankings and profile distributions.

---

## 8. Out of scope / prohibited interpretations

- Employee-level tracking across files or months.
- Distinct employee headcount based on descriptive combinations.
- Turnover / attrition rates without a valid denominator and compatible time series.
- Net workforce growth inferred from accession minus separation records.
- Claims about employee satisfaction, performance, productivity, absenteeism or reasons for leaving beyond the recorded action category.
- Automatic correction of conflicting labels without official crosswalk / temporal evidence.

---

## 9. Implementation update — 18 December 2026

The physical implementation was adjusted after measuring the actual source payload and the available disk space.

- The original Parquet files in `01_Source_Data/Raw` are the complete, immutable raw landing layer. No source columns or rows were removed from those files.
- SQL does not duplicate every source column into wide raw tables. The SQL staging layer persists only dashboard-relevant source fields: 26 Employment fields, 28 Accessions fields, and 29 Separations fields.
- SQL staging tables are `stg.Employment`, `stg.Accessions`, and `stg.Separations`.
- Each staging table uses a clustered columnstore index to compress the large Employment extract and reduce storage pressure.
- Database data and log files are located under `D:\SQLData`, not on the nearly full C: drive.
- The ETL reads Parquet in batches and compresses open columnstore rowgroups periodically. Source values remain text in staging; typed analytical parsing belongs in the next transformation layer.
- The `raw` schema remains available for future source-specific landing objects if needed, but the current full raw source is the Parquet files.

This is a deliberate storage-aware implementation of the logical model. It does not change the source grain, record counts, or the rule against person-level joins.

---

## 10. Implemented semantic model — 18 December 2026

The current SQL implementation now contains physical conformed dimensions and typed fact views. The fact views read the staging tables directly rather than duplicating the 2-million-row Employment extract into a second physical copy.

### Physical dimensions created
- `hr.DimAgency`: 126 codes.
- `hr.DimOccupationalCategory`: 7 codes.
- `hr.DimOccupationalGroup`: 61 codes.
- `hr.DimOccupationalSeries`: 665 codes.
- `hr.DimMonth`: 25 months (2024-10 through 2026-10).

A SQL-level cross-file code/label test found no multi-label code conflicts for these four conformed dimensions in the current extracts. This does not clear other mappings such as pay plan, tenure, bargaining unit, or agency subelement; those remain source attributes.

### Typed fact views created
- `hr.vw_FactEmploymentSnapshot`
- `hr.vw_FactAccessions`
- `hr.vw_FactSeparations`

Each view preserves one row per staging source row and exposes typed count / month / pay / service-year fields, explicit value-status fields, and conformed dimension keys. `SourceStagingRowId` is a technical staging-row identifier only, not an Employee ID or cross-file join key.

### Reporting views created
- `reporting.vw_EmploymentProfile`
- `reporting.vw_Accessions`
- `reporting.vw_Separations`
- `reporting.vw_MonthlyMovementComparison`
- Agency and category aggregate views for dashboard use.

### Reconciliation results
- Each typed fact view returns exactly the same row count and SUM(SourceCount) as its staging source.
- The 24-month movement reporting view reconciles to 19,398 Accessions, 18,829 Separations, and a +569 action-record difference.
- The movement view spans 2024-11 through 2026-10.
- 7 Accessions and 14,890 Separations records have a blank/missing occupational-category code. Their source occupational-category labels are retained in the fact views; these are missing source codes, not unmatched dimension codes.
- Employment valid numeric pay count remains 1,063,870 (52.65% coverage). REDACTED and source NULL remain distinguishable.

The executable scripts are in `03_SQL_Scripts/03_Model` and `03_SQL_Scripts/04_Views`.

## Analysis execution update — 18 December 2026

All four SQL analysis scripts in 05_Analysis executed successfully (exit code 0). Logs are stored in 05_Analysis\_validation_logs. The analysis pack demonstrates CASE-based conditional aggregation, CTEs, ROW_NUMBER, LAG, grouping, and explicit numeric parsing.

A major concentration was observed in the latest month: October 2026 represents 77.18% of accession records and 75.11% of separation records in the common 24-month window. Reconcile this concentration with OPM Table Builder / release notes before interpreting it as a genuine movement trend.
