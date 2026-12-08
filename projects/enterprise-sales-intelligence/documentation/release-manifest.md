# Release Manifest — 8 December 2026

## Public deliverables
- Complete public release archive: EnterpriseSalesDB_Public_Release.zip (PBIX, 61 SQL files, screenshots, documentation and test evidence).
- Case study page: index.html
- Consolidated four-page technical report PDF: documentation/EnterpriseSalesDB_Technical_Project_Report.pdf
- Power BI report: powerbi.pbix
- Dashboard screenshots: overview.png, sales-profitability.png, finance-analysis.png, inventory-operations.png
- Model evidence: assets/powerbi-model-relationships.png
- Physical SQL Server ERD: documentation/physical-database-erd.md (23 project tables, 22 FK relationships).
- SQL source archive: source-scripts/ (61 SQL files)
- Updated one-page CV: repository assets/Ahmed-Gaber-CV.pdf
- Technical documentation: documentation/
- Test evidence: testing/

## PBIX file integrity
- File: powerbi.pbix
- Size: 3,985,720 bytes
- SHA-256: AE6F03D11754FD0595805CF086EB82294AD72BAE6FC0E6E04788E671FF0870A0
- Last modified on the source device: 8 December 2026, 08:07:13
- Package check: PBIX is a ZIP-based package and its report definition, page definitions, visual definitions and DataModel payload were enumerated.
- Secret scan: scanned text assets for local device names, SQL Server instance names, connection-string patterns and password/token patterns. No local machine/server names or connection secrets were found in the scanned assets.
- Data classification: the model contains synthetic demonstration data. It does not represent a real employer or customer dataset.

## Screenshots
The four report screenshots were captured by the project owner after the latest dashboard corrections and are included as visual evidence. The Power BI model relationship image is a separate screenshot of the semantic model; it is not a full ERD of the SQL Server physical database.

## SQL archive boundaries
The public SQL archive includes the schema, selected table, procedure, view, analytics, validation, deployment and extracted-definition materials. Seed scripts with generated customer names, email addresses and phone-like values are intentionally excluded. The archive includes historical/original and tested variants; filenames and SQL Source Guide explain that these are not one linear execution sequence.

## Excluded artifacts
- SQL Server .bak database backups
- Old or unverified PBIX backup copies
- Credentials, passwords, API keys and connection strings
- Local server/device names and machine paths
- Private working data and seed scripts with generated contact-like values

## Known limitations disclosed to reviewers
- Zero-COGS assumption for eligible orders without posted cost may overstate gross profit and margin.
- Operational sales and financial revenue still require an OrderID-level bridge.
- Liability/equity balances are absent; balance sheet is incomplete.
- Product-level profit is unsupported without ProductID-level COGS allocation.
- Cash/bank movements are not a formal cash-flow statement.
- Shipment, delivery and return event data are absent.
- Inventory movement history is concentrated on one day.
- Isolated concurrency tests are controlled tests, not stress tests.

## Final artifact checksums
- PBIX SHA-256: AE6F03D11754FD0595805CF086EB82294AD72BAE6FC0E6E04788E671FF0870A0 (3,985,720 bytes).
- Complete public ZIP SHA-256: F5C75AEEE7308E2810C629DEB3789414556BAE1633216C6117190676C4D73C5C (6,717,598 bytes).
- Technical report PDF SHA-256: EAF615875A57753BD0A6EC4BAB16A4854990A04E1C9676E29A177D6DB1ADA826 (121,395 bytes).
- Updated CV SHA-256: C127A74476281BF58D8B047B17D821CA5652D131CAE3050BBC8FCAAD8EF9A2E3 (67,852 bytes).
