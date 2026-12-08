# Production Deployment & Validation Report

**Project:** EnterpriseSalesDB  
**Validation date:** 8 December 2026  
**Environment:** Local SQL Server Express project instance (machine-specific connection details intentionally omitted).

## Deployment summary
Five SQL fixes were validated in a disposable restored database and then deployed to the original project database after a pre-deployment backup was created with COPY_ONLY and CHECKSUM and passed RESTORE VERIFYONLY WITH CHECKSUM. A post-deployment backup was also created and verified. Backup files remain private and are not part of the public portfolio.

## Deployed fixes
1. **Trial Balance view:** posted/reversed journal eligibility is applied to the journal-line source using EXISTS, excluding DRAFT lines.
2. **Cash/bank movement view:** restricts the listing to chart-of-accounts codes 1100 and 1110. This is a cash/bank movement listing, not a formally classified cash-flow statement.
3. **Payment posting:** locks the parent sales order while checking cumulative posted payments, serializing payment posting per order.
4. **COGS posting:** aggregates requested quantities by ProductID before comparing demand with available stock.
5. **Journal protection trigger:** uses NULL-safe PostedAt comparison and protects posted/reversed journal records.

The consolidated script is published in the SQL source archive. It is reference/deployment evidence, not a turnkey installer.

## Post-deployment checks

| Check | Result |
|---|---:|
| Trial Balance total debits | 50,983,424.50 |
| Trial Balance total credits | 50,983,424.50 |
| Cash/bank movement rows | 350 |
| Cash/bank account codes | 1100 and 1110 only |
| Posted journal Description mutation | Blocked by trigger error 50021; rolled back |
| Eligible non-cancelled orders | 475 |
| Operational net sales | 28,732,065.00 |
| Posted COGS | 12,603,750.25 |
| Gross profit under approved zero-COGS policy | 16,128,314.75 |
| Gross margin | 56.1335% |
| Inventory value | 9,379,672.25 |
| Low-stock products | 11 |

The attempt to set PostedAt to NULL was blocked by a table CHECK constraint (error 547). The separate Description mutation was blocked specifically by the protection trigger (error 50021). Both attempts were rolled back; posted journal row count remained 1,000.

## Power BI refresh and KPI reconciliation
After deployment, the affected semantic-model tables finance vw_TrialBalance and finance vw_CashFlow were refreshed. DAX checks returned:
- Sales Revenue: 28,732,065
- Orders: 475
- COGS: 12,603,750.25
- Gross Profit: 16,128,314.75
- Gross Margin: 56.1335%
- Financial Revenue: 18,942,195.75
- Net Profit: 6,338,445.50
- Net Profit Margin: 33.4620%
- Total Assets: 6,338,445.50
- Total Liabilities: BLANK
- Trial Balance debit and credit: 50,983,424.50 each
- Cash inflow: 19,107,290
- Cash outflow: 165,094.25
- Net cash/bank movement: 18,942,195.75
- Inventory value: 9,379,672.25
- Low-stock products: 11

The PBIX was saved by the project owner. The current public download file is 3,985,720 bytes with SHA-256 AE6F03D11754FD0595805CF086EB82294AD72BAE6FC0E6E04788E671FF0870A0. It was checked as a ZIP-based PBIX package and its report definition, page definitions, visual definitions and DataModel payload were enumerated. This package check does not replace a fresh Power BI Desktop open-and-render test by a reviewer.

## Source data coverage
- sales.Orders: 500 rows; OrderDate populated for 500/500; 2025-01-01 to 2026-11-30.
- finance.Payments: 500 rows; PaymentDate populated for 500/500; 2025-01-01 to 2026-11-30.
- finance.Refunds: 50 rows; RefundDate populated for 50/50; 2025-01-20 to 2026-12-07.
- inventory.StockMovements: 1,002 rows; MovementDate populated for 1,002/1,002, but all timestamps are concentrated on 2026-12-06.
- finance.JournalEntries: 1,000 rows; EntryDate populated for 1,000/1,000; 2025-01-01 to 2026-12-07.
- shipping.Shipments and shipping.DeliveryStatus: zero rows.
- sales.Returns and sales.ReturnItems: zero rows.
- SQL reporting.DimDate, reporting.FactSales, reporting.DimCustomer and reporting.DimProduct: zero rows.
- Power BI semantic-model DimDate: 730 rows, 2025-01-01 through 2026-12-31. This is separate from the empty SQL reporting.DimDate.
- DimCustomer and DimProduct are descriptive dimensions; their lack of transaction-date columns is expected.

## Approved reporting policy
Include all orders except Cancelled in operational sales and profitability. If an eligible order has no posted COGS, assign zero COGS under the approved reporting assumption; do not exclude the order solely because cost is missing. Disclose that this can overstate gross profit and margin. Product-level profit is unsupported until COGS is allocated by ProductID.

## Known limitations — not represented as resolved
1. Operational sales (28.732M) and financial revenue (18.942M) still require an OrderID-level reconciliation bridge.
2. Liability and equity balances are absent; the balance sheet is incomplete.
3. Missing posted COGS is treated as zero; gross margin may be overstated.
4. Product-level profitability requires ProductID-level COGS lineage/allocation.
5. Shipment, delivery and return analysis requires genuine source events; those tables currently contain no rows.
6. SQL reporting star-schema dimensions/facts remain empty.
7. Stock movement timestamps are concentrated on one day and do not support long-term trend analysis.
8. The payment concurrency and duplicate-product stock checks were controlled isolated tests, not high-volume stress tests.

## Publication and security
Public materials omit database backups, credentials, passwords, connection strings, local server/device names and private working data. Synthetic seed scripts containing generated customer contact-like data are excluded. The PBIX contains synthetic demonstration data and is offered as a portfolio artifact, not as a production data model.
