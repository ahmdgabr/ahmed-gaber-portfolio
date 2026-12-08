# EnterpriseSalesDB — Live Database Extraction

Extraction date: 2026-12-06  
Source: `local SQL Server Express instance` / `EnterpriseSalesDB`  
Database state at extraction: ONLINE

## Safety and provenance

All SQL Server reads in this extraction used metadata catalog views through a read-only-purpose connection. No project CREATE, ALTER, DROP, INSERT, UPDATE, or DELETE statements were sent to the database. This folder is a record of deployed definitions and reconstruction material; do not execute the combined scripts against the populated database.

## Export contents

| File | Contents |
|---|---|
| `00_All_Module_Definitions.sql` | Full deployed definitions for 20 project procedures, views, and triggers |
| `01_Table_Columns_Keys_Constraints.txt` | Human-readable table/column/relationship metadata |
| `02_Schema_Object_Inventory.txt` | Schemas, tables, and module inventory |
| `03_Project_Tables_Create_DDL.sql` | CREATE TABLE column definitions and defaults for 23 project tables |
| `04_ForeignKeys_Checks_PrimaryKeys.sql` | Reconstructed FK, CHECK, PK, and UNIQUE constraint statements |
| `05_NonConstraint_Indexes.sql` | 24 non-constraint index statements |
| `06_Final_Count_Verification.txt` | Counts queried again after export |
| `finance\Stored_Procedures` | Five deployed finance procedures |
| `finance\Triggers` | Two deployed finance triggers |
| `finance\Views` | Five deployed finance views |
| `inventory\Stored_Procedures` | Deployed stock processing procedure |
| `reporting\Views` | Seven deployed reporting views |

## Verified inventory

- Seven project schemas: customers, catalog, sales, inventory, finance, shipping, reporting.
- 23 project user tables across those schemas.
- 24 user tables total in the database inventory, including one dbo support table.
- 20 project programmable modules: 6 stored procedures, 2 triggers, and 12 views.
- 24 non-constraint indexes exported.
- 99 combined FK / CHECK / PK / UNIQUE reconstruction statements exported.

## Reconciliation findings

1. Live `finance.usp_PostSalesOrder` accepts Confirmed, Shipped, and Delivered; the earlier saved script was stale.
2. Live `finance.usp_PostSalesCOGS` uses weighted-average unit cost; the older saved join-based draft was not authoritative.
3. Live `inventory.usp_ProcessSalesStock` accepts `@OrderID BIGINT`; the earlier draft used INT.
4. Live `finance.vw_TrialBalance` has its status predicate in the LEFT JOIN. This should be reviewed because non-posted journal lines can still be included in aggregates.
5. Live `finance.vw_CashFlow` filters account codes 1001 and 1002, while the project's seeded cash and bank accounts are 1100 and 1110. This mapping needs review.
6. Live `finance.usp_PostRefund` debits Sales Revenue directly; a mature accounting design would generally use a dedicated contra-revenue account.
7. No deployed `ReverseJournalEntry` procedure was found among the 20 project modules.

## Reconstruction limitations

The CREATE TABLE file contains columns, SQL types, nullability, identity properties, and defaults. The separate constraint and index files hold primary keys, unique constraints, foreign keys, checks, and non-constraint indexes. This is a reconstruction package, not a byte-for-byte SMO-generated deployment script; review dependencies and table creation order before using it in a separate test database.

The relationship diagram screenshot supplied by the project owner is copied to `01_Database_Design/ERD/EnterpriseSalesDB_Relationships_From_SSMS.png`. It is retained as evidence; no diagram was fabricated or altered.

The deployed database is authoritative for current object definitions. Earlier chat drafts and project scripts remain historical evidence and must not be silently treated as final.
