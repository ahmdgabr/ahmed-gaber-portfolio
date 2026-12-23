/*
Create conformed dimensions from mappings validated in the loaded source extracts.
Validated code-to-label pairs:
Agency: 126 codes / 126 pairs.
Occupational Category: 7 codes / 7 pairs.
Occupational Group: 61 codes / 61 pairs.
Occupational Series: 665 codes / 665 pairs.
No code mapped to multiple labels across the three current extracts.
*/
USE [FederalWorkforceAnalytics];
GO

IF OBJECT_ID(N'hr.DimAgency',N'U') IS NULL
BEGIN
    CREATE TABLE hr.DimAgency
    (
        AgencyKey INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimAgency PRIMARY KEY,
        AgencyCode NVARCHAR(500) NOT NULL,
        AgencyName NVARCHAR(500) NULL,
        CONSTRAINT UQ_DimAgency_AgencyCode UNIQUE (AgencyCode)
    );
END;

IF OBJECT_ID(N'hr.DimOccupationalCategory',N'U') IS NULL
BEGIN
    CREATE TABLE hr.DimOccupationalCategory
    (
        OccupationalCategoryKey INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimOccupationalCategory PRIMARY KEY,
        OccupationalCategoryCode NVARCHAR(500) NOT NULL,
        OccupationalCategory NVARCHAR(500) NULL,
        CONSTRAINT UQ_DimOccupationalCategory_Code UNIQUE (OccupationalCategoryCode)
    );
END;

IF OBJECT_ID(N'hr.DimOccupationalGroup',N'U') IS NULL
BEGIN
    CREATE TABLE hr.DimOccupationalGroup
    (
        OccupationalGroupKey INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimOccupationalGroup PRIMARY KEY,
        OccupationalGroupCode NVARCHAR(500) NOT NULL,
        OccupationalGroup NVARCHAR(500) NULL,
        CONSTRAINT UQ_DimOccupationalGroup_Code UNIQUE (OccupationalGroupCode)
    );
END;

IF OBJECT_ID(N'hr.DimOccupationalSeries',N'U') IS NULL
BEGIN
    CREATE TABLE hr.DimOccupationalSeries
    (
        OccupationalSeriesKey INT IDENTITY(1,1) NOT NULL CONSTRAINT PK_DimOccupationalSeries PRIMARY KEY,
        OccupationalSeriesCode NVARCHAR(500) NOT NULL,
        OccupationalSeries NVARCHAR(500) NULL,
        CONSTRAINT UQ_DimOccupationalSeries_Code UNIQUE (OccupationalSeriesCode)
    );
END;

IF OBJECT_ID(N'hr.DimMonth',N'U') IS NULL
BEGIN
    CREATE TABLE hr.DimMonth
    (
        MonthKey INT NOT NULL CONSTRAINT PK_DimMonth PRIMARY KEY,
        MonthStartDate DATE NOT NULL,
        CalendarYear SMALLINT NOT NULL,
        MonthNumber TINYINT NOT NULL,
        MonthName NVARCHAR(20) NOT NULL,
        QuarterNumber TINYINT NOT NULL,
        YearMonthLabel CHAR(7) NOT NULL,
        CONSTRAINT UQ_DimMonth_MonthStartDate UNIQUE (MonthStartDate)
    );
END;
GO

-- Refresh dimensions from the current staging extracts. Fact views use surrogate keys.
TRUNCATE TABLE hr.DimAgency;
TRUNCATE TABLE hr.DimOccupationalCategory;
TRUNCATE TABLE hr.DimOccupationalGroup;
TRUNCATE TABLE hr.DimOccupationalSeries;
TRUNCATE TABLE hr.DimMonth;
GO

INSERT INTO hr.DimAgency (AgencyCode, AgencyName)
SELECT Code, MAX(Label)
FROM
(
    SELECT agency_code AS Code, agency AS Label FROM stg.Employment
    UNION ALL SELECT agency_code, agency FROM stg.Accessions
    UNION ALL SELECT agency_code, agency FROM stg.Separations
) A
WHERE NULLIF(LTRIM(RTRIM(Code)),N'') IS NOT NULL
GROUP BY Code;

INSERT INTO hr.DimOccupationalCategory (OccupationalCategoryCode, OccupationalCategory)
SELECT Code, MAX(Label)
FROM
(
    SELECT occupational_category_code AS Code, occupational_category AS Label FROM stg.Employment
    UNION ALL SELECT occupational_category_code, occupational_category FROM stg.Accessions
    UNION ALL SELECT occupational_category_code, occupational_category FROM stg.Separations
) C
WHERE NULLIF(LTRIM(RTRIM(Code)),N'') IS NOT NULL
GROUP BY Code;

INSERT INTO hr.DimOccupationalGroup (OccupationalGroupCode, OccupationalGroup)
SELECT Code, MAX(Label)
FROM
(
    SELECT occupational_group_code AS Code, occupational_group AS Label FROM stg.Employment
    UNION ALL SELECT occupational_group_code, occupational_group FROM stg.Accessions
    UNION ALL SELECT occupational_group_code, occupational_group FROM stg.Separations
) G
WHERE NULLIF(LTRIM(RTRIM(Code)),N'') IS NOT NULL
GROUP BY Code;

INSERT INTO hr.DimOccupationalSeries (OccupationalSeriesCode, OccupationalSeries)
SELECT Code, MAX(Label)
FROM
(
    SELECT occupational_series_code AS Code, occupational_series AS Label FROM stg.Employment
    UNION ALL SELECT occupational_series_code, occupational_series FROM stg.Accessions
    UNION ALL SELECT occupational_series_code, occupational_series FROM stg.Separations
) S
WHERE NULLIF(LTRIM(RTRIM(Code)),N'') IS NOT NULL
GROUP BY Code;

;WITH MonthList AS
(
    SELECT CONVERT(date,'2024-10-01') AS MonthStartDate
    UNION ALL
    SELECT DATEADD(MONTH,1,MonthStartDate)
    FROM MonthList
    WHERE MonthStartDate < CONVERT(date,'2026-10-01')
)
INSERT INTO hr.DimMonth
(
    MonthKey, MonthStartDate, CalendarYear, MonthNumber,
    MonthName, QuarterNumber, YearMonthLabel
)
SELECT
    YEAR(MonthStartDate)*100+MONTH(MonthStartDate),
    MonthStartDate,
    YEAR(MonthStartDate),
    MONTH(MonthStartDate),
    DATENAME(MONTH,MonthStartDate),
    DATEPART(QUARTER,MonthStartDate),
    CONVERT(char(7),MonthStartDate,126)
FROM MonthList
OPTION (MAXRECURSION 100);
GO

-- Dimension row-count controls.
SELECT 'DimAgency' AS DimensionName,COUNT(*) AS RowsLoaded FROM hr.DimAgency
UNION ALL SELECT 'DimOccupationalCategory',COUNT(*) FROM hr.DimOccupationalCategory
UNION ALL SELECT 'DimOccupationalGroup',COUNT(*) FROM hr.DimOccupationalGroup
UNION ALL SELECT 'DimOccupationalSeries',COUNT(*) FROM hr.DimOccupationalSeries
UNION ALL SELECT 'DimMonth',COUNT(*) FROM hr.DimMonth;
GO
