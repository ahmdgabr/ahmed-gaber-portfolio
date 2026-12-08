# EnterpriseSalesDB – Power BI Reconciliation & DAX Findings
Date: 2026-12-08
Database: local SQL Server Express instance / EnterpriseSalesDB
PBIX: 06_PowerBI/powerbi.pbix
Method: Read-only SQL Server queries and live Power BI Desktop model inspection.

## Backup
A byte-for-byte backup was created before further work:
- powerbi.pbix
- powerbi_before_dax_fixes_2026-12-08.pbix
Both were 3,983,558 bytes at copy time.

## Confirmed live model facts
- 4 report pages.
- 15 model tables including the measures table and hidden date objects.
- 25 model relationships.
- The original PBIX was open during inspection.
- No model changes were saved.

## Sales reconciliation
The live SQL definitions and grouped source queries establish:
- reporting.vw_SalesDetails includes all statuses, including Cancelled.
- reporting.vw_MonthlySalesPerformance filters out OrderStatus = 'Cancelled'.
- Cancelled orders: 25 orders; NetSales = 3,179,137.50; COGS = 0.
- All sales detail: 500 orders; NetSales = 31,911,202.50.
- Non-cancelled monthly scope: 475 orders; NetSales = 28,732,065.00.
- Difference between detailed and monthly revenue is exactly cancelled-order revenue: 3,179,137.50.
Therefore the previously observed Monthly Revenue difference is explained by scope, not by a missing join or aggregation bug. Document this scope explicitly and use consistent status filters when comparing visuals.

COGS and order-status results:
- Cancelled: 25 orders; revenue 3,179,137.50; COGS 0.
- Confirmed: 125 orders; revenue 6,119,835.00; COGS 4,001,926.50.
- Delivered: 175 orders; revenue 10,072,767.50; COGS 4,322,490.25.
- Pending: 50 orders; revenue 3,964,535.00; COGS 0.
- Processing: 50 orders; revenue 2,114,107.50; COGS 0.
- Shipped: 75 orders; revenue 6,460,820.00; COGS 4,279,333.50.
The current profitability views include all 500 orders, while the monthly view excludes cancelled orders. Orders with no posted SALES_COGS entry still contribute revenue but no COGS. This means current gross profit is a mixed-status/posted-cost metric, not a fully accrued margin for every order. Do not present it as finalized accounting gross profit without a business rule for unfulfilled orders and cost recognition.

## Financial reconciliation
The Balance Sheet view definition filters AccountType in ASSET, LIABILITY, EQUITY and includes journal statuses POSTED and REVERSED. Its live result currently contains only:
- ASSET: 4 accounts with balances, total 6,338,445.50.
- No LIABILITY rows.
- No EQUITY rows.
ChartOfAccounts does contain 3 liability accounts and 3 equity accounts, but their balances have no journal lines. This is a source-data/posting coverage issue, not a DAX filter-only issue.
General ledger totals:
- ASSET: Debit 38,214,580.00; Credit 31,876,134.50.
- REVENUE: Debit 165,094.25; Credit 19,107,290.00.
- EXPENSE: Debit 12,603,750.25; Credit 0.
Journal entry line totals by POSTED status are balanced: Debit 50,983,424.50; Credit 50,983,424.50.
Do not claim a complete balance sheet while liability/equity accounts have no posted activity.

## DAX corrections recommended (not applied)
### Total Assets
Current expression filters GeneralLedger but aggregates BalanceSheet:
```DAX
Total Assets =
CALCULATE(
    SUM('finance vw_BalanceSheet'[AccountBalance]),
    'finance vw_GeneralLedger'[AccountType] = "ASSET"
)
```
Recommended self-contained version:
```DAX
Total Assets =
CALCULATE(
    SUM('finance vw_BalanceSheet'[AccountBalance]),
    'finance vw_BalanceSheet'[AccountType] = "ASSET"
)
```

### Profit Margin
Current:
```DAX
Profit Margin =
DIVIDE([Net Profit], [Total Revenue], 0)
```
Net Profit is from General Ledger while Total Revenue is operational sales detail revenue. They have different bases and scopes.
An accounting net profit margin should use financial revenue:
```DAX
Profit Margin =
DIVIDE([Net Profit], [Financial Revenue], 0)
```
The model already has a Net Profit Margin measure using Net Income / Financial Revenue. Confirm the intended KPI and avoid duplicating two differently defined measures.

## Live model results observed
- Total Gross Sales: 32,375,005.00
- Sales Details Net Revenue: 31,911,202.50
- Financial Revenue: 18,942,195.75
- Financial Expenses: 12,603,750.25
- Net Income / Net Profit: 6,338,445.50
- Sales Details rows: 1,501
- Sales Orders: 500
- Cash Inflow: 19,107,290.00
- Cash Outflow: 165,094.25
- Net Cash Movement: 18,942,195.75
- Total Assets: 6,338,445.50
- Total Liabilities: blank

## Next work
1. Decide operational sales scope: exclude Cancelled everywhere in sales/profitability pages, or clearly label a separate all-status view.
2. Define when COGS should be recognized for Confirmed/Pending/Processing orders.
3. Decide whether financial revenue should reconcile to sales revenue or whether the difference is intentional (e.g. cash-basis/accounting events, refunds, adjustments). Reconcile the 18.94M ledger revenue to order sales; do not force equality without evidence.
4. Populate/post liability and equity journal activity or label the balance sheet as incomplete for this dataset.
5. Apply only the two safe DAX corrections after a working-model copy is confirmed, then validate visual-level results and save as a new version.
