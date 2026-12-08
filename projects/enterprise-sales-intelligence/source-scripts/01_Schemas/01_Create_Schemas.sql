USE [EnterpriseSalesDB];
GO

/* Creates the seven logical schemas used by the project.
   Safe to re-run: existing schemas are skipped. */

IF SCHEMA_ID(N'customers') IS NULL EXEC(N'CREATE SCHEMA customers');
GO
IF SCHEMA_ID(N'catalog') IS NULL EXEC(N'CREATE SCHEMA catalog');
GO
IF SCHEMA_ID(N'sales') IS NULL EXEC(N'CREATE SCHEMA sales');
GO
IF SCHEMA_ID(N'inventory') IS NULL EXEC(N'CREATE SCHEMA inventory');
GO
IF SCHEMA_ID(N'finance') IS NULL EXEC(N'CREATE SCHEMA finance');
GO
IF SCHEMA_ID(N'shipping') IS NULL EXEC(N'CREATE SCHEMA shipping');
GO
IF SCHEMA_ID(N'reporting') IS NULL EXEC(N'CREATE SCHEMA reporting');
GO
