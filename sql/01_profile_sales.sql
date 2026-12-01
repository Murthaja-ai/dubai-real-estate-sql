
-- ============================================================
-- Dubai Real Estate Analysis
-- Phase 1: Sales Data Profiling
-- Source: raw.sales_raw
--
-- Purpose:
-- Inspect the raw sales dataset before creating clean tables.
-- These queries are for profiling only. They do not modify data.
--
-- Important:
-- Raw columns are stored as TEXT.
-- Do not delete or update raw records during profiling.
-- ============================================================


-- ------------------------------------------------------------
-- 1. BASIC DATASET OVERVIEW
-- ------------------------------------------------------------

-- 1.1 Total number of rows
SELECT COUNT(*) AS total_rows
FROM raw.sales_raw;


-- 1.2 Confirm the date range
SELECT
    MIN(instance_date) AS earliest_date,
    MAX(instance_date) AS latest_date,
    COUNT(DISTINCT LEFT(instance_date, 10)) AS distinct_transaction_dates
FROM raw.sales_raw;


-- 1.3 Sales group distribution
SELECT
    group_en,
    COUNT(*) AS record_count
FROM raw.sales_raw
GROUP BY group_en
ORDER BY record_count DESC;


-- ------------------------------------------------------------
-- 2. PROCEDURE PROFILING
-- ------------------------------------------------------------

-- 2.1 Count records by procedure
SELECT
    procedure_en,
    COUNT(*) AS record_count
FROM raw.sales_raw
GROUP BY procedure_en
ORDER BY record_count DESC;


-- 2.2 Compare procedure with off-plan indicator
SELECT
    procedure_en,
    is_offplan_en,
    COUNT(*) AS record_count
FROM raw.sales_raw
GROUP BY procedure_en, is_offplan_en
ORDER BY procedure_en, is_offplan_en;


-- 2.3 Count records by procedure and property type
SELECT
    procedure_en,
    prop_type_en,
    prop_sb_type_en,
    COUNT(*) AS record_count
FROM raw.sales_raw
GROUP BY
    procedure_en,
    prop_type_en,
    prop_sb_type_en
ORDER BY
    procedure_en,
    record_count DESC;



-- ------------------------------------------------------------
-- 3. MISSING AND INVALID VALUES
-- ------------------------------------------------------------

-- 3.1 Check NULL, blank, and invalid values.
--
-- Numeric text fields:
-- actual_area, procedure_area, trans_value
--
-- Categorical text fields:
-- is_offplan_en, rooms_en, project_en
--
-- NULL and blank values are counted separately.
-- Numeric validation is not applicable to categorical fields.

SELECT
    'actual_area' AS column_name,
    COUNT(*) FILTER (WHERE actual_area IS NULL) AS null_count,
    COUNT(*) FILTER (
        WHERE actual_area IS NOT NULL AND TRIM(actual_area) = ''
    ) AS blank_count,
    COUNT(*) FILTER (
        WHERE actual_area IS NOT NULL
          AND TRIM(actual_area) <> ''
          AND TRIM(actual_area) !~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
    ) AS invalid_numeric_count
FROM raw.sales_raw

UNION ALL

SELECT
    'procedure_area',
    COUNT(*) FILTER (WHERE procedure_area IS NULL),
    COUNT(*) FILTER (
        WHERE procedure_area IS NOT NULL AND TRIM(procedure_area) = ''
    ),
    COUNT(*) FILTER (
        WHERE procedure_area IS NOT NULL
          AND TRIM(procedure_area) <> ''
          AND TRIM(procedure_area) !~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
    )
FROM raw.sales_raw

UNION ALL

SELECT
    'trans_value',
    COUNT(*) FILTER (WHERE trans_value IS NULL),
    COUNT(*) FILTER (
        WHERE trans_value IS NOT NULL AND TRIM(trans_value) = ''
    ),
    COUNT(*) FILTER (
        WHERE trans_value IS NOT NULL
          AND TRIM(trans_value) <> ''
          AND TRIM(trans_value) !~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
    )
FROM raw.sales_raw

UNION ALL

SELECT
    'is_offplan_en',
    COUNT(*) FILTER (WHERE is_offplan_en IS NULL),
    COUNT(*) FILTER (
        WHERE is_offplan_en IS NOT NULL AND TRIM(is_offplan_en) = ''
    ),
    COUNT(*) FILTER (
        WHERE is_offplan_en IS NOT NULL
          AND TRIM(is_offplan_en) <> ''
          AND TRIM(is_offplan_en) NOT IN ('Off-Plan', 'Ready')
    )
FROM raw.sales_raw

UNION ALL

SELECT
    'rooms_en',
    COUNT(*) FILTER (WHERE rooms_en IS NULL),
    COUNT(*) FILTER (
        WHERE rooms_en IS NOT NULL AND TRIM(rooms_en) = ''
    ),
    NULL::BIGINT
FROM raw.sales_raw

UNION ALL

SELECT
    'project_en',
    COUNT(*) FILTER (WHERE project_en IS NULL),
    COUNT(*) FILTER (
        WHERE project_en IS NOT NULL AND TRIM(project_en) = ''
    ),
    NULL::BIGINT
FROM raw.sales_raw;



-- 3.2 Check numeric values that are zero or negative.
-- Values are converted safely before checking.

WITH numeric_values AS (
    SELECT
        CASE
            WHEN TRIM(trans_value) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(trans_value)::NUMERIC
        END AS trans_value_num,

        CASE
            WHEN TRIM(actual_area) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(actual_area)::NUMERIC
        END AS actual_area_num,

        CASE
            WHEN TRIM(procedure_area) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(procedure_area)::NUMERIC
        END AS procedure_area_num

    FROM raw.sales_raw
)

SELECT
    'trans_value' AS column_name,
    COUNT(*) FILTER (
        WHERE trans_value_num <= 0
    ) AS zero_or_negative_count
FROM numeric_values

UNION ALL

SELECT
    'actual_area',
    COUNT(*) FILTER (
        WHERE actual_area_num <= 0
    )
FROM numeric_values

UNION ALL

SELECT
    'procedure_area',
    COUNT(*) FILTER (
        WHERE procedure_area_num <= 0
    )
FROM numeric_values;



-- ------------------------------------------------------------
-- 4. MONTHLY TRANSACTION COUNTS
-- ------------------------------------------------------------

-- 4.1 Monthly sales records.
-- Use this output to reconcile monthly counts with the
-- original project handoff.

SELECT
    TO_CHAR(
        DATE_TRUNC(
            'month',
            TO_TIMESTAMP(instance_date, 'YYYY-MM-DD HH24:MI:SS')
        ),
        'YYYY-MM'
    ) AS transaction_month,
    COUNT(*) AS transaction_count
FROM raw.sales_raw
GROUP BY DATE_TRUNC(
    'month',
    TO_TIMESTAMP(instance_date, 'YYYY-MM-DD HH24:MI:SS')
)
ORDER BY transaction_month;


-- 4.2 Monthly counts split by off-plan indicator.

SELECT
    TO_CHAR(
        DATE_TRUNC(
            'month',
            TO_TIMESTAMP(instance_date, 'YYYY-MM-DD HH24:MI:SS')
        ),
        'YYYY-MM'
    ) AS transaction_month,
    is_offplan_en,
    COUNT(*) AS transaction_count
FROM raw.sales_raw
GROUP BY
    DATE_TRUNC(
        'month',
        TO_TIMESTAMP(instance_date, 'YYYY-MM-DD HH24:MI:SS')
    ),
    is_offplan_en
ORDER BY transaction_month, is_offplan_en;


-- ------------------------------------------------------------
-- 5. DUPLICATE TRANSACTION NUMBER CHECK
-- ------------------------------------------------------------

-- 5.1 Number of distinct transaction numbers and excess rows.

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT transaction_number) AS distinct_transaction_numbers,
    COUNT(*) - COUNT(DISTINCT transaction_number) AS duplicate_excess_rows
FROM raw.sales_raw;


-- 5.2 Transaction numbers appearing more than once.

SELECT
    transaction_number,
    COUNT(*) AS occurrence_count
FROM raw.sales_raw
GROUP BY transaction_number
HAVING COUNT(*) > 1
ORDER BY occurrence_count DESC, transaction_number;


-- 5.3 Inspect the records for repeated transaction numbers.
-- Do not remove these records from the raw table.

SELECT *
FROM raw.sales_raw
WHERE transaction_number IN (
    SELECT transaction_number
    FROM raw.sales_raw
    GROUP BY transaction_number
    HAVING COUNT(*) > 1
)
ORDER BY transaction_number, row_id;


-- ------------------------------------------------------------
-- 6. PROPERTY TYPE AND SUBTYPE PROFILING
-- ------------------------------------------------------------

-- 6.1 Overall property type and subtype counts.

SELECT
    prop_type_en,
    prop_sb_type_en,
    COUNT(*) AS record_count
FROM raw.sales_raw
GROUP BY prop_type_en, prop_sb_type_en
ORDER BY record_count DESC;


-- 6.2 Flat records by procedure.
-- This helps compare the different ready and off-plan
-- procedure categories using the same property type.

SELECT
    procedure_en,
    is_offplan_en,
    COUNT(*) AS flat_record_count
FROM raw.sales_raw
WHERE prop_type_en = 'Unit'
  AND prop_sb_type_en = 'Flat'
GROUP BY procedure_en, is_offplan_en
ORDER BY flat_record_count DESC;


-- ------------------------------------------------------------
-- 7. ACTUAL AREA VS PROCEDURE AREA
-- ------------------------------------------------------------

-- 7.1 For flats, compare the two area fields by procedure.
--
-- Only valid numeric values are compared.
-- Missing and invalid values are counted separately.

WITH flat_records AS (
    SELECT
        procedure_en,
        actual_area,
        procedure_area
    FROM raw.sales_raw
    WHERE prop_type_en = 'Unit'
      AND prop_sb_type_en = 'Flat'
),
area_checks AS (
    SELECT
        procedure_en,
        actual_area,
        procedure_area,
        CASE
            WHEN TRIM(actual_area) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(actual_area)::NUMERIC
        END AS actual_area_num,
        CASE
            WHEN TRIM(procedure_area) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(procedure_area)::NUMERIC
        END AS procedure_area_num
    FROM flat_records
)
SELECT
    procedure_en,
    COUNT(*) AS total_flats,
    COUNT(*) FILTER (
        WHERE actual_area_num IS NULL
    ) AS missing_or_invalid_actual_area,
    COUNT(*) FILTER (
        WHERE procedure_area_num IS NULL
    ) AS missing_or_invalid_procedure_area,
    COUNT(*) FILTER (
        WHERE actual_area_num IS NOT NULL
          AND procedure_area_num IS NOT NULL
    ) AS comparable_area_records,
    COUNT(*) FILTER (
        WHERE actual_area_num IS NOT NULL
          AND procedure_area_num IS NOT NULL
          AND actual_area_num <> procedure_area_num
    ) AS area_difference_count
FROM area_checks
GROUP BY procedure_en
ORDER BY total_flats DESC;



-- 7.2 Compare the magnitude of actual_area and procedure_area differences.

WITH area_comparison AS (
    SELECT
        procedure_en,
        TRIM(actual_area)::NUMERIC AS actual_area_num,
        TRIM(procedure_area)::NUMERIC AS procedure_area_num
    FROM raw.sales_raw
    WHERE prop_type_en = 'Unit'
      AND prop_sb_type_en = 'Flat'
      AND TRIM(actual_area) ~ '^[0-9]+(\.[0-9]+)?$'
      AND TRIM(procedure_area) ~ '^[0-9]+(\.[0-9]+)?$'
)
SELECT
    procedure_en,
    COUNT(*) AS comparable_records,
    COUNT(*) FILTER (
        WHERE actual_area_num <> procedure_area_num
    ) AS different_records,
    ROUND(
        AVG(ABS(actual_area_num - procedure_area_num)), 2
    ) AS average_absolute_difference,
    ROUND(
        MAX(ABS(actual_area_num - procedure_area_num)), 2
    ) AS maximum_absolute_difference
FROM area_comparison
GROUP BY procedure_en
ORDER BY different_records DESC;




-- 7.3 Inspect the 20 largest differences between area fields.

SELECT
    row_id,
    transaction_number,
    instance_date,
    procedure_en,
    is_offplan_en,
    area_en,
    master_project_en,
    project_en,
    trans_value,
    actual_area,
    procedure_area,
    ABS(
        actual_area::NUMERIC - procedure_area::NUMERIC
    ) AS area_difference
FROM raw.sales_raw
WHERE prop_type_en = 'Unit'
  AND prop_sb_type_en = 'Flat'
  AND TRIM(actual_area) ~ '^[0-9]+(\.[0-9]+)?$'
  AND TRIM(procedure_area) ~ '^[0-9]+(\.[0-9]+)?$'
  AND actual_area::NUMERIC <> procedure_area::NUMERIC
ORDER BY area_difference DESC
LIMIT 20;



-- ------------------------------------------------------------
-- 8. DELAYED SELL PROCEDURE REVIEW
-- ------------------------------------------------------------

-- 8.1 Property types and subtypes within Delayed Sell.
-- Required before deciding whether this procedure belongs
-- in the ready-property analytical scope.

SELECT
    prop_type_en,
    prop_sb_type_en,
    COUNT(*) AS record_count
FROM raw.sales_raw
WHERE procedure_en = 'Delayed Sell'
GROUP BY prop_type_en, prop_sb_type_en
ORDER BY record_count DESC;


-- 8.2 Monthly Delayed Sell records.

SELECT
    TO_CHAR(
        DATE_TRUNC(
            'month',
            TO_TIMESTAMP(instance_date, 'YYYY-MM-DD HH24:MI:SS')
        ),
        'YYYY-MM'
    ) AS transaction_month,
    COUNT(*) AS delayed_sell_count
FROM raw.sales_raw
WHERE procedure_en = 'Delayed Sell'
GROUP BY DATE_TRUNC(
    'month',
    TO_TIMESTAMP(instance_date, 'YYYY-MM-DD HH24:MI:SS')
)
ORDER BY transaction_month;


-- ------------------------------------------------------------
-- 9. PRICE AND AREA DISTRIBUTION
-- ------------------------------------------------------------

-- 9.1 Numeric range and average for transaction value,
-- actual area, and procedure area.
--
-- Invalid and blank values are excluded from these summaries.

WITH numeric_values AS (
    SELECT
        CASE
            WHEN TRIM(trans_value) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(trans_value)::NUMERIC
        END AS trans_value_num,
        CASE
            WHEN TRIM(actual_area) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(actual_area)::NUMERIC
        END AS actual_area_num,
        CASE
            WHEN TRIM(procedure_area) ~ '^[+-]?([0-9]+(\.[0-9]*)?|\.[0-9]+)$'
            THEN TRIM(procedure_area)::NUMERIC
        END AS procedure_area_num
    FROM raw.sales_raw
)
SELECT
    MIN(trans_value_num) AS min_transaction_value,
    MAX(trans_value_num) AS max_transaction_value,
    AVG(trans_value_num) AS avg_transaction_value,
    MIN(actual_area_num) AS min_actual_area,
    MAX(actual_area_num) AS max_actual_area,
    AVG(actual_area_num) AS avg_actual_area,
    MIN(procedure_area_num) AS min_procedure_area,
    MAX(procedure_area_num) AS max_procedure_area,
    AVG(procedure_area_num) AS avg_procedure_area
FROM numeric_values;





-- ------------------------------------------------------------
-- 9.2 EXPLORATORY READY-FLAT PROCEDURE COMPARISON
-- ------------------------------------------------------------
--
-- Compare median price per sqm for:
-- Sale
-- Delayed Sell
-- Sale On Payment Plan
--
-- This is exploratory only.
-- The final procedure scope has not been approved.
-- Uses actual_area as a provisional denominator.
-- Includes only positive numeric transaction values and areas.
--

WITH valid_flats AS (
    SELECT
        procedure_en,
        TRIM(trans_value)::NUMERIC AS transaction_value,
        TRIM(actual_area)::NUMERIC AS actual_area
    FROM raw.sales_raw
    WHERE group_en = 'Sales'
      AND prop_type_en = 'Unit'
      AND prop_sb_type_en = 'Flat'
      AND procedure_en IN (
          'Sale',
          'Delayed Sell',
          'Sale On Payment Plan'
      )
      AND TRIM(trans_value) ~ '^[0-9]+(\.[0-9]+)?$'
      AND TRIM(actual_area) ~ '^[0-9]+(\.[0-9]+)?$'
      AND TRIM(trans_value)::NUMERIC > 0
      AND TRIM(actual_area)::NUMERIC > 0
),
priced_flats AS (
    SELECT
        procedure_en,
        transaction_value / actual_area AS price_per_sqm
    FROM valid_flats
)
SELECT
    procedure_en,
    COUNT(*) AS record_count,
    ROUND(
        PERCENTILE_CONT(0.5)
        WITHIN GROUP (ORDER BY price_per_sqm)::NUMERIC,
        2
    ) AS median_price_per_sqm
FROM priced_flats
GROUP BY procedure_en
ORDER BY procedure_en;

-- ------------------------------------------------------------
-- END OF SALES PROFILING SCRIPT
-- ------------------------------------------------------------