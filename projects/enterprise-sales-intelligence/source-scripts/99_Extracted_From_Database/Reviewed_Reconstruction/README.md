# Reviewed Reconstruction Package

This folder contains reconstruction scripts generated from live EnterpriseSalesDB metadata and statically checked on 2026-12-06.

## Execution order (separate disposable database only)

1. `01_Create_Project_Tables_Ordered.sql`
2. `02_PrimaryKeys_UniqueConstraints.sql`
3. `03_ForeignKeys.sql`
4. `04_CheckConstraints.sql`
5. `05_NonConstraint_Indexes.sql`

`00_Reconstruction_Package_READ_ONLY_REVIEW.sql` concatenates the same five files in this order.

## Count reconciliation

- Project tables: 23
- Primary keys: 23
- Unique constraints: 14
- Foreign keys: 22
- Check constraints: 38
- Non-constraint indexes: 24

The combined constraint count is 97. The older parent-folder file `04_ForeignKeys_Checks_PrimaryKeys.sql` is historical/superseded: its first extraction query could duplicate CHECK constraints because it joined them to table columns. Use the corrected individual files here for review, not that old combined file.

## Safety

These scripts have not been executed. They are not certified as a production deployment package and do not capture every possible physical storage/index option. Test in a disposable database first. Never run against the populated portfolio database.
