# Enterprise Sales Intelligence & Financial Analytics

**SQL Server + Power BI | End-to-end portfolio case study**

This project demonstrates relational database design, transactional SQL workflows, accounting controls, inventory processing, reporting views, Power BI semantic modeling, KPI reconciliation and evidence-based business recommendations. All records and values are synthetic portfolio demonstration data.

## Quick access
- [Open the live case study](https://ahmdgabr.github.io/ahmed-gaber-portfolio/projects/enterprise-sales-intelligence/)
- [Download the Power BI report](powerbi.pbix)
- [Download the complete public project package (ZIP)](EnterpriseSalesDB_Public_Release.zip)
- [Download the technical project report (PDF)](documentation/EnterpriseSalesDB_Technical_Project_Report.pdf)
- [Browse all published SQL source files](https://github.com/ahmdgabr/ahmed-gaber-portfolio/tree/main/projects/enterprise-sales-intelligence/source-scripts)
- [Browse technical documentation](https://github.com/ahmdgabr/ahmed-gaber-portfolio/tree/main/projects/enterprise-sales-intelligence/documentation)
- [View four dashboard screenshots](#power-bi-report)
- [View the Power BI semantic model image](assets/powerbi-model-relationships.png)
- [Open the physical SQL Server ERD](documentation/physical-database-erd.md)

## Project scope
- Seven SQL Server schemas: customers, catalog, sales, inventory, finance, shipping and reporting.
- 23 project tables.
- 20 reviewed programmable modules: six stored procedures, two triggers and 12 views.
- 97 constraints: 23 primary keys, 14 unique constraints, 22 foreign keys and 38 check constraints.
- Sales, payment, refund, journal posting, COGS and inventory workflows.
- Four-page Power BI report: Executive Overview, Sales & Profitability, Financial Analysis, Inventory & Operations.

## Validated KPI snapshot
| Metric | Result |
|---|---:|
| Eligible non-cancelled orders | 475 |
| Operational net sales | 28,732,065.00 |
| Posted COGS | 12,603,750.25 |
| Gross profit | 16,128,314.75 |
| Gross margin | 56.13% |
| Financial revenue | 18,942,195.75 |
| Net profit | 6,338,445.50 |
| Net profit margin | 33.462% |
| Trial Balance debits / credits | 50,983,424.50 / 50,983,424.50 |
| Inventory value | 9,379,672.25 |
| Low-stock products | 11 |

## SQL engineering and validation
Five fixes were deployed after isolated validation: Trial Balance eligibility, cash/bank account mapping, payment posting serialization, aggregated ProductID stock validation for COGS posting, and NULL-safe posted-journal protection. Production checks included Trial Balance equality, cash/bank account scope, posted journal mutation protection, sales reconciliation and inventory metrics.

The SQL archive contains original development scripts, tested candidate definitions, deployment scripts, extracted live module definitions and read-only reconstruction material. See source-scripts/README.md before using any SQL. It is not a one-click installer.

## Power BI report

![Executive Overview](overview.png)

![Sales & Profitability](sales-profitability.png)

![Financial Analysis](finance-analysis.png)

![Inventory & Operations](inventory-operations.png)

The Power BI model relationship screenshot is included under assets/. It describes the semantic model, not the physical SQL Server ERD.

## Business findings and limitations
- The zero-COGS assumption for eligible orders without posted cost can overstate gross profit and gross margin.
- Operational sales and financial revenue require an OrderID-level reconciliation bridge.
- Liability and equity balances are absent; the balance sheet is incomplete.
- Product-level gross profit is not supported without ProductID-level COGS allocation.
- Cash/bank movements are not a formally classified cash-flow statement.
- Shipment, delivery and return tables have no event rows.
- Stock movement timestamps are concentrated on one day; long-term movement trends cannot be inferred.
- SQL reporting dimensions/facts remain empty; the Power BI date dimension is a separate semantic-model object.
- All data and metrics are synthetic demonstration data, not actual company results.

## Safe use and publication boundary
The PBIX contains synthetic demonstration data. Public materials exclude SQL Server backups, old PBIX backups, credentials, passwords, connection strings, local server/device names, private working files and seed scripts containing generated customer contact-like data. SQL scripts are provided for review and learning; confirm dependencies, back up the target database, and test in a disposable environment before execution.

## SQL analysis and visual evidence
The case-study page now surfaces three authentic SQL patterns from the validated project definitions: weighted-average COGS, a ledger running-balance window, and an UPDLOCK/HOLDLOCK parent-order guard for concurrent payments. It also displays the physical SSMS ERD and a curated set of original database, accounting, and SQL validation screenshots under `assets/sql-evidence/`. The complete SQL source remains organized in `source-scripts/`; start with `source-scripts/README.md` and `source-scripts/06_Analytics_Queries/01_Core_Analytics_Queries.sql`.

The SQL reporting `DimDate` and `FactSales` tables are empty in the validated snapshot. A separate scheduled ETL pipeline, execution-plan tuning study, and role/grant security matrix are not implemented and are not claimed as deliverables.
