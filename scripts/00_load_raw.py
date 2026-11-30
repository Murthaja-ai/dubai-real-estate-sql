
import csv
import getpass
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
# 2. READ CSV HEADERS
# --------------------------------------------------

def read_headers(file_path):
    """Read the column names from a CSV file."""

    with file_path.open(
        "r",
        encoding="utf-8-sig",
        newline=""
    ) as file:
        reader = csv.reader(file)
        headers = next(reader, None)

    if not headers:
        raise ValueError(f"CSV file is empty: {file_path.name}")

    if any(not header.strip() for header in headers):
        raise ValueError(f"Empty column name found: {file_path.name}")

    if len(set(headers)) != len(headers):
        raise ValueError(f"Duplicate column names found: {file_path.name}")

    return headers


# --------------------------------------------------
# 3. CREATE RAW TABLE
# --------------------------------------------------

def create_raw_table(cursor, table_name, headers):
    """Create a table with all columns stored as TEXT."""

    column_definitions = [
        sql.SQL("{} TEXT").format(sql.Identifier(header))
        for header in headers
    ]

    query = sql.SQL("""
        CREATE TABLE IF NOT EXISTS {}.{} (
            {}
        )
    """).format(
        sql.Identifier("raw"),
        sql.Identifier(table_name),
        sql.SQL(", ").join(column_definitions)
    )

    cursor.execute(query)


# --------------------------------------------------
# 4. LOAD CSV DATA
# --------------------------------------------------

def load_csv(cursor, file_path, table_name, headers):
    """Load CSV rows into PostgreSQL using COPY."""

    copy_query = sql.SQL("""
        COPY {}.{} ({})
        FROM STDIN
        WITH (FORMAT CSV, HEADER TRUE, ENCODING 'UTF8')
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
# 5. MAIN PROGRAM
# --------------------------------------------------

def main():

    print("=" * 60)
    print("DUBAI REAL ESTATE - RAW DATA LOADER")
    print("=" * 60)

    password = getpass.getpass("Enter your PostgreSQL password: ")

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

            print("\nConnected to PostgreSQL successfully.\n")

            for filename, table_name in DATASETS.items():

                file_path = RAW_DATA_DIR / filename

                if not file_path.exists():
                    raise FileNotFoundError(
                        f"Dataset not found: {file_path}"
                    )

                print("-" * 60)
                print(f"Processing: {filename}")

                headers = read_headers(file_path)

                print(f"Columns detected: {len(headers)}")

                # Prevent accidental duplicate loading.
                cursor.execute(
                    """
                    SELECT to_regclass(%s)
                    """,
                    (f"raw.{table_name}",)
                )

                table_exists = cursor.fetchone()[0] is not None

                if table_exists:
                    raise RuntimeError(
                        f"Table raw.{table_name} already exists. "
                        "Loading stopped to avoid duplicate records."
                    )

                create_raw_table(cursor, table_name, headers)

                load_csv(cursor, file_path, table_name, headers)

                cursor.execute(
                    sql.SQL("SELECT COUNT(*) FROM {}.{}").format(
                        sql.Identifier("raw"),
                        sql.Identifier(table_name)
                    )
                )

                row_count = cursor.fetchone()[0]

                print(f"Table created: raw.{table_name}")
                print(f"Rows loaded: {row_count:,}")

        # The transaction commits automatically if everything succeeds.
        # If an error occurs, PostgreSQL rolls back the changes.

    print("\n" + "=" * 60)
    print("ALL DATASETS LOADED SUCCESSFULLY")
    print("=" * 60)


if __name__ == "__main__":
    main()
