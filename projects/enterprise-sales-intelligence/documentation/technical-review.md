# Technical Review Report — EnterpriseSalesDB
Review date: 2026-12-06
Scope: read-only review of live SQL module definitions, schema metadata, generated reconstruction scripts, and project evidence.
Database: EnterpriseSalesDB on local SQL Server Express instance

## Review outcome

The deployed database was not modified. No project procedure, view, trigger, or DDL script was executed during this review. The review is static code and metadata inspection only.

The live extraction contains 23 project tables in seven project schemas and 20 project programmable modules (6 procedures, 2 triggers, 12 views). The 24th user table is a dbo support/diagram object and is excluded from the project reconstruction package.

## Reconstruction package — corrected

The initial reconstruction exports were reviewed. The original combined constraint file had a query join that could repeat CHECK constraints once per table column. It is retained unchanged as historical output and must not be used as a deployment script.

A corrected package was generated under `Reviewed_Reconstruction`:

| File | Verified statement count | Purpose |
|---|---:|---|
| `01_Create_Project_Tables_Ordered.sql` | 23 | CREATE TABLE, columns sorted by column_id |
| `02_PrimaryKeys_UniqueConstraints.sql` | 37 | 23 PK + 14 UNIQUE constraints |
| `03_ForeignKeys.sql` | 22 | Foreign keys with column order and referential actions |
| `04_CheckConstraints.sql` | 38 | CHECK constraints including trust/disabled state handling |
| `05_NonConstraint_Indexes.sql` | 24 | Non-constraint indexes, key columns separated from INCLUDE columns |
| `00_Reconstruction_Package_READ_ONLY_REVIEW.sql` | combined | Ordered concatenation of the five files above |

Expected project constraint totals: 23 PK + 14 UNIQUE + 22 FK + 38 CHECK = 97 constraints. The corrected files have exactly these counts. The 99-statement historical combined file is superseded because its original extraction query could duplicate CHECK rows.

This package is reconstruction material, not a fully certified deployment script. It does not reproduce every possible storage/filegroup/compression/index option. Validate it in a disposable database before any use.

## Critical / high-priority code findings

### 1. Trial Balance — confirmed reporting defect
Live `finance.vw_TrialBalance` puts `JE.EntryStatus IN ('POSTED','REVERSED')` in the LEFT JOIN condition but sums all matching journal lines from `L`. Lines belonging to DRAFT entries can therefore still be included. The filter must be applied to the journal-line aggregation/source, not only to the LEFT JOIN predicate. Do not use current output as an authoritative trial balance until corrected and reconciled.

### 2. Cash Flow — account mapping defect
Live `finance.vw_CashFlow` filters account codes 1001 and 1002. The chart of accounts used in the project identifies cash and bank as 1100 and 1110. The view will omit the intended cash/bank accounts. Also, the current view is a cash-account movement listing rather than a complete indirect/direct cash-flow statement.

### 3. COGS stock availability — aggregate validation gap
Live `finance.usp_PostSalesCOGS` checks availability separately for each order-item row, while stock processing aggregates quantities by ProductID. If an order contains multiple lines for the same product, each line can pass independently while the combined quantity exceeds stock. COGS can be posted before the later stock-processing procedure rejects the aggregate shortage. Change the validation to aggregate requested quantity by ProductID before comparison. This was not changed in the live database.

### 4. Payment posting — concurrent order-balance race
Live `finance.usp_PostPayment` locks the individual payment row, then calculates the already-posted amount across the order. Two different payment rows for the same order can be processed concurrently and each may read the same remaining balance. Serialize payment posting per OrderID (for example, lock the parent sales order row consistently before checking the aggregate). No live change made.

### 5. Journal entry protection trigger — NULL comparison gap
Live `finance.trg_Protect_JournalEntries` compares nullable `PostedAt` values using `<>`. SQL three-valued logic can make a comparison UNKNOWN when one side is NULL, allowing an otherwise protected POSTED row to have PostedAt cleared. Use explicit NULL-safe comparisons. The REVERSED state branch is otherwise immutable for updates; posted deletion is blocked.

### 6. Refund accounting classification
Live `finance.usp_PostRefund` debits Sales Revenue directly. For stronger accounting presentation, use a dedicated Sales Returns / Contra-Revenue account. This is a design improvement, not a failure of the debit-credit balancing mechanism.

### 7. Payment method mapping
Both payment and refund procedures map Cash to account 1100 and every other method to 1110. This is a simplified mapping: Wallet, DebitCard, CreditCard, and BankTransfer all hit the same bank account. Document as a demo assumption or introduce method-to-account mapping before production use.

## Reporting view observations

- `reporting.vw_MonthlySalesPerformance` includes all non-Cancelled order statuses in sales totals, while COGS comes only from posted COGS journal entries. Treat this as operational order sales, not strictly posted accounting revenue, unless status filters and revenue recognition are aligned.
- `reporting.vw_OrderProfitability` similarly compares operational order totals against posted COGS. Label as indicative order profitability, not audited gross profit.
- `reporting.vw_PaymentSummary` counts Completed refunds whether or not the refund journal entry has been posted. It is an operational payment/refund summary, not posted cash ledger reconciliation.
- `reporting.vw_CustomerPerformance` and `vw_ProductPerformance` include order lines across statuses, including cancelled orders. Their metric labels should make that scope explicit or filters should be added.
- `reporting.vw_InventoryStatus` aggregates inventory and reorder levels across warehouse rows. This is suitable as a total-stock indicator, but hides per-warehouse shortages.
- Finance General Ledger, Income Statement, and Balance Sheet filter to POSTED/REVERSED entries; they still require reconciliation tests before being treated as financial statements.

## Stored procedure and trigger observations

- `usp_PostJournalEntry` has a transaction, balance/line-count validation, and account active/postable checks. This is a sound core posting pattern. Consider validating that each line has exactly one positive side in the procedure as defense in depth, in addition to table constraints.
- `usp_PostSalesOrder` serializes work on the parent order row and prevents a second reference posting. It recognizes revenue at Confirmed/Shipped/Delivered; document that recognition policy.
- `usp_PostSalesCOGS` uses weighted-average stock cost, but needs the aggregate availability fix above.
- `usp_ProcessSalesStock` wraps deductions and OUT movement inserts in one transaction and checks total availability by product. It is designed for one-time stock issue per order. It should be stress-tested for concurrent orders drawing the same stock; its aggregate availability locks are intended to protect this but require a concurrency test.
- `trg_Protect_Posted_JournalEntryLines` blocks insert/update/delete against non-DRAFT journal entries. Good immutability control.
- A deployed ReverseJournalEntry procedure was not found in the module inventory. The old local script remains unverified and must not be represented as deployed.

## Test evidence status

Existing evidence supports only the two Chart of Accounts constraint tests and the final processing count snapshot reported previously. The following still need retained proof in an isolated test database: unbalanced journal rejection, one-sided journal-line rule, posted-entry and line protection negative tests, non-successful payment rejection, refund cap rejection, insufficient-stock rollback, concurrency cases, and corrected finance view reconciliations.

## Safe next steps

1. Preserve the live definitions as the baseline.
2. Correct Trial Balance, Cash Flow, COGS aggregate validation, payment serialization, and nullable trigger comparisons in a separate development/test database.
3. Add a Contra-Revenue account and method-to-account mapping only if extending the accounting design.
4. Run test cases in a disposable database and retain the exact scripts, outputs, and screenshots.
5. Do not overwrite the live database or its extracted definitions during portfolio documentation work.

## Final review status

- Live module definitions: extracted and statically reviewed.
- Project table metadata: extracted.
- Reconstruction scripts: regenerated with corrected column ordering and index INCLUDE handling; constraint counts reconciled.
- ERD screenshot: owner-provided image preserved in the ERD folder; visual detail inspection not independently certified.
- Live SQL correctness: NOT certified, due to the defects and unrun isolated tests listed above.


## Follow-up validation update — 2026-12-06

This section supersedes the earlier statement that concurrency and corrected-view tests had not yet been run. Five candidate fixes were applied only to a disposable restored database and tested; the original database remained unchanged. Results are documented in `02_SQL_Scripts/07_Test_Fixes_Validated/TEST_RESULTS.md` and `03_Testing/Test_Results/02_Isolated_Concurrency_And_Stock_Validation.md`.

- Trial Balance independent reconciliation: zero account mismatches; debit and credit totals both 50,983,424.5000.
- Cash movement view: 350 rows, using cash/bank codes 1100/1110; still not a formal cash-flow statement.
- NULL PostedAt protection: trigger-specific retest blocked the attempted change with error 50021.
- Payment concurrency: two simultaneous requests for separate 700 payments against a 1,000 order balance resulted in one rejection (50045) and one successful posting; final posted total 700.
- Duplicate product lines: an 8-unit combined request against 6 available units was rejected by the patched COGS procedure (50076), with no COGS entry created for the test order.
- Invalid payment ID (50040), duplicate COGS (50073), zero negative-stock rows, and unchanged COGS count (325) were also verified.

The concurrency check was a controlled two-connection test, not a high-load stress test. The aggregate stock check did not exercise the complete inventory issue workflow for the synthetic order. The five patched SQL definitions remain test candidates and have not been applied to the original database. The disposable database and temporary backup were removed; the original database was confirmed ONLINE.
> **Historical review note — 8 December 2026:** This document records findings from an earlier development-stage audit. Where its deployment status, PBIX persistence, visual corrections or release readiness statements conflict with the current release, use the dated Production Deployment & Validation Report and Release Manifest as the current source of truth. Earlier observations are retained for traceability and are not silently rewritten.

