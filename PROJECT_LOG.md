# Dubai Real Estate Data Analysis – Project Log

## 1. Project Setup

**Project name:** Dubai Real Estate Data Analysis

**Database:** PostgreSQL

**Database management tool:** DBeaver Community Edition

**Operating system:** Windows

## 2. Software Installed

### PostgreSQL
- Installed PostgreSQL locally.
- PostgreSQL acts as the database server.
- Default port: 5432.
- Default administrative username: postgres.
- PostgreSQL password was configured during installation.

### DBeaver Community Edition
- Installed DBeaver Community Edition.
- Used DBeaver to connect to PostgreSQL.
- Downloaded the PostgreSQL standard JDBC driver through DBeaver.

### Installation notes
- Kept the optional DBeaver features enabled.
- Created the sample SQLite database.
- Did not enable anonymous usage statistics.

## 3. Database Connection

Created a PostgreSQL connection in DBeaver.

| Setting | Value |
|---|---|
| Connection type | PostgreSQL |
| Host | localhost |
| Port | 5432 |
| Database | postgres |
| Username | postgres |

**Connection status:** Successfully connected.

## 4. Project Database

Created a separate database:

`dubai_re`

The database was created through DBeaver's database creation interface.

## 5. Database Schemas

Created two schemas inside `dubai_re`.

| Schema | Purpose |
|---|---|
| raw | Store original imported datasets |
| clean | Store cleaned and transformed data |

### SQL commands executed

```sql
CREATE SCHEMA raw;

SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'raw';

CREATE SCHEMA clean;
```

### Verification

Executed the following query:

```sql
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw', 'clean')
ORDER BY schema_name;
```

**Output:**

- clean
- raw

Both schemas were successfully created.

## 6. SQL Connection Test

Executed:

```sql
SELECT 'Hello, SQL!' AS message;
```

**Output:** Hello, SQL!

This confirmed that SQL queries could be executed successfully through DBeaver.

## 7. Local Project Folder Structure

Created the following folders on the computer:

```text
dubai-real-estate-sql/
│
├── data/
│   └── raw/
│
├── sql/
│
├── scripts/
│
├── docs/
│
└── PROJECT_LOG.md
```

## 8. Current Project Progress

Completed:
- [x] Installed PostgreSQL.
- [x] Installed DBeaver Community Edition.
- [x] Downloaded PostgreSQL JDBC driver.
- [x] Established PostgreSQL connection.
- [x] Created database dubai_re.
- [x] Created raw schema.
- [x] Created clean schema.
- [x] Verified schema creation.
- [x] Executed a test SQL query.
- [x] Created local project folders.

Pending:
- [ ] Identify and download the real estate dataset.
- [ ] Inspect the original CSV files.
- [ ] Import datasets into PostgreSQL raw schema.
- [ ] Perform data quality checks.
- [ ] Clean and transform the data.
- [ ] Store cleaned data in clean schema.
- [ ] Perform SQL analysis.
- [ ] Develop project insights and visualizations.
- [ ] Prepare final project documentation.

## 9. Important Notes

- PostgreSQL is the database system we selected for this project.
- DBeaver is the graphical interface used to interact with PostgreSQL.
- MySQL is a separate database system and is not required for this project.
- The PostgreSQL database and the Windows project folders are separate.
- Original datasets will be preserved in data/raw.
- SQL scripts and project documentation will be maintained separately.

**Current status:** Initial environment and database setup completed. Ready to proceed with dataset acquisition and inspection.


## Git and GitHub Setup

**Git version:** 2.53.0.windows.1

**GitHub repository:** https://github.com/Murthaja-ai/dubai-real-estate-sql

**Default branch:** `main`

**Git configuration:**
- Username: Murthaja Afham
- Email: murthajaafham@gmail.com

**Completed activities:**
- Initialized local Git repository.
- Created `.gitignore` to exclude raw datasets and CSV files.
- Created initial commit: `011d092` (`Initial project setup`).
- Created GitHub remote repository.
- Connected local repository to GitHub using HTTPS.
- Successfully pushed the `main` branch.
- Verified that `.gitignore` and `PROJECT_LOG.md` are visible on GitHub.
- Confirmed that raw datasets are excluded from the remote repository.

**Status:** Git and GitHub setup completed successfully.


---

## Phase 0: Environment Setup and Raw Data Loading

### Python Environment
- Python version: 3.13.2
- Virtual environment: `.venv`
- Pip version: 26.3
- PostgreSQL connector: psycopg 3.3.9
- Python syntax check: Passed

### Database Connection
- Database: dubai_re
- DBMS: PostgreSQL 17.12
- Host: localhost
- Port: 5432
- User: postgres
- Python-to-PostgreSQL connection: Successful
- DBeaver connection test: Successful

### Raw Datasets Loaded

| Dataset | PostgreSQL table | Columns | Rows loaded |
|---|---|---:|---:|
| Transactions | raw.sales_raw | 22 | 145,209 |
| Rents | raw.rents_raw | 20 | 207,339 |
| Projects snapshot | raw.projects_snapshot_raw | 38 | 3,474 |
| Projects portal | raw.projects_portal_raw | 22 | 363 |
| **Total** | **4 tables** | | **356,385** |

### Loading Script
- Script: `scripts/00_load_raw.py`
- CSV headers detected automatically.
- All raw columns stored as TEXT.
- PostgreSQL COPY used for loading.
- Duplicate loading prevented when a target table already exists.
- Database transaction used for loading.

### Verification
- Python loader completed successfully.
- SQL row-count verification completed in DBeaver.
- All four actual row counts matched expected counts.
- Total verified records: 356,385.
- Original CSV files remain unchanged in `data/raw/`.

### Phase 0 Status
COMPLETED

### Next Phase
Phase 1: Raw Data Profiling and Data Quality Assessment.

## Source CSV Integrity Checks

Independent CSV row counts were verified against PostgreSQL raw table counts. All four datasets matched.

Total source records: 356,385

SHA256 fingerprints calculated using Python hashlib:

| Dataset | SHA256 |
|---|---|
| projects-2026-11-29.csv | 376add6e6fbbe61a8118b5c06393cee4ad8a5063dfd0b0fab3d8aac7e783bc82 |
| projects_2026-11-01_18-17-23_0001.csv | 0dd88b35471a67a9bf61107fd50bc5c70dfc4398689fffaf50c7fc2a7d6a9be7 |
| rents-2026-11-29.csv | f471d7206c224d621d3cc73d199846108e23c5e594329be98075351005ff3d26 |
| transactions-2026-11-29.csv | 3b750890e3537f6de82d071c055a23ef18137f7644e163e05bd745844d16df0c |

These fingerprints represent the original CSV files at the time of verification.