# Isolated SQL Fix Validation — 2026-12-06

## Isolation and safety

- Source database: `EnterpriseSalesDB` on `local SQL Server Express instance`.
- Test database: `EnterpriseSalesDB_TEST_TEMP`, restored from a COPY_ONLY backup.
- All five fixes below were applied only to the disposable test database.
- The original database was not altered.
- After testing, the disposable database was dropped and the temporary backup/files were removed. The original database was confirmed ONLINE.

## Changes applied only to the disposable test database

1. `finance.vw_TrialBalance`: journal-entry status eligibility was moved into the journal-line source using EXISTS, excluding DRAFT entries.
2. `finance.vw_CashFlow`: cash/bank account mapping was corrected from 1001/1002 to seeded codes 1100/1110. This remains a cash-account movement listing, not a formal cash-flow statement.
3. `finance.usp_PostSalesCOGS`: requested quantity is aggregated by ProductID before comparison with aggregate available stock.
4. `finance.usp_PostPayment`: obtains an update/hold lock on the parent sales order before calculating posted payment total, serializing payments for the same order.
5. `finance.trg_Protect_JournalEntries`: uses an explicit NULL-safe comparison for PostedAt.

## Test environment integrity

- Backup RESTORE VERIFYONLY WITH CHECKSUM: passed.
- Restore to disposable DB: passed; database ONLINE.
- DBCC CHECKDB on disposable DB: completed with no errors reported.
- Source/test inventory matched: 7 project schemas, 23 project tables, 20 project programmable modules, 22 foreign keys, 38 check constraints.
- Row counts matched for all 23 project tables.
- All 20 project module definitions matched before patch (SHA-256 comparison; 0 differences).

## Test results

| Test | Setup / action | Expected | Actual | Result |
|---|---|---|---|---|
| Trial Balance reconciliation | Compare view with independent posted/reversed journal aggregation | No account differences; debit = credit | 0 mismatches; debit and credit both 50,983,424.5000 | PASS |
| Cash account mapping | Query corrected cash movement view | Only seeded cash/bank codes | 350 rows; codes 1100/1110 only | PASS |
| PostedAt NULL protection | Attempt protected PostedAt change to NULL | Trigger blocks change | Trigger error 50021 on trigger-specific retest | PASS |
| Invalid payment ID | Call payment procedure with missing ID | Reject | Error 50040 | PASS |
| Duplicate COGS posting | Call COGS procedure again for already-posted order | Reject duplicate | Error 50073; COGS count remained 325 | PASS |
| Aggregate duplicate-product stock | Order 1502 had two lines for ProductID 11, 4 units each; available quantity was 6 | Reject combined demand of 8 | Error 50076; no COGS journal entry created | PASS |
| Concurrent payments | Two SQL connections simultaneously posted payment IDs 502 and 503 for order 1503; sales balance 1,000 and each payment 700 | At most one posts; total <= 1,000 | Payment 502 rejected with 50045; payment 503 posted; one posted payment totaling 700 | PASS |
| Negative stock after checks | Check stock after negative-path tests | No negative stock | 0 negative-stock rows | PASS |

## Test limitations

- The concurrency test used two simultaneous requests in a controlled two-connection test; it is not a high-volume stress or deadlock test.
- The aggregate stock test verified the COGS pre-check rejects duplicate lines whose combined demand exceeds stock. It did not run the complete end-to-end inventory stock-issue workflow for that synthetic order.
- No successful new payment or COGS posting was committed against the original database. Test inserts/postings existed only in the disposable database, which was dropped after testing.
- No complete formal cash-flow statement or full statutory financial-statement reconciliation was produced.
- No fix was applied to the original database.

## Script files

The five SQL files in this folder contain patched definitions extracted from the isolated test database. They are review candidates, not automatically approved deployment scripts. Review dependencies and approve separately before applying to any persistent database.

## Cleanup verification

- `EnterpriseSalesDB_TEST_TEMP`: dropped.
- Temporary backup and test files under `D:\EnterpriseSalesDB_TEST_TEMP`: removed.
- Original `EnterpriseSalesDB`: confirmed ONLINE after cleanup.
