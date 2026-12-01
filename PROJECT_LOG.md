# Dubai Real Estate Data Analysis

## 1. Project Overview

**Project:** Dubai Real Estate Data Analysis
**Database:** PostgreSQL
**Database Management Tool:** DBeaver Community Edition
**Programming Language:** Python 3.13.2
**Operating System:** Windows
**Repository:** `Murthaja-ai/dubai-real-estate-sql`

### Objective

The objective of this project is to analyse Dubai's real estate market using SQL and Python.

The project uses property transaction records, rental records, and project development data to explore market trends, property prices, rental activity, and real estate development patterns.

The project follows a structured data workflow:

1. Data acquisition
2. Raw data storage
3. Data verification
4. Data cleaning and transformation
5. Exploratory data analysis
6. Business analysis using SQL
7. Insights and documentation

---

## 2. Technology Stack

| Technology | Purpose |
|---|---|
| PostgreSQL | Database management and SQL analysis |
| DBeaver Community Edition | Database interface |
| Python | Data loading and verification |
| psycopg | Python–PostgreSQL connection |
| VS Code | Code editing and project development |
| Git | Version control |
| GitHub | Project repository |

---

## 3. Project Structure

```text
dubai-real-estate-sql/
│
├── data/
│   └── raw/
│       ├── transactions-2026-11-29.csv
│       ├── rents-2026-11-29.csv
│       ├── projects_2026-11-01_18-17-23_0001.csv
│       └── projects-2026-11-29.csv
│
├── docs/
│   ├── data_sources.md
│   └── verification_log.md
│
├── scripts/
│   └── 00_load_raw.py
│
├── sql/
│   └── 00_setup.sql
│
├── DECISIONS.md
├── PROJECT_LOG.md
├── requirements.txt
└── .gitignore
```

The virtual environment `.venv` is used locally and is not intended to be committed to Git.

Raw CSV files are also excluded from version control.

---

## 4. Data Sources and Raw Datasets

Four CSV datasets have been acquired and loaded into PostgreSQL.

| Dataset | Source file | Database table | Columns | Rows |
|---|---|---|---:|---:|
| Transactions | `transactions-2026-11-29.csv` | `raw.sales_raw` | 22 | 145,209 |
| Rents | `rents-2026-11-29.csv` | `raw.rents_raw` | 20 | 207,339 |
| Projects snapshot | `projects_2026-11-01_18-17-23_0001.csv` | `raw.projects_snapshot_raw` | 38 | 3,474 |
| Projects portal | `projects-2026-11-29.csv` | `raw.projects_portal_raw` | 22 | 363 |


The two project datasets are stored separately because they represent different source files and reporting dates. They will not be combined without first examining their structure and meaning.

Further source information is documented in:

`docs/data_sources.md`

---

## 5. Database Structure

The PostgreSQL database is named:

`dubai_re`

Three schemas have been created:

| Schema | Purpose |
|---|---|
| `raw` | Stores the original source datasets |
| `clean` | Will contain cleaned and transformed datasets |
| `analysis` | Will contain analytical tables and views |

### Current raw tables

```text
raw.sales_raw
raw.rents_raw
raw.projects_snapshot_raw
raw.projects_portal_raw
raw.load_log
```

The four raw dataset tables contain:

- A generated `row_id` primary key.
- Original source columns converted to lowercase snake_case.
- Source data stored as TEXT to preserve the original values before cleaning.

The `raw.load_log` table records information about data loading, including source filename, row counts, SHA256 fingerprint, and load timestamp.

---

## 6. Raw Data Loading Process

The Python script responsible for loading the CSV files is:

`scripts/00_load_raw.py`

The script uses Python and psycopg to connect to PostgreSQL and load the source files.

### Main features

1. Connects to PostgreSQL using an interactive password prompt (`getpass`).
2. Reads the four CSV datasets.
3. Normalizes column names to lowercase snake_case.
4. Checks for duplicate column names after normalization.
5. Creates raw tables with a generated `row_id`.
6. Stores source columns as TEXT.
7. Uses PostgreSQL COPY through psycopg for data loading.
8. Counts source CSV records independently.
9. Compares CSV row counts with database row counts.
10. Generates SHA256 fingerprints for source files.
11. Records loading information in `raw.load_log`.
12. Prevents accidental duplicate loading when target tables already exist.

### Loading command

Run from the project root with the virtual environment activated:

```powershell
python scripts/00_load_raw.py
```

The loader intentionally prevents loading into existing target tables. Existing tables must be handled deliberately before a new load.

---

## 7. Data Verification

The four datasets were successfully loaded and verified on **30 November 2026**.

| Dataset | CSV rows | Database rows | Result |
|---|---:|---:|---|
| Transactions | 145,209 | 145,209 | Passed |
| Rents | 207,339 | 207,339 | Passed |
| Projects snapshot | 3,474 | 3,474 | Passed |
| Projects portal | 363 | 363 | Passed |

All four CSV row counts match their corresponding PostgreSQL table counts.

### SHA256 fingerprints

| Dataset | SHA256 |
|---|---|
| Transactions | `3b750890e3537f6de82d071c055a23ef18137f7644e163e05bd745844d16df0c` |
| Rents | `f471d7206c224d621d3cc73d199846108e23c5e594329be98075351005ff3d26` |
| Projects snapshot | `0dd88b35471a67a9bf61107fd50bc5c70dfc4398689fffaf50c7fc2a7d6a9be7` |
| Projects portal | `376add6e6fbbe61a8118b5c06393cee4ad8a5063dfd0b0fab3d8aac7e783bc82` |

Detailed verification information is available in:

`docs/verification_log.md`

---

## 8. Database Setup

The initial schema setup script is:

`sql/00_setup.sql`

It creates the three schemas if they do not already exist:

```sql
CREATE SCHEMA IF NOT EXISTS raw;
CREATE SCHEMA IF NOT EXISTS clean;
CREATE SCHEMA IF NOT EXISTS analysis;
```

The script also contains verification queries for checking the schemas and raw database tables.

The setup script has been executed successfully in the `dubai_re` database.

---

## 9. Project Design Decisions

Important technical decisions are documented in:

`DECISIONS.md`

Current decisions include:

- PostgreSQL is used as the primary database.
- Raw, clean, and analysis schemas are maintained separately.
- Original source datasets are preserved in the raw layer.
- Source columns are initially stored as TEXT.
- Column names are normalized to lowercase snake_case.
- A generated row identifier is added to raw tables.
- CSV loading uses PostgreSQL COPY.
- Row counts and file fingerprints are recorded for verification.
- Different project datasets remain separate until their structures are evaluated.

---

## 10. Data Quality and Profiling Observations

### Transactions

The sales dataset contains 145,209 records.

The following sales profiling checks have been completed:

- Confirmed 145,209 records and 145,183 distinct transaction numbers.
- Identified 26 repeated transaction-number pairs involving 52 records.
- Confirmed that the repeated records differ in proximity fields (`nearest_metro_en` or `nearest_mall_en`).
- Completed explicit SQL `NULL`, blank and invalid-value checks for selected fields.
- Confirmed that `usage_en` is blank in all 145,209 records. The supplied CSV does not contain `usage_ar`.
- Checked transaction date range and monthly transaction counts.
- Reconciled monthly transaction counts to 145,209.
- Checked zero and negative values in the tested numeric fields.
- Compared `actual_area` and `procedure_area` for flat records.
- Inspected unusual Dubai Marina and Silicon Oasis transactions.
- Examined procedure categories, property types and subtypes.
- Examined the `Delayed Sell` category and compared exploratory median prices for selected ready-flat procedures.

Important findings and limitations are documented in:

- `docs/phase1_sales_profiling.md`
- `DECISIONS.md`
- `sql/01_profile_sales.sql`

The raw sales table has not been modified. No final duplicate-removal or outlier-removal rule has been approved.

### Rental data

- The rental dataset contains 207,339 records.
- Registration dates range from 1 October 2026 to 28 November 2026.

These are initial observations. Rental profiling and cleaning have not yet been completed.

### Project snapshot

The initial project status distribution includes:

| Status | Records |
|---|---:|
| FINISHED | 1,684 |
| ACTIVE | 1,237 |
| NOT_STARTED | 314 |
| PENDING | 227 |
| CONDITIONAL_ACTIVATING | 11 |
| FRIEZED | 1 |

These are initial observations, not final analytical conclusions.

Further profiling is required before creating the clean project datasets.

---

## 11. Git and GitHub

**GitHub repository:**

https://github.com/Murthaja-ai/dubai-real-estate-sql

### Existing commits

| Commit | Description |
|---|---|
| `011d092` | Initial project setup |
| `55dfe9b` | Update project setup documentation |
| `5ea73ff` | Add raw data loader and document verification |
| `e2e4c89` | Add project dependencies and data source documentation |
| `f68ef82` | Complete raw data verification and project documentation |
| `66b0592` | Update project progress and verification documentation |

The commits above represent the previously completed and pushed work. Further Phase 1 documentation changes are pending Git review and commit.

The raw CSV files and local Python virtual environment are excluded from version control through `.gitignore`.

Future project changes will be tracked through Git commits to maintain a clear development history.

---

## 12. Current Project Status

### Phase 0 — Project Setup and Raw Data Acquisition

| Task | Status |
|---|---|
| Project repository created | Completed |
| PostgreSQL database configured | Completed |
| Raw, clean and analysis schemas created | Completed |
| Four CSV datasets acquired | Completed |
| Python database connection configured | Completed |
| Raw loading script developed | Completed |
| Four datasets loaded into PostgreSQL | Completed |
| CSV and database row counts verified | Completed |
| SHA256 fingerprints generated | Completed |
| Verification documentation created | Completed |
| Initial SQL setup script created | Completed |
| Project decision documentation created | Completed |
| Project status counts verified | Completed |
| Arabic project and developer names checked | Completed |
| Rental registration date range verified | Completed |
| Verification log updated and reviewed | Completed |

**Phase 0 status: Completed.**

### Phase 1 — Data Profiling and Cleaning

**Current status: In Progress**

Sales profiling has been substantially completed.

Work completed:

1. Inspected the sales table structure and columns.
2. Checked transaction dates and date range.
3. Profiled transaction procedures and off-plan/ready status.
4. Completed explicit NULL, blank and invalid-value checks for selected fields.
5. Checked zero and negative values in the tested numeric fields.
6. Investigated repeated transaction numbers.
7. Reconciled monthly transaction counts.
8. Examined property types and subtypes.
9. Compared `actual_area` and `procedure_area`.
10. Inspected unusual transaction values and area differences.
11. Examined the `Delayed Sell` category.
12. Compared exploratory median prices per square metre for selected ready-flat procedures.
13. Documented provisional cleaning decisions and remaining limitations.

Documentation and SQL profiling files:

- `DECISIONS.md`
- `docs/phase1_sales_profiling.md`
- `sql/01_profile_sales.sql`

Remaining work:

1. Finalise sales procedure scope.
2. Verify area-field definitions if possible.
3. Decide the duplicate-handling approach.
4. Define and test outlier flags and sensitivity checks.
5. Finalise missing-value treatment.
6. Create and validate the clean sales table.
7. Profile the rental dataset.
8. Profile both project datasets.
9. Evaluate relationships and join cardinalities between datasets.
10. Reconcile clean record counts with raw records.

**Phase 1 exit condition:** Cleaning rules must be documented, clean tables must be validated against raw data, and crosswalk and join quality must be recorded before moving to the main business analysis.

### Phase 2 — SQL Business Analysis

**Status: Planned**

The project will answer the five main analytical questions:

1. Compare off-plan and ready-property prices per square metre by community and property type.
2. Analyse monthly sales transaction volume in 2026 by off-plan and ready status.
3. Estimate gross rental yield for ready flats using rental and sales data, with the limitations of the estimate clearly documented.
4. Analyse project completion and delivery delays using project status and registered end dates.
5. Identify communities with high off-plan transaction activity and a high share of overdue active projects.

SQL techniques will include:

- Joins
- Common Table Expressions (CTEs)
- Aggregations
- Window functions
- Ranking
- Rolling averages
- Date calculations

### Phase 3 — Excel Analysis and Dashboard

**Status: Planned**

Planned work:

- Import and transform the validated SQL outputs using Power Query.
- Create pivot tables and charts.
- Add slicers for relevant filters.
- Use Excel functions such as XLOOKUP where appropriate.
- Build a one-page dashboard.
- Create a reconciliation sheet to compare Excel results with SQL outputs.

### Phase 4 — Findings and Portfolio Documentation

**Status: Planned**

Planned work:

- Document findings for the five business questions.
- Explain important trends and limitations.
- Prepare recommendations based on the analysis.
- Update the project README.
- Prepare the GitHub repository for portfolio presentation.

### Phase 5 — AI Text-to-SQL Assistant

**Status: Planned**

Planned work:

- Build a natural-language interface for asking questions about the analytical database.
- Use a controlled, read-only SQL execution approach.
- Add SQL validation and safety restrictions.
- Evaluate the assistant using approximately 40–60 test questions.
- Compare its generated SQL and answers against verified SQL results.
- Explore a FastAPI interface and Docker deployment.

---

## 13. Current Development Focus

The initial project setup, raw data loading and database verification activities have been completed.

The current focus is **Phase 1 — Data Profiling and Cleaning**.

Sales profiling is substantially completed, but the cleaning decisions and clean table are not yet finalised.

### Immediate priorities

1. Complete the remaining sales cleaning decisions.
2. Design and create the typed `clean.sales` table.
3. Preserve the raw sales records and reconcile the clean table to the raw table.
4. Profile the rental dataset.
5. Profile both project datasets.
6. Examine possible relationships and join cardinalities.
7. Record cleaning rules, data-quality flags and validation results.

The rental and project datasets will be addressed after the sales cleaning work is sufficiently documented.

**Important:** The original raw source data will remain unchanged throughout the cleaning process. All cleaning and transformation operations will be performed in the `clean` schema.