/*
Federal Workforce Intelligence & HR Analytics
Create database on D: to keep the SQL data files off the nearly full C: drive.
Safe only for a new project database; this script does not drop an existing database.
*/
USE [master];
GO
IF DB_ID(N'FederalWorkforceAnalytics') IS NULL
BEGIN
    CREATE DATABASE [FederalWorkforceAnalytics]
    ON PRIMARY
    (
        NAME = N'FederalWorkforceAnalytics',
        FILENAME = N'D:\SQLData\FederalWorkforceAnalytics.mdf',
        SIZE = 128MB,
        FILEGROWTH = 128MB,
        MAXSIZE = 10GB
    )
    LOG ON
    (
        NAME = N'FederalWorkforceAnalytics_log',
        FILENAME = N'D:\SQLData\FederalWorkforceAnalytics_log.ldf',
        SIZE = 64MB,
        FILEGROWTH = 64MB,
        MAXSIZE = 2GB
    );
END;
GO
ALTER DATABASE [FederalWorkforceAnalytics] SET RECOVERY SIMPLE;
GO
USE [FederalWorkforceAnalytics];
GO
IF SCHEMA_ID(N'raw') IS NULL EXEC(N'CREATE SCHEMA [raw]');
IF SCHEMA_ID(N'stg') IS NULL EXEC(N'CREATE SCHEMA [stg]');
IF SCHEMA_ID(N'hr') IS NULL EXEC(N'CREATE SCHEMA [hr]');
IF SCHEMA_ID(N'reporting') IS NULL EXEC(N'CREATE SCHEMA [reporting]');
GO
SELECT
    DB_NAME() AS CurrentDatabase,
    s.name AS SchemaName,
    df.physical_name AS DataFilePath
FROM sys.schemas s
CROSS JOIN sys.database_files df
WHERE s.name IN (N'raw', N'stg', N'hr', N'reporting')
  AND df.type_desc = N'ROWS'
ORDER BY s.name;
GO
