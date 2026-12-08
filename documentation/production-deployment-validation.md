# Production Deployment & Validation Report — 8 December 2026

Project: EnterpriseSalesDB
Database: .\SQLEXPRESS / EnterpriseSalesDB
Deployment scope: five previously isolated-tested SQL fixes.
Pre-deployment backup: `C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\Backup\EnterpriseSalesDB_pre_validated_fixes_2026-12-08.bak`
Backup method: COPY_ONLY + CHECKSUM.
Backup verification: RESTORE VERIFYONLY WITH CHECKSUM — PASS.
Deployment script: `02_SQL_Scripts/08_Validated_Production_Deployment/Deploy_Validated_Fixes_to_EnterpriseSalesDB.sql`
Deployment result: SQLCMD completed with exit code 0; DEPLOYMENT_PASS.

## Deployed changes

1. `finance.vw_TrialBalance`: posted/reversed eligibility is applied to the journal-line source using EXISTS, so DRAFT lines are excluded.
2. `finance.vw_CashFlow`: cash/bank mapping now uses the chart-of-accounts codes 1100 and 1110. This remains a cash-account movement listing, not a formal cash-flow statement.
3. `finance.usp_PostPayment`: locks the parent sales order while checking cumulative posted payments, serializing payment posting per order.
4. `finance.usp_PostSalesCOGS`: aggregates requested quantities by ProductID before comparing against total available stock.
5. `finance.trg_Protect_JournalEntries`: applies NULL-safe comparison to PostedAt and protects posted/reversed journal records.

These definitions were previously validated in a disposable restored database. The production deployment used the same candidate definitions; no synthetic test payments or COGS postings were created in the production database.

## Post-deployment checks

| Check | Result |
|---|---:|
| Trial Balance total debits | 50,983,424.50 |
| Trial Balance total credits | 50,983,424.50 |
| Cash movement rows | 350 |
| Cash/bank accounts | 1100 and 1110 only |
| Posted-journal mutation attempt | Blocked with trigger error 50021 |
| Non-cancelled operational orders | 475 distinct orders |
| Operational net sales | 28,732,065.00 |
| Posted COGS | 12,603,750.25 |
| Gross profit under approved zero-missing-COGS policy | 16,128,314.75 |
| Inventory value | 9,379,672.25 |
| Low-stock products | 11 |

The PostedAt=NULL negative test was also blocked by a table CHECK constraint (error 547); a separate attempt to modify the Description of a posted journal entry was blocked specifically by the protection trigger (error 50021). Both attempts were rolled back; posted journal row count remained 1,000.

## Power BI refresh and reopen verification

The PBIX was closed and reopened by the user before this validation pass. The reopened file loaded successfully and retained the corrected DAX measures:
- Total Assets filters `finance vw_BalanceSheet[AccountType] = "ASSET"`.
- Profit Margin reuses `[Net Profit Margin]`.

After the SQL deployment, the two affected semantic-model tables (`finance vw_TrialBalance` and `finance vw_CashFlow`) were refreshed through the local Analysis Services model. DAX checks after refresh returned:
- Sales Revenue 28,732,065
- Orders 475
- COGS 12,603,750.25
- Gross Profit 16,128,314.75
- Gross Margin 56.1335%
- Financial Revenue 18,942,195.75
- Net Profit 6,338,445.50
- Net Profit Margin 33.4620%
- Total Assets 6,338,445.50
- Total Liabilities blank
- Trial Balance debits and credits 50,983,424.50 each
- Cash inflow 19,107,290; cash outflow 165,094.25; net cash movement 18,942,195.75
- Inventory value 9,379,672.25; low-stock products 11

Important persistence note: the PBIX file timestamp/size has not yet been rechecked after this latest semantic-model refresh. Save the open report in Power BI Desktop and then verify the saved PBIX timestamp and reopen it before taking final screenshots or publishing.

## Source-data and date coverage

Direct SQL validation:
- `sales.Orders`: 500 rows; OrderDate populated for 500/500; range 2025-01-01 to 2026-11-30.
- `finance.Payments`: 500 rows; PaymentDate populated for 500/500; range 2025-01-01 to 2026-11-30.
- `finance.Refunds`: 50 rows; RefundDate populated for 50/50; range 2025-01-20 to 2026-12-07.
- `inventory.StockMovements`: 1,002 rows; MovementDate populated for 1,002/1,002, but all movements are concentrated on 2026-12-06 within a short time window; long-term inventory movement trends cannot be inferred.
- `finance.JournalEntries`: 1,000 rows; EntryDate populated for 1,000/1,000; range 2025-01-01 to 2026-12-07.
- `shipping.Shipments` and `shipping.DeliveryStatus`: zero rows.
- `sales.Returns` and `sales.ReturnItems`: zero rows.
- SQL `reporting.DimDate`, `reporting.FactSales`, `reporting.DimCustomer`, and `reporting.DimProduct`: zero rows.
- Power BI semantic-model `DimDate`: 730 rows, from 2025-01-01 through 2026-12-31. This is separate from the empty SQL `reporting.DimDate`; do not conflate the two.
- `DimCustomer` and `DimProduct` are descriptive dimensions; their lack of transaction-date columns is not itself a defect.

## Remaining limitations — not repaired by fabricating data

1. Operational sales (28.732M) and financial revenue (18.942M) still require an OrderID-level revenue bridge.
2. Liability and equity accounts still have no posted balances; the balance sheet remains incomplete.
3. Missing posted COGS is treated as zero by approved policy; margin may be overstated.
4. Product-level profitability still requires ProductID-level COGS lineage/allocation.
5. Shipment, delivery, and return analysis cannot be populated until genuine source events exist.
6. SQL reporting star-schema dimensions/facts remain empty. Populate them from validated operational sources only if that reporting architecture is retained.
7. Stock movement dates are concentrated on one day; historical inventory trend analysis requires real historical movement data.
8. The four report pages still require visual-level review. This deployment did not edit report visuals.

## Release gate

- [x] Fresh database backup created and checksum-verified.
- [x] Five validated SQL fixes deployed.
- [x] Cash movement mapping checked.
- [x] Trial Balance totals balanced.
- [x] Posted journal mutation trigger test blocked and rolled back.
- [x] Power BI tables refreshed and DAX totals checked.
- [ ] Save PBIX after the latest refresh and verify file timestamp/hash.
- [ ] Review/adjust report visuals and slicer interactions.
- [ ] Capture fresh report-page and model screenshots.
- [ ] Update portfolio case study only after all release gates pass.


## Backup artifact location clarification
- Pre-deployment backup (before the five SQL fixes): `C:\Program Files\Microsoft SQL Server\MSSQL17.SQLEXPRESS\MSSQL\Backup\EnterpriseSalesDB_pre_validated_fixes_2026-12-08.bak` — checksum-verified before deployment.
- Post-deployment backup (after all five SQL fixes): `06_PowerBI/EnterpriseSalesDB_after_validated_fixes_2026-12-08.bak` — created with COPY_ONLY and CHECKSUM; RESTORE VERIFYONLY passed.


## PBIX persistence verification — 8 December 2026, 07:48:39
The user confirmed saving the report after the Trial Balance and Cash Flow semantic tables were refreshed.
- File: `06_PowerBI/powerbi.pbix`
- Size after save: 4,010,413 bytes.
- SHA-256: `811D84EF354E25B971633973D17C0555782B6100C407879FFB7767BD4575AF58`
- Previous backup SHA-256: `1088FCF3A3D09EFBFF7B43465551AEE4CA4DA4B0956190533A06797557B56BBF`
- The current PBIX is not byte-identical to the backup. The open local model was queried after the user's save and returned the post-refresh figures documented above.
- This confirms file persistence metadata and model query results; visual behavior still needs manual validation in Power BI Desktop.

## Exact visual-level issue confirmed from PBIX report definition
Page: `sales & profitability`
Visual: bar chart using Category = `reporting vw_SalesDetails[ProductName]` and Y = `mesures[profit]`.
Measure definition: `[profit] = [Total Revenue] - [Total COGS]`.
`[Total Revenue]` sums `reporting vw_SalesDetails[NetSales]`, which has ProductName grain. `[Total COGS]` sums `reporting vw_OrderProfitability[COGS]`, which is order-level and has no ProductID allocation. Therefore subtracting the order-level COGS from a product-filtered sales amount does not calculate product gross profit and can produce misleading negative results.
Required visual correction: keep ProductName as Category, replace `mesures[profit]` on Y with `mesures[Total Revenue]`, and title the chart `Sales by Product`. Keep profit analysis at order/company grain until ProductID-level COGS allocation is implemented and reconciled.
A DAX query grouped `[Total Revenue]` by `reporting vw_SalesDetails[ProductName]` successfully returned product sales values, confirming the field/measure combination is supported.

## Report visual audit — pending manual UI corrections
- Sales & Profitability: correct the product profitability chart as described above.
- Order status analysis: confirm cancelled orders are excluded from financial KPI totals while still being visible as a separate operational status. Recheck the exact measure/filter interaction before changing the matrix.
- Add the approved missing-COGS=0 caveat near Gross Profit/Margin visuals.
- Finance Analysis: clearly label cash movement as cash/bank movements, not a formally classified cash-flow statement; show a visible incomplete-balance-sheet warning because liability/equity balances are absent.
- Inventory & Operation: retain the verified inventory value 9,379,672.25 and low-stock product count 11, but make chart grain explicit (product vs product-warehouse) and avoid interpreting the one-day movement dataset as a historical trend.
- Final page screenshots remain on hold until all these corrections and slicer interactions are checked in Power BI Desktop.


## Portfolio release amendment — 8 December 2026

This amendment supersedes earlier release-gate statements above where they conflict with the completed work recorded here.

- The user confirmed saving the current Power BI report after the latest semantic-model refresh. The saved `06_PowerBI/powerbi.pbix` was verified at 4,010,413 bytes with SHA-256 `811D84EF354E25B971633973D17C0555782B6100C407879FFB7767BD4575AF58`.
- The product chart was corrected from unsupported product-level profit to `Total Revenue`, titled `Sales by Product`.
- The missing-COGS assumption is documented as a methodology limitation rather than added as a dashboard text box.
- The Overview cash KPI label was changed to `Net Cash Movement`; the Finance movement visual was labelled `Cash & Bank Movements`.
- Four refreshed report screenshots were captured by the user and placed beside the PBIX in `06_PowerBI`: overview, sales & profit, finance, and inventory.
- The four screenshot images and a case-study page were published in the public portfolio. The homepage lists Enterprise Sales Intelligence as project 01, ahead of the prior case studies.
- Public repository documentation now includes the approved sales/COGS reporting policy, deployed-fix evidence, synthetic-data disclosure, and known accounting/data limitations.

### Remaining deliverable boundaries

- The PBIX and database backup files remain local and are intentionally excluded from the public repository. The public case study uses screenshots and selected, documented SQL material.
- The public SQL file is reference material, not a turnkey database installer. Historical scripts and reconstructed DDL must not be treated as a single ordered deployment package.
- The missing-COGS assumption, incomplete balance sheet, sales-to-GL revenue variance, missing shipment/delivery/return events, and limited historical inventory movement remain open business/data issues; they must not be presented as resolved.
- The Power BI model relationship image is retained locally; it has not been included in the public case-study folder in this release.
- No claim is made that the live report PBIX is downloadable from the public site.
