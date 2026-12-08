# Enterprise Sales Intelligence & Financial Analytics

**SQL Server + Power BI | End-to-end portfolio case study**

This repository folder contains the public case-study page, four report screenshots, selected SQL implementation evidence, and technical documentation for a synthetic enterprise sales and finance analytics system.

## Start here
- [Project case study](index.html)
- [Power BI report screenshots](./)
- [Validated SQL production fixes](../../sql/validated-production-fixes.sql)
- [Production deployment and validation report](../../documentation/production-deployment-validation.md)
- [Business rules](../../documentation/business-rules.md)
- [Data dictionary](../../documentation/data-dictionary.md)
- [Business recommendations and roadmap](../../documentation/business-recommendations-and-roadmap.md)
- [Isolated SQL fix tests](../../testing/isolated-sql-fix-tests.md)

## System scope
- Seven database schemas and 23 project tables.
- 20 programmable modules in the reviewed inventory: six stored procedures, two triggers and 12 views.
- 97 constraints: 23 primary keys, 14 unique constraints, 22 foreign keys and 38 check constraints.
- SQL Server workflows for sales, payment, refunds, journal posting, COGS and inventory.
- Four-page Power BI report: Executive Overview, Sales & Profitability, Financial Analysis, and Inventory & Operations.

## Key validated figures
- 475 non-cancelled orders.
- Operational net sales: 28,732,065.00.
- Posted COGS: 12,603,750.25.
- Gross profit: 16,128,314.75.
- Gross margin: 56.13% under the documented zero-missing-COGS assumption.
- Trial Balance debits and credits: 50,983,424.50 each.
- Inventory value: 9,379,672.25; low-stock products: 11.

## Important limitations
- All records and figures are synthetic demonstration data, not actual company results.
- Missing posted COGS is treated as zero; this can overstate gross profit and gross margin.
- Operational sales and financial revenue still require an OrderID-level reconciliation bridge.
- Liability and equity balances are absent; the balance sheet is incomplete.
- Product-level gross profit is not supported until COGS is allocated by ProductID.
- Cash/bank movements are not a formally classified cash-flow statement.
- Shipment, delivery and return event records are absent; stock movement history is concentrated on one day.
- The isolated concurrency test was controlled and is not a high-volume stress test.

## Safe use
The SQL file in this folder contains validated production definitions for the five changes documented in the deployment report. It is provided as review/reference material, not as a turnkey installer. Review dependencies, confirm the target database, create a verified backup, and test in a disposable environment before executing SQL. Historical scripts and reconstructed DDL may represent different development stages.

The public portfolio does not include database backup files, credentials, connection strings, local server details, raw private working data, or the PBIX binary. The report screenshots are visual evidence; the live PBIX remains in the owner's project folder.

## Technology
Microsoft SQL Server · T-SQL · Relational Database Design · Stored Procedures · Triggers · Constraints · Accounting Controls · Inventory Management · Power BI · DAX · Data Reconciliation
