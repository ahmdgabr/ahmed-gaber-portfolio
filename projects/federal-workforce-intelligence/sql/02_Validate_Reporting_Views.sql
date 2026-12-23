USE [FederalWorkforceAnalytics];
GO
SET NOCOUNT ON;

DECLARE
    @MonthRows INT,
    @Accessions BIGINT,
    @Separations BIGINT,
    @Difference BIGINT,
    @FirstMonth CHAR(7),
    @LastMonth CHAR(7);

SELECT
    @MonthRows=COUNT(*),
    @Accessions=SUM(AccessionRecords),
    @Separations=SUM(SeparationRecords),
    @Difference=SUM(ActionRecordDifference),
    @FirstMonth=MIN(YearMonthLabel),
    @LastMonth=MAX(YearMonthLabel)
FROM reporting.vw_MonthlyMovementComparison;

SELECT
    @MonthRows AS MonthRows,
    @Accessions AS AccessionRecords,
    @Separations AS SeparationRecords,
    @Difference AS ActionRecordDifference,
    @FirstMonth AS FirstMonth,
    @LastMonth AS LastMonth;

IF @MonthRows <> 24
    THROW 51201, 'Monthly movement view must contain 24 common-window months.', 1;

IF @Accessions <> 19398 OR @Separations <> 18829 OR @Difference <> 569
    THROW 51202, 'Monthly movement totals do not reconcile to source controls.', 1;

IF @FirstMonth <> '2024-11' OR @LastMonth <> '2026-10'
    THROW 51203, 'Monthly movement view has an unexpected month range.', 1;

PRINT 'PASS: Monthly movement reporting view reconciles to the source extracts.';
GO
