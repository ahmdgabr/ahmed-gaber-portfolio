# Dimension Mapping Review

## Scope
Reviewed all 21 code-to-label pairs in `cross_file_dimension_consistency.json` across the October 2026 Employment extract and the Accessions/Separations extracts.

The comparison collects distinct labels across each entire file. It is not month-by-month, so it identifies conflicts but does not by itself prove when a label changed.

## Results
- 21 dimension/code-label pairs reviewed.
- 15 pairs have zero cross-file label conflicts.
- 6 pairs have conflicts, across 84 shared codes in total:
  - `agency_subelement_code`: 2
  - `pay_plan_code`: 1
  - `tenure_code`: 3
  - `bargaining_unit_code`: 5
  - `core_based_statistical_area_code`: 41
  - `consolidated_statistical_area_code`: 32

## Interpretation
1. Agency subelement: DD16 contains Department of Defense and Department of War labels in Accessions, while the other extracts show Department of War. Treat as a possible organizational rename / time-context difference, not a reason to overwrite source values. NV52 is a shortened versus expanded label.
2. Pay plan GL: the descriptions are materially the same but one is abbreviated.
3. Tenure codes 0, 1, and 2: the same codes have both detailed subgroup definitions and shorter tenure-group descriptions. Preserve source labels and use the official data dictionary / authoritative code definitions for any canonical display mapping.
4. Bargaining unit: differences are shortened organization names or omitted qualifiers such as nationwide / state context. Preserve raw code and label.
5. CBSA and CSA: differences include suffixes such as Metropolitan/Micropolitan/Combined Statistical Area, punctuation, and changed place names. These statistical geographies can be revised over time. The Census Bureau confirms that delineations and names can change and warns users to take care when comparing areas across dates.

## Modeling decisions
- Keep all raw source code and label columns unchanged in staging.
- Do not treat code-label conflicts as duplicate records or delete rows.
- For stable code domains with no observed conflicts, build conformed dimensions only after checking the official dictionary and code scope.
- For agency subelements, pay plans, tenure, bargaining units, CBSA and CSA, retain source descriptions and add a source-period/effective-period-aware mapping layer only when the effective dates and authoritative definitions are available.
- Do not join Employment, Accessions and Separations at person level: no public employee identifier is available.
- Keep CBSA and CSA as separate geography attributes; do not infer a one-to-one relationship between them.
- The comparison report is a profiling result, not a full historical crosswalk.

## External validation references
- OPM Federal Workforce Data downloads and data dictionary: https://data.opm.gov/explore-data/data/data-downloads
- OPM Table Builder (October 2026 data context and release caveats): https://data.opm.gov/explore-data/data/table-builder
- U.S. Census Bureau metropolitan/micropolitan delineations and historical changes: https://www.census.gov/programs-surveys/metro-micro/about/delineation-files.html
- U.S. Census Bureau historical delineation files: https://www.census.gov/geographies/reference-files/time-series/demo/metro-micro/historical-delineation-files.html

## Next milestone
Proceed to the warehouse logical model and staging design. Keep the three source datasets as separate fact-like record sets; define dimensions and relationships only where the source supports them. Load raw records without deduplication or person-level joins, then reconcile selected aggregate counts against OPM Table Builder.
