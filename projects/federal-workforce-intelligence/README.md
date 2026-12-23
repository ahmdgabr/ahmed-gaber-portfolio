# Federal Workforce Intelligence & HR Analytics

**Python · SQL Server · Tableau | End-to-end HR and workforce analytics case study**

## Project objective
Build a reproducible analytics workflow from public U.S. Office of Personnel Management (OPM) Federal Workforce Data, then answer workforce-management questions through validated SQL analysis and four Tableau dashboards.

## Source datasets and scope
| Dataset | Source coverage | Records | Analytical grain |
|---|---|---:|---|
| Employment | October 2026 snapshot | 2,020,602 | Published employment records in one monthly snapshot |
| Accessions | November 2024–October 2026 | 19,398 | Published accession/personnel-action records |
| Separations | October 2024–October 2026 | 18,830 | Published separation/personnel-action records |

The aligned comparison window for Accessions and Separations is November 2024–October 2026. In that common 24-month window, the project reports 19,398 accession records and 18,829 separation records, a difference of +569 action records. This is not net headcount growth, a turnover rate, or a count of distinct employees.

## Workflow
1. Download and preserve the official OPM Parquet source files and data dictionary.
2. Inspect schemas, data types, nulls, category values, date coverage, duplicate patterns, and candidate keys with Python and PyArrow.
3. Load selected source columns into SQL Server staging tables in batches using Python, PyArrow, and pyodbc.
4. Validate source row counts and the additive `count` field; preserve source values such as REDACTED and missing-value placeholders.
5. Build separate analytical fact-like views for Employment, Accessions, and Separations, plus conformed dimensions and reporting views.
6. Write SQL analysis for executive workforce overview, workforce profile, accessions, and separations.
7. Build four Tableau dashboards and document their business questions, measures, filters, assumptions, and limitations.

## Dashboard pages
- **Executive Workforce Overview:** October 2026 snapshot size, aligned accession/separation record totals, action-record difference, monthly movement comparison, and agency rankings.
- **Workforce Profile:** agency and occupational composition, grade/pay-plan distribution, service-year distribution, average reported basic pay, and pay reporting coverage.
- **Accessions Analysis:** total accession records, new hires, transfer-ins, new-hire share, monthly records, categories, agencies, and occupational categories.
- **Separations Analysis:** separation categories, quits, retirements, transfers out, agency rankings, DRP indicator, and service years at separation.

## Business questions answered
1. **How large is the latest published workforce snapshot?**  
   The October 2026 Employment extract contains 2,020,602 published records.

2. **How is the workforce distributed?**  
   The profile compares agencies, occupational categories, pay plans, grades, and federal service-year bands. The Department of Veterans Affairs is the largest agency in the snapshot, with 449,243 records.

3. **What does the pay profile show, and how complete is the pay data?**  
   Average reported annualized adjusted basic pay is 118,144 among valid numeric values. Valid pay values cover 52.65% of Employment records, so the coverage figure is displayed alongside pay analysis.

4. **What do accession records consist of?**  
   The aligned 24-month extract contains 19,398 accession records: 18,974 new-hire records and 424 transfer-in records. New hires account for 97.81% of the accession records.

5. **Which agencies have the highest accession-record counts?**  
   The Department of Veterans Affairs ranks first with 4,173 records, followed by the Department of the Navy (2,067) and Department of Defense (1,874).

6. **What are the main recorded separation categories?**  
   In the aligned 24-month window, there are 18,829 separation records, including 6,649 quits, 5,018 retirement records, and 1,431 transfer-out records.

7. **What does the DRP indicator show?**  
   The aligned separation records include 241 records marked Yes and 18,588 marked No. Missing values are not silently recoded as No.

8. **How do accessions and separations compare over the same period?**  
   There are 569 more accession records than separation records in the aligned 24-month window. This is a difference between administrative action-record totals, not measured workforce growth.

9. **What patterns need additional investigation?**  
   October 2026 accounts for a pronounced share of the movement records. The concentration is flagged for reconciliation with OPM Table Builder and source release notes; the dashboard does not infer a cause from the extract alone.

## Modeling decisions and limitations
- Employment is a single monthly snapshot; it is not a historical employment trend.
- Accessions and Separations are personnel-action records, not unique people.
- The public extracts do not contain a stable employee identifier. The project does not track individuals across datasets or months.
- The three fact-like datasets are modeled separately; they are not joined directly at employee level.
- Identical-looking source rows are not deleted as presumed duplicates because the source does not provide identifiers to distinguish people or events.
- REDACTED, NULL, blanks, UNKNOWN, and other placeholders are treated as distinct source states, not converted to zero.
- Pay averages use valid numeric values only and are qualified by pay reporting coverage.
- No attrition or turnover rate is calculated because the extracts do not provide a defensible aligned average-headcount denominator.
- The +569 figure is an action-record difference, not net workforce growth.
- The unusual October 2026 movement concentration requires source-level reconciliation before causal or operational conclusions.

## Technology and skills
Python · pandas · PyArrow · pyodbc · Parquet · ETL · SQL Server · T-SQL · Relational Modeling · Fact and Dimension Design · SQL Views · CTEs · Window Functions · Data Quality · Source Reconciliation · Tableau · Calculated Fields · KPI Design · Interactive Dashboards · Workforce Analytics · HR Analytics.

## Official source
- OPM Federal Workforce Data downloads: https://data.opm.gov/get-data/data-downloads
- OPM data dictionary: https://data.opm.gov/explore-data/data/FWD%20Data%20Dictionary.xlsx
- OPM API access: https://data.opm.gov/get-data/api-access

## Public release boundary
The public case study includes curated dashboard screenshots, a walkthrough video, selected SQL scripts, Python ETL/profiling code, and technical documentation. The raw source Parquet files are not copied into the portfolio repository. The Tableau workbook itself remains a local working artifact because its live data source references a local SQL Server instance; the screenshots and video provide the public dashboard preview without publishing a non-portable connection.
