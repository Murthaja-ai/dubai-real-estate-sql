# Raw Data Verification Log

## 1. Project Information

**Project:** Dubai Real Estate Data Analysis
**Database:** `dubai_re`
**Platform:** PostgreSQL
**Verification Date:** 30 November 2026

## 2. Dataset Loading Summary

Four CSV datasets were loaded into the PostgreSQL `raw` schema using the Python script:

`scripts/00_load_raw.py`

| Dataset | Source CSV | Database Table | Columns | Expected Rows |
|---|---|---|---:|---:|
| Transactions | `transactions-2026-11-29.csv` | `raw.sales_raw` | 22 | 145,209 |
| Rents | `rents-2026-11-29.csv` | `raw.rents_raw` | 20 | 207,339 |
| Projects snapshot | `projects_2026-11-01_18-17-23_0001.csv` | `raw.projects_snapshot_raw` | 38 | 3,474 |
| Projects portal | `projects-2026-11-29.csv` | `raw.projects_portal_raw` | 22 | 363 |

**Total records: 356,385**

## 3. CSV-to-Database Row Count Verification

The source CSV record counts were independently calculated and compared with the corresponding PostgreSQL table counts.

| Dataset | CSV Record Count | PostgreSQL Record Count | Result |
|---|---:|---:|---|
| Transactions | 145,209 | 145,209 | PASS |
| Rents | 207,339 | 207,339 | PASS |
| Projects snapshot | 3,474 | 3,474 | PASS |
| Projects portal | 363 | 363 | PASS |

**Result:** All four datasets passed row count verification.

## 4. SHA256 File Fingerprints

SHA256 fingerprints were generated for the source CSV files during loading.

| Dataset | SHA256 |
|---|---|
| Transactions | `3b750890e3537f6de82d071c055a23ef18137f7644e163e05bd745844d16df0c` |
| Rents | `f471d7206c224d621d3cc73d199846108e23c5e594329be98075351005ff3d26` |
| Projects snapshot | `0dd88b35471a67a9bf61107fd50bc5c70dfc4398689fffaf50c7fc2a7d6a9be7` |
| Projects portal | `376add6e6fbbe61a8118b5c06393cee4ad8a5063dfd0b0fab3d8aac7e783bc82` |

These fingerprints can be used to identify changes in the source files.

## 5. Database Structure Verification

The following schemas were created and verified:

| Schema | Purpose | Status |
|---|---|---|
| `raw` | Original source data | Verified |
| `clean` | Cleaned and transformed data | Created |
| `analysis` | Analytical tables and views | Created |

The following tables were verified in the `raw` schema:

| Table |
|---|
| `raw.load_log` |
| `raw.sales_raw` |
| `raw.rents_raw` |
| `raw.projects_snapshot_raw` |
| `raw.projects_portal_raw` |

## 6. Raw Table Structure

The four raw dataset tables contain:

- A generated `row_id` column.
- Original source columns normalized to lowercase snake_case.
- Source data stored as TEXT.

The `raw.load_log` table stores:

- Load ID
- Table name
- Source filename
- Source row count
- Loaded row count
- SHA256 fingerprint
- Load timestamp

## 7. Verification Method

The verification process included:

1. Reading each source CSV file.
2. Independently counting CSV records.
3. Loading the data into the corresponding PostgreSQL table.
4. Counting the records in PostgreSQL.
5. Comparing the source and database record counts.
6. Generating SHA256 fingerprints.
7. Recording the loading information in `raw.load_log`.
8. Checking the database schemas and raw table structure.

## 8. Verification Result

The initial data loading and verification checks passed.

The following additional database checks were also completed:

| Verification Check | Result |
|---|---|
| Project status distribution | PASS – All six status counts matched the expected values. |
| Arabic project and developer names | PASS – Arabic text displayed correctly in the sampled records. |
| Rental registration date range | PASS – Minimum and maximum dates matched the expected values, with consistent date string lengths. |

**Overall result: PASSED**

All four source datasets were successfully loaded into PostgreSQL.

The independently calculated CSV record counts matched the database record counts for all four datasets.

The source file fingerprints and loading information were recorded in the database load log.

The additional project status, Arabic text display and rental registration date checks also passed.

## 9. Next Verification Activities

The following checks are planned for the data profiling and cleaning phase:

- Identify NULL values and empty strings.
- Investigate duplicate transaction numbers.
- Validate date and numeric fields.
- Check invalid and inconsistent categorical values.
- Examine possible relationships between sales, rental, and project datasets.
- Document cleaning rules and rejected records.
- Reconcile raw and cleaned record counts.

**Note:** The checks above are planned activities. They should not be interpreted as completed verification.