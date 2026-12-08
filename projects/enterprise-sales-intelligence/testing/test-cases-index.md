# Test Cases and Evidence Register

A test is marked PASS only when an execution result is retained in a test-result document or genuine SSMS evidence. A PASS on a disposable database does not certify the original database's current deployed definition.

| Test ID | Scenario | Expected result | Current evidence status | Evidence / next action |
|---|---|---|---|---|
| TC-COA-001 | Insert duplicate AccountCode | UNIQUE constraint rejects row | PASS recorded | `01_ChartOfAccounts_Test_Results.md`; screenshot 03 |
| TC-COA-002 | Insert invalid NormalBalance for ASSET | CHECK constraint rejects row | PASS recorded | `01_ChartOfAccounts_Test_Results.md`; screenshot 03 |
| TC-JE-001 | Attempt to post unbalanced journal entry | Posting procedure rejects it | Needs retained result | Capture procedure output and error |
| TC-JE-002 | Insert journal line with both debit and credit | CHECK constraint rejects row | Needs retained result | Capture constraint failure |
| TC-JE-003 | Modify/delete posted journal entry or lines | Protection trigger rejects operation | Partial evidence | NULL PostedAt protection passed on disposable DB; retain broader update/delete evidence and screenshot |
| TC-PAY-001 | Attempt to post non-successful payment | Procedure rejects it | Needs retained result | Capture procedure output |
| TC-PAY-002 | Concurrently post two different payments against one order | No overpayment; requests serialize | PASS on disposable DB | `02_Isolated_Concurrency_And_Stock_Validation.md`; one rejected with 50045, one posted |
| TC-RFD-001 | Attempt refund exceeding source payment | Procedure rejects it | Needs retained result | Capture procedure output |
| TC-INV-001 | Process stock issue when available stock is insufficient | Transaction rolls back; stock is not negative | Needs end-to-end retained result | Run only in disposable DB |
| TC-INV-002 | Verify final sales/COGS/stock processing coverage | Counts reconcile; no negative stock | PASS reported in final validation | Screenshot 10; 325 processed orders, 0 negative stock |
| TC-INV-003 | Same product appears on multiple order lines and combined demand exceeds stock | COGS availability validation rejects aggregate demand | PASS on disposable DB | `02_Isolated_Concurrency_And_Stock_Validation.md`; error 50076 |
| TC-RPT-001 | Monthly analytics returns expected monthly records | Monthly result set populated | 23 records reported | Screenshot 12 |
| TC-FIN-001 | Reconcile Trial Balance to independent journal aggregation | No account differences; total debit equals credit | PASS on disposable DB | `02_Isolated_Concurrency_And_Stock_Validation.md` |
| TC-FIN-002 | Validate cash/bank movement account mapping | Uses seeded cash/bank codes | PASS on disposable DB | `02_Isolated_Concurrency_And_Stock_Validation.md`; codes 1100/1110 |

## Test execution policy

- Run destructive or failure-path tests only in a disposable test transaction or dedicated test database.
- Do not rerun bulk seed/processing scripts on the populated portfolio database.
- Record exact script version, execution date, expected result, actual result, and screenshot path.
- Keep test-database results clearly distinguished from live/original-database verification.
