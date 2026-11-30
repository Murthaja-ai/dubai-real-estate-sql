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