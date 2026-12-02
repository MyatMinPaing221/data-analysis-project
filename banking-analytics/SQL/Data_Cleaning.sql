-- DATA CLEANING
-- Purpose: Standardize missing values.
-- The raw CSV files store missing text values as empty strings ('')
-- or a single space (' '). SQL treats these as real values, so
-- IS NULL checks do not count them as missing.
-- This script converts them to NULL so missing data is handled
-- consistently in validation and analysis.
-- Run order: Schema -> Import CSV -> Data Cleaning -> Data Quality Validation
-- ============================================================

-- SECTION 1: BEFORE CLEANING - CHECK EMPTY / BLANK VALUES
-- ============================================================

SELECT 'trans.operation' AS coulumn_name,
	COUNT(*) FILTER (WHERE TRIM(operation) = '') AS blank_values,
	COUNT(*) FILTER (WHERE operation IS NULL) AS null_values
FROM banking.trans

UNION ALL
SELECT 'trans.k_symbol',
	COUNT(*) FILTER (WHERE TRIM(k_symbol) = ''),
	COUNT(*) FILTER (WHERE k_symbol IS NULL)
FROM banking.trans

UNION ALL
SELECT 'bank_order.k_symbol',
	COUNT(*) FILTER (WHERE TRIM(k_symbol) = ''),
	COUNT(*) FILTER (WHERE k_symbol IS NULL)
FROM banking.bank_order;


-- SECTION 2: CONVERT EMPTY / BLANK VALUES TO NULL
-- ============================================================

UPDATE banking.trans
SET operation = NULL
WHERE TRIM(operation) = '';

UPDATE banking.trans
SET k_symbol = NULL
WHERE TRIM(k_symbol) = '';

UPDATE banking.trans
SET bank = NULL
WHERE TRIM(bank) = '';

UPDATE banking.trans
SET account = NULL
WHERE TRIM(account) = '';

UPDATE banking.trans
SET account = NULL
WHERE account = '0';

UPDATE banking.bank_order
SET k_symbol = NULL
WHERE TRIM(k_symbol) = '';

-- SECTION 3: AFTER CLEANING - VERIFY
-- Expected: blank_values = 0 for every column.
-- Expected null_values:
-- ============================================================

SELECT 'trans.operation' AS column_name,
       COUNT(*) FILTER (WHERE TRIM(operation) = '') AS blank_values,
       COUNT(*) FILTER (WHERE operation IS NULL)    AS null_values
FROM banking.trans

UNION ALL
SELECT 'trans.k_symbol',
       COUNT(*) FILTER (WHERE TRIM(k_symbol) = ''),
       COUNT(*) FILTER (WHERE k_symbol IS NULL)
FROM banking.trans

UNION ALL
SELECT 'trans.bank',
       COUNT(*) FILTER (WHERE TRIM(bank) = ''),
       COUNT(*) FILTER (WHERE bank IS NULL)
FROM banking.trans

UNION ALL
SELECT 'trans.account',
       COUNT(*) FILTER (WHERE TRIM(account) = ''),
       COUNT(*) FILTER (WHERE account IS NULL)
FROM banking.trans

UNION ALL
SELECT 'bank_order.k_symbol',
       COUNT(*) FILTER (WHERE TRIM(k_symbol) = ''),
       COUNT(*) FILTER (WHERE k_symbol IS NULL)
FROM banking.bank_order;



