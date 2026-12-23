USE [FederalWorkforceAnalytics];
GO
SET NOCOUNT ON;

-- Row counts and source-count totals must remain unchanged after dimension lookups.
SELECT 'Employment' AS Dataset,
       (SELECT COUNT_BIG(*) FROM stg.Employment) AS StagingRows,
       (SELECT COUNT_BIG(*) FROM hr.vw_FactEmploymentSnapshot) AS FactViewRows,
       (SELECT SUM(SourceCount) FROM hr.vw_FactEmploymentSnapshot) AS FactViewSumCount
UNION ALL
SELECT 'Accessions',
       (SELECT COUNT_BIG(*) FROM stg.Accessions),
       (SELECT COUNT_BIG(*) FROM hr.vw_FactAccessions),
       (SELECT SUM(SourceCount) FROM hr.vw_FactAccessions)
UNION ALL
SELECT 'Separations',
       (SELECT COUNT_BIG(*) FROM stg.Separations),
       (SELECT COUNT_BIG(*) FROM hr.vw_FactSeparations),
       (SELECT SUM(SourceCount) FROM hr.vw_FactSeparations);

IF (SELECT COUNT_BIG(*) FROM stg.Employment) <>
   (SELECT COUNT_BIG(*) FROM hr.vw_FactEmploymentSnapshot)
    THROW 51101, 'Employment fact view row count changed after dimension joins.', 1;

IF (SELECT COUNT_BIG(*) FROM stg.Accessions) <>
   (SELECT COUNT_BIG(*) FROM hr.vw_FactAccessions)
    THROW 51102, 'Accessions fact view row count changed after dimension joins.', 1;

IF (SELECT COUNT_BIG(*) FROM stg.Separations) <>
   (SELECT COUNT_BIG(*) FROM hr.vw_FactSeparations)
    THROW 51103, 'Separations fact view row count changed after dimension joins.', 1;

IF EXISTS (SELECT 1 FROM hr.vw_FactEmploymentSnapshot
           WHERE SnapshotMonthKey IS NULL OR AgencyKey IS NULL
              OR SourceCount <> 1)
    THROW 51104, 'Employment fact view has a missing month/agency key or invalid source count.', 1;

IF EXISTS (SELECT 1 FROM hr.vw_FactAccessions
           WHERE EffectiveMonthKey IS NULL OR AgencyKey IS NULL
              OR SourceCount <> 1)
    THROW 51105, 'Accessions fact view has a missing month/agency key or invalid source count.', 1;

IF EXISTS (SELECT 1 FROM hr.vw_FactSeparations
           WHERE EffectiveMonthKey IS NULL OR AgencyKey IS NULL
              OR SourceCount <> 1)
    THROW 51106, 'Separations fact view has a missing month/agency key or invalid source count.', 1;

-- A missing occupational key is allowed only when the source code itself is missing.
IF EXISTS (SELECT 1 FROM hr.vw_FactAccessions
           WHERE NULLIF(LTRIM(RTRIM(OccupationalCategoryCode)),N'') IS NOT NULL
             AND OccupationalCategoryKey IS NULL)
    THROW 51107, 'Accessions contains a non-null occupational category code with no dimension match.', 1;

IF EXISTS (SELECT 1 FROM hr.vw_FactSeparations
           WHERE NULLIF(LTRIM(RTRIM(OccupationalCategoryCode)),N'') IS NOT NULL
             AND OccupationalCategoryKey IS NULL)
    THROW 51108, 'Separations contains a non-null occupational category code with no dimension match.', 1;

PRINT 'PASS: Typed fact views preserve source row counts and measures; dimension joins do not multiply rows.';
GO

-- Missing source category codes are visible separately from unmatched codes.
SELECT 'Accessions' AS Dataset,
       SUM(CASE WHEN NULLIF(LTRIM(RTRIM(OccupationalCategoryCode)),N'') IS NULL THEN 1 ELSE 0 END) AS MissingSourceCategoryCodeRows,
       SUM(CASE WHEN OccupationalCategoryKey IS NULL THEN 1 ELSE 0 END) AS NullCategoryKeyRows,
       SUM(CASE WHEN OccupationalCategorySource IS NOT NULL THEN 1 ELSE 0 END) AS SourceCategoryLabelPresentRows
FROM hr.vw_FactAccessions
UNION ALL
SELECT 'Separations',
       SUM(CASE WHEN NULLIF(LTRIM(RTRIM(OccupationalCategoryCode)),N'') IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN OccupationalCategoryKey IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN OccupationalCategorySource IS NOT NULL THEN 1 ELSE 0 END)
FROM hr.vw_FactSeparations;
GO
