/*
Validate the three independently loaded OPM staging datasets.
Expected source extract controls:
Employment: 2,020,602 rows; snapshot 202610.
Accessions: 19,398 rows; effective months 202411-202610.
Separations: 18,830 rows; effective months 202410-202610.
Common movement comparison window: 202411-202610 (18,829 separations).
*/
USE [FederalWorkforceAnalytics];
GO
SET NOCOUNT ON;

DECLARE
    @EmploymentRows BIGINT,
    @EmploymentCount BIGINT,
    @AccessionsRows BIGINT,
    @AccessionsCount BIGINT,
    @SeparationsRows BIGINT,
    @SeparationsCount BIGINT,
    @CommonSeparationsRows BIGINT;

SELECT @EmploymentRows=COUNT_BIG(*),
       @EmploymentCount=SUM(TRY_CONVERT(BIGINT,[count]))
FROM stg.Employment;

SELECT @AccessionsRows=COUNT_BIG(*),
       @AccessionsCount=SUM(TRY_CONVERT(BIGINT,[count]))
FROM stg.Accessions;

SELECT @SeparationsRows=COUNT_BIG(*),
       @SeparationsCount=SUM(TRY_CONVERT(BIGINT,[count])),
       @CommonSeparationsRows=SUM(
           CASE WHEN personnel_action_effective_date_yyyymm BETWEEN '202411' AND '202610'
                THEN TRY_CONVERT(BIGINT,[count]) ELSE 0 END)
FROM stg.Separations;

-- 1. Row-count and SUM(count) controls.
SELECT N'Employment' AS Dataset,@EmploymentRows AS RowsLoaded,
       @EmploymentCount AS SumSourceCount,
       MIN(snapshot_yyyymm) AS MinMonth,MAX(snapshot_yyyymm) AS MaxMonth
FROM stg.Employment
UNION ALL
SELECT N'Accessions',@AccessionsRows,@AccessionsCount,
       MIN(personnel_action_effective_date_yyyymm),
       MAX(personnel_action_effective_date_yyyymm)
FROM stg.Accessions
UNION ALL
SELECT N'Separations',@SeparationsRows,@SeparationsCount,
       MIN(personnel_action_effective_date_yyyymm),
       MAX(personnel_action_effective_date_yyyymm)
FROM stg.Separations;

SELECT N'Separations common comparison window' AS ControlName,
       @CommonSeparationsRows AS Records_202411_to_202610;

-- 2. Count field must be numeric and equal to 1 in every source row.
SELECT N'Employment' AS Dataset,
       SUM(CASE WHEN TRY_CONVERT(BIGINT,[count]) IS NULL THEN 1 ELSE 0 END) AS InvalidCountRows,
       SUM(CASE WHEN TRY_CONVERT(BIGINT,[count]) <> 1 THEN 1 ELSE 0 END) AS CountNotOneRows
FROM stg.Employment
UNION ALL
SELECT N'Accessions',
       SUM(CASE WHEN TRY_CONVERT(BIGINT,[count]) IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN TRY_CONVERT(BIGINT,[count]) <> 1 THEN 1 ELSE 0 END)
FROM stg.Accessions
UNION ALL
SELECT N'Separations',
       SUM(CASE WHEN TRY_CONVERT(BIGINT,[count]) IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN TRY_CONVERT(BIGINT,[count]) <> 1 THEN 1 ELSE 0 END)
FROM stg.Separations;

-- 3. Expected extract controls. Stop if any control fails.
IF @EmploymentRows <> 2020602 OR @EmploymentCount <> 2020602
    THROW 51001, 'Employment row count or SUM(count) does not match source control.', 1;

IF @AccessionsRows <> 19398 OR @AccessionsCount <> 19398
    THROW 51002, 'Accessions row count or SUM(count) does not match source control.', 1;

IF @SeparationsRows <> 18830 OR @SeparationsCount <> 18830
    THROW 51003, 'Separations full extract row count or SUM(count) does not match source control.', 1;

IF @CommonSeparationsRows <> 18829
    THROW 51004, 'Separations common-window control does not match 18,829.', 1;

IF EXISTS (SELECT 1 FROM stg.Employment WHERE snapshot_yyyymm <> '202610' OR snapshot_yyyymm IS NULL)
    THROW 51005, 'Unexpected Employment snapshot month found.', 1;

IF EXISTS (SELECT 1 FROM stg.Accessions
           WHERE personnel_action_effective_date_yyyymm < '202411'
              OR personnel_action_effective_date_yyyymm > '202610'
              OR personnel_action_effective_date_yyyymm IS NULL)
    THROW 51006, 'Unexpected Accessions effective month found.', 1;

IF EXISTS (SELECT 1 FROM stg.Separations
           WHERE personnel_action_effective_date_yyyymm < '202410'
              OR personnel_action_effective_date_yyyymm > '202610'
              OR personnel_action_effective_date_yyyymm IS NULL)
    THROW 51007, 'Unexpected Separations effective month found.', 1;

PRINT 'PASS: All staging row-count, source-count and month-window controls passed.';
GO

-- 4. Data integrity checks on loaded columnstore tables.
DBCC CHECKTABLE (N'stg.Employment') WITH NO_INFOMSGS;
DBCC CHECKTABLE (N'stg.Accessions') WITH NO_INFOMSGS;
DBCC CHECKTABLE (N'stg.Separations') WITH NO_INFOMSGS;
GO
