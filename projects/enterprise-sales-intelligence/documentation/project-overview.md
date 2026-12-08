# Project Overview

## Executive summary
Enterprise Sales Intelligence & Financial Analytics is an end-to-end portfolio project built around a synthetic multi-function business. It combines relational database design, transactional SQL workflows, accounting controls, inventory processing, reporting views, Power BI semantic modeling, KPI reconciliation and business recommendations.

The project demonstrates the complete analytics workflow: understand business processes, model data, implement controls, validate reporting logic, identify limitations, and communicate findings without overstating what the data supports.

## Solution scope
- Seven SQL Server schemas: customers, catalog, sales, inventory, finance, shipping and reporting.
- 23 project tables and a reviewed inventory of 20 programmable modules (six stored procedures, two triggers and 12 views).
- 97 constraints: 23 primary keys, 14 unique constraints, 22 foreign keys and 38 check constraints.
- SQL workflows for sales orders, payments, refunds, journal posting, COGS and inventory processing.
- Reporting outputs for sales detail, order profitability, Trial Balance, cash/bank movements and inventory.
- Four-page Power BI report: Executive Overview, Sales & Profitability, Financial Analysis, and Inventory & Operations.
- Separate Power BI semantic-model date dimension, DAX measures, report relationships and page-level KPI analysis.

## Validated reporting snapshot
| Metric | Validated value |
|---|---:|
| Eligible non-cancelled orders | 475 |
| Operational net sales | 28,732,065.00 |
| Posted COGS | 12,603,750.25 |
| Gross profit | 16,128,314.75 |
| Gross margin | 56.13% |
| Financial revenue | 18,942,195.75 |
| Net profit | 6,338,445.50 |
| Net profit margin | 33.462% |
| Trial Balance debits | 50,983,424.50 |
| Trial Balance credits | 50,983,424.50 |
| Net cash/bank movement | 18,942,195.75 |
| Inventory value | 9,379,672.25 |
| Low-stock products | 11 |

All data and figures are synthetic demonstration data, not actual company results. Amounts are shown in the source dataset's reporting units; no currency is asserted.

## Approved sales and COGS reporting policy
- Include every order except orders with status Cancelled in operational sales and profitability.
- Do not exclude an otherwise eligible order solely because it has no posted COGS journal.
- Assign zero COGS to eligible orders without posted COGS under the approved reporting assumption.
- Disclose that this assumption can overstate gross profit and gross margin.
- Do not claim product-level gross profit until COGS is reliably allocated by ProductID.

## Production remediation and validation
Five SQL fixes were tested in a disposable restored database and then deployed to the original project database after a verified pre-deployment backup:
1. Trial Balance view excludes draft journal lines by applying posted/reversed journal eligibility.
2. Cash/bank movement view is restricted to modeled account codes 1100 and 1110.
3. Payment posting locks the parent sales order while checking cumulative posted payments.
4. COGS posting aggregates requested quantities by ProductID before stock validation.
5. Journal-entry protection trigger applies NULL-safe PostedAt comparison and protects posted/reversed records.

Post-deployment checks included Trial Balance debit/credit equality, cash/bank account scope, posted-journal mutation protection, sales totals, inventory valuation and low-stock count. The payment concurrency and duplicate-product stock checks were controlled tests in an isolated restored database, not high-volume production stress tests.

## Key business findings
1. Operational sales (28.732M) and financial revenue (18.942M) require an OrderID-level revenue bridge.
2. Liability and equity balances are absent; the balance sheet is incomplete.
3. Missing posted COGS is treated as zero, which can overstate profitability.
4. Product-level profitability is unsupported without ProductID-level cost lineage.
5. Shipment, delivery and return tables contain no event rows.
6. Stock movement timestamps are concentrated on one day, so long-term inventory movement trends cannot be inferred.
7. Cash/bank movements are not a formally classified cash-flow statement.
8. SQL reporting star-schema dimensions/facts remain empty; the Power BI date dimension is a separate semantic-model object.

## Deliverables
- Downloadable Power BI report file (PBIX).
- Four refreshed report-page screenshots.
- Power BI model relationship screenshot.
- SQL source archive, including development scripts, stored procedures, views, validation scripts, extracted module definitions, and read-only reconstruction material.
- Business rules, data dictionary, technical review, SQL audit, production deployment validation, test evidence and business recommendations.

## Security and publication boundaries
The public release excludes database backup files, credentials, connection strings, local server/device names, private working files and synthetic seed scripts containing generated customer contact-like data. The PBIX was checked for local machine/server names and connection-secret patterns in its package text assets; none were found in the scanned assets. The PBIX still contains the synthetic model data and should be treated as a demonstration artifact.

## Reproduction guidance
This is not a turnkey installer. SQL scripts reflect different stages of an iterative build. Review the SQL Source Guide, dependencies, target database and test scope before execution. Always create and verify a backup and test in a disposable environment first. The reconstructed DDL package is read-only review material, not a certified deployment sequence.
