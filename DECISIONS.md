# Project Decisions

## 1. Database Design

**Decision:** Use PostgreSQL as the primary database.

**Reason:** PostgreSQL supports structured data storage, SQL analysis, data transformations, and analytical queries.

## 2. Data Layer Architecture

**Decision:** Separate the database into three schemas.

| Schema | Purpose |
|---|---|
| `raw` | Stores imported source data |
| `clean` | Stores cleaned and transformed data |
| `analysis` | Stores analytical outputs and business queries |

**Reason:** Separating these layers makes the project easier to maintain, understand, and extend.

## 3. Raw Data Preservation

**Decision:** Store the original imported data in the `raw` schema without applying cleaning transformations.

**Reason:** Preserving source values allows future validation, comparison, and reproducibility.

## 4. Raw Data Column Types

**Decision:** Initially store source CSV columns as PostgreSQL `TEXT`.

**Reason:** This avoids premature data conversion and preserves the original values. Appropriate data types will be applied in the clean layer.

## 5. Column Naming Convention

**Decision:** Convert source column names into lowercase snake_case.

**Reason:** Consistent naming makes SQL queries easier to read and maintain.

## 6. Row Identification

**Decision:** Add an automatically generated `row_id` primary key to each raw table.

**Reason:** This provides a unique identifier for individual imported records without assuming that source transaction or project identifiers are unique.

## 7. Data Loading and Verification

**Decision:** Use Python with Psycopg to load CSV files into PostgreSQL using the COPY operation.

**Reason:** This provides an efficient way to load larger CSV datasets.

Independent CSV record counts are compared with PostgreSQL table counts. SHA256 fingerprints are also recorded in `raw.load_log`.

## 8. Project Dataset Separation

**Decision:** Keep the two project datasets in separate raw tables:

- `projects_snapshot_raw`
- `projects_portal_raw`

**Reason:** They originate from different source files and dates. Keeping them separate avoids assuming that their structures or contents are identical.

## 9. Data Cleaning Strategy

**Decision:** Perform cleaning and type conversion in the `clean` schema rather than modifying the raw tables.

**Reason:** This preserves the imported source data and makes transformations easier to validate.

## 10. Analytical Layer

**Decision:** Keep business analysis queries and analytical outputs in the `analysis` schema.

**Reason:** This separates business questions and analytical results from source data and cleaning operations.

---

**Document status:** Initial project design decisions recorded. Decisions may be updated as the project develops.