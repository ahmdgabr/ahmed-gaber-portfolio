# SQL Script Audit — 2026-12-06

## Purpose

Inventory and risk notes for the saved SQL files. This audit does not execute SQL or modify the database. Existing scripts are preserved; this file identifies where the saved script may not match the final object that was iteratively altered in SQL Server.

## Current file inventory

- Schemas: `01_Schemas/01_Create_Schemas.sql`
- Seeds: `01_Seed_Master_Data.sql`, `02_Seed_Sales_Transactions.sql`
- Finance tables: ChartOfAccounts, JournalEntries, JournalEntryLines scripts.
- Constraints/triggers: JournalEntries protection, JournalEntryLines protection, Stock UnitCost addition.
- Procedures: PostJournalEntry, ReverseJournalEntry, PostPayment, PostRefund, PostSalesOrder, PostSalesCOGS, ProcessSalesStock.
- Views: General Ledger, Trial Balance, Income Statement, Balance Sheet, Cash Flow, reporting views, monthly analytics.
- Analytics: `06_Analytics_Queries/01_Core_Analytics_Queries.sql`

## High-priority reconciliation findings

1. **PostSalesOrder saved script:** current saved file checks only `OrderStatus = 'Confirmed'`. The final workflow was reported as altered to allow Confirmed, Shipped, and Delivered. Do not treat the saved file as the final deployed definition.
2. **PostSalesCOGS saved script:** current saved file calculates COGS by joining order items to every stock row and summing `Quantity * UnitCost`. This can multiply the quantity by the number of warehouse stock rows. The final workflow was reported as altered to use weighted-average unit cost. The saved file is therefore not a safe authoritative final script.
3. **Trial Balance view:** the `EntryStatus` filter is in the LEFT JOIN condition rather than filtering journal lines before aggregation. Lines from non-posted entries can still be included in the sums. Review before using the view for financial reporting.
4. **Cash Flow view:** current saved file filters account codes `1001` and `1002`, while the documented seeded cash/bank accounts are `1100` and `1110`. This mapping is inconsistent and may return no cash/bank rows. Also, the view is a cash-movement listing, not a complete formal cash-flow statement.
5. **JournalEntryLines trigger filename:** the existing filename begins with an underscore and has an awkward suffix. Its contents define `finance.trg_Protect_Posted_JournalEntryLines`. Preserve the original; create a cleanly named copy only after confirming the exact contents.
6. **ReverseJournalEntry:** a saved script exists, but successful creation/execution was not confirmed in the retained workflow evidence. Treat as unverified until checked.
7. **Operational table DDL:** the current `02_Tables` folder contains finance table scripts only. Standalone CREATE TABLE scripts for customers, catalog, sales, inventory, shipping, and reporting dimensions/facts are missing from the visible repository inventory.
8. **Seed scripts:** these are intended for synthetic demo data. Do not rerun them on the populated database without reviewing their duplicate guards and effects.

## Safe next steps

1. Obtain the final deployed definitions from SQL Server using read-only metadata/script extraction, without altering objects.
2. Save those exact definitions as the authoritative `FINAL_FROM_DATABASE` scripts, keeping the historical versions untouched.
3. Create missing operational CREATE TABLE scripts only after recovering their exact deployed definitions.
4. Correct and test the Trial Balance and Cash Flow views in a separate review cycle; do not silently change the deployed database as part of file organization.
5. Capture the remaining screenshots and update this audit with evidence paths.

## Non-destructive scope of this audit

No SQL statements were executed against `EnterpriseSalesDB`. No existing SQL file was deleted, renamed, or overwritten during this audit.


## Follow-up performed on 2026-12-06

- A cleanly named copy, `03_Protect_Posted_JournalEntryLines.sql`, was created from the exact contents of the existing trigger script. The oddly named original was preserved unchanged.
- Documentation refreshes were backed up before editing in `99_Backup_Before_Organization_2026-12-06`.
- No SQL Server connection or database execution was performed during this file-organization pass.


## Live SSMS extraction — 2026-12-06

A read-only connection to `local SQL Server Express instance` / `EnterpriseSalesDB` succeeded. The database was ONLINE. The metadata inventory returned 24 user tables and 20 project programmable modules across the seven project schemas. Full definitions for the 20 project procedures, views, and triggers were exported into `02_SQL_Scripts/99_Extracted_From_Database`; table columns, defaults, foreign keys, and constraints were also exported as metadata. No CREATE/ALTER/DROP/INSERT/UPDATE/DELETE statements were executed against the database.

The live definitions confirm the saved PostSalesOrder and PostSalesCOGS drafts were stale. The deployed stock procedure takes BIGINT, not INT. The deployed Trial Balance still has the LEFT JOIN status-filter issue, and Cash Flow still filters 1001/1002 while the project cash/bank codes are 1100/1110. These are findings only; the database was not changed.

Correction to the earlier follow-up note: this pass DID establish a read-only SQL Server connection and extract metadata. The previous statement that no SQL Server connection was performed applied only to the earlier file-organization pass.


## Follow-up: live table and relationship documentation — 2026-12-06

- Copied the owner's existing SSMS relationship screenshot from Desktop to `01_Database_Design/ERD/EnterpriseSalesDB_Relationships_From_SSMS.png`; the source screenshot was not changed.
- Generated `03_Project_Tables_Create_DDL.sql` for 23 project tables from live catalog metadata (columns, types, nullability, identity, defaults).
- Generated `04_ForeignKeys_Checks_PrimaryKeys.sql` with 99 combined FK/CHECK/PK/UNIQUE reconstruction statements, and `05_NonConstraint_Indexes.sql` with 24 non-constraint index statements.
- Generated `Data_Dictionary_From_Live_Database.md` for 23 project tables.
- Verified inventory again: 23 project tables in seven project schemas; 24 user tables total including one dbo support table; 20 project modules.
- The extraction package is reconstruction material, not an automatically safe deployment script. No SQL DDL was run against the database.
- Direct computer screenshot capture was unavailable in this session; the owner's existing screenshot was used instead. No new screenshot was fabricated.


## Static technical review completed — 2026-12-06

See `Technical_Review_Report.md` for detailed findings. A corrected reconstruction set is in `02_SQL_Scripts/99_Extracted_From_Database/Reviewed_Reconstruction`. The old parent-folder combined constraint export is historical/superseded because the original CHECK extraction joined each constraint to table columns and could duplicate rows. Correct project totals are 23 PK, 14 UNIQUE, 22 FK, 38 CHECK = 97 constraints, plus 24 non-constraint indexes. The review identified confirmed Trial Balance and Cash Flow mapping defects, a duplicate-product-line stock validation gap in COGS posting, a concurrency race in payment posting across different payment IDs for one order, and a NULL-safe comparison gap in the journal-entry protection trigger. No live SQL object was altered and no test procedure was executed during this static review.


## Isolated fix testing and verification — 2026-12-06 (later update)

The five proposed fixes were applied and tested only in a disposable restored copy named `EnterpriseSalesDB_TEST_TEMP`. The original `EnterpriseSalesDB` was not altered. Detailed results are retained in `02_SQL_Scripts/07_Test_Fixes_Validated/TEST_RESULTS.md` and `03_Testing/Test_Results/02_Isolated_Concurrency_And_Stock_Validation.md`.

- Trial Balance: independent posted/reversed journal reconciliation returned zero mismatched accounts; debit and credit totals both equalled 50,983,424.5000.
- Cash movement view: 350 rows returned and only seeded cash/bank account codes 1100/1110 were present. This is still not a formal cash-flow statement.
- Journal protection: a trigger-specific attempt to change protected PostedAt to NULL was blocked with error 50021.
- Payment concurrency: two distinct payment rows were submitted concurrently through separate SQL connections for an order with a 1,000 sales balance. One 700 payment was rejected with error 50045; the other posted. Final posted count was one and total posted amount was 700.
- Aggregate stock: a disposable order with two lines for ProductID 11 (4 units each) was tested against 6 available units. COGS validation rejected combined demand of 8 with error 50076; no COGS entry was created for that test order.
- Negative/idempotency checks: invalid payment ID returned 50040; duplicate COGS returned 50073; COGS posted count remained 325 and negative-stock rows remained zero.

The disposable database and temporary backup/files were removed after testing. The original database was confirmed ONLINE. These tests validate the patched definitions in the temporary copy only; the five scripts remain review candidates and have not been applied to the original database.

The concurrency test is a controlled two-connection test, not a high-volume stress test. The duplicate-product test validates the COGS aggregate availability guard, not the complete stock-issue workflow for that synthetic order. Remaining tests are listed in `03_Testing/Test_Cases/Test_Cases.md`.
> **Historical review note — 8 December 2026:** This document records findings from an earlier development-stage audit. Where its deployment status, PBIX persistence, visual corrections or release readiness statements conflict with the current release, use the dated Production Deployment & Validation Report and Release Manifest as the current source of truth. Earlier observations are retained for traceability and are not silently rewritten.

