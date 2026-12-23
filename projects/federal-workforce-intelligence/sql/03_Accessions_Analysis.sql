/*
Accessions analysis — common published extract window Nov 2024 to Oct 2026.
*/
USE [FederalWorkforceAnalytics];
GO

-- KPI cards: new hires and transfer-ins are action-record categories.
SELECT
    SUM(SourceCount) AS TotalAccessionRecords,
    SUM(CASE WHEN AccessionCategory LIKE 'NEW HIRE%' THEN SourceCount ELSE 0 END)
        AS NewHireRecords,
    SUM(CASE WHEN AccessionCategory LIKE 'TRANSFER IN%' THEN SourceCount ELSE 0 END)
        AS TransferInRecords,
    CAST(
        100.0*SUM(CASE WHEN AccessionCategory LIKE 'NEW HIRE%' THEN SourceCount ELSE 0 END)
        / NULLIF(SUM(SourceCount),0) AS DECIMAL(6,2)
    ) AS NewHireSharePct
FROM hr.vw_FactAccessions
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610;

-- Category breakdown.
SELECT AccessionCategoryCode,AccessionCategory,
       SUM(SourceCount) AS AccessionRecords
FROM hr.vw_FactAccessions
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY AccessionCategoryCode,AccessionCategory
ORDER BY AccessionRecords DESC;

-- Monthly accession records and month-over-month change.
SELECT
    M.YearMonthLabel,
    SUM(F.SourceCount) AS AccessionRecords,
    SUM(F.SourceCount)-LAG(SUM(F.SourceCount)) OVER (ORDER BY M.MonthKey)
        AS MoM_RecordChange
FROM hr.vw_FactAccessions F
JOIN hr.DimMonth M ON M.MonthKey=F.EffectiveMonthKey
WHERE F.EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY M.MonthKey,M.YearMonthLabel
ORDER BY M.MonthKey;

-- Top 10 agencies.
WITH Ranked AS
(
    SELECT AgencyCode,AgencyNameSource AS AgencyName,
           SUM(SourceCount) AS AccessionRecords,
           ROW_NUMBER() OVER (ORDER BY SUM(SourceCount) DESC,AgencyCode) AS AgencyRank
    FROM hr.vw_FactAccessions
    WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
    GROUP BY AgencyCode,AgencyNameSource
)
SELECT AgencyRank,AgencyCode,AgencyName,AccessionRecords
FROM Ranked WHERE AgencyRank<=10
ORDER BY AgencyRank;

-- Accession records by occupational category.
SELECT OccupationalCategorySource,
       SUM(SourceCount) AS AccessionRecords
FROM hr.vw_FactAccessions
WHERE EffectiveMonthKey BETWEEN 202411 AND 202610
GROUP BY OccupationalCategorySource
ORDER BY AccessionRecords DESC;
