# Business Rules & Evidence Status

This document distinguishes implemented production rules from controlled tests and known accounting limitations. A saved SQL script alone is not proof of deployment; deployment evidence is summarized in [Production Deployment & Validation](production-deployment-validation.md).

| ID | Business rule / control | SQL object | Evidence status |
|---|---|---|---|
| BR-001 | Posted journal entries must contain at least two lines and total debits must equal total credits. | `finance.usp_PostJournalEntry` | Posting workflow is implemented; retain transaction-level posting evidence with the project test records. |
| BR-002 | Posted/reversed journal entries and their lines are protected from unauthorized changes. | `finance.trg_Protect_JournalEntries`; `finance.trg_Protect_Posted_JournalEntryLines` | Posted journal Description mutation was blocked by the deployed header trigger (error 50021) and rolled back. |
| BR-003 | A journal line contains one positive debit or one positive credit, not both. | CHECK constraint on `finance.JournalEntryLines` | Constraint is part of the implemented database design; see schema and constraint documentation. |
| BR-004 | Revenue recognition and cash collection are separate events. | `finance.usp_PostSalesOrder`; `finance.usp_PostPayment` | Implemented workflow; operational sales and GL revenue still need an OrderID-level reconciliation bridge. |
| BR-005 | Only eligible successful payments may be posted, and cumulative posted payments must not exceed the order balance. | `finance.usp_PostPayment` | Parent-order locking fix deployed. Controlled two-connection test passed on a disposable restored database; no synthetic test payments were added to production. |
| BR-006 | Refund posting is controlled against the source payment and completion status. | `finance.usp_PostRefund` | Workflow exists. Refund accounting classification remains simplified; a dedicated contra-revenue account is recommended. |
| BR-007 | A sales order must be posted before its COGS entry is posted. | `finance.usp_PostSalesCOGS` | Workflow exists. Duplicate ProductID lines are aggregated before stock validation; controlled shortage test passed on a disposable restored database. |
| BR-008 | Stock issue must not create negative stock and must create movement records. | `inventory.usp_ProcessSalesStock`; stock constraints | Production snapshot reported 0 negative-stock rows; historical stock-movement dates are concentrated on one day. |
| BR-009 | Stock movement quantity must be positive and movement type must be IN, OUT or ADJUSTMENT. | CHECK constraints on `inventory.StockMovements` | Implemented constraint design; see extracted schema/constraint inventory. |
| BR-010 | Trial Balance includes eligible posted/reversed journal activity and excludes draft journal lines. | `finance.vw_TrialBalance` | Deployed fix; debit and credit totals both validated at 50,983,424.50. |
| BR-011 | Cash/bank movement reporting is restricted to the modeled cash and bank accounts. | `finance.vw_CashFlow` | Deployed mapping uses account codes 1100 and 1110; 350 rows returned in post-deployment validation. This is not a formal cash-flow statement. |

## Approved sales and profitability reporting policy

- Include all orders except those with status `Cancelled` in operational sales and profitability.
- When no posted COGS journal exists for an otherwise eligible order, assign zero COGS for this report.
- Do not remove eligible orders solely because posted COGS is missing.
- Disclose that this assumption can overstate gross profit and gross margin.
- Do not claim product-level gross profit until COGS is reliably allocated to ProductID.

Validated snapshot: 475 eligible orders; operational net sales 28,732,065.00; posted COGS 12,603,750.25; gross profit 16,128,314.75; gross margin 56.13%.

## Accounting and data limitations

- The refund procedure currently debits Sales Revenue directly. A production-grade design should normally use a dedicated sales-returns/contra-revenue account.
- The cash/bank movement view is not a formally classified cash-flow statement.
- Liability and equity balances are absent; the balance sheet is incomplete.
- Operational sales of 28.732M and financial revenue of 18.942M require an OrderID-level bridge before the variance can be explained.
- All figures are synthetic portfolio demonstration data, not actual company results.
- The project demonstrates database and analytics controls; it is not a complete statutory accounting system.

## Test scope distinction

The payment concurrency and duplicate-product stock-validation scenarios were executed in a disposable restored database. Post-deployment production checks verified the deployed objects and selected outcomes, including Trial Balance reconciliation, cash/bank account scope, posted-journal mutation protection, inventory valuation and low-stock count. No synthetic payment or COGS transactions were inserted into the production database. The concurrency test was controlled and is not a high-volume stress test.
