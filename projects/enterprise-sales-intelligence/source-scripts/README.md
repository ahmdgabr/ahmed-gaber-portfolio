# SQL Source Guide

This folder publishes the project's SQL source files for review. It is an evidence-oriented source archive, not a one-click installation package.

## Folder map
- 01_Schemas — seven logical schema definitions.
- 02_Tables — selected finance table and chart-of-accounts definitions.
- 03_Constraints_Indexes — journal protection, stock cost and constraint/index scripts.
- 04_Stored_Procedures — sales, payment, refund, journal, COGS and inventory workflows.
- 05_Views — general ledger, reporting, monthly analytics and financial statement views.
- 06_Analytics_Queries — reusable business analysis queries.
- 07_Test_Fixes_Validated — candidate fixes and isolated test evidence.
- 08_Validated_Production_Deployment — consolidated five-fix deployment script and validation report.
- 99_Extracted_From_Database — live metadata, object definitions, schema inventory and read-only reconstruction material.

## Important execution guidance
1. The project was developed iteratively. Scripts marked original, tested, reconstruction or read-only represent different stages and must not be executed as one sequence.
2. The authoritative production remediation is the consolidated script in 08_Validated_Production_Deployment; its five changes were tested in a disposable restored database, then deployed after a verified backup. It is still reference material, not a turnkey installer.
3. 99_Extracted_From_Database/Reviewed_Reconstruction is explicitly for read-only review. It is not certified as a fresh-database installer.
4. Several table definitions are not reproduced as a single linear bootstrap sequence in the public source archive. Review dependencies and live DDL before rebuilding the database.
5. Always confirm the target database, create and verify a backup, test on a disposable database, and inspect every script before execution.

## Publication exclusions
Synthetic seed-data scripts containing generated customer names, email addresses and phone-like values are intentionally excluded from this public archive. Database backups, PBIX backups, credentials, connection strings, server/device names and private working files are also excluded. The current Power BI report is published separately as ../powerbi.pbix.

## Evidence status
- Five SQL fixes are documented as deployed in the deployment validation report.
- Trial Balance totals were validated equal at 50,983,424.50 debit and credit.
- Cash/bank movements were restricted to modeled accounts 1100 and 1110.
- Posted journal description mutation was blocked by the protection trigger and rolled back.
- Payment concurrency and duplicate-product stock validation were controlled tests on a disposable restored database, not production stress tests.