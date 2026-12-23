# Dashboard Field & Measure Mapping
## Federal Workforce Intelligence & HR Analytics

**Status:** Implemented field/measure mapping for the four Tableau dashboards; see the final QA notes in DASHBOARD_BLUEPRINT.md.
**Source window:** Employment snapshot 202610; Accessions and Separations common comparison window 202411–202610.
**Important:** This document defines measures over source records. It does not define unique employees.

---

## 1. Analytical model and grain

| Dataset | Source grain | Time field | Count interpretation |
|---|---|---|---|
| Employment | One published employment record in the October 2026 workforce snapshot | `snapshot_yyyymm` | `SUM(count)` = published snapshot record count |
| Accessions | One published accession/personnel-action record | `personnel_action_effective_date_yyyymm` | `SUM(count)` = accession record count |
| Separations | One published separation/personnel-action record | `personnel_action_effective_date_yyyymm` | `SUM(count)` = separation record count |

There is no published Employee ID. Do not join the three datasets at person level, infer that matching attribute combinations identify the same person, or describe record counts as distinct employees. Exact-looking duplicate rows are not proof of duplicate people and must not be deleted solely for matching values.

### Implemented SQL staging objects
The project loads three independently staged source tables:
- stg.Employment — 2,020,602 rows; 26 selected source fields.
- stg.Accessions — 19,398 rows; 28 selected source fields.
- stg.Separations — 18,830 rows; 29 selected source fields.

The raw Parquet files remain unchanged and retain all source columns. The staging tables preserve the approved source fields and ETL lineage. The analytical fact-like layer is implemented as typed views (hr.vw_FactEmploymentSnapshot, hr.vw_FactAccessions, hr.vw_FactSeparations) rather than duplicated physical fact tables. Do not force a relationship between the three fact-like datasets.

---

## 2. Shared measure definitions

| Measure | Definition | SQL expression / rule |
|---|---|---|
| Employment snapshot records | Sum of source `count` for snapshot 202610 | `SUM(count)` filtered to `snapshot_yyyymm = '202610'` |
| Accession records | Sum of source `count` from 202411 through 202610 | `SUM(count)` filtered to effective month in range |
| Separation records | Sum of source `count` from 202411 through 202610 | Same; deliberately exclude 202410 for comparability |
| Action-count difference | Accession records minus separation records | `19,398 - 18,829 = 569` for the current extract |
| Average reported basic pay | Average of successfully parsed numeric pay values only | `AVG(TRY_CONVERT(DECIMAL(18,2), NULLIF(pay_text,'REDACTED')))` after placeholder handling |
| Pay reporting coverage | Valid numeric pay records divided by all Employment records | `valid_numeric_pay_records * 1.0 / total_employment_records` |
| Average federal service years | Average valid numeric `length_of_service_years` | `AVG(TRY_CONVERT(DECIMAL(9,2), length_of_service_years))` after invalid-token handling |

**Interpretation guardrails**
- `count` was observed as 1 for every source row. It counts published records; it does not establish unique people or unique actions.
- The +569 difference is not workforce growth, net headcount change, or a turnover measure. It compares two action-record totals and includes transfers.
- Do not calculate turnover/attrition rates: this extract set does not provide a defensible aligned average-headcount denominator.
- `REDACTED`, `NULL`, blanks, `UNKNOWN`, `NO DATA REPORTED`, and `*` are distinct source states. Never turn them into zero. Preserve raw values and create explicit parsed-value / quality-status fields during ETL.
- Averages of pay or service years describe only records with valid numeric values. Display coverage / valid-record count alongside them.
- Employment is one snapshot only; do not draw a monthly employment trend from it.

---

## 3. Dashboard 1 — Executive Workforce Overview

**Purpose:** One-page management view of the current snapshot size and the movement-record pattern over the common 24-month window.

### KPI cards

| KPI | Dataset | Source fields | Calculation | Display label |
|---|---|---|---|---|
| Employment records | Employment | `snapshot_yyyymm`, `count` | `SUM(count)`, snapshot = 202610 | Employment records · Oct 2026 snapshot |
| Accession records | Accessions | `personnel_action_effective_date_yyyymm`, `count` | `SUM(count)`, 202411–202610 | Accession records · 24 months |
| Separation records | Separations | `personnel_action_effective_date_yyyymm`, `count` | `SUM(count)`, 202411–202610 | Separation records · 24 months |
| Action-count difference | Both movement datasets | effective month, `count` | Accession total minus separation total | Accession–separation record difference (not headcount growth) |

### Charts

| Chart | Dataset | Dimension (axis) | Measure | Notes |
|---|---|---|---|---|
| Monthly accessions vs separations | Accessions + Separations, aggregated independently | `personnel_action_effective_date_yyyymm` | Monthly `SUM(count)` for each dataset | Build two monthly aggregate result sets and combine on month (full outer join or scaffold). Keep the same 202411–202610 month range. Never join raw rows. |
| Top 10 agencies by accessions | Accessions | `agency` (retain `agency_code`) | `SUM(count)` | Rank within the selected common period. |
| Top 10 agencies by separations | Separations | `agency` (retain `agency_code`) | `SUM(count)` | Rank within the selected common period. |

**Filters:** effective month (movement pages only), agency / agency code, department / department code. Do not apply an Employment month filter; its single snapshot month is fixed.

---

## 4. Dashboard 2 — Workforce Profile (October 2026)

**Purpose:** Describe the composition of the Employment snapshot.

### KPI cards

| KPI | Source fields | Calculation | Qualification |
|---|---|---|---|
| Employment records | `count`, `snapshot_yyyymm` | `SUM(count)` for 202610 | Published snapshot records |
| Average annualized adjusted basic pay | `annualized_adjusted_basic_pay` | Average of valid numeric values only | Show valid-pay count / coverage; exclude REDACTED and NULL |
| Average federal service years | `length_of_service_years` | Average of valid numeric values | Show valid-value coverage |
| Pay reporting coverage | `annualized_adjusted_basic_pay`, `count` | Valid numeric pay records / all snapshot records | Current profiling: 1,063,870 / 2,020,602 ≈ 52.65% |

### Charts

| Chart | Dimension | Measure | Notes |
|---|---|---|---|
| Workforce distribution by agency | `agency` (code retained) | `SUM(count)` | Top 10 agencies; snapshot 202610 |
| Workforce by occupational category | `occupational_category` (and code) | `SUM(count)` | Category-level distribution |
| Grade distribution by pay plan | `pay_plan`, `grade` | `SUM(count)` | Use heatmap or stacked bars. Grade is alphanumeric (e.g. PH, DE, KE); treat as a category, not an integer. |
| Federal service-years distribution | `length_of_service_years` | Record count / `SUM(count)` by tenure band | Define and document bands; exclude invalid/missing values from numeric bins and show them separately. |
| Average basic pay by grade or pay plan | `grade` or `pay_plan` | Average valid numeric pay | Include valid-pay count or coverage in tooltip / companion mark to avoid misleading comparisons. |

**Filters:** agency / department; occupational category, group and series; pay plan and grade; work schedule; supervisory status; duty-station geography. Employment month remains fixed at 202610.

---

## 5. Dashboard 3 — Accessions Analysis (November 2024–October 2026)

### KPI cards

| KPI | Source fields | Calculation |
|---|---|---|
| Total accession records | `count`, effective month | `SUM(count)` over 202411–202610 = 19,398 |
| New-hire records | `accession_category`, `count` | Sum count for the three NEW HIRE categories = 18,974 |
| Transfer-in records | `accession_category`, `count` | Sum count for both TRANSFER IN categories = 424 |
| New-hire share | `accession_category`, `count` | New-hire records / all accession records = 18,974 / 19,398 |

### Charts

| Chart | Dimension | Measure | Notes |
|---|---|---|---|
| Monthly accession records | Effective month | `SUM(count)` | Nov 2024–Oct 2026 |
| Accession category breakdown | `accession_category` | `SUM(count)` | Use category label; retain code for audit |
| Top 10 agencies by accession records | `agency` | `SUM(count)` | Rank within selected period |
| Accessions by occupational category | `occupational_category` | `SUM(count)` | `SUM(count)` by category |

**Filters:** effective month; agency / department; accession category; occupational category / group; pay plan / grade.

---

## 6. Dashboard 4 — Separations Analysis (November 2024–October 2026)

### KPI cards

| KPI | Source fields | Calculation |
|---|---|---|
| Total separation records | `count`, effective month | `SUM(count)` over 202411–202610 = 18,829 |
| Quit records | `separation_category`, `count` | Sum count where category = QUIT = 6,649 |
| Retirement records | `separation_category`, `count` | Sum count for RETIREMENT - VOLUNTARY, RETIREMENT - OTHER, RETIREMENT - EARLY OUT = 5,018 |
| Transfer-out records | `separation_category`, `count` | Sum count for individual + mass transfer out = 1,431 |

### Charts

| Chart | Dimension | Measure | Notes |
|---|---|---|---|
| Monthly separation records | Effective month | `SUM(count)` | Nov 2024–Oct 2026; exclude 202410 |
| Separation category breakdown | `separation_category` | `SUM(count)` | Use category labels; retain code |
| Top 10 agencies by separation records | `agency` | `SUM(count)` | Rank within common period |
| DRP indicator distribution | `drp_indicator` | `SUM(count)` | Preserve source states; do not assume null = N |
| Federal service years at separation | `length_of_service_years` | Record count / `SUM(count)` by tenure band | Distribution of reported service years, not a causal explanation |

**Filters:** effective month; agency / department; separation category; DRP indicator; occupational category / group; pay plan / grade.

---

## 7. SQL measure patterns (staging-level examples)

The examples assume source text fields have been retained. Adapt names to the final staging schema after the ETL design is approved.

### 7.1 Snapshot employment records
```sql
SELECT
    SUM(TRY_CONVERT(bigint, [count])) AS employment_records
FROM stg.Employment
WHERE snapshot_yyyymm = '202610';
```

### 7.2 Monthly accessions and separations (aggregate first, then combine)
```sql
WITH A AS
(
    SELECT personnel_action_effective_date_yyyymm AS effective_month,
           SUM(TRY_CONVERT(bigint, [count])) AS accession_records
    FROM stg.Accessions
    WHERE personnel_action_effective_date_yyyymm BETWEEN '202411' AND '202610'
    GROUP BY personnel_action_effective_date_yyyymm
),
S AS
(
    SELECT personnel_action_effective_date_yyyymm AS effective_month,
           SUM(TRY_CONVERT(bigint, [count])) AS separation_records
    FROM stg.Separations
    WHERE personnel_action_effective_date_yyyymm BETWEEN '202411' AND '202610'
    GROUP BY personnel_action_effective_date_yyyymm
)
SELECT
    COALESCE(A.effective_month, S.effective_month) AS effective_month,
    COALESCE(A.accession_records, 0) AS accession_records,
    COALESCE(S.separation_records, 0) AS separation_records
FROM A
FULL OUTER JOIN S
    ON A.effective_month = S.effective_month
ORDER BY effective_month;
```

### 7.3 New-hire share
```sql
SELECT
    SUM(CASE WHEN accession_category LIKE 'NEW HIRE%' THEN TRY_CONVERT(bigint, [count]) ELSE 0 END) AS new_hire_records,
    SUM(CASE WHEN accession_category LIKE 'TRANSFER IN%' THEN TRY_CONVERT(bigint, [count]) ELSE 0 END) AS transfer_in_records,
    SUM(TRY_CONVERT(bigint, [count])) AS all_accession_records,
    1.0 * SUM(CASE WHEN accession_category LIKE 'NEW HIRE%' THEN TRY_CONVERT(bigint, [count]) ELSE 0 END)
        / NULLIF(SUM(TRY_CONVERT(bigint, [count])), 0) AS new_hire_share
FROM stg.Accessions
WHERE personnel_action_effective_date_yyyymm BETWEEN '202411' AND '202610';
```

### 7.4 Pay parsing and coverage
```sql
WITH P AS
(
    SELECT
        TRY_CONVERT(decimal(18,2),
            CASE WHEN UPPER(LTRIM(RTRIM(annualized_adjusted_basic_pay))) IN
                      ('REDACTED', 'NULL', '', 'UNKNOWN', 'NO DATA REPORTED', '*')
                 THEN NULL
                 ELSE annualized_adjusted_basic_pay
            END) AS pay_value,
        TRY_CONVERT(bigint, [count]) AS source_count
    FROM stg.Employment
    WHERE snapshot_yyyymm = '202610'
)
SELECT
    AVG(pay_value) AS average_reported_basic_pay,
    SUM(CASE WHEN pay_value IS NOT NULL THEN source_count ELSE 0 END) AS valid_pay_records,
    SUM(source_count) AS all_employment_records,
    1.0 * SUM(CASE WHEN pay_value IS NOT NULL THEN source_count ELSE 0 END)
        / NULLIF(SUM(source_count), 0) AS pay_reporting_coverage
FROM P;
```

### 7.5 Separation category KPIs
```sql
SELECT
    SUM(TRY_CONVERT(bigint, [count])) AS total_separation_records,
    SUM(CASE WHEN separation_category = 'QUIT'
             THEN TRY_CONVERT(bigint, [count]) ELSE 0 END) AS quit_records,
    SUM(CASE WHEN separation_category IN
             ('RETIREMENT - VOLUNTARY', 'RETIREMENT - OTHER', 'RETIREMENT - EARLY OUT')
             THEN TRY_CONVERT(bigint, [count]) ELSE 0 END) AS retirement_records,
    SUM(CASE WHEN separation_category IN
             ('TRANSFER OUT - INDIVIDUAL TRANSFER', 'TRANSFER OUT - MASS TRANSFER')
             THEN TRY_CONVERT(bigint, [count]) ELSE 0 END) AS transfer_out_records
FROM stg.Separations
WHERE personnel_action_effective_date_yyyymm BETWEEN '202411' AND '202610';
```

---

## 8. Implementation decisions before Tableau

1. Complete staging and raw-value preservation before building reporting views.
2. Parse YYYYMM as a month date in a controlled ETL step (for example, first day of month) while retaining the original source string.
3. Build separate reporting views for Employment, Accessions, and Separations. A monthly movement comparison view may combine pre-aggregated monthly totals only.
4. Use source codes and labels together; do not silently overwrite one with the other where cross-file mapping conflicts were found.
5. Keep REDACTED / blank / NULL / placeholder flags available for data-quality reporting.
6. Validate headline totals against the downloaded source extracts and, where feasible, reconcile with OPM Table Builder.
7. Only after these checks, connect Tableau to the reporting views and build the four dashboards.

## 9. Known limitations to disclose

- No Employee ID or personal identifier is available; no person-level linkage or unique employee count can be produced.
- The Employment data available for this project is one snapshot (202610), not a time series.
- Accessions and Separations are action-record extracts, not a complete employee movement ledger.
- The common comparison period is 202411–202610; the extra 202410 separation month is excluded from comparison.
- The +569 difference is not net workforce growth.
- Pay is REDACTED or unavailable for a substantial share of Employment records; pay averages apply only to valid numeric records.
- Identical attribute rows may represent different people; they are not automatically removable duplicates.

---

## Data interpretation alert — October 2026 movement concentration

SQL analysis confirms that October 2026 accounts for 77.18% of Accessions and 75.11% of Separations records in the common 24-month extracts. The monthly comparison chart will therefore show a pronounced latest-month spike. Retain the month in the chart, but flag it for reconciliation with OPM Table Builder / source release notes before drawing operational conclusions. Do not infer a cause from this extract alone.

---

## SQL implementation mapping

The approved dashboard fields are now available through:
- Staging: `stg.Employment` (26 selected fields), `stg.Accessions` (28), `stg.Separations` (29).
- Typed fact views: `hr.vw_FactEmploymentSnapshot`, `hr.vw_FactAccessions`, `hr.vw_FactSeparations`.
- Tableau-facing reporting views: `reporting.vw_EmploymentProfile`, `reporting.vw_Accessions`, `reporting.vw_Separations`, `reporting.vw_MonthlyMovementComparison`, and agency/category aggregates.

The complete source files still retain all original fields. Add a source field to SQL staging only when a dashboard or analysis requirement needs it and the field has been profiled.

Connection/build instructions for Tableau are in `06_Tableau/TABLEAU_CONNECTION_AND_BUILD_GUIDE.md`.
