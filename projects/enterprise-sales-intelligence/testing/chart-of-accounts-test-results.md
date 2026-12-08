# ChartOfAccounts Constraint Test Results

**Database:** EnterpriseSalesDB  
**Table:** finance.ChartOfAccounts  
**Overall Result:** PASS

## Test 1 — Duplicate AccountCode
- Test input: AccountCode = 1000 (already exists).
- Expected: The UNIQUE constraint rejects the duplicate.
- Actual: PASS — SQL Server rejected the duplicate account code.
- Data cleanup: Transaction rolled back; no test row retained.

## Test 2 — Invalid NormalBalance for ASSET
- Test input: AccountType = ASSET, NormalBalance = CREDIT.
- Expected: The CHECK constraint rejects the invalid combination.
- Actual: PASS — SQL Server rejected the invalid normal balance.
- Data cleanup: Transaction rolled back; no test row retained.

## Conclusion
Both constraint tests passed. The table enforces uniqueness of account codes and validates the normal balance against the account type for the tested cases.

**Evidence:** Capture the SSMS output showing PASS for both tests and save it as:
`04_Screenshots\Financial_Accounting\03_ChartOfAccounts_Constraint_Tests.png`
