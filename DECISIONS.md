# Project Decisions

This document records the technical design choices, data-handling rules and analytical decisions for the Dubai real-estate analytics project.

Decisions may be updated as the project develops. Any changes to data-cleaning or analytical rules must be documented with their reasons and the number of affected records.

## 1. Database Design

**Decision:** Use PostgreSQL as the primary database.

**Reason:**

- PostgreSQL is free and open-source.
- It supports analytical SQL features such as Common Table Expressions (CTEs), window functions and aggregations.
- Its `COPY` command supports efficient loading of large CSV datasets.
- It is widely used for database management and analytics.
- SQL skills developed with PostgreSQL are transferable to other relational databases, including MySQL and SQL Server, although some syntax differs.

## 2. Data Layer Architecture

**Decision:** Separate the database into three schemas.

| Schema | Purpose |
|---|---|
| `raw` | Stores imported source data without cleaning transformations |
| `clean` | Stores cleaned, validated and typed datasets |
| `analysis` | Stores analytical queries, views and business outputs |

**Reason:** Separating these layers makes the project easier to maintain, understand, validate and extend.

## 3. Raw Data Preservation

**Decision:** Preserve the original imported data in the `raw` schema without applying cleaning transformations.

**Reason:** Preserving source values allows future validation, comparison and reproducibility.

Raw records must not be deleted simply because they appear duplicated, incomplete or unusual. Any exclusions or transformations must be applied in the clean layer and documented.

## 4. Raw Data Column Types

**Decision:** Initially store source CSV columns as PostgreSQL `TEXT`.

**Reason:** This avoids premature data conversion and preserves the imported source values. Appropriate data types will be applied in the clean layer after profiling and validation.

## 5. Column Naming Convention

**Decision:** Convert source column names into lowercase `snake_case`.

**Reason:** Consistent naming makes SQL queries easier to read and maintain.

The loader also checks for duplicate column names after normalization.

## 6. Row Identification

**Decision:** Add an automatically generated `row_id` primary key to each raw table.

**Reason:** This provides a unique identifier for individual imported records without assuming that source transaction or project identifiers are unique.

The `row_id` will also help trace records between raw and clean tables.

## 7. Data Loading and Verification

**Decision:** Use Python with Psycopg to load CSV files into PostgreSQL using the `COPY` operation.

**Reason:** This provides an efficient way to load larger CSV datasets.

The loading process:

- Counts source CSV records independently.
- Compares source record counts with database table counts.
- Generates SHA256 fingerprints for source files.
- Records loading information in `raw.load_log`.
- Prevents accidental duplicate loading when target tables already exist.

### Verified raw table counts

| Dataset | Raw table | Verified rows |
|---|---|---:|
| Transactions | `raw.sales_raw` | 145,209 |
| Rents | `raw.rents_raw` | 207,339 |
| Projects snapshot | `raw.projects_snapshot_raw` | 3,474 |
| Projects portal | `raw.projects_portal_raw` | 363 |

The raw table counts and source file fingerprints were verified. The original CSV files remain unchanged.

## 8. Project Dataset Separation

**Decision:** Keep the two project datasets in separate raw tables:

- `raw.projects_snapshot_raw`
- `raw.projects_portal_raw`

**Reason:** They originate from different source files and dates. Keeping them separate avoids assuming that their structures, reporting dates or contents are identical.

Their suitability for joining or combining will be examined during profiling and cleaning.

## 9. Data Cleaning Strategy

**Decision:** Perform cleaning and type conversion in the `clean` schema rather than modifying raw tables.

**Reason:** This preserves the imported source data and makes transformations easier to validate.

Every important cleaning rule must record:

- The reason for the rule.
- The number of records affected.
- How the records are handled.
- Any remaining limitations.

The clean tables must reconcile with their corresponding raw tables. Retained records plus excluded records must account for the original raw record count.

## 10. Sales Data - Profiling Results and Decisions

### 10.1 Dataset scope

**Verified results:**

- Raw sales records: 145,209.
- All 145,209 records have `group_en = 'Sales'`.
- There are 15 distinct transaction procedure categories.
- Off-plan records: 96,761 (66.64%).
- Ready records: 48,448 (33.36%).
- Transaction dates range from 1 January 2026 to 28 November 2026.

The monthly transaction counts reconcile to the total of 145,209 records.

**Provisional analytical scope:**

- `Sell - Pre registration`: main off-plan candidate.
- `Sale`: main ready-property candidate.
- `Delayed Sell`: analyse separately.
- `Sale On Payment Plan`: analyse separately.
- Other procedures require further evaluation before inclusion.

The procedure labels and `is_offplan_en` values will be retained in the clean layer. No final procedure filter has been approved.

### 10.2 Duplicate transaction numbers

**Verified results:**

- Total raw records: 145,209.
- Distinct transaction numbers: 145,183.
- Repeated transaction numbers: 26.
- Records belonging to repeated pairs: 52.
- Excess occurrences: 26.

Inspection found that the repeated records share the same core transaction information but differ in proximity fields:

- 25 pairs differ in `nearest_metro_en`.
- 1 pair differs in `nearest_mall_en`.

These are not exact duplicate rows.

**Decision:**

Preserve all 145,209 records in the raw table.

In the clean layer, add a duplicate transaction flag so that repeated transaction numbers can be investigated separately.

Do not automatically delete one record from each pair. Any future deduplication rule must be justified and its effect on analytical results measured.

### 10.3 Area selection for price-per-square-metre calculations

The two available fields are:

- `actual_area`
- `procedure_area`

**Verified flat-record checks:**

- Total flat records: 112,776.
- Flats with missing or invalid `actual_area`: 0.
- Flats with missing or invalid `procedure_area`: 2.
- Flats with both fields available: 112,774.
- Records where the two fields differ: 5,870.

The differences are concentrated mainly in:

- `Sell - Pre registration`: 5,339 records.
- `Sale`: 475 records.
- `Delayed Sell`: 34 records.
- `Sell Development`: 19 records.
- `Development Registration`: 2 records.
- `Lease to Own Registration Pre-Registration`: 1 record.

Some individual records have very large differences. The two Silicon Oasis `Development Registration` records have differences of 4,573.31 sq.m and 4,500.66 sq.m.

**Provisional decision:**

Retain both area fields in the clean table.

Use `actual_area` as the provisional denominator for price-per-square-metre calculations because it is available for all flat records.

This choice is subject to verification of the source definitions. Add an area discrepancy flag where the two fields differ. Do not delete records solely because the area fields disagree.

The calculation is:

`price_per_sqm = trans_value / actual_area`

Only positive numeric transaction values and positive numeric actual areas are eligible for this calculation.

### 10.4 Outlier handling

The proposed review thresholds remain:

- Below AED 2,000 per sq.m.
- Above AED 100,000 per sq.m.

These thresholds are not yet approved as final rules.

Unusual observations must be flagged for investigation rather than automatically removed.

For example, transaction `11-31149-2026` in Dubai Marina has a transaction value of AED 919,789,428 and an actual area of 70.74 sq.m. Its implied price per sq.m is approximately AED 13 million.

This record requires investigation. It is not confirmed to be a data-entry error.

The two Silicon Oasis `Development Registration` transactions, each with a transaction value of AED 100 million, also require investigation.

Any final outlier rule must document the number of affected records and include sensitivity analysis.

### 10.5 Missing, blank and invalid values

Explicit checks have been completed for the following fields:


| Field | SQL NULL | Blank | Invalid |
|---|---:|---:|---:|
| `actual_area` | 0 | 0 | 0 |
| `procedure_area` | 0 | 2 | 0 |
| `trans_value` | 0 | 0 | 0 |
| `is_offplan_en` | 0 | 0 | 0 |
| `rooms_en` | 0 | 12,029 | Not applicable |
| `project_en` | 0 | 11,239 | Not applicable |


The two blank `procedure_area` records are:

- Row ID 112649 — transaction `11-2671-2026`, THE GREENS.
- Row ID 116984 — transaction `11-30754-2026`, BURJ KHALIFA.

No zero or negative values were found in the tested numeric fields:

- `trans_value`
- `actual_area`
- `procedure_area`

Blank values must not be silently converted to zero.

Missing `rooms_en` and `project_en` values must be retained and handled according to the requirements of each analysis.

### 10.6 Usage field

**Verified results:**

- `usage_en` exists but is blank in all 145,209 records.
- The supplied sales CSV does not contain a `usage_ar` column.

**Decision:**

Do not use `usage_en` as an analytical variable unless a reliable alternative source becomes available.

Do not document `usage_ar` as a missing or blank field.

### 10.7 Property type scope

The dataset contains 112,776 flat records and 11,229 `Building — Villa` records.

The main residential analysis will focus on flats. Villas may be analysed separately after checking the valid sample size and data quality.

Other property categories, including offices, shops and hotel apartments, may be considered separately if they support meaningful comparisons.

Property type and subtype must be retained in the clean table.

### 10.8 Delayed Sell procedure

**Verified results:**

- Total `Delayed Sell` records: 10,609.
- Flat records: 3,237.
- Building Villa records: 463.
- Land Residential records: 2,005.
- Land Commercial records: 1,777.
- Land records with blank subtype: 1,343.

`Delayed Sell` includes several property types and is not limited to residential flats.

**Decision:**

Keep `Delayed Sell` separate from ordinary `Sale` for the initial analysis.

For flat price comparisons, examine its 3,237 flat records separately. Do not automatically combine it with `Sale`.

### 10.9 Ready-flat procedure comparison

An exploratory comparison was performed using positive numeric `trans_value` and `actual_area` for flat records.

| Procedure | Records | Median price per sq.m (AED) |
|---|---:|---:|
| `Delayed Sell` | 3,237 | 18,038.33 |
| `Sale` | 24,718 | 14,844.40 |
| `Sale On Payment Plan` | 283 | 12,916.68 |

These are unadjusted raw-data medians.

They are not final market findings and do not establish that the procedure itself causes a price difference. Community, project, property size, transaction mix, duplicate handling and outliers may influence the results.

**Decision:**

Use `Sale` as the main ready-flat candidate. Analyse `Delayed Sell` and `Sale On Payment Plan` separately as sensitivity comparisons.

Do not combine these procedures into a single ready category without further justification.

### 10.10 Monthly transaction counts

The monthly counts have been reconciled against the original project handoff.

| Month | Records |
|---|---:|
| January 2026 | 17,400 |
| February 2026 | 17,015 |
| March 2026 | 13,478 |
| April 2026 | 14,022 |
| May 2026 | 10,266 |
| June 2026 | 13,915 |
| July 2026 | 14,128 |
| August 2026 | 11,841 |
| September 2026 | 11,184 |
| October 2026 | 11,902 |
| November 2026 | 10,058 |
| **Total** | **145,209** |

November is a partial month because the dataset ends on 28 November 2026.

Monthly off-plan and ready counts also reconcile to their respective totals.

### 10.11 Community-level comparison limitations

An initial exploratory comparison was performed using `Sale` and `Sell - Pre registration` flat records, with positive numeric transaction values and actual areas.

The query produced 29 matching area categories using a minimum of 100 records in each group.

These results are exploratory only.

Limitations include:

- The final procedure scope is not approved.
- The area definition requires source verification.
- Duplicate and outlier handling rules are not final.
- `area_en` may represent administrative areas rather than commonly recognised communities.
- Ready and off-plan records may have different project and building compositions.
- Community and project matching rules have not been finalised.

No final off-plan price premium or community-level market conclusion has been approved.

### 10.12 Sales cleaning status

The raw sales table remains unchanged.

Before creating `clean.sales`, the following must be completed:

- Confirm the analytical procedure scope.
- Verify the meaning of the area fields where possible.
- Finalise the duplicate flag and handling approach.
- Define and test outlier flags.
- Define the typed clean-table columns.
- Document retained, excluded and flagged record counts.
- Validate that clean records reconcile to all 145,209 raw records.

No sales records will be removed from the raw layer.

## 11. Rental Data - Planned Cleaning Rules

The rental dataset will be profiled before building the clean rental table.

The original analysis plan proposes:

- Focus on single-property rental contracts.
- Require valid positive property areas.
- Use `ANNUAL_AMOUNT` for gross rental calculations, after verifying its meaning and completeness.
- Examine duplicate rental records and compare results with and without duplicate handling.
- Examine the registration-date range and select an appropriate analysis period.
- Record the number of retained, excluded and flagged records.

Rental cleaning rules are not final until profiling and validation are complete.

Gross rental yield will be treated as an estimate based on aggregated rental and sales values, not as the actual yield of an individual property.

## 12. Project Data - Planned Cleaning Rules

The project snapshot and portal datasets will be profiled separately.

For the project snapshot, the analysis will examine:

- Project status.
- Project start and end dates.
- Actual completion dates.
- Percentage completed.
- Zoning authority and master developer information.
- English and Arabic project and developer names.

The snapshot will be the primary source for project delivery-status analysis, subject to validation.

The portal dataset will be assessed separately for its structure and suitability for supplementary analysis.

Sensitive fields, including escrow account numbers and broker or developer contact details, must not be included in published analytical outputs.

Escrow-related fields may be excluded from the clean or published layer where they are not needed for analysis.

## 13. Crosswalks and Join Validation

**Decision:** Validate joins before using combined datasets for business analysis.

Potential matching fields include:

- Area or community names.
- Master project names.
- Normalised project names.
- Project numbers, where applicable.

For each important join, record:

- Number of matched records.
- Number of unmatched records.
- Number of duplicate matches created.
- Join coverage percentage.
- Known limitations.

A join must not be treated as reliable simply because it returns matching rows.

Community-level and project-level analysis must clearly state the matching method and its limitations.

## 14. Analytical Layer

**Decision:** Keep business analysis queries and analytical outputs in the `analysis` schema.

**Reason:** This separates business questions and analytical results from source data and cleaning operations.

The planned business questions are:

1. Compare off-plan and ready property prices per square metre by community and property type.
2. Analyse monthly sales volume during 2026 for off-plan and ready properties.
3. Estimate gross rental yield for ready flats by building or project, aggregated to community.
4. Analyse finished-project completion delays and active-project overdue status.
5. Identify communities combining high off-plan sales activity with a high share of overdue active projects.

These questions are provisional and depend on successful data cleaning and join validation.

## 15. Reproducibility and Documentation

**Decision:** Save important SQL queries, cleaning rules, validation results and analytical findings in the project repository.

**Reason:** This makes the work reproducible and allows results to be reviewed independently.

The project will maintain:

- SQL scripts for profiling, cleaning and analysis.
- A data-quality and verification log.
- A record of project decisions.
- Documentation of source datasets and limitations.
- Git commits describing meaningful project changes.

## 16. Excel Analysis and Reconciliation

**Decision:** Rebuild key SQL analysis results in Excel after the SQL analysis phase.

Planned tools and features:

- Power Query for importing and transforming SQL results.
- PivotTables and slicers for interactive analysis.
- XLOOKUP for mapping and matching.
- A one-page dashboard.
- A reconciliation sheet comparing Excel totals with SQL results.

**Exit condition:** Key Excel totals must reconcile with the corresponding SQL results.

## 17. Future AI Text-to-SQL Project

**Decision:** Treat the AI text-to-SQL assistant as a separate future project.

It will begin only after the SQL and Excel analytics project is completed.

The proposed scope includes a question evaluation set, read-only SQL guardrails, query logging, FastAPI and Docker.

## Document Status

**Status:** Initial technical decisions and proposed data-handling rules recorded.

Some sales, rental, project-cleaning and analytical decisions remain provisional. They must be finalised using profiling results and documented evidence before the corresponding clean tables and final business analysis are approved.
