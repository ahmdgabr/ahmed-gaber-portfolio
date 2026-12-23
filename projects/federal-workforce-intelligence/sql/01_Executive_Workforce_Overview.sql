/*
Business questions:
1) What is the size of the latest published Employment snapshot?
2) How many accession and separation records appear in the common 24-month window?
3) How do movement records vary by month and agency?
*/
USE [FederalWorkforceAnalytics];
GO

-- KPI cards: source-record counts, not unique employees.
SELECT
    (SELECT SUM(SourceCount) FROM hr.vw_FactEmploymentSnapshot) AS EmploymentSnapshotRecords,
    (SELECT SUM(SourceCount) FROM hr.vw_FactAccessions
     WHERE EffectiveMonthKey BETWEEN 202411 AND 202610) AS AccessionRecords_24M,
    (SELECT SUM(SourceCount) FROM hr.vw_FactSeparations
     WHERE EffectiveMonthKey BETWEEN 202411 AND 202610) AS SeparationRecords_24M,
    (SELECT SUM(ActionRecordDifference) FROM reporting.vw_MonthlyMovementComparison)
        AS AccessionMinusSeparationRecordDifference;

-- Monthly movement trend and month-over-month record change.
SELECT
    YearMonthLabel,
    AccessionRecords,
    SeparationRecords,
    ActionRecordDifference,
    AccessionRecords-LAG(AccessionRecords) OVER (ORDER BY MonthKey)
        AS MoM_AccessionRecordChange,
    SeparationRecords-LAG(SeparationRecords) OVER (ORDER BY MonthKey)
        AS MoM_SeparationRecordChange
FROM reporting.vw_MonthlyMovementComparison
ORDER BY MonthKey;

-- Top 10 agencies by accession records.
WITH Ranked AS
(
    SELECT AgencyCode,AgencyName,
           AccessionRecords,
           ROW_NUMBER() OVER (ORDER BY AccessionRecords DESC,AgencyCode) AS AgencyRank
    FROM reporting.vw_AccessionsByAgency
)
SELECT AgencyRank,AgencyCode,AgencyName,AccessionRecords
FROM Ranked
WHERE AgencyRank<=10
ORDER BY AgencyRank;

-- Top 10 agencies by separation records.
WITH Ranked AS
(
    SELECT AgencyCode,AgencyName,
           SeparationRecords,
           ROW_NUMBER() OVER (ORDER BY SeparationRecords DESC,AgencyCode) AS AgencyRank
    FROM reporting.vw_SeparationsByAgency
)
SELECT AgencyRank,AgencyCode,AgencyName,SeparationRecords
FROM Ranked
WHERE AgencyRank<=10
ORDER BY AgencyRank;

-- Interpretation reminder:
-- The +569 difference is a difference between action-record totals.
-- It is NOT net headcount growth or a turnover rate.
