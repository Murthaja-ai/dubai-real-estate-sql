
-- =====================================================
-- DUBAI REAL ESTATE ANALYSIS
-- Database: dubai_re
-- Purpose: Initial schema setup
-- =====================================================

-- Create schemas for different data layers.

CREATE SCHEMA IF NOT EXISTS raw;

CREATE SCHEMA IF NOT EXISTS clean;

CREATE SCHEMA IF NOT EXISTS analysis;


-- =====================================================
-- VERIFY SCHEMAS
-- =====================================================

SELECT
    schema_name
FROM information_schema.schemata
WHERE schema_name IN ('raw', 'clean', 'analysis')
ORDER BY schema_name;


-- =====================================================
-- VERIFY RAW TABLES
-- =====================================================

SELECT
    table_schema,
    table_name
FROM information_schema.tables
WHERE table_schema = 'raw'
  AND table_type = 'BASE TABLE'
ORDER BY table_name;
