# Technical Documentation Index

The documents below describe the current release, database design, analytics model, validation evidence and improvement opportunities. Historical audit reports are retained for traceability; the current production deployment report and release manifest are the source of truth for final status.

## Core project documentation
- [Physical SQL Server ERD](physical-database-erd.md) — reconstructed from the extracted live foreign-key metadata (23 tables, 22 relationships).
- [Technical Project Report (PDF)](EnterpriseSalesDB_Technical_Project_Report.pdf) — consolidated project and validation summary.
- [Project Overview](project-overview.md) — objective, architecture, validated KPI snapshot, scope and limitations.
- [Business Rules](business-rules.md) — business logic, enforcement objects and evidence status.
- [Data Dictionary](data-dictionary.md) — live database tables, columns and definitions.
- [Production Deployment & Validation](production-deployment-validation.md) — five deployed SQL fixes and post-deployment checks.
- [Release Manifest](release-manifest.md) — public deliverables, PBIX integrity and publication boundaries.
- [Business Recommendations & Growth Roadmap](business-recommendations-and-roadmap.md) — evidence-based recommendations and priorities.
- [SQL Script Audit](sql-script-audit.md) — review of script inventory and source consistency.
- [Technical Review](technical-review.md) — historical technical findings; read with the current deployment report.

## Power BI documentation
- [DAX Model Audit](powerbi-dax-model-audit.md)
- [SQL-to-Power BI Reconciliation Findings](powerbi-reconciliation-findings.md)
- [Sales & Profitability Fix Report](powerbi-sales-profitability-fix-report.md)
- [Visual Review](powerbi-visual-review.md)

## Testing evidence
- [Chart of Accounts Test Results](../testing/chart-of-accounts-test-results.md)
- [Isolated Concurrency & Stock Validation](../testing/isolated-concurrency-and-stock-validation.md)
- [Test Cases Index](../testing/test-cases-index.md)
- [SQL Source Guide](../source-scripts/README.md)

## Evidence boundaries
- Production checks and isolated tests are distinguished explicitly.
- No synthetic transactions were added to the production database solely to create test evidence.
- The Power BI relationship image describes the semantic model, not the physical SQL Server ERD.
- The PBIX is a synthetic demonstration artifact; backups, secrets and local connection details are excluded.
