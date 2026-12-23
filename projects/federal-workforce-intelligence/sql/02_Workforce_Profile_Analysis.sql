/*
Employment snapshot profile — October 2026.
All measures describe published snapshot records, not verified unique people.
*/
USE [FederalWorkforceAnalytics];
GO

-- KPI cards: pay averages use valid numeric values only.
SELECT
    SUM(SourceCount) AS EmploymentSnapshotRecords,
    AVG(AnnualizedAdjustedBasicPay) AS AverageReportedAnnualizedBasicPay,
    SUM(CASE WHEN PayValueStatus='VALID_NUMERIC' THEN SourceCount ELSE 0 END)
        AS ValidNumericPayRecords,
    CAST(
        100.0*SUM(CASE WHEN PayValueStatus='VALID_NUMERIC' THEN SourceCount ELSE 0 END)
        / NULLIF(SUM(SourceCount),0) AS DECIMAL(6,2)
    ) AS PayReportingCoveragePct,
    AVG(LengthOfServiceYears) AS AverageFederalServiceYears,
    SUM(CASE WHEN ServiceYearsValueStatus='VALID_NUMERIC' THEN SourceCount ELSE 0 END)
        AS ValidServiceYearsRecords
FROM hr.vw_FactEmploymentSnapshot;

-- Workforce records by agency: Top 10.
WITH Ranked AS
(
    SELECT AgencyCode,AgencyNameSource AS AgencyName,
           SUM(SourceCount) AS EmploymentRecords,
           ROW_NUMBER() OVER (ORDER BY SUM(SourceCount) DESC,AgencyCode) AS AgencyRank
    FROM hr.vw_FactEmploymentSnapshot
    GROUP BY AgencyCode,AgencyNameSource
)
SELECT AgencyRank,AgencyCode,AgencyName,EmploymentRecords
FROM Ranked
WHERE AgencyRank<=10
ORDER BY AgencyRank;

-- Distribution by occupational category (source labels retained even if codes are absent).
SELECT OccupationalCategorySource,
       SUM(SourceCount) AS EmploymentRecords,
       CAST(100.0*SUM(SourceCount)/SUM(SUM(SourceCount)) OVER () AS DECIMAL(6,2))
           AS ShareOfSnapshotPct
FROM hr.vw_FactEmploymentSnapshot
GROUP BY OccupationalCategorySource
ORDER BY EmploymentRecords DESC;

-- Grade distribution by pay plan. Grade is text / alphanumeric, not an integer.
SELECT PayPlan,Grade,SUM(SourceCount) AS EmploymentRecords
FROM hr.vw_FactEmploymentSnapshot
GROUP BY PayPlan,Grade
ORDER BY PayPlan,Grade;

-- Federal service-years distribution; missing / invalid values remain visible.
SELECT
    CASE
        WHEN ServiceYearsValueStatus<>'VALID_NUMERIC' THEN 'Not reported / invalid'
        WHEN LengthOfServiceYears<5 THEN 'Under 5 years'
        WHEN LengthOfServiceYears<10 THEN '5 to under 10 years'
        WHEN LengthOfServiceYears<20 THEN '10 to under 20 years'
        ELSE '20 years or more'
    END AS ServiceYearsBand,
    SUM(SourceCount) AS EmploymentRecords
FROM hr.vw_FactEmploymentSnapshot
GROUP BY
    CASE
        WHEN ServiceYearsValueStatus<>'VALID_NUMERIC' THEN 'Not reported / invalid'
        WHEN LengthOfServiceYears<5 THEN 'Under 5 years'
        WHEN LengthOfServiceYears<10 THEN '5 to under 10 years'
        WHEN LengthOfServiceYears<20 THEN '10 to under 20 years'
        ELSE '20 years or more'
    END
ORDER BY ServiceYearsBand;

-- Average pay by pay plan and grade, with coverage counts.
SELECT
    PayPlan,Grade,
    AVG(AnnualizedAdjustedBasicPay) AS AverageReportedBasicPay,
    SUM(CASE WHEN PayValueStatus='VALID_NUMERIC' THEN SourceCount ELSE 0 END)
        AS ValidPayRecords,
    SUM(SourceCount) AS AllRecords
FROM hr.vw_FactEmploymentSnapshot
GROUP BY PayPlan,Grade
HAVING SUM(CASE WHEN PayValueStatus='VALID_NUMERIC' THEN SourceCount ELSE 0 END)>0
ORDER BY PayPlan,Grade;
