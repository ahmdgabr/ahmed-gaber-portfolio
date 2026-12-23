/*
Separations analysis — use common comparison window Nov 2024 to Oct 2026.
The extra Oct 2024 month in the source extract is excluded from direct comparison.
*/
USE [FederalWorkforceAnalytics];
GO

-- KPI cards.
SELECT
    SUM(SourceCount) AS TotalSeparationRecords,
    SUM(CASE WHEN SeparationCategory='QUIT' THEN SourceCount ELSE 0 END)
        AS QuitRecords,
    SUM(CASE WHEN SeparationCategory IN
        ('RETIREMENT - VOLUNTARY','RETIREMENT - OTHER','RETIREMENT - EARLY OUT')
        THEN SourceCount ELSE 0 END) AS RetirementRecords,
    SUM(CASE WHEN SeparationCategory IN
        ('TRANSFER OUT - INDIVIDUAL TRANSFER','TRANSFER OUT - MASS TRANSFER')
        THEN SourceCount ELSE 0 END) AS TransferOutRecords
FROM hr.vw_FactSeparations
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610;

-- Separation category breakdown.
SELECT SeparationCategoryCode,SeparationCategory,
       SUM(SourceCount) AS SeparationRecords
FROM hr.vw_FactSeparations
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY SeparationCategoryCode,SeparationCategory
ORDER BY SeparationRecords DESC;

-- Monthly separations and month-over-month record change.
SELECT
    M.YearMonthLabel,
    SUM(F.SourceCount) AS SeparationRecords,
    SUM(F.SourceCount)-LAG(SUM(F.SourceCount)) OVER (ORDER BY M.MonthKey)
        AS MoM_RecordChange
FROM hr.vw_FactSeparations F
JOIN hr.DimMonth M ON M.MonthKey=F.EffectiveMonthKey
WHERE F.EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY M.MonthKey,M.YearMonthLabel
ORDER BY M.MonthKey;

-- Top 10 agencies.
WITH Ranked AS
(
    SELECT AgencyCode,AgencyNameSource AS AgencyName,
           SUM(SourceCount) AS SeparationRecords,
           ROW_NUMBER() OVER (ORDER BY SUM(SourceCount) DESC,AgencyCode) AS AgencyRank
    FROM hr.vw_FactSeparations
    WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
    GROUP BY AgencyCode,AgencyNameSource
)
SELECT AgencyRank,AgencyCode,AgencyName,SeparationRecords
FROM Ranked WHERE AgencyRank<=10
ORDER BY AgencyRank;

-- DRP indicator distribution. Missing source values are not treated as N.
SELECT
    COALESCE(NULLIF(LTRIM(RTRIM(DRPIndicator)),''),'Not reported') AS DRPStatus,
    SUM(SourceCount) AS SeparationRecords
FROM hr.vw_FactSeparations
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY COALESCE(NULLIF(LTRIM(RTRIM(DRPIndicator)),''),'Not reported')
ORDER BY SeparationRecords DESC;

-- Federal service-years at separation.
SELECT
    CASE
        WHEN ServiceYearsValueStatus<>'VALID_NUMERIC' THEN 'Not reported / invalid'
        WHEN LengthOfServiceYears<5 THEN 'Under 5 years'
        WHEN LengthOfServiceYears<10 THEN '5 to under 10 years'
        WHEN LengthOfServiceYears<20 THEN '10 to under 20 years'
        ELSE '20 years or more'
    END AS ServiceYearsBand,
    SUM(SourceCount) AS SeparationRecords
FROM hr.vw_FactSeparations
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY
    CASE
        WHEN ServiceYearsValueStatus<>'VALID_NUMERIC' THEN 'Not reported / invalid'
        WHEN LengthOfServiceYears<5 THEN 'Under 5 years'
        WHEN LengthOfServiceYears<10 THEN '5 to under 10 years'
        WHEN LengthOfServiceYears<20 THEN '10 to under 20 years'
        ELSE '20 years or more'
    END
ORDER BY ServiceYearsBand;
