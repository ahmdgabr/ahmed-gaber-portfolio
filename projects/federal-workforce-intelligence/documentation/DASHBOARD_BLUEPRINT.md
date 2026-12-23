# Federal Workforce Intelligence & HR Analytics
## Tableau Dashboard Blueprint

**Status:** Implemented in Tableau Desktop; final chronological month-axis and common 24-month window corrections are complete.
**Source extracts:** Employment (snapshot 202610), Accessions (202411–202610), Separations (202410–202610).
**Implemented dashboard count:** 4 pages.
**Release note (2026-12-23):** The movement charts now use chronological YYYY-MM values and the Separations Analysis page is aligned to 202411–202610. The four public preview images and walkthrough video were refreshed from the corrected workbook.

## 1. Executive Workforce Overview

**Purpose:** Give management one landing page showing the current workforce snapshot and the balance of accession/separation records over a consistent period.

### KPI cards
1. Employment records in snapshot — Employment `SUM(count)`, snapshot 202610. Label explicitly as the October 2026 snapshot; do not present it as a historical trend.
2. Accession records — Accessions `SUM(count)`, common period 202411–202610: 19,398.
3. Separation records — Separations `SUM(count)`, common period 202411–202610: 18,829. Excludes the extra 202410 month in the source extract.
4. Net accession–separation difference — 19,398 minus 18,829 = +569. This is an action-count difference, NOT measured workforce growth or net headcount change.

### Charts
- Monthly accession vs. separation records — dual-line time series, Nov 2024–Oct 2026.
- Top 10 agencies by accession records — horizontal bar chart.
- Top 10 agencies by separation records — horizontal bar chart.

### Filters
- Effective month (shared 24-month movement window).
- Agency / department.

## 2. Workforce Profile — October 2026 Snapshot

**Purpose:** Describe the composition of the workforce represented in the October 2026 Employment snapshot.

### KPI cards
1. Employment records in snapshot.
2. Average annualized adjusted basic pay — calculate only from valid numeric values; exclude REDACTED and NULL.
3. Average federal service years — from `length_of_service_years`.
4. Pay reporting coverage — valid numeric pay records divided by all Employment records. The current profile shows 1,063,870 valid pay values out of 2,020,602 records (about 52.65%); show the coverage to qualify any pay analysis.

### Charts
- Workforce distribution by agency — horizontal bar, Top 10.
- Workforce by occupational category — bar chart.
- Grade distribution by pay plan — heatmap or stacked bar; retain grade as a category because values can be alphanumeric.
- Federal service-years distribution — histogram / tenure bands.
- Average annualized basic pay by grade or pay plan — bar chart, with valid-pay coverage visible.

### Filters
- Agency / department.
- Occupational category / group / series.
- Pay plan and grade.
- Work schedule and supervisory status.
- Geography (state or duty-station location), where useful.

**Time treatment:** This page is a single October 2026 snapshot. Do not add a month trend filter to Employment.

## 3. Accessions Analysis — Nov 2024 to Oct 2026

**Purpose:** Understand the volume and composition of personnel actions that resulted in onboarding.

### KPI cards
1. Total accession records: 19,398.
2. New-hire records: 18,974.
3. Transfer-in records: 424.
4. New-hire share: new-hire records / total accession records.

The current categories support these groupings:
- New hire: NEW HIRE - COMPETITIVE SERVICE APPOINTMENT; NEW HIRE - EXCEPTED SERVICE APPOINTMENT; NEW HIRE - SENIOR EXECUTIVE SERVICE (SES) APPT.
- Transfer in: TRANSFER IN - INDIVIDUAL TRANSFER; TRANSFER IN - MASS TRANSFER.

### Charts
- Monthly accession records — line chart.
- Accession category breakdown — horizontal bar.
- Top 10 agencies by accession records — horizontal bar.
- Accessions by occupational category — bar chart.

### Filters
- Effective month.
- Agency / department.
- Accession category.
- Occupational category / group.
- Pay plan / grade.

## 4. Separations Analysis — Nov 2024 to Oct 2026

**Purpose:** Understand the volume and recorded administrative categories of separation actions.

### KPI cards
1. Total separation records in common 24-month period: 18,829.
2. Quit records: 6,649.
3. Retirement records: 5,018 (voluntary, other, and early-out retirement categories combined).
4. Transfer-out records: 1,431 (individual and mass transfers combined).

### Charts
- Monthly separation records — line chart.
- Separation category breakdown — horizontal bar.
- Top 10 agencies by separation records — horizontal bar.
- Deferred Resignation Program (DRP) indicator — Y/N distribution using `drp_indicator`.
- Federal service-years at separation — distribution / tenure bands.

### Filters
- Effective month.
- Agency / department.
- Separation category.
- DRP indicator.
- Occupational category / group.
- Pay plan / grade.

## Modeling and interpretation rules

- Employment is a monthly snapshot; this extract contains only snapshot month 202610.
- Accessions and Separations are personnel-action records. Their common comparison window is 202411–202610 (24 months).
- Separations contains one additional month, 202410; exclude it from direct comparison with Accessions.
- OPM defines `count` as the value 1 used for counting/aggregating records. Label outputs as reported counts/records, not distinct people.
- No published Employee ID is available. Do not link individual people across the three datasets or claim employee-level tracking.
- Do not calculate a turnover/attrition rate or claim net workforce growth from this one Employment snapshot. The +569 KPI is only the difference between accession and separation record counts in the common window.
- Exact duplicate-looking rows must not be deleted as if they were proven duplicate people/actions.
- Keep REDACTED distinct from NULL. Do not convert either to zero. Pay averages must use valid numeric pay values and disclose coverage.
- Do not infer employee satisfaction, performance, productivity, absence, or psychological reasons for leaving.
- The dashboard is descriptive HR/workforce intelligence, not an employee-level HRIS.

## Recommended Tableau navigation

1. Executive Overview
2. Workforce Profile
3. Accessions
4. Separations

Use consistent agency and occupational terminology, shared colors for accession vs. separation measures, clear date-window subtitles, and tooltips that state the measure is a record/action count.

---

## Data interpretation alert — October 2026 movement concentration

SQL analysis confirms that October 2026 accounts for 77.18% of Accessions and 75.11% of Separations records in the common 24-month extracts. The monthly comparison chart will therefore show a pronounced latest-month spike. Retain the month in the chart, but flag it for reconciliation with OPM Table Builder / source release notes before drawing operational conclusions. Do not infer a cause from this extract alone.
