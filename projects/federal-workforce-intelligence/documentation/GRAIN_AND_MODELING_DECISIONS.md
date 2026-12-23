# Grain and modeling decisions

**Project:** Federal Workforce Intelligence & HR Analytics  
**Source:** U.S. Office of Personnel Management (OPM), Federal Workforce Data (FWD)  
**Assessment date:** 2026-12-17

## 1. Official source description

OPM describes the three downloads as individual record-level data:
- Employment is sourced from EHRI Status and is a snapshot of active employees in pay status on the last day of each month.
- Accessions and Separations are sourced from EHRI Dynamics and contain personnel actions processed for individuals entering or leaving federal civilian employment.
- The public downloads do not include personally identifiable information (PII); some fields are redacted for sensitive individual records.

Official references:
- https://data.opm.gov/get-data/data-downloads
- https://data.opm.gov/info-and-help/getting-started
- https://data.opm.gov/explore-data/data/table-builder

## 2. Grain decisions

| Dataset | Confirmed business meaning | Modeling grain | Source period in downloaded file | Rows |
|---|---|---|---|---:|
| Employment | Active federal civilian employee records in an EHRI Status snapshot | One published employee record in the monthly snapshot; not a persistent identifiable employee across months | October 2026 snapshot | 2,020,602 |
| Accessions | Personnel actions for individuals entering federal civilian employment | One published accession action record; not a persistent identifiable person | 2024-11 through 2026-10 observed in file | 19,398 |
| Separations | Personnel actions for individuals leaving federal civilian employment | One published separation action record; not a persistent identifiable person | 2024-10 through 2026-10 observed in file | 18,830 |

Important distinction: Employment is person-record-oriented at a point-in-time snapshot. Accessions and Separations are action-record-oriented. Do not interpret all three as the same grain, and do not assume one person can appear only once in a dynamics dataset.

## 3. Identifier limitation

The downloaded public extracts contain no employee name or stable employee identifier. The tested composite attribute combinations are not unique:
- Employment candidate keys tested: neither candidate was unique.
- Accessions candidate action context: not unique.
- Separations candidate action context: not unique.

Therefore:
- No tested composite may be treated as EmployeeID or ActionID.
- The same person cannot be tracked across Employment, Accessions, Separations, or months.
- A generated warehouse row key may be used for technical lineage only. It must not be represented as a real-world employee identifier.
- Do not build one-to-one relationships between the three facts.

## 4. Exact duplicate ambiguity

Exact duplicate groups were verified across all columns except count:
- Employment: 37,159 groups; 71,138 excess rows; largest multiplicity 90.
- Accessions: 695 groups; 1,566 excess rows; largest multiplicity 27.
- Separations: 95 groups; 108 excess rows; largest multiplicity 5.

These results do not establish whether the rows represent different people with identical published attributes or repeated source records. The public extracts lack identifiers that could distinguish these cases. No raw rows are to be deleted or deduplicated on this evidence alone.

## 5. Count field validation

The OPM data dictionary defines count as an integer equal to 1 used for counting/aggregation. Direct validation against the downloaded Parquet files found:
- Employment: 2,020,602 rows; SUM(count) = 2,020,602; null count values = 0; only value = 1.
- Accessions: 19,398 rows; SUM(count) = 19,398; null count values = 0; only value = 1.
- Separations: 18,830 rows; SUM(count) = 18,830; null count values = 0; only value = 1.

For these exact extracts, SUM(count) is a valid record-count measure. It does not prove unique people or unique actions. Reconcile selected slices against OPM Table Builder before publishing final KPIs.

## 6. Proposed warehouse structure

Use three separate fact tables:
- FactEmploymentSnapshot — one row per published Employment record per snapshot month.
- FactAccessions — one row per published accession action record.
- FactSeparations — one row per published separation action record.

Potential conformed dimensions, subject to profiling and key/label validation:
- DimAgency (agency_code and validated agency attributes)
- DimAgencySubelement (agency_subelement_code, with agency context where required)
- DimOccupation (occupational_series_code and related occupational attributes)
- DimLocation (duty station/location codes; handle nulls and source-specific code semantics)
- DimEducation (education_level_code and description)
- DimJob (validated job classification attributes such as pay plan, pay basis, grade, appointment type, tenure, supervisory status)
- DimDateMonth (month key, with separate role-playing relationships for snapshot month and personnel action month)

Do not force every descriptive field into a dimension immediately. Profile cardinality, nulls, functional dependencies, and conflicting labels first. Some attributes may be better retained directly in a fact table until a stable dimension key is established.

## 7. Relationship and comparison rules

- Dimensions may filter each fact through validated one-to-many relationships.
- Do not relate fact tables directly to each other.
- Do not join by personnel_office_identifier_code alone; it identifies a personnel office, not an employee.
- Do not use row order, hash values, or generated warehouse keys to claim cross-file identity.
- Employment currently contains only October 2026, while Accessions and Separations span multiple months. Do not compare the October snapshot count directly with multi-month movement totals as if they cover the same period.
- For a monthly net workforce movement analysis, use aligned Accessions and Separations periods; compare against Employment snapshots only when matching monthly snapshots are available and the definitions/time boundaries are compatible.

## 8. Open validation items

1. Reconcile row counts and SUM(count) with OPM Table Builder for selected month/agency/category slices.
2. Confirm no month gaps or unexpected month coverage in Accessions and Separations.
3. Validate dimension code-to-description consistency and null handling.
4. Decide whether to use a single shared month dimension with role-playing relationships or separate date dimensions in the BI semantic model.
5. Keep the exact-duplicate ambiguity visible in project limitations; do not silently remove rows.

