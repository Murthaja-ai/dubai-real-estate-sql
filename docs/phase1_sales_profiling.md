# Phase 1 — Sales Data Profiling

## 1. Dataset Overview

**Source file:** `transactions-2026-11-29.csv`

**Raw table:** `raw.sales_raw`

| Item | Value |
|---|---:|
| Source records | 145,209 |
| Source columns | 22 |
| Database columns, including `row_id` | 23 |
| Distinct transaction numbers | 145,183 |
| Minimum transaction date | 2026-01-01 |
| Maximum transaction date | 2026-11-28 |

The original source data is preserved in the `raw` schema. No cleaning or deletion has been applied to the raw sales table.

The raw table contains transaction details such as transaction number, date, procedure, off-plan status, property type, transaction value, area, rooms, project and location information.

### Important source columns

- `transaction_number`
- `instance_date`
- `group_en`
- `procedure_en`
- `is_offplan_en`
- `is_free_hold_en`
- `usage_en`
- `area_en`
- `prop_type_en`
- `prop_sb_type_en`
- `trans_value`
- `procedure_area`
- `actual_area`
- `rooms_en`
- `nearest_metro_en`
- `nearest_mall_en`
- `master_project_en`
- `project_en`

## 2. Column and Missing-Value Checks

### Usage field

- `usage_en` exists in the source dataset but is blank in all 145,209 records.
- The supplied sales CSV does not contain a `usage_ar` column.

The `usage_en` field will not be used as an analytical variable unless a reliable alternative source becomes available.

### Important missing-value checks

Explicit checks were completed for SQL `NULL`, blank and invalid values.

| Field | SQL NULL | Blank | Invalid |
|---|---:|---:|---:|
| `actual_area` | 0 | 0 | 0 |
| `procedure_area` | 0 | 2 | 0 |
| `is_offplan_en` | 0 | 0 | 0 |
| `rooms_en` | 0 | 12,029 | Not applicable |
| `project_en` | 0 | 11,239 | Not applicable |

The two blank `procedure_area` records are:

| Row ID | Transaction number | Date | Area |
|---:|---|---|---|
| 112649 | 11-2671-2026 | 2026-01-20 | THE GREENS |
| 116984 | 11-30754-2026 | 2026-10-07 | BURJ KHALIFA |

No zero or negative values were found in the tested fields:

- `trans_value`
- `actual_area`
- `procedure_area`

**Interpretation:**

- Blank values must not automatically be converted to zero.
- Missing `rooms_en` and `project_en` values will be retained.
- The missing-value treatment will depend on the requirements of each analysis.
- The raw records will remain unchanged.

## 3. Duplicate Transaction Numbers

The raw sales table contains:

- 145,209 total records.
- 145,183 distinct transaction numbers.
- 26 transaction numbers appearing twice each.
- 52 records belonging to these repeated transaction-number pairs.
- 26 excess occurrences when counting distinct transaction numbers.

### Detailed duplicate transaction inspection

The repeated records share the same transaction number, transaction date and time, transaction value, property details, area values and other displayed transaction information.

However, the proximity fields differ:

- `nearest_metro_en` differs in 25 of the 26 pairs.
- `nearest_mall_en` differs in 1 pair (`11-3543-2026`).
- No differences were observed in the other displayed transaction details.

These records are not exact duplicates.

**Cleaning approach:**

- Preserve all raw records.
- A duplicate transaction flag may be added in the clean layer.
- Do not automatically delete repeated transaction numbers.
- No row-removal or deduplication rule has been approved.

Any future deduplication approach must be justified and its impact on analytical results measured.

## 4. Transaction Dates

The transaction date checks found:

| Check | Result |
|---|---|
| Minimum date | 2026-01-01 |
| Maximum date | 2026-11-28 |
| Distinct transaction dates | 331 |
| Missing or unexpected date-format values in the initial check | 0 |

The dataset covers January to November 2026.

November is a partial month because the latest transaction date in the supplied data is 28 November 2026.

### Monthly transaction count reconciliation

The monthly transaction counts have been checked and reconcile to the original handoff figures.

| Month | Total transactions |
|---|---:|
| 2026-01 | 17,400 |
| 2026-02 | 17,015 |
| 2026-03 | 13,478 |
| 2026-04 | 14,022 |
| 2026-05 | 10,266 |
| 2026-06 | 13,915 |
| 2026-07 | 14,128 |
| 2026-08 | 11,841 |
| 2026-09 | 11,184 |
| 2026-10 | 11,902 |
| 2026-11 | 10,058 |
| **Total** | **145,209** |

The monthly counts reconcile to the complete raw sales table.

## 5. Numeric Field Profiling

The following fields are stored as `TEXT` in the raw table:

- `trans_value`
- `actual_area`
- `procedure_area`

Explicit validation was performed to identify blank, invalid, zero and negative values.

### Initial numeric distributions

| Metric | Minimum | Maximum | Average |
|---|---:|---:|---:|
| Transaction value (AED) | 163.35 | 3,130,254,657.13 | 3,057,969.08 |
| Actual area | 6.55 | 1,201,279.59 | 225.11 |
| Procedure area | 0.75 | 1,201,279.59 | 219.29 |

The unusually high maximum values require investigation.

They must not automatically be treated as errors or removed from the dataset.

### Numeric validation results

- No invalid populated numeric values were identified in `trans_value`.
- No invalid populated numeric values were identified in `actual_area`.
- The two invalid `procedure_area` values are blank strings.
- No zero or negative values were found in the three tested numeric fields.

The raw values will be preserved. Numeric conversion and validation will be handled in the clean layer.

## 6. Unusual Transaction Records

Some transaction records have unusual values and require further investigation.

They should be flagged for review rather than automatically deleted.

### 6.1 Dubai Marina

**Transaction number:** `11-31149-2026`

| Field | Value |
|---|---|
| Date | 2026-10-12 |
| Procedure | Sale |
| Property status | Ready |
| Area | DUBAI MARINA |
| Property type | Unit |
| Property subtype | Flat |
| Transaction value | AED 919,789,428 |
| Actual area | 70.74 |
| Rooms | 1 B/R |

The implied price per square metre is approximately AED 13 million.

This is an unusually high value and must be investigated. It is not confirmed to be a data-entry error.

The earlier claim that AED 55,323 was the second-highest Dubai Marina price per square metre was not established by the available query. It must not be presented as a verified finding.

### 6.2 Silicon Oasis

Two unusual records were identified:

- Transaction `133-228-2026`
- Transaction `133-278-2026`

Both have:

- Procedure: `Development Registration`
- Area: `SILICON OASIS`
- Property type: `Unit`
- Property subtype: `Flat`
- Transaction value: AED 100 million
- Procedure area: 4,618.60 sq.m

Their area values are:

| Transaction number | Actual area | Procedure area |
|---|---:|---:|
| 133-228-2026 | 45.29 | 4,618.60 |
| 133-278-2026 | 117.94 | 4,618.60 |

These records require investigation.

They are not ordinary `Sale` procedure records and should not be treated as normal resale transactions.

## 7. Transaction Procedure Distribution

The source contains 15 procedure categories.

### 7.1 Off-plan procedure categories

| Procedure | Records |
|---|---:|
| Sell - Pre registration | 94,585 |
| Development Registration Pre-Registration | 2,138 |
| Sell Development - Pre Registration | 35 |
| Lease to Own Registration Pre-Registration | 3 |
| **Total** | **96,761** |

### 7.2 Ready procedure categories

| Procedure | Records |
|---|---:|
| Sale | 35,557 |
| Delayed Sell | 10,609 |
| Sell Development | 935 |
| Lease to Own Registration | 539 |
| Development Registration | 345 |
| Sale On Payment Plan | 322 |
| Delayed Development | 75 |
| Delayed Sell Lease to Own Registration | 53 |
| Adding Land By Sell | 7 |
| Delayed Sell Development | 4 |
| Lease to Own on Development Registration | 2 |
| **Total** | **48,448** |

The procedure counts reconcile to the raw sales total of 145,209.

### 7.3 Off-plan and ready distribution

| Status | Records | Percentage |
|---|---:|---:|
| Off-plan | 96,761 | 66.64% |
| Ready | 48,448 | 33.36% |
| **Total** | **145,209** | **100%** |

These percentages represent transaction counts, not transaction-value market shares.

### 7.4 Monthly off-plan and ready transaction counts

| Month | Off-plan | Ready | Total |
|---|---:|---:|---:|
| 2026-01 | 11,189 | 6,211 | 17,400 |
| 2026-02 | 10,562 | 6,453 | 17,015 |
| 2026-03 | 9,464 | 4,014 | 13,478 |
| 2026-04 | 10,225 | 3,797 | 14,022 |
| 2026-05 | 7,419 | 2,847 | 10,266 |
| 2026-06 | 10,084 | 3,831 | 13,915 |
| 2026-07 | 9,758 | 4,370 | 14,128 |
| 2026-08 | 8,078 | 3,763 | 11,841 |
| 2026-09 | 7,364 | 3,820 | 11,184 |
| 2026-10 | 6,848 | 5,054 | 11,902 |
| 2026-11 | 5,770 | 4,288 | 10,058 |
| **Total** | **96,761** | **48,448** | **145,209** |

November is a partial month.

### 7.5 Procedure scope

The original project plan identified the following procedures as candidates:

| Procedure | Initial role |
|---|---|
| `Sell - Pre registration` | Main off-plan candidate |
| `Sale` | Main ready-property candidate |
| `Delayed Sell` | Separate ready-property analysis |
| `Sale On Payment Plan` | Separate ready-property analysis |

The other procedures require further investigation before deciding whether they belong in the main comparison.

No final procedure filter has been approved.

### 7.6 Delayed Sell property-type inspection

The `Delayed Sell` category contains 10,609 records.

| Property type | Subtype | Records |
|---|---|---:|
| Unit | Flat | 3,237 |
| Land | Residential | 2,005 |
| Land | Commercial | 1,777 |
| Land | Blank subtype | 1,343 |
| Land | General Use | 690 |
| Building | Villa | 463 |
| Unit | Hotel Rooms | 336 |
| Land | Land | 147 |
| Land | Commercial / Offices / Residential | 139 |
| Land | Airport | 138 |
| Land | Residential / Villas | 136 |
| Unit | Shop | 68 |
| Unit | Hotel Apartment | 52 |
| Land | Residential Flats | 35 |
| Land | Villa | 33 |
| Unit | Office | 4 |
| Land | Sports Club | 3 |
| Land | Residential / Residential Villa | 2 |
| Land | Residential / Attached Villas | 1 |
| **Total** | | **10,609** |

The 3,237 flat records represent approximately 30.51% of all `Delayed Sell` records.

**Interpretation:**

`Delayed Sell` is not limited to residential flats. It contains several property types and land categories.

It should be analysed separately rather than automatically combined with ordinary `Sale` records.

### 7.7 Exploratory ready-flat procedure comparison

A median price-per-square-metre comparison was performed for flat records using positive numeric `trans_value` and `actual_area`.

| Procedure | Records | Median price per sq.m (AED) |
|---|---:|---:|
| Delayed Sell | 3,237 | 18,038.33 |
| Sale | 24,718 | 14,844.40 |
| Sale On Payment Plan | 283 | 12,916.68 |

The `Delayed Sell` median is approximately 21.5% higher than the `Sale` median.

The `Sale On Payment Plan` median is approximately 13.0% lower than the `Sale` median.

**Important limitation:**

These are exploratory raw-data medians. They are not adjusted for community, project, property size, duplicate handling or outliers. They do not establish that the procedure itself causes a price difference.

**Provisional approach:**

- Use `Sale` as the main ready-property candidate.
- Keep `Delayed Sell` separate.
- Keep `Sale On Payment Plan` separate.
- Use the other procedures only after further investigation.
- Test the impact of alternative procedure selections during sensitivity analysis.

## 8. Property Type and Subtype

The source contains different property types and subtypes.

The main property categories include flats, villas, offices, hotel apartments, shops, hotel rooms and different land categories.

### 8.1 Main property categories in the complete dataset

| Property type | Property subtype | Records |
|---|---|---:|
| Unit | Flat | 112,776 |
| Building | Villa | 11,229 |
| Land | Residential | 4,875 |
| Unit | Office | 4,671 |
| Land | Commercial | 3,420 |
| Unit | Hotel Apartment | 2,174 |
| Land | Blank subtype | 1,647 |
| Unit | Shop | 1,415 |
| Unit | Hotel Rooms | 892 |
| Land | General Use | 730 |
| Land | Land | 252 |
| Land | Airport | 170 |
| Land | Industrial | 164 |
| Land | Residential / Villas | 151 |
| Land | Commercial / Offices / Residential | 140 |
| Land | Villa | 124 |
| Land | Residential Flats | 118 |
| Land | Residential / Attached Villas | 62 |
| Land | Government Housing | 56 |
| Land | Labor Camp | 54 |
| Land | Unit | 20 |
| Land | Sports Club | 12 |
| Land | Agricultural | 11 |
| Unit | Show Rooms | 7 |
| Unit | Warehouse | 6 |
| Land | Shop | 6 |
| Unit | Stacked Townhouses | 6 |
| Unit | Workshop | 4 |
| Land | Residential / Residential Villa | 4 |
| Land | Warehouse | 4 |
| Land | School | 3 |
| Building | Building | 3 |
| Unit | Gymnasium | 1 |
| Land | Shopping Mall | 1 |
| Land | Clinic | 1 |
| **Total** | | **145,209** |

### 8.2 Main residential categories

Flats and villas together account for 124,005 records, approximately 85.40% of the complete dataset.

| Property category | Records | Percentage of total |
|---|---:|---:|
| Unit — Flat | 112,776 | 77.66% |
| Building — Villa | 11,229 | 7.73% |
| **Combined** | **124,005** | **85.40%** |

Flats are the largest property category in the dataset.

**Provisional analytical approach:**

- Use flats as the primary property category for the first comparison.
- Analyse villas separately if the available sample sizes are adequate.
- Do not combine different property types without a clear analytical reason.
- Other property categories may be considered as additional analysis.

### 8.3 Main procedure comparison

The initial comparison of the two main candidate procedures identified the following categories:

| Property category | Ready Sale | Off-plan Sell - Pre registration |
|---|---:|---:|
| Unit — Flat | 24,718 | 81,885 |
| Building — Villa | 2,605 | 7,198 |
| Unit — Office | 1,542 | 3,005 |
| Unit — Hotel Apartment | 806 | 1,309 |
| Unit — Shop | 475 | 837 |
| Unit — Hotel Rooms | 210 | 346 |
| Unit — Show Rooms | 2 | 5 |

These counts are based only on `Sale` and `Sell - Pre registration`. They do not represent the final transaction scope.

## 9. Area Comparison and Price-per-Square-Metre

The raw sales dataset contains two area fields:

- `actual_area`
- `procedure_area`

Both fields are stored as text in the raw table.

Their source definitions have not yet been verified.

### 9.1 Area availability and differences for flats

| Procedure | Flat records | Missing/invalid actual area | Missing/invalid procedure area | Both available | Areas differ |
|---|---:|---:|---:|---:|---:|
| Sell - Pre registration | 81,885 | 0 | 0 | 81,885 | 5,339 |
| Sale | 24,718 | 0 | 2 | 24,716 | 475 |
| Delayed Sell | 3,237 | 0 | 0 | 3,237 | 34 |
| Development Registration Pre-Registration | 1,330 | 0 | 0 | 1,330 | 0 |
| Sell Development | 636 | 0 | 0 | 636 | 19 |
| Lease to Own Registration | 355 | 0 | 0 | 355 | 0 |
| Sale On Payment Plan | 283 | 0 | 0 | 283 | 0 |
| Development Registration | 190 | 0 | 0 | 190 | 2 |
| Delayed Development | 75 | 0 | 0 | 75 | 0 |
| Delayed Sell Lease to Own Registration | 36 | 0 | 0 | 36 | 0 |
| Sell Development - Pre Registration | 23 | 0 | 0 | 23 | 0 |
| Delayed Sell Development | 4 | 0 | 0 | 4 | 0 |
| Lease to Own Registration Pre-Registration | 2 | 0 | 0 | 2 | 1 |
| Lease to Own on Development Registration | 2 | 0 | 0 | 2 | 0 |

A total of 5,870 flat records have different values in `actual_area` and `procedure_area`.

### 9.2 Magnitude of area differences

The average and maximum absolute differences for selected procedures are shown below.

**Note:** The average absolute difference is calculated across all comparable records, including records where the two area values are equal. The maximum absolute difference is also calculated across all comparable records.

| Procedure | Comparable records | Different records | Average absolute difference | Maximum absolute difference |
|---|---:|---:|---:|---:|
| Sell - Pre registration | 81,885 | 5,339 | 0.18 | 353.19 |
| Sale | 24,716 | 475 | 0.78 | 360.60 |
| Delayed Sell | 3,237 | 34 | 0.57 | 145.02 |
| Sell Development | 636 | 19 | 1.40 | 121.15 |
| Development Registration | 190 | 2 | 47.76 | 4,573.31 |
| Lease to Own Registration Pre-Registration | 2 | 1 | 0.02 | 0.03 |

For the remaining listed procedures, the compared area values were equal.

### 9.3 Inspection of large area differences

The largest differences include:

| Transaction | Procedure | Area | Actual area | Procedure area |
|---|---|---|---:|---:|
| 133-228-2026 | Development Registration | SILICON OASIS | 45.29 | 4,618.60 |
| 133-278-2026 | Development Registration | SILICON OASIS | 117.94 | 4,618.60 |
| 11-36284-2026 | Sale | DUBAI MARINA | 360.60 | 721.20 |
| Other inspected records | Sale / Sell - Pre registration | Various | Values differ | Values differ |

Other inspected records showed substantial differences, including cases where one area value was approximately twice the other.

These differences may be related to the way the source records the two area fields. However, the source definitions have not been verified.

Therefore, the differences must not automatically be treated as data-entry errors.

### 9.4 Provisional area approach

For the initial price-per-square-metre analysis:

- Keep both `actual_area` and `procedure_area` in the clean table.
- Use `actual_area` as the provisional denominator.
- Add a flag identifying records where the two fields differ.
- Do not delete records based only on area differences.
- Use positive numeric values for price-per-square-metre calculations.
- Verify the source definitions before finalising the analytical methodology.

The provisional calculation is:

`price_per_sqm = trans_value / actual_area`

This is a provisional analytical decision, not a verified statement about the official meaning of the area fields.

## 10. Exploratory Community Comparison

An initial exploratory comparison was performed using:

- `procedure_en` equal to `Sale` or `Sell - Pre registration`.
- `prop_type_en = 'Unit'`.
- `prop_sb_type_en = 'Flat'`.
- Positive numeric `actual_area` and `trans_value`.
- Median price per square metre.
- At least 100 records in each group for a community or area category.

The initial query produced 29 matching area categories.

**Important: These results are exploratory raw-data comparisons, not final market findings.**

### Limitations

- No approved outlier rule.
- No approved duplicate-handling rule.
- No final transaction procedure scope.
- `actual_area` is only a provisional denominator.
- The source definitions of the two area fields have not been verified.
- `area_en` may represent administrative zones rather than commonly recognised communities.
- Ready and off-plan properties may have different building and project compositions.
- Some areas have limited off-plan sample sizes.
- Project concentration may influence community-level comparisons.
- The comparison has not controlled for property characteristics or project mix.

The earlier observation that the off-plan median was higher in all 29 categories must not be presented as a verified off-plan premium, a final business finding or a CV achievement.

The community comparison must be revisited after finalising the cleaning rules and community mapping.

## 11. Profiling Work Completed and Remaining

### 11.1 Completed profiling checks

The following sales profiling tasks have been completed:

1. Verified the sales dataset contains 145,209 records.
2. Checked the transaction date range and date format.
3. Checked `group_en` distribution.
4. Profiled transaction procedures and off-plan/ready status.
5. Checked explicit SQL `NULL`, blank and invalid values in selected fields.
6. Checked zero and negative values in the tested numeric fields.
7. Reconciled monthly transaction counts to 145,209.
8. Checked monthly off-plan and ready transaction counts.
9. Identified and inspected repeated transaction numbers.
10. Profiled property types and subtypes.
11. Examined flat counts by procedure.
12. Compared `actual_area` and `procedure_area` for flat records by procedure.
13. Inspected large area differences.
14. Examined `Delayed Sell` property types and subtypes.
15. Compared exploratory median prices per square metre for `Sale`, `Delayed Sell` and `Sale On Payment Plan`.
16. Documented unusual Dubai Marina and Silicon Oasis records.
17. Confirmed `usage_en` is blank in all records and that `usage_ar` is not present in the supplied CSV.
18. Documented the limitations of the initial community comparison.

The profiling queries are documented in:

`sql/01_profile_sales.sql`

### 11.2 Remaining work

The following tasks are still required before the clean sales table can be finalised:

1. Finalise the analytical procedure scope.
2. Verify the source definitions of `actual_area` and `procedure_area`, if possible.
3. Approve the duplicate-handling approach. Do not remove records without justification.
4. Define and test outlier flags and sensitivity checks.
5. Decide how blank `rooms_en` and `project_en` values will be handled in each analysis.
6. Design the typed `clean.sales` table while preserving raw records.
7. Add appropriate data-quality flags, including duplicate and area-difference flags.
8. Reconcile the clean table to all 145,209 raw records.
9. Document cleaning rules and affected record counts in `DECISIONS.md`.

## 12. Current Status

**Status: Sales profiling substantially completed; cleaning decisions still in progress.**

The raw sales dataset has been profiled across transaction counts, procedures, dates, numeric fields, duplicates, missing values, area differences, property types and unusual records.

The main analytical choices are still provisional.

No final procedure filter, duplicate-removal rule or outlier-removal rule has been approved.

No cleaned sales table has been created.

The raw dataset remains unchanged.

The next stage is to finalise the remaining cleaning decisions and then design and validate `clean.sales`.