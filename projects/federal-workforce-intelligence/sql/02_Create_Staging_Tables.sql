/* SQL staging tables contain dashboard-relevant columns only.
   Original Parquet files remain the complete, immutable raw source. */
USE [FederalWorkforceAnalytics];
GO
IF OBJECT_ID(N'stg.Employment', N'U') IS NULL
BEGIN
    CREATE TABLE [stg].[Employment]
    (
        [age_bracket] NVARCHAR(500) NULL,
        [agency] NVARCHAR(500) NULL,
        [agency_code] NVARCHAR(500) NULL,
        [annualized_adjusted_basic_pay] NVARCHAR(500) NULL,
        [appointment_type] NVARCHAR(500) NULL,
        [count] NVARCHAR(10) NOT NULL,
        [department] NVARCHAR(500) NULL,
        [department_code] NVARCHAR(500) NULL,
        [duty_station_country] NVARCHAR(500) NULL,
        [duty_station_state] NVARCHAR(500) NULL,
        [education_level] NVARCHAR(500) NULL,
        [grade] NVARCHAR(500) NULL,
        [length_of_service_years] NVARCHAR(500) NULL,
        [occupational_category] NVARCHAR(500) NULL,
        [occupational_group] NVARCHAR(500) NULL,
        [occupational_series] NVARCHAR(500) NULL,
        [pay_plan] NVARCHAR(500) NULL,
        [pay_plan_code] NVARCHAR(500) NULL,
        [snapshot_yyyymm] NVARCHAR(500) NULL,
        [supervisory_status] NVARCHAR(500) NULL,
        [tenure] NVARCHAR(500) NULL,
        [veteran_indicator] NVARCHAR(500) NULL,
        [work_schedule] NVARCHAR(500) NULL,
        [SourceFileName] NVARCHAR(260) NOT NULL,
        [LoadBatchId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_stg_Employment_LoadBatchId] DEFAULT NEWID(),
        [LoadedAtUtc] DATETIME2(0) NOT NULL CONSTRAINT [DF_stg_Employment_LoadedAtUtc] DEFAULT SYSUTCDATETIME(),
        [SourceRowId] BIGINT IDENTITY(1,1) NOT NULL
    );
END;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'stg.Employment') AND type=5)
    CREATE CLUSTERED COLUMNSTORE INDEX [CCI_stg_Employment] ON [stg].[Employment];
GO
IF OBJECT_ID(N'stg.Accessions', N'U') IS NULL
BEGIN
    CREATE TABLE [stg].[Accessions]
    (
        [accession_category] NVARCHAR(500) NULL,
        [accession_category_code] NVARCHAR(500) NULL,
        [age_bracket] NVARCHAR(500) NULL,
        [agency] NVARCHAR(500) NULL,
        [agency_code] NVARCHAR(500) NULL,
        [agency_subelement] NVARCHAR(500) NULL,
        [agency_subelement_code] NVARCHAR(500) NULL,
        [annualized_adjusted_basic_pay] NVARCHAR(500) NULL,
        [appointment_type] NVARCHAR(500) NULL,
        [count] NVARCHAR(10) NOT NULL,
        [department] NVARCHAR(500) NULL,
        [department_code] NVARCHAR(500) NULL,
        [education_level] NVARCHAR(500) NULL,
        [grade] NVARCHAR(500) NULL,
        [length_of_service_years] NVARCHAR(500) NULL,
        [occupational_category] NVARCHAR(500) NULL,
        [occupational_category_code] NVARCHAR(500) NULL,
        [occupational_group] NVARCHAR(500) NULL,
        [occupational_group_code] NVARCHAR(500) NULL,
        [occupational_series] NVARCHAR(500) NULL,
        [occupational_series_code] NVARCHAR(500) NULL,
        [pay_basis] NVARCHAR(500) NULL,
        [pay_plan] NVARCHAR(500) NULL,
        [pay_plan_code] NVARCHAR(500) NULL,
        [personnel_action_effective_date_yyyymm] NVARCHAR(500) NULL,
        [supervisory_status] NVARCHAR(500) NULL,
        [tenure] NVARCHAR(500) NULL,
        [work_schedule] NVARCHAR(500) NULL,
        [SourceFileName] NVARCHAR(260) NOT NULL,
        [LoadBatchId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_stg_Accessions_LoadBatchId] DEFAULT NEWID(),
        [LoadedAtUtc] DATETIME2(0) NOT NULL CONSTRAINT [DF_stg_Accessions_LoadedAtUtc] DEFAULT SYSUTCDATETIME(),
        [SourceRowId] BIGINT IDENTITY(1,1) NOT NULL
    );
END;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'stg.Accessions') AND type=5)
    CREATE CLUSTERED COLUMNSTORE INDEX [CCI_stg_Accessions] ON [stg].[Accessions];
GO
IF OBJECT_ID(N'stg.Separations', N'U') IS NULL
BEGIN
    CREATE TABLE [stg].[Separations]
    (
        [age_bracket] NVARCHAR(500) NULL,
        [agency] NVARCHAR(500) NULL,
        [agency_code] NVARCHAR(500) NULL,
        [agency_subelement] NVARCHAR(500) NULL,
        [agency_subelement_code] NVARCHAR(500) NULL,
        [annualized_adjusted_basic_pay] NVARCHAR(500) NULL,
        [appointment_type] NVARCHAR(500) NULL,
        [count] NVARCHAR(10) NOT NULL,
        [department] NVARCHAR(500) NULL,
        [department_code] NVARCHAR(500) NULL,
        [drp_indicator] NVARCHAR(500) NULL,
        [education_level] NVARCHAR(500) NULL,
        [grade] NVARCHAR(500) NULL,
        [length_of_service_years] NVARCHAR(500) NULL,
        [occupational_category] NVARCHAR(500) NULL,
        [occupational_category_code] NVARCHAR(500) NULL,
        [occupational_group] NVARCHAR(500) NULL,
        [occupational_group_code] NVARCHAR(500) NULL,
        [occupational_series] NVARCHAR(500) NULL,
        [occupational_series_code] NVARCHAR(500) NULL,
        [pay_basis] NVARCHAR(500) NULL,
        [pay_plan] NVARCHAR(500) NULL,
        [pay_plan_code] NVARCHAR(500) NULL,
        [personnel_action_effective_date_yyyymm] NVARCHAR(500) NULL,
        [separation_category] NVARCHAR(500) NULL,
        [separation_category_code] NVARCHAR(500) NULL,
        [supervisory_status] NVARCHAR(500) NULL,
        [tenure] NVARCHAR(500) NULL,
        [work_schedule] NVARCHAR(500) NULL,
        [SourceFileName] NVARCHAR(260) NOT NULL,
        [LoadBatchId] UNIQUEIDENTIFIER NOT NULL CONSTRAINT [DF_stg_Separations_LoadBatchId] DEFAULT NEWID(),
        [LoadedAtUtc] DATETIME2(0) NOT NULL CONSTRAINT [DF_stg_Separations_LoadedAtUtc] DEFAULT SYSUTCDATETIME(),
        [SourceRowId] BIGINT IDENTITY(1,1) NOT NULL
    );
END;
GO
IF NOT EXISTS (SELECT 1 FROM sys.indexes WHERE object_id=OBJECT_ID(N'stg.Separations') AND type=5)
    CREATE CLUSTERED COLUMNSTORE INDEX [CCI_stg_Separations] ON [stg].[Separations];
GO
SELECT s.name AS SchemaName, t.name AS TableName, SUM(p.rows) AS CurrentRows
FROM sys.tables t JOIN sys.schemas s ON t.schema_id=s.schema_id
JOIN sys.partitions p ON p.object_id=t.object_id AND p.index_id IN (0,1)
WHERE s.name=N'stg' AND t.name IN (N'Employment',N'Accessions',N'Separations')
GROUP BY s.name,t.name ORDER BY t.name;
GO-- Employment requires source codes for the shared occupational dimensions.
IF COL_LENGTH(N'stg.Employment', N'occupational_category_code') IS NULL
    ALTER TABLE stg.Employment ADD occupational_category_code NVARCHAR(500) NULL;
IF COL_LENGTH(N'stg.Employment', N'occupational_group_code') IS NULL
    ALTER TABLE stg.Employment ADD occupational_group_code NVARCHAR(500) NULL;
IF COL_LENGTH(N'stg.Employment', N'occupational_series_code') IS NULL
    ALTER TABLE stg.Employment ADD occupational_series_code NVARCHAR(500) NULL;
GO
