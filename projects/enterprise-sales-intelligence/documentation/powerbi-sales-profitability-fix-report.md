# Power BI – Sales Profitability Policy Implementation
Date: 2026-12-08
Database: local SQL Server Express instance / EnterpriseSalesDB
PBIX currently open: 06_PowerBI/powerbi.pbix

## Approved policy
All non-cancelled orders are included in operational revenue and gross profit, even when there is no posted SALES_COGS journal entry. For such orders, COGS is treated as zero. Cancelled orders remain excluded from realized sales and profitability.

## Backup created and verified
- EnterpriseSalesDB_before_sales_policy_2026-12-08.bak
- SQL Server RESTORE VERIFYONLY completed successfully.
- powerbi_before_dax_fixes_2026-12-08.pbix (byte-for-byte copy of original at backup time).

## SQL views changed in live database
1. reporting.vw_SalesDetails now filters out OrderStatus = 'Cancelled'.
2. reporting.vw_OrderProfitability now filters out OrderStatus = 'Cancelled'; COGS remains LEFT JOIN and ISNULL(COGS,0), preserving all non-cancelled orders with no COGS posting.
3. reporting.vw_MonthlySalesPerformance was not changed; it already excluded Cancelled and treated missing COGS as zero.

Script:
- 06_PowerBI/Apply_Sales_Profitability_Scope_Fix.sql

## SQL validation after change
SalesDetails, OrderProfitability and MonthlySalesPerformance reconcile exactly:
- Orders: 475
- Net Sales: 28,732,065.00
- COGS: 12,603,750.25
- Gross Profit: 16,128,314.75

Status breakdown:
- Confirmed: 125 orders; Sales 6,119,835.00; COGS 4,001,926.50; GP 2,117,908.50
- Delivered: 175 orders; Sales 10,072,767.50; COGS 4,322,490.25; GP 5,750,277.25
- Pending: 50 orders; Sales 3,964,535.00; COGS 0; GP 3,964,535.00
- Processing: 50 orders; Sales 2,114,107.50; COGS 0; GP 2,114,107.50
- Shipped: 75 orders; Sales 6,460,820.00; COGS 4,279,333.50; GP 2,181,486.50

## DAX changes applied to the live Power BI Desktop model
1. Total Assets corrected to filter the same table it aggregates:
```DAX
Total Assets =
CALCULATE(
    SUM('finance vw_BalanceSheet'[AccountBalance]),
    'finance vw_BalanceSheet'[AccountType] = "ASSET"
)
```
2. Profit Margin now reuses the existing accounting Net Profit Margin:
```DAX
Profit Margin = [Net Profit Margin]
```
The latter is Net Income / Financial Revenue. This avoids dividing General Ledger net profit by operational sales detail revenue.

## Live Power BI model validation after refresh
- Revenue: 28,732,065.00
- Orders: 475
- Gross Profit: 16,128,314.75
- Gross Profit Margin: 56.1335%
- Net Profit: 6,338,445.50
- Financial Revenue: 18,942,195.75
- Net Profit Margin: 33.4620%
- Profit Margin: 33.4620%
- Total Assets: 6,338,445.50
- Total Liabilities: blank (source data still has no liability postings).

The live model now returns 475 orders after the refresh; this confirms the revised SQL view scope was loaded into the in-memory Power BI model.

## Persistence status – important
The live model expressions were updated and the model refresh completed. Ctrl+S was sent to the Power BI Desktop window, but the PBIX file's LastWriteTime did not change in the verification check. Therefore, do not claim the PBIX changes are safely persisted to disk yet. Re-open/save a versioned copy from Power BI Desktop and verify the file timestamp and reopen the saved file before replacing the original.

## Outstanding issues (not silently changed)
- Balance Sheet has no liability/equity account activity. Do not present it as a complete financial position.
- Product-level gross profit is not directly supported by the current OrderProfitability view; current profitability is order-level. Do not imply product profit is verified.
- Orders without COGS are intentionally assigned zero COGS under the user's approved policy; this may overstate gross profit for uncosted orders. Disclose this assumption in the report.
- Financial Revenue (18.94M) differs from operational sales revenue (28.73M); needs accounting reconciliation and should not be forced equal.
- Model relationship design still requires a separate review. No relationships were changed in this implementation.
