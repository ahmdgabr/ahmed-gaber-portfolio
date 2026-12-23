# Data quality, grain, and modeling decisions

## Source release
- Publisher: U.S. Office of Personnel Management (OPM), Federal Workforce Data.
- Data period: October 2026; published 2026-12-02.
- Source files: Employment (2,020,602 rows × 64 columns), Accessions (19,398 × 68), Separations (18,830 × 69).
- Employment covers snapshot 202610. Accessions covers 202411–202610. Separations covers 202410–202610.
- Source `count` equals 1 for every row in all three files; `SUM(count)` reconciles to each source row count.

## Grain and identity
- OPM describes the files as individual record-level data, but the public extracts do not include a stable Employee ID or unique action ID.
- Candidate composite keys are not unique. Examples: the Employment full-dimension candidate has 1,897,858 distinct keys across 2,020,602 rows; the Accessions action-context candidate has 1,947 distinct keys across 19,398 rows; the Separations action-context candidate has 3,134 distinct keys across 18,830 rows.
- These are not valid employee IDs or event IDs. The project does not join Employment, Accessions, and Separations at person level.

## Exact duplicate verification
A two-pass process used 64-bit fingerprints to locate repeated groups, then compared canonical full-row payloads to verify exact equality (excluding the documented constant `count` field):
- Employment: 37,159 exact repeated groups; 71,138 excess rows; largest group multiplicity 90.
- Accessions: 695 groups; 1,566 excess rows; largest multiplicity 27.
- Separations: 95 groups; 108 excess rows; largest multiplicity 5.
- No hash-collision groups were detected in the verification output.

Identical published attributes do not prove that records represent the same person or duplicate events. Because the source does not provide identifiers, the project preserves these rows and does not deduplicate them.

## Code-to-label consistency
- 21 code/label pairs were reviewed across the three files.
- 15 pairs had zero cross-file label conflicts.
- 6 pairs had conflicts across 84 shared codes: agency subelement (2), pay plan (1), tenure (3), bargaining unit (5), CBSA (41), and CSA (32).
- Raw source codes and labels are retained. Conflicting domains are not forced into a single shared dimension without source-aware or effective-dated mapping.

## Implemented dimensions
- Agency: 126 rows.
- Occupational Category: 7 rows.
- Occupational Group: 61 rows.
- Occupational Series: 665 rows.
- Month: 25 rows.
- Employment, Accessions, and Separations remain separate fact-like views. A technical staging row ID is not an employee identifier.

## Missing and special values
- REDACTED, NULL, blanks, UNKNOWN, NO DATA REPORTED, and `*` are distinct source states.
- Pay averages use valid numeric values only. There are 1,063,870 valid numeric pay records out of 2,020,602 Employment records (52.65%).
- The average valid annualized adjusted basic pay is 118,144.44; coverage is always displayed with this measure.
- Missing occupational-category codes are not silently replaced with a category or removed.

## Time windows and movement interpretation
- Employment: one October 2026 snapshot; not a historical trend.
- Accessions: 24 months, November 2024–October 2026, 19,398 records.
- Separations source: 25 months, October 2024–October 2026, 18,830 records.
- Aligned comparison: November 2024–October 2026, 18,829 separation records. The additional October 2024 separation record is excluded from direct comparison.
- The aligned difference is +569 action records, not net headcount growth or turnover.
- October 2026 contains 14,972 Accessions (77.18%) and 14,142 Separations (75.11%) of the common-window totals. This concentration is flagged for reconciliation with OPM Table Builder and release notes.

## Dashboard QA observations
- The current workbook has four Tableau dashboards.
- The month fields in the movement charts are currently used as a Month date part, so the view groups the same calendar month across different years into 12 month-of-year categories. This is a seasonal aggregation, not a chronological 24-month trend.
- The Separations Analysis page currently displays the full 25-month source total (18,830) and retirement total (5,019), while the Executive Overview uses the common 24-month window (18,829 and 5,018).
- Before presenting the movement charts as monthly trends or comparing all dashboard pages as one time window, change the axis to a year-month value (YYYY-MM) and align the Separations Analysis page to 202411–202610. This QA item is intentionally visible rather than hidden.
