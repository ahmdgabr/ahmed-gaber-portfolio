/*
Typed analytical fact views.
The source grain is preserved: one view row per staging source row.
SourceStagingRowId is a warehouse staging row identifier, NOT an Employee ID.
No fact-to-fact joins are performed.
*/
USE [FederalWorkforceAnalytics];
GO

CREATE OR ALTER VIEW hr.vw_FactEmploymentSnapshot
AS
SELECT
    E.SourceRowId AS SourceStagingRowId,
    E.SourceFileName,
    E.LoadBatchId,
    E.LoadedAtUtc,
    TRY_CONVERT(INT,E.snapshot_yyyymm) AS SnapshotMonthKey,
    M.MonthStartDate AS SnapshotMonthStartDate,

    A.AgencyKey,
    OC.OccupationalCategoryKey,
    OG.OccupationalGroupKey,
    OS.OccupationalSeriesKey,

    TRY_CONVERT(BIGINT,E.[count]) AS SourceCount,

    E.agency_code AS AgencyCode,
    E.agency AS AgencyNameSource,
    E.occupational_category_code AS OccupationalCategoryCode,
    E.occupational_category AS OccupationalCategorySource,
    E.occupational_group_code AS OccupationalGroupCode,
    E.occupational_group AS OccupationalGroupSource,
    E.occupational_series_code AS OccupationalSeriesCode,
    E.occupational_series AS OccupationalSeriesSource,
    E.department_code AS DepartmentCode,
    E.department AS DepartmentName,
    E.age_bracket AS AgeBracket,
    E.appointment_type AS AppointmentType,

    E.annualized_adjusted_basic_pay AS AnnualizedAdjustedBasicPayRaw,
    TRY_CONVERT(DECIMAL(18,2),E.annualized_adjusted_basic_pay) AS AnnualizedAdjustedBasicPay,
    CASE
        WHEN E.annualized_adjusted_basic_pay IS NULL THEN 'SOURCE_NULL'
        WHEN LTRIM(RTRIM(E.annualized_adjusted_basic_pay)) = N'' THEN 'BLANK'
        WHEN UPPER(LTRIM(RTRIM(E.annualized_adjusted_basic_pay))) = N'REDACTED' THEN 'REDACTED'
        WHEN UPPER(LTRIM(RTRIM(E.annualized_adjusted_basic_pay))) IN (N'NULL',N'UNKNOWN',N'NO DATA REPORTED',N'*') THEN 'PLACEHOLDER'
        WHEN TRY_CONVERT(DECIMAL(18,2),E.annualized_adjusted_basic_pay) IS NOT NULL THEN 'VALID_NUMERIC'
        ELSE 'INVALID_FORMAT'
    END AS PayValueStatus,

    E.length_of_service_years AS LengthOfServiceYearsRaw,
    TRY_CONVERT(DECIMAL(9,2),E.length_of_service_years) AS LengthOfServiceYears,
    CASE
        WHEN E.length_of_service_years IS NULL THEN 'SOURCE_NULL'
        WHEN LTRIM(RTRIM(E.length_of_service_years)) = N'' THEN 'BLANK'
        WHEN UPPER(LTRIM(RTRIM(E.length_of_service_years))) = N'REDACTED' THEN 'REDACTED'
        WHEN UPPER(LTRIM(RTRIM(E.length_of_service_years))) IN (N'NULL',N'UNKNOWN',N'NO DATA REPORTED',N'*') THEN 'PLACEHOLDER'
        WHEN TRY_CONVERT(DECIMAL(9,2),E.length_of_service_years) IS NOT NULL THEN 'VALID_NUMERIC'
        ELSE 'INVALID_FORMAT'
    END AS ServiceYearsValueStatus,

    E.grade AS Grade,
    E.pay_plan AS PayPlan,
    E.pay_plan_code AS PayPlanCode,
    E.duty_station_country AS DutyStationCountry,
    E.duty_station_state AS DutyStationState,
    E.education_level AS EducationLevel,
    E.supervisory_status AS SupervisoryStatus,
    E.tenure AS Tenure,
    E.veteran_indicator AS VeteranIndicator,
    E.work_schedule AS WorkSchedule
FROM stg.Employment E
LEFT JOIN hr.DimMonth M
    ON M.MonthKey = TRY_CONVERT(INT,E.snapshot_yyyymm)
LEFT JOIN hr.DimAgency A
    ON A.AgencyCode = E.agency_code
LEFT JOIN hr.DimOccupationalCategory OC
    ON OC.OccupationalCategoryCode = E.occupational_category_code
LEFT JOIN hr.DimOccupationalGroup OG
    ON OG.OccupationalGroupCode = E.occupational_group_code
LEFT JOIN hr.DimOccupationalSeries OS
    ON OS.OccupationalSeriesCode = E.occupational_series_code;
GO

CREATE OR ALTER VIEW hr.vw_FactAccessions
AS
SELECT
    X.SourceRowId AS SourceStagingRowId,
    X.SourceFileName,
    X.LoadBatchId,
    X.LoadedAtUtc,
    TRY_CONVERT(INT,X.personnel_action_effective_date_yyyymm) AS EffectiveMonthKey,
    M.MonthStartDate AS EffectiveMonthStartDate,

    A.AgencyKey,
    OC.OccupationalCategoryKey,
    OG.OccupationalGroupKey,
    OS.OccupationalSeriesKey,

    TRY_CONVERT(BIGINT,X.[count]) AS SourceCount,

    X.accession_category AS AccessionCategory,
    X.accession_category_code AS AccessionCategoryCode,
    X.agency_code AS AgencyCode,
    X.agency AS AgencyNameSource,
    X.occupational_category_code AS OccupationalCategoryCode,
    X.occupational_category AS OccupationalCategorySource,
    X.occupational_group_code AS OccupationalGroupCode,
    X.occupational_group AS OccupationalGroupSource,
    X.occupational_series_code AS OccupationalSeriesCode,
    X.occupational_series AS OccupationalSeriesSource,
    X.agency_subelement_code AS AgencySubelementCode,
    X.agency_subelement AS AgencySubelement,
    X.department_code AS DepartmentCode,
    X.department AS DepartmentName,
    X.age_bracket AS AgeBracket,
    X.appointment_type AS AppointmentType,

    X.annualized_adjusted_basic_pay AS AnnualizedAdjustedBasicPayRaw,
    TRY_CONVERT(DECIMAL(18,2),X.annualized_adjusted_basic_pay) AS AnnualizedAdjustedBasicPay,
    CASE
        WHEN X.annualized_adjusted_basic_pay IS NULL THEN 'SOURCE_NULL'
        WHEN LTRIM(RTRIM(X.annualized_adjusted_basic_pay)) = N'' THEN 'BLANK'
        WHEN UPPER(LTRIM(RTRIM(X.annualized_adjusted_basic_pay))) = N'REDACTED' THEN 'REDACTED'
        WHEN UPPER(LTRIM(RTRIM(X.annualized_adjusted_basic_pay))) IN (N'NULL',N'UNKNOWN',N'NO DATA REPORTED',N'*') THEN 'PLACEHOLDER'
        WHEN TRY_CONVERT(DECIMAL(18,2),X.annualized_adjusted_basic_pay) IS NOT NULL THEN 'VALID_NUMERIC'
        ELSE 'INVALID_FORMAT'
    END AS PayValueStatus,

    X.length_of_service_years AS LengthOfServiceYearsRaw,
    TRY_CONVERT(DECIMAL(9,2),X.length_of_service_years) AS LengthOfServiceYears,
    CASE
        WHEN X.length_of_service_years IS NULL THEN 'SOURCE_NULL'
        WHEN LTRIM(RTRIM(X.length_of_service_years)) = N'' THEN 'BLANK'
        WHEN UPPER(LTRIM(RTRIM(X.length_of_service_years))) = N'REDACTED' THEN 'REDACTED'
        WHEN UPPER(LTRIM(RTRIM(X.length_of_service_years))) IN (N'NULL',N'UNKNOWN',N'NO DATA REPORTED',N'*') THEN 'PLACEHOLDER'
        WHEN TRY_CONVERT(DECIMAL(9,2),X.length_of_service_years) IS NOT NULL THEN 'VALID_NUMERIC'
        ELSE 'INVALID_FORMAT'
    END AS ServiceYearsValueStatus,

    X.education_level AS EducationLevel,
    X.grade AS Grade,
    X.pay_basis AS PayBasis,
    X.pay_plan AS PayPlan,
    X.pay_plan_code AS PayPlanCode,
    X.supervisory_status AS SupervisoryStatus,
    X.tenure AS Tenure,
    X.work_schedule AS WorkSchedule
FROM stg.Accessions X
LEFT JOIN hr.DimMonth M
    ON M.MonthKey = TRY_CONVERT(INT,X.personnel_action_effective_date_yyyymm)
LEFT JOIN hr.DimAgency A
    ON A.AgencyCode = X.agency_code
LEFT JOIN hr.DimOccupationalCategory OC
    ON OC.OccupationalCategoryCode = X.occupational_category_code
LEFT JOIN hr.DimOccupationalGroup OG
    ON OG.OccupationalGroupCode = X.occupational_group_code
LEFT JOIN hr.DimOccupationalSeries OS
    ON OS.OccupationalSeriesCode = X.occupational_series_code;
GO

CREATE OR ALTER VIEW hr.vw_FactSeparations
AS
SELECT
    S.SourceRowId AS SourceStagingRowId,
    S.SourceFileName,
    S.LoadBatchId,
    S.LoadedAtUtc,
    TRY_CONVERT(INT,S.personnel_action_effective_date_yyyymm) AS EffectiveMonthKey,
    M.MonthStartDate AS EffectiveMonthStartDate,

    A.AgencyKey,
    OC.OccupationalCategoryKey,
    OG.OccupationalGroupKey,
    OS.OccupationalSeriesKey,

    TRY_CONVERT(BIGINT,S.[count]) AS SourceCount,

    S.separation_category AS SeparationCategory,
    S.separation_category_code AS SeparationCategoryCode,
    S.agency_code AS AgencyCode,
    S.agency AS AgencyNameSource,
    S.occupational_category_code AS OccupationalCategoryCode,
    S.occupational_category AS OccupationalCategorySource,
    S.occupational_group_code AS OccupationalGroupCode,
    S.occupational_group AS OccupationalGroupSource,
    S.occupational_series_code AS OccupationalSeriesCode,
    S.occupational_series AS OccupationalSeriesSource,
    S.agency_subelement_code AS AgencySubelementCode,
    S.agency_subelement AS AgencySubelement,
    S.department_code AS DepartmentCode,
    S.department AS DepartmentName,
    S.age_bracket AS AgeBracket,
    S.appointment_type AS AppointmentType,
    S.drp_indicator AS DRPIndicator,

    S.annualized_adjusted_basic_pay AS AnnualizedAdjustedBasicPayRaw,
    TRY_CONVERT(DECIMAL(18,2),S.annualized_adjusted_basic_pay) AS AnnualizedAdjustedBasicPay,
    CASE
        WHEN S.annualized_adjusted_basic_pay IS NULL THEN 'SOURCE_NULL'
        WHEN LTRIM(RTRIM(S.annualized_adjusted_basic_pay)) = N'' THEN 'BLANK'
        WHEN UPPER(LTRIM(RTRIM(S.annualized_adjusted_basic_pay))) = N'REDACTED' THEN 'REDACTED'
        WHEN UPPER(LTRIM(RTRIM(S.annualized_adjusted_basic_pay))) IN (N'NULL',N'UNKNOWN',N'NO DATA REPORTED',N'*') THEN 'PLACEHOLDER'
        WHEN TRY_CONVERT(DECIMAL(18,2),S.annualized_adjusted_basic_pay) IS NOT NULL THEN 'VALID_NUMERIC'
        ELSE 'INVALID_FORMAT'
    END AS PayValueStatus,

    S.length_of_service_years AS LengthOfServiceYearsRaw,
    TRY_CONVERT(DECIMAL(9,2),S.length_of_service_years) AS LengthOfServiceYears,
    CASE
        WHEN S.length_of_service_years IS NULL THEN 'SOURCE_NULL'
        WHEN LTRIM(RTRIM(S.length_of_service_years)) = N'' THEN 'BLANK'
        WHEN UPPER(LTRIM(RTRIM(S.length_of_service_years))) = N'REDACTED' THEN 'REDACTED'
        WHEN UPPER(LTRIM(RTRIM(S.length_of_service_years))) IN (N'NULL',N'UNKNOWN',N'NO DATA REPORTED',N'*') THEN 'PLACEHOLDER'
        WHEN TRY_CONVERT(DECIMAL(9,2),S.length_of_service_years) IS NOT NULL THEN 'VALID_NUMERIC'
        ELSE 'INVALID_FORMAT'
    END AS ServiceYearsValueStatus,

    S.education_level AS EducationLevel,
    S.grade AS Grade,
    S.pay_basis AS PayBasis,
    S.pay_plan AS PayPlan,
    S.pay_plan_code AS PayPlanCode,
    S.supervisory_status AS SupervisoryStatus,
    S.tenure AS Tenure,
    S.work_schedule AS WorkSchedule
FROM stg.Separations S
LEFT JOIN hr.DimMonth M
    ON M.MonthKey = TRY_CONVERT(INT,S.personnel_action_effective_date_yyyymm)
LEFT JOIN hr.DimAgency A
    ON A.AgencyCode = S.agency_code
LEFT JOIN hr.DimOccupationalCategory OC
    ON OC.OccupationalCategoryCode = S.occupational_category_code
LEFT JOIN hr.DimOccupationalGroup OG
    ON OG.OccupationalGroupCode = S.occupational_group_code
LEFT JOIN hr.DimOccupationalSeries OS
    ON OS.OccupationalSeriesCode = S.occupational_series_code;
GO
