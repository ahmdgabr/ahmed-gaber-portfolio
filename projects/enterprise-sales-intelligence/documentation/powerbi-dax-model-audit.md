# Power BI Model & DAX Audit
Date: 2026-12-08
Report file: 06_PowerBI/powerbi.pbix
Audit method: Read-only inspection of the live Power BI Desktop Analysis Services model. No model changes were made.

## Model inventory
- Report pages: overview, sales & profitability, Finance Analysis, Inventory & Operation.
- Model tables: 15 (including hidden auto date table objects).
- Explicit model tables include 12 SQL views, DimDate, DimAccount, and mesures.
- Relationships: 25 total, including inactive and automatically detected date relationships.
- Power BI Desktop was open with the target PBIX at audit time.

## Confirmed DAX findings

### 1. Profit Margin denominator is inconsistent
Current:
```DAX
Profit Margin =
DIVIDE(
    [Net Profit],
    [Total Revenue],
    0
)
```
[Net Profit] is calculated from General Ledger revenue and expenses, while [Total Revenue] is based on reporting.vw_SalesDetails[NetSales]. These are different reporting bases.
Observed values:
- Net Profit: 6,338,445.50
- Sales Details Net Revenue: 31,911,202.50
- Financial Revenue: 18,942,195.75
- Current Profit Margin: 19.86%
- Net Profit / Financial Revenue: 33.46%
Recommendation: if this KPI is intended as accounting net profit margin, use DIVIDE([Net Profit],[Financial Revenue],0). Confirm accounting policy and period alignment before replacing.

### 2. Total Assets uses a filter from the wrong table
Current:
```DAX
Total Assets =
CALCULATE(
    SUM('finance vw_BalanceSheet'[AccountBalance]),
    'finance vw_GeneralLedger'[AccountType] = "ASSET"
)
```
The filter references GeneralLedger while the aggregation is on BalanceSheet. Replace the filter with 'finance vw_BalanceSheet'[AccountType] = "ASSET" so the measure is self-contained. Direct check currently returns 6,338,445.50 for ASSET. Current value coincides, but the expression is semantically unsafe.

### 3. Balance Sheet contains no LIABILITY or EQUITY rows
Direct grouping of finance.vw_BalanceSheet in the live model returned:
- ASSET: 4 rows; 6,338,445.50
- LIABILITY: blank
- EQUITY: blank
This makes Total Liabilities blank and prevents a complete financial position / balance sheet. Investigate source view definition and chart-of-accounts mapping before presenting this page as a complete balance sheet.

### 4. Revenue and gross profit measures use inconsistent scopes
Live measure results:
- Total Gross Sales: 32,375,005.00
- Total Revenue (SalesDetails NetSales): 31,911,202.50
- Gross Profit (OrderProfitability): 19,307,452.25
- Monthly Revenue: 28,732,065.00
- Monthly Gross Profit: 16,128,314.75
- Orders: 500
The monthly aggregate differs from detailed sales and order-profitability totals. Determine whether the monthly view filters order status, date range, or another scope; do not use monthly and detail measures interchangeably until reconciled.

### 5. Model design risks
- 25 relationships include inactive relationships and automatically detected local date relationships.
- Several bidirectional relationships exist.
- Auto date table objects are present despite a dedicated DimDate.
- The model includes aggregate/reporting views alongside detail views; avoid fact-to-fact relationships and relationships on numeric measures.
Recommendation: review each relationship by its exact column pair and cardinality, then move toward conformed dimensions and separate fact tables. Do not mass-delete relationships.

## Live DAX snapshot (selected)
- Net Profit: 6,338,445.50
- Financial Revenue: 18,942,195.75
- Financial Expenses: 12,603,750.25
- Net Income: 6,338,445.50
- Cash Inflow: 19,107,290.00
- Cash Outflow: 165,094.25
- Net Cash Movement: 18,942,195.75
- Total Assets: 6,338,445.50
- Total Liabilities: blank

## Actions intentionally not taken
- No DAX measure was changed.
- No relationship was changed or deleted.
- No PBIX overwrite or save was performed.
Reason: the financial source views and monthly-vs-detail scope must be reconciled first; editing the live model without resolving those dependencies could silently change report results.

## Recommended next steps
1. Inspect SQL definitions for finance.vw_BalanceSheet and reporting.vw_MonthlySalesPerformance.
2. Reconcile SalesDetails, OrderProfitability, and MonthlySalesPerformance by date/status and totals.
3. Confirm intended definition of Net Profit Margin, then correct its denominator.
4. Correct Total Assets to filter its own BalanceSheet table.
5. Review relationship pairs and visual field assignments, then validate slicer propagation.
6. Save a versioned PBIX only after before/after measure validation.
