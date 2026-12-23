/*
Tableau-facing reporting layer.
Monthly accessions and separations are aggregated independently before being combined.
The action-record difference is not a headcount-growth measure.
*/
USE [FederalWorkforceAnalytics];
GO

CREATE OR ALTER VIEW reporting.vw_EmploymentProfile
AS
SELECT * FROM hr.vw_FactEmploymentSnapshot;
GO

CREATE OR ALTER VIEW reporting.vw_Accessions
AS
SELECT * FROM hr.vw_FactAccessions;
GO

CREATE OR ALTER VIEW reporting.vw_Separations
AS
SELECT * FROM hr.vw_FactSeparations;
GO

CREATE OR ALTER VIEW reporting.vw_MonthlyMovementComparison
AS
WITH A AS
(
    SELECT EffectiveMonthKey,
           SUM(SourceCount) AS AccessionRecords
    FROM hr.vw_FactAccessions
    WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
    GROUP BY EffectiveMonthKey
),
S AS
(
    SELECT EffectiveMonthKey,
           SUM(SourceCount) AS SeparationRecords
    FROM hr.vw_FactSeparations
    WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
    GROUP BY EffectiveMonthKey
)
SELECT
    M.MonthKey,
    M.MonthStartDate,
    M.CalendarYear,
    M.MonthNumber,
    M.MonthName,
    M.QuarterNumber,
    M.YearMonthLabel,
    COALESCE(A.AccessionRecords,0) AS AccessionRecords,
    COALESCE(S.SeparationRecords,0) AS SeparationRecords,
    COALESCE(A.AccessionRecords,0)-COALESCE(S.SeparationRecords,0)
        AS ActionRecordDifference
FROM A
FULL OUTER JOIN S
    ON S.EffectiveMonthKey=A.EffectiveMonthKey
INNER JOIN hr.DimMonth M
    ON M.MonthKey=COALESCE(A.EffectiveMonthKey,S.EffectiveMonthKey);
GO

CREATE OR ALTER VIEW reporting.vw_EmploymentByAgency
AS
SELECT
    F.AgencyKey,
    D.AgencyCode,
    D.AgencyName,
    SUM(F.SourceCount) AS EmploymentRecords
FROM hr.vw_FactEmploymentSnapshot F
LEFT JOIN hr.DimAgency D ON D.AgencyKey=F.AgencyKey
GROUP BY F.AgencyKey,D.AgencyCode,D.AgencyName;
GO

CREATE OR ALTER VIEW reporting.vw_AccessionsByAgency
AS
SELECT
    F.AgencyKey,
    D.AgencyCode,
    D.AgencyName,
    SUM(F.SourceCount) AS AccessionRecords
FROM hr.vw_FactAccessions F
LEFT JOIN hr.DimAgency D ON D.AgencyKey=F.AgencyKey
WHERE F.EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY F.AgencyKey,D.AgencyCode,D.AgencyName;
GO

CREATE OR ALTER VIEW reporting.vw_SeparationsByAgency
AS
SELECT
    F.AgencyKey,
    D.AgencyCode,
    D.AgencyName,
    SUM(F.SourceCount) AS SeparationRecords
FROM hr.vw_FactSeparations F
LEFT JOIN hr.DimAgency D ON D.AgencyKey=F.AgencyKey
WHERE F.EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY F.AgencyKey,D.AgencyCode,D.AgencyName;
GO

CREATE OR ALTER VIEW reporting.vw_AccessionsByCategory
AS
SELECT
    AccessionCategoryCode,
    AccessionCategory,
    SUM(SourceCount) AS AccessionRecords
FROM hr.vw_FactAccessions
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY AccessionCategoryCode,AccessionCategory;
GO

CREATE OR ALTER VIEW reporting.vw_SeparationsByCategory
AS
SELECT
    SeparationCategoryCode,
    SeparationCategory,
    SUM(SourceCount) AS SeparationRecords
FROM hr.vw_FactSeparations
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY SeparationCategoryCode,SeparationCategory;
GO

-- Basic output controls.
SELECT 'MonthlyMovementComparison' AS ViewName,COUNT(*) AS RowsReturned
FROM reporting.vw_MonthlyMovementComparison
UNION ALL
SELECT 'EmploymentByAgency',COUNT(*) FROM reporting.vw_EmploymentByAgency
UNION ALL
SELECT 'AccessionsByAgency',COUNT(*) FROM reporting.vw_AccessionsByAgency
UNION ALL
SELECT 'SeparationsByAgency',COUNT(*) FROM reporting.vw_SeparationsByAgency
UNION ALL
SELECT 'AccessionsByCategory',COUNT(*) FROM reporting.vw_AccessionsByCategory
UNION ALL
SELECT 'SeparationsByCategory',COUNT(*) FROM reporting.vw_SeparationsByCategory;
GO
