# Executive Findings, Business Recommendations & Growth Roadmap
Project: EnterpriseSalesDB
Assessment date: 8 December 2026
Evidence: SQL Server live metadata and query results, Power BI live-model inspection, existing technical review and isolated test reports.
Data status: synthetic / portfolio demonstration data. Findings describe this dataset and its modeled processes, not a real company's audited performance.

## 1. Executive summary
The demonstration company has an integrated operational database spanning sales, customers, products, inventory, payments/refunds and double-entry finance. It has a SQL reporting layer and a four-page Power BI report. The strongest control achievement is that journal posting is designed around balanced entries and protected posted records, while selected candidate fixes for payment concurrency, duplicate-product stock checks, Trial Balance and cash-account mapping passed isolated tests in a disposable restored database.

The analysis also reveals material management-information gaps: operational sales (28.73M) do not reconcile to posted financial revenue (18.94M); liabilities and equity have no posted balances; orders without posted COGS are assigned zero cost under the approved demonstration policy; and product-level profit cannot be established from the current model. These are not cosmetic dashboard issues. They require accounting-policy, source-process and data-model remediation before management should use the outputs for real decisions.

## 2. Findings, business impact and recommended actions

### F-01 — Revenue reconciliation gap
Evidence: non-cancelled operational order sales = 28,732,065.00 across 475 orders. Financial Revenue in the ledger = 18,942,195.75. Difference = 9,789,869.25.
Impact: management cannot assume sales orders and recognized ledger revenue are the same measure. Sales recognition timing, posting coverage, returns, discounts, tax treatment and status eligibility may explain the gap, but the current evidence does not isolate the causes.
Recommendation:
1. Create a transaction-level revenue bridge by OrderID: eligible order net sales, sales journal reference, posted/reversed status, journal revenue amount, refunds/returns, and variance.
2. Enforce a one-to-one or explicitly documented one-to-many posting reference between eligible order and sales journal.
3. Reconcile daily and monthly subledgers to General Ledger; publish an exception queue for missing, duplicate or mismatched postings.
4. Keep operational order sales and financial recognized revenue as separate, clearly labelled KPIs until reconciled.
Priority: Critical. Owner: Finance + Sales Operations. KPI: unreconciled revenue variance and percentage of eligible orders posted.

### F-02 — Incomplete financial position
Evidence: Balance Sheet view currently returns asset balances totaling 6,338,445.50, while liability and equity accounts have no posted activity. Chart of Accounts contains liability/equity accounts but no corresponding journal activity.
Impact: the current report cannot represent a complete balance sheet or prove the accounting equation.
Recommendation:
1. Validate opening balances and source balances for cash, receivables, inventory, payables, loans, capital and retained earnings.
2. Load opening balances through approved balanced journal entries, with source documents and effective dates.
3. Add a close checklist: Trial Balance, subledger tie-outs, accruals, depreciation, inventory valuation, retained earnings and balance-sheet equation.
4. Keep the page labelled “Financial Analysis – Demonstration Dataset”; do not label it a complete balance sheet until assets = liabilities + equity and all control accounts reconcile.
Priority: Critical. Owner: Finance. KPI: balance-sheet out-of-balance amount (target 0).

### F-03 — Gross profit is overstated for orders without posted cost
Evidence: approved rule includes all non-cancelled orders in operational sales and assigns COGS=0 when no posted SALES_COGS journal exists. Pending and Processing orders currently have no posted COGS; their full revenue therefore contributes to gross profit. Current order/monthly Gross Profit = 16,128,314.75 and margin = 56.13%.
Impact: this is a policy-driven indicative margin, not an audited or fully costed margin. Zero recorded cost does not prove zero economic cost.
Recommendation:
1. Retain the approved metric for demonstrating the chosen business rule, but label it “Gross Profit (posted COGS; missing COGS treated as zero)” and add a visible methodology note.
2. Add a second operational KPI for “Orders missing posted COGS” and associated sales value.
3. Define COGS recognition event (e.g., stock issue/fulfilment) and block or flag margin reporting for uncosted orders.
4. Add a completeness-adjusted margin that excludes uncosted orders from both numerator and denominator, after business approval.
Priority: High. Owner: Finance + Warehouse + Sales Ops. KPI: percentage of fulfilled orders with posted COGS; uncosted order value.

### F-04 — Product-level profitability is not supported
Evidence: vw_OrderProfitability is at order grain and has no ProductID; vw_SalesDetails has ProductID and sales but not allocated COGS. Joining order-level COGS to each product line would duplicate costs.
Impact: a “Profit by Product” visual would be misleading if built by naively combining those views.
Recommendation:
1. Build a product-grain profitability fact using inventory issue/COGS journal lines tied to OrderID + ProductID (or a governed allocation method).
2. If allocation is needed, document the driver (actual issue cost preferred; otherwise quantity or revenue share) and reconcile allocated cost back to order-level COGS.
3. Until then replace “Profit by Product” with “Sales by Product” or “Units Sold by Product”, and label it accurately.
Priority: High. Owner: Data + Finance. KPI: product COGS coverage and allocated-to-ledger variance.

### F-05 — Finance reporting view defects identified
Evidence from static technical review: original Trial Balance view can include DRAFT lines because the status predicate is in a LEFT JOIN condition rather than filtering the aggregated journal-line source. Original Cash Flow view filters account codes 1001/1002 while project chart of accounts identifies cash/bank as 1100/1110. Patched candidate definitions passed isolated tests in a disposable restored database; they are NOT deployed to the original database.
Impact: financial reports may omit cash/bank activity or include draft journal lines.
Recommendation:
1. Promote the tested candidate definitions only through controlled change management: restore backup to test, apply, run independent reconciliation, peer review, then deploy.
2. For Trial Balance, independently aggregate only POSTED/REVERSED entries and reconcile every account, total debits, total credits and zero account-level mismatches.
3. For cash movements, use governed cash/bank account mapping rather than hard-coded stale codes; reconcile to bank/cash ledger accounts.
4. Do not describe the current cash movement listing as a formal cash-flow statement until operating/investing/financing classification and period movement reconciliation are implemented.
Priority: Critical. Owner: Finance Systems / DBA. KPI: zero Trial Balance account mismatches; cash-ledger reconciliation variance = 0.

### F-06 — Transaction-control risks require production deployment
Evidence: live technical review identified payment concurrency race across separate payment IDs for one order, duplicate-product-line stock availability gap in COGS posting, and NULL-safe comparison gap in posted journal protection. Patched candidates passed controlled isolated tests; they remain unapplied to the original database.
Impact: concurrent payment requests could exceed receivable balance; duplicate lines could bypass per-line stock checks; a nullable PostedAt field could bypass a protection comparison.
Recommendation:
1. Review and deploy the tested candidates to a staging database, not directly to production.
2. Run repeatable two-session concurrency tests, rollback tests and idempotency tests.
3. Add monitoring for duplicate posting references, overpayment attempts, negative inventory and protected journal mutations.
4. Require code review and release scripts with rollback plan.
Priority: High. Owner: DBA + Application/Operations. KPI: zero overpayments, zero negative stock, zero unauthorized posted-journal mutations.

### F-07 — Refund and payment accounting classification is simplified
Evidence: refund procedure debits Sales Revenue directly; payment method mapping sends Cash to 1100 and all other methods to 1110.
Impact: returns may distort gross revenue presentation, and multiple payment channels are not separately reconciled.
Recommendation:
1. Introduce Sales Returns / Contra-Revenue and link refund postings to original invoice/payment.
2. Create a PaymentMethod-to-GLAccount mapping table with effective dates and approval controls.
3. Reconcile completed operational refunds to posted refund journals and cash/bank movements.
Priority: Medium. Owner: Finance. KPI: refunds posted within SLA; refund-to-ledger variance = 0.

### F-08 — Inventory visibility is aggregated across warehouses
Evidence: InventoryStatus aggregates stock and reorder levels across warehouse rows; it can hide a shortage at one warehouse behind surplus at another.
Impact: stock may appear sufficient overall while the fulfilment warehouse is short.
Recommendation:
1. Report on-hand, reserved, available and reorder quantities by Product + Warehouse.
2. Add stockout-risk and replenishment lead-time indicators.
3. Use reorder point, safety stock and supplier lead time per warehouse.
4. Monitor inventory ageing and slow-moving stock once movement history supports it.
Priority: Medium. Owner: Warehouse + Procurement. KPI: stockout rate, inventory turnover, days on hand, fulfilment fill rate.

### F-09 — Power BI semantic model needs governance
Evidence: 15 model tables including hidden auto-date objects; 25 relationships including inactive/auto-detected date relationships and bidirectional paths. Several reporting/aggregate views coexist with detail facts.
Impact: ambiguous filter paths and fact-to-fact interactions can create confusing or incorrect totals.
Recommendation:
1. Design a star schema with conformed Date, Customer, Product, Category, Warehouse, Account and Payment Method dimensions.
2. Keep separate fact tables for sales lines, order profitability, inventory movements, payments and journal lines at documented grains.
3. Prefer single-direction dimension-to-fact relationships; use inactive date roles with USERELATIONSHIP only when required.
4. Disable auto date/time after validating explicit DimDate role relationships.
5. Document grain, relationships, measure definitions, filter behavior and RLS (if implemented).
Priority: High. Owner: BI Developer. KPI: all measures reconcile to SQL control totals under all slicer combinations.

### F-10 — Data quality and operational monitoring
Recommendation:
1. Add scheduled checks for orphan foreign keys, duplicate business keys, missing dates, invalid statuses, negative quantities, unbalanced journals and missing postings.
2. Maintain a data-quality issue log with owner, severity, detected date, resolution and recurrence.
3. Add exception dashboards rather than silently coercing missing values.
Priority: Medium. Owner: Data Operations. KPI: data-quality exceptions by severity and mean time to resolution.

## 3. Recommended management dashboard additions
- Revenue bridge: operational sales → eligible revenue → posted revenue → refunds/returns → variance.
- Order fulfilment funnel: Pending → Processing → Confirmed → Shipped → Delivered / Cancelled, with ageing.
- COGS coverage: fulfilled orders with/without posted COGS, and uncosted sales value.
- Inventory risk: low-stock SKUs by warehouse, stockout days, reorder exposure.
- Finance controls: Trial Balance status, balance-sheet equation, cash/bank reconciliation, unposted journal exceptions.
- Customer concentration: top customers' share of revenue and overdue receivables (only after AR ageing is validated).

## 4. 30/60/90-day improvement roadmap
### First 30 days — control and reconciliation
- Reconcile order revenue to ledger revenue by OrderID.
- Resolve missing liability/equity opening balances and document accounting period.
- Deploy validated Trial Balance/Cash mapping candidates through staging and approval.
- Publish clear KPI definitions and caveats; flag missing COGS.
- Add automated daily exception queries.

### Days 31–60 — operational margin and inventory
- Build ProductID-level COGS lineage from stock movements and journal lines.
- Add warehouse-level available-to-promise and reorder controls.
- Add payment-method account mapping and contra-revenue refund treatment.
- Run repeatable concurrency and rollback regression tests.

### Days 61–90 — decision intelligence and growth
- Build customer/product/warehouse profitability only after cost allocation is reconciled.
- Add cohort and repeat-purchase analysis, customer concentration, and sales pipeline/fulfilment conversion.
- Add forecast scenarios for demand, inventory and cash requirements after sufficient clean history exists.
- Introduce role-based access, refresh monitoring and controlled release/versioning.

## 5. Limitations and disclosure
- All records and values in this portfolio project are synthetic demonstration data; they do not describe a real company.
- The approved Power BI rule treats missing posted COGS as zero. This is a modeling assumption and can overstate margin.
- Financial revenue is not reconciled to operational sales revenue.
- Liability/equity accounts have no posted balances, so the Balance Sheet is incomplete.
- Product-level gross profit is not currently evidenced.
- The isolated SQL fixes are candidate definitions tested on a disposable restored database; they are not deployed to the source database.
- The Power BI model changes were made in the live in-memory model, but persistence to a saved PBIX has not yet been confirmed. Do not publish the current PBIX as the corrected final deliverable until it is saved as a new version, closed, reopened and revalidated.

## 6. Suggested portfolio narrative
“Built an integrated SQL Server analytics solution for a synthetic multi-function business, covering sales, finance, inventory and payments. Implemented relational constraints, controlled journal posting, stored procedures, reporting views and a four-page Power BI report. Reconciled operational and financial metrics, identified reporting/control gaps, and translated them into a prioritized 30/60/90-day improvement roadmap. Clearly documented assumptions and limitations rather than presenting incomplete financial measures as audited results.”


### F-11 — Incomplete date coverage across source tables
Evidence: the source database does not provide usable date values consistently across all relevant business tables. Some records/tables lack transaction or event dates, limiting the ability to place those records on a common timeline. This is a source-data limitation, not something a Power BI date table can repair by itself.
Impact:
- Time-intelligence measures may return incomplete or misleading results when records have no source date.
- Trends, month-over-month/year-over-year comparisons, ageing, fulfilment lead-time and period-based reconciliations may exclude undated records or group them incorrectly.
- A calendar dimension can standardize valid dates, but it cannot infer the true event date for a record.
Recommendation:
1. Define the required business date for each process (OrderDate, PaymentDate, RefundDate, ShipmentDate, DeliveryDate, JournalDate, StockMovementDate, etc.).
2. Make mandatory event dates NOT NULL where the business process requires them, with validation at data entry and controlled defaults only where semantically valid.
3. Backfill historical dates only from authoritative source documents or reliable audit/event logs; never fabricate dates.
4. Add an explicit Unknown/Not Provided date member in the semantic model and report undated-record counts and values.
5. Use role-playing date dimensions for separate date roles and document which date each KPI uses.
Priority: High. Owner: Data Engineering + Process Owners. KPI: percentage of records with valid required event dates; undated transaction value/count.


### F-11 evidence refinement — reporting date layer is empty
A direct SQL metadata/data check found that reporting.DimDate contains 0 rows and reporting.FactSales contains 0 rows. reporting.FactSales has an integer DateKey, but there are currently no fact rows to validate against the date dimension. The reporting.DimCustomer and reporting.DimProduct tables are descriptive dimensions and do not have their own date columns by design; their absence of a date column should not be treated as a defect. The actionable issue is that the reporting date/fact layer is unpopulated, so it cannot currently support time-based analysis through that star-schema path. Operational tables do contain separate event/creation date columns (for example OrderDate, PaymentDate, RefundDate, MovementDate, EntryDate, ShippedAt and DeliveredAt), but each KPI must use the correct event date and null coverage still needs process-level validation.


### F-11 live SQL validation — row counts and date completeness
A live scan of all non-reporting date/datetime columns found:
- sales.Orders: 500 rows; OrderDate NULL = 0.
- finance.Payments: 500 rows; PaymentDate NULL = 0.
- finance.Refunds: 50 rows; RefundDate NULL = 0.
- inventory.StockMovements: 1,002 rows; MovementDate NULL = 0.
- finance.JournalEntries: 1,000 rows; EntryDate NULL = 0; ReversedAt is NULL for all 1,000 rows (interpret as no reversal timestamp recorded, not automatically a missing required event date).
- shipping.Shipments: 0 rows; shipping.DeliveryStatus: 0 rows.
- sales.Returns and sales.ReturnItems: 0 rows.
- reporting.DimDate and reporting.FactSales: 0 rows each; FactSales has DateKey but no fact rows.
Conclusion: current core order/payment/refund/stock-movement/journal event dates are populated for existing rows. The major date-analysis limitation is missing/unpopulated reporting star-schema date/fact layer and no shipment/delivery/return event records, rather than NULL event dates in populated core tables. Build/seed the reporting layer from validated operational sources and populate shipping/return transactions only when the business process actually generates them.


## Production deployment status update — 8 December 2026

This update supersedes the earlier F-05/F-06 wording that the validated SQL fixes had not been deployed. A fresh COPY_ONLY database backup with CHECKSUM was created and RESTORE VERIFYONLY passed. The five candidate definitions previously tested in the disposable restore were then deployed to the original EnterpriseSalesDB using the versioned script in `02_SQL_Scripts/08_Validated_Production_Deployment/`.

Production post-deployment checks:
- Trial Balance totals: debit 50,983,424.50 and credit 50,983,424.50.
- Cash movement view: 350 rows, mapped only to cash/bank accounts 1100 and 1110.
- Posted journal Description mutation was blocked by the trigger with error 50021 and rolled back.
- Power BI refreshed the Trial Balance and Cash Flow model tables; their measures now return the updated SQL view results.
- Payment concurrency and duplicate-product COGS protections are deployed. Their behavioral test evidence remains the controlled two-connection / isolated-database tests documented in the test report; no high-volume stress test was run against the original database.

The cash movement view remains a cash/bank movement listing, not a formal cash-flow statement. The Trial Balance totals balance; a complete financial-statement certification is not implied.
