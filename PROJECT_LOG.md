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

**Total records loaded: 356,385**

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

1. Connects to PostgreSQL using environment configuration and a password prompt.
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

## 10. Initial Data Quality Observations

Some initial observations have been identified during raw data inspection.

### Transactions

- The transaction dataset contains 145,209 records.
- A transaction number check identified 145,183 unique transaction numbers.
- This requires further investigation before deciding how duplicate records should be handled.
- The `usage_en` column contains empty strings in the inspected records.

### Rental data

- The rental dataset contains 207,339 records.
- Registration dates range from 1 October 2026 to 28 November 2026.

### Project snapshot

The project status distribution includes:

| Status | Records |
|---|---:|
| FINISHED | 1,684 |
| ACTIVE | 1,237 |
| NOT_STARTED | 314 |
| PENDING | 227 |
| CONDITIONAL_ACTIVATING | 11 |
| FRIEZED | 1 |

These are initial observations, not final analytical conclusions.

Further profiling is required before creating the clean datasets.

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

Additional raw loading improvements, SQL setup, verification documentation, and project decision records are prepared for version control.

---

## 12. Current Project Status

### Phase 0 — Project Setup and Raw Data Acquisition

| Task | Status |
|---|---|
| Project repository created | Completed |
| PostgreSQL database configured | Completed |
| Raw, clean, and analysis schemas created | Completed |
| Four CSV datasets acquired | Completed |
| Python database connection configured | Completed |
| Raw loading script developed | Completed |
| Four datasets loaded into PostgreSQL | Completed |
| CSV and database row counts verified | Completed |
| SHA256 fingerprints generated | Completed |
| Verification documentation created | Completed |
| Initial SQL setup script created | Completed |
| Project decision documentation created | Completed |

### Phase 1 — Data Profiling and Cleaning

**Next phase**

Planned tasks:

1. Inspect the structure and data types of all four raw tables.
2. Identify missing values, empty strings, and invalid values.
3. Investigate duplicate transaction numbers.
4. Examine date, numeric, and categorical columns.
5. Decide appropriate data types for the clean layer.
6. Define cleaning and validation rules.
7. Create cleaned sales, rental, and project datasets.
8. Record data quality issues and cleaning decisions.
9. Reconcile cleaned record counts with raw records.

### Phase 2 — SQL Exploratory and Business Analysis

Planned tasks:

- Analyse transaction trends over time.
- Investigate property prices by location and property type.
- Compare ready and off-plan transactions.
- Analyse rental amounts and rental activity.
- Explore project development status.
- Use SQL joins, CTEs, aggregations, and window functions.
- Develop analytical views and answer business questions.

### Phase 3 — Insights and Portfolio Presentation

Planned tasks:

- Identify important market trends.
- Prepare meaningful visualisations.
- Create a project summary.
- Document business insights and limitations.
- Prepare the repository for portfolio presentation.

---

## 13. Current Development Focus

The immediate focus is to complete the documentation and version-control review for the raw data loading stage.

After that, the next major task is **systematic data profiling and cleaning**, beginning with the sales transaction dataset.

The raw source data will remain unchanged throughout the cleaning process.