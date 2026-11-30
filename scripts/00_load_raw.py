
import csv
import getpass
import hashlib
import re
from pathlib import Path

import psycopg
from psycopg import sql


# --------------------------------------------------
# 1. PROJECT CONFIGURATION
# --------------------------------------------------

PROJECT_DIR = Path(__file__).resolve().parent.parent
RAW_DATA_DIR = PROJECT_DIR / "data" / "raw"

DATASETS = {
    "transactions-2026-11-29.csv": "sales_raw",
    "rents-2026-11-29.csv": "rents_raw",
    "projects_2026-11-01_18-17-23_0001.csv": "projects_snapshot_raw",
    "projects-2026-11-29.csv": "projects_portal_raw",
}


# --------------------------------------------------
# 2. NORMALIZE COLUMN NAMES
# --------------------------------------------------

def normalize_column_name(header):
    """Convert headers into lowercase snake_case."""

    name = header.strip().lower()
    name = re.sub(r"[^a-z0-9]+", "_", name)
    name = name.strip("_")

    if not name:
        raise ValueError(f"Invalid column name: {header!r}")

    return name


def read_headers(file_path):
    """Read and normalize CSV headers."""

    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:
        reader = csv.reader(file)
        headers = next(reader, None)

    if not headers:
        raise ValueError(f"CSV is empty: {file_path.name}")

    normalized = [normalize_column_name(h) for h in headers]

    if len(normalized) != len(set(normalized)):
        raise ValueError(
            f"Duplicate column names after normalization: {file_path.name}"
        )

    return normalized


# --------------------------------------------------
# 3. COUNT CSV RECORDS INDEPENDENTLY
# --------------------------------------------------

def count_csv_rows(file_path):
    """Count CSV data records, excluding the header."""

    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:
        reader = csv.reader(file)
        next(reader, None)

        return sum(1 for _ in reader)


# --------------------------------------------------
# 4. CALCULATE SHA256
# --------------------------------------------------

def calculate_sha256(file_path):
    """Calculate the SHA256 fingerprint of a file."""

    digest = hashlib.sha256()

    with file_path.open("rb") as file:
        while chunk := file.read(1024 * 1024):
            digest.update(chunk)

    return digest.hexdigest()


# --------------------------------------------------
# 5. CREATE RAW TABLE
# --------------------------------------------------

def create_raw_table(cursor, table_name, headers):
    """Create TEXT columns and an automatically generated row_id."""

    column_definitions = [
        sql.SQL("{} TEXT").format(sql.Identifier(header))
        for header in headers
    ]

    query = sql.SQL("""
        CREATE TABLE {}.{} (
            row_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            {}
        )
    """).format(
        sql.Identifier("raw"),
        sql.Identifier(table_name),
        sql.SQL(", ").join(column_definitions)
    )

    cursor.execute(query)


# --------------------------------------------------
# 6. LOAD CSV INTO POSTGRESQL
# --------------------------------------------------

def load_csv(cursor, file_path, table_name, headers):
    """Load CSV data using PostgreSQL COPY."""

    copy_query = sql.SQL("""
        COPY {}.{} ({})
        FROM STDIN
        WITH (
            FORMAT CSV,
            HEADER TRUE,
            ENCODING 'UTF8'
        )
    """).format(
        sql.Identifier("raw"),
        sql.Identifier(table_name),
        sql.SQL(", ").join(
            sql.Identifier(header) for header in headers
        )
    )

    with cursor.copy(copy_query) as copy:
        with file_path.open("rb") as file:
            while chunk := file.read(1024 * 1024):
                copy.write(chunk)


# --------------------------------------------------
# 7. CREATE LOAD LOG
# --------------------------------------------------

def create_load_log(cursor):

    cursor.execute("""
        CREATE TABLE IF NOT EXISTS raw.load_log (
            load_id BIGINT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
            table_name TEXT NOT NULL,
            file_name TEXT NOT NULL,
            source_rows BIGINT NOT NULL,
            loaded_rows BIGINT NOT NULL,
            sha256 TEXT NOT NULL,
            loaded_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
        )
    """)


# --------------------------------------------------
# 8. MAIN PROGRAM
# --------------------------------------------------

def main():

    print("=" * 65)
    print("DUBAI REAL ESTATE - IMPROVED RAW DATA LOADER")
    print("=" * 65)

    password = getpass.getpass("Enter PostgreSQL password: ")

    connection_config = {
        "host": "localhost",
        "port": 5432,
        "dbname": "dubai_re",
        "user": "postgres",
        "password": password,
        "connect_timeout": 10,
    }

    with psycopg.connect(**connection_config) as connection:

        with connection.cursor() as cursor:

            print("\nConnected to PostgreSQL.\n")

            cursor.execute("CREATE SCHEMA IF NOT EXISTS raw")

            create_load_log(cursor)

            for filename, table_name in DATASETS.items():

                file_path = RAW_DATA_DIR / filename

                if not file_path.exists():
                    raise FileNotFoundError(
                        f"Dataset not found: {file_path}"
                    )

                print("-" * 65)
                print(f"Processing: {filename}")

                # Normalize headers
                headers = read_headers(file_path)

                # Independent CSV record count
                source_rows = count_csv_rows(file_path)

                # File fingerprint
                file_hash = calculate_sha256(file_path)

                # Prevent accidental duplicate loading
                cursor.execute(
                    "SELECT to_regclass(%s)",
                    (f"raw.{table_name}",)
                )

                if cursor.fetchone()[0] is not None:
                    raise RuntimeError(
                        f"Table raw.{table_name} already exists. "
                        "No data was loaded. Resolve this before retrying."
                    )

                # Create table
                create_raw_table(cursor, table_name, headers)

                # Load data
                load_csv(cursor, file_path, table_name, headers)

                # Database row count
                cursor.execute(
                    sql.SQL("SELECT COUNT(*) FROM {}.{}").format(
                        sql.Identifier("raw"),
                        sql.Identifier(table_name)
                    )
                )

                loaded_rows = cursor.fetchone()[0]

                # Verify source and database counts
                if source_rows != loaded_rows:
                    raise RuntimeError(
                        f"Count mismatch in {table_name}: "
                        f"CSV={source_rows}, Database={loaded_rows}"
                    )

                # Record successful load
                cursor.execute(
                    """
                    INSERT INTO raw.load_log (
                        table_name,
                        file_name,
                        source_rows,
                        loaded_rows,
                        sha256
                    )
                    VALUES (%s, %s, %s, %s, %s)
                    """,
                    (
                        table_name,
                        filename,
                        source_rows,
                        loaded_rows,
                        file_hash
                    )
                )

                print(f"Table: raw.{table_name}")
                print(f"CSV rows: {source_rows:,}")
                print(f"Database rows: {loaded_rows:,}")
                print(f"SHA256: {file_hash}")
                print("Count verification: PASSED")

        # All changes commit together if successful.
        # Any error rolls back the entire transaction.

    print("\n" + "=" * 65)
    print("ALL DATASETS LOADED AND VERIFIED SUCCESSFULLY")
    print("=" * 65)


if __name__ == "__main__":
    main()
