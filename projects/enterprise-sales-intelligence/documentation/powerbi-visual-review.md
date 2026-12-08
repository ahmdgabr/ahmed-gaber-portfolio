# Power BI Visual Review — 8 December 2026

Reviewed existing screenshots:
- dashboard overview.png
- dashboard sales & profit.png
- dashboard finance.png
- dashboard inventory.png

## Critical corrections before re-capture

### Executive Overview
- Screenshot displays Total Revenue 31.9M and Total Orders 500. Current corrected SQL scope validates 28,732,065.00 and 475 non-cancelled orders. Refresh and verify the cards and all charts after the new PBIX is persisted.
- Screenshot's Finance Snapshot shows Cash balance 18.9M and Total Assets 6.3M; label this as a finance snapshot, not a full balance sheet.

### Sales & Profitability
- Screenshot displays Total Revenue 31.9M. Correct scope is 28.73M for 475 non-cancelled orders.
- Gross Profit shown as 19.31M does not match validated order profitability gross profit 16.128M; after refresh it must show the validated number for the all-non-cancelled-orders, missing-COGS-zero policy.
- “Profit by Product” displays negative values (approximately -6.4M to -11.7M). Product-level COGS is not allocated in the current model; this visual is not supportable. Replace with “Sales by Product” or “Units Sold by Product” until product-grain COGS is built and reconciled.
- Order status matrix includes Cancelled 3.18M; cancelled orders should not be included in sales/profit measures under approved scope. Confirm the matrix is built from corrected detail data and filter/measure excludes cancelled.
- Show a visible note: “Orders without posted COGS are assigned zero COGS; gross margin may be overstated.”

### Financial Analysis
- Financial Position donut displays 100% ASSET; liabilities/equity have no posted balances. Do not present this as a complete financial position.
- Add a clear warning/subtitle: “Incomplete demonstration balance sheet — liability and equity balances are not populated.”
- Trial Balance screenshot contains ASSET, EXPENSE, REVENUE only. Confirm POSTED-only filter and reconcile debit/credit totals before publication.
- Cash flow visual should be described as cash movements unless formal operating/investing/financing classification and reconciliation exist.

### Inventory & Operations
- Inventory quantity by product and warehouse visuals appear operationally useful, but verify warehouse-level grain and avoid summing duplicated product totals.
- Low-stock count 11 should be checked against product-warehouse vs product-level definition.
- Inventory value total 9,379,672.25 should reconcile to SQL inventory valuation view under identical filters.
- Improve chart titles to clarify whether measures are by product, warehouse, or product-warehouse pair.

## Design review
- Consistent navy/gold identity and coherent page navigation across four pages.
- Visuals are dense but legible at full report size; some decorative icons and gradients compete with data labels.
- Keep consistent currency units (M/K), decimal precision, and date sort order.
- Avoid displaying misleading percentages or financial claims without a definition tooltip or subtitle.

## Release gate
Do not recapture the four pages until the corrected model is saved into a new PBIX, closed, reopened, refreshed, and verified. Current file timestamp/size did not change after the attempted Ctrl+S, so the in-memory model refresh has not yet been proven persisted to disk.


## Production remediation update — 8 December 2026
The SQL fixes are deployed and the Trial Balance/Cash Flow model tables were refreshed. Validated after refresh: Trial Balance debit/credit 50,983,424.50 each; Cash Flow movement rows 350 using accounts 1100/1110; inventory value 9,379,672.25; low-stock product count 11. The old screenshots remain stale and must not be used as final evidence.

Outstanding visual work remains:
- Replace “Profit by Product” with “Sales by Product” or “Units Sold by Product”.
- Ensure cancelled orders are excluded from sales/profitability visuals and clearly separated in status analysis.
- Add the missing-COGS=0 methodology caveat.
- Label Financial Revenue separately from Operational Sales and explain the 9.789869M variance as unreconciled pending OrderID bridge.
- Mark the Balance Sheet incomplete because liability/equity balances are absent.
- Confirm inventory visual grain and low-stock definition.
No new screenshots have been captured in this update.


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
