# Business Rules

The rules below describe the intended behavior implemented or partially implemented in the current SQL project. Evidence status is deliberately conservative: an object being present in a saved script is not, by itself, proof that the same version is deployed and tested.

| ID | Rule | SQL enforcement / object | Evidence status |
|---|---|---|---|
| BR-001 | A posted journal entry must contain at least two lines and total debits must equal total credits. | `finance.usp_PostJournalEntry` | Procedure creation reported successful; retain posting test output. |
| BR-002 | Posted/reversed journal entries and their lines are protected from unauthorized edits/deletes. | `finance.trg_Protect_JournalEntries`; `finance.trg_Protect_Posted_JournalEntryLines` | Trigger creation reported successful; screenshot still required. |
| BR-003 | Each journal line must contain one positive debit or one positive credit, not both. | CHECK constraint on `finance.JournalEntryLines` | Table creation and constraint test evidence should be retained. |
| BR-004 | Revenue recognition and cash collection are separate accounting events. | `finance.usp_PostSalesOrder`; `finance.usp_PostPayment` | Workflow implementation reported; final procedure files require version reconciliation. |
| BR-005 | Only successful payments may be posted to the ledger. | `finance.usp_PostPayment` | Procedure workflow reported; preserve a negative test result. |
| BR-006 | Only completed refunds may be posted, and cumulative completed refunds must not exceed the source payment. | `finance.usp_PostRefund` | Procedure workflow reported; preserve test output. |
| BR-007 | A sales order must be posted before its COGS entry is posted. | `finance.usp_PostSalesCOGS` | Workflow validation reported; final script requires version reconciliation. |
| BR-008 | Stock issue must not create negative stock; stock movements must be recorded. | `inventory.usp_ProcessSalesStock`; StockMovements CHECK constraints | Final validation reported 0 negative-stock rows and 325 processed orders. |
| BR-009 | A stock movement quantity must be greater than zero and its type must be IN, OUT, or ADJUSTMENT. | CHECK constraints on `inventory.StockMovements` | Constraint definitions reported; capture the relevant SSMS evidence. |

## Important accounting limitations

- The current refund procedure debits Sales Revenue directly. A production-grade design would normally use a dedicated sales-returns/contra-revenue account.
- The current cash movement view must be checked against the actual cash and bank account codes before use.
- The project is a portfolio demonstration and does not claim to implement a complete statutory accounting system.


## Additional control findings from isolated validation

- Payment posting must serialize at the order level, not only lock the individual payment row. A two-connection test confirmed the patched candidate definition prevents overpayment in the tested scenario.
- COGS stock validation must aggregate requested quantity by ProductID across all order lines before comparing it with stock. A duplicate-line shortage test confirmed the patched candidate definition rejects combined demand above available quantity.
- These two candidate fixes were validated in a disposable database only; the original database was not altered. See `02_SQL_Scripts/07_Test_Fixes_Validated/TEST_RESULTS.md`.
