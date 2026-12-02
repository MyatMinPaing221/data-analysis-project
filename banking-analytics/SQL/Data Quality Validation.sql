
-- ============================================================
-- SECTION 1: ROW COUNT VALIDATION
-- Purpose: Check the total number of imported records
-- in each table.
-- ============================================================

SELECT 'district' AS table_name, COUNT(*) AS total_rows
FROM banking.district

UNION ALL
SELECT 'client', COUNT(*) FROM banking.client

UNION ALL
SELECT 'account', COUNT(*) FROM banking.account

UNION ALL
SELECT 'disp', COUNT(*) FROM banking.disp

UNION ALL
SELECT 'card', COUNT(*) FROM banking.card

UNION ALL
SELECT 'loan', COUNT(*) FROM banking.loan

UNION ALL
SELECT 'trans', COUNT(*) FROM banking.trans

UNION ALL
SELECT 'bank_order', COUNT(*) FROM banking.bank_order

ORDER BY table_name;


-- ============================================================
-- SECTION 2: PRIMARY KEY CONSTRAINT VALIDATION
-- Purpose: Confirm that all expected Primary Key constraints
-- exist in the banking schema.
-- ============================================================

SELECT
    tc.table_name,
    kcu.column_name AS primary_key_column,
    tc.constraint_name,
    tc.constraint_type
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema
    AND tc.table_name = kcu.table_name
WHERE tc.table_schema = 'banking'
  AND tc.constraint_type = 'PRIMARY KEY'
ORDER BY tc.table_name;


-- ============================================================
-- SECTION 3: FOREIGN KEY CONSTRAINT VALIDATION
-- Purpose: Confirm that expected Foreign Key constraints
-- exist in the banking schema.
-- ============================================================

SELECT
    tc.table_name AS child_table,
    kcu.column_name AS child_column,
    ccu.table_name AS parent_table,
    ccu.column_name AS parent_column,
    tc.constraint_name
FROM information_schema.table_constraints tc
JOIN information_schema.key_column_usage kcu
    ON tc.constraint_name = kcu.constraint_name
    AND tc.table_schema = kcu.table_schema
    AND tc.table_name = kcu.table_name
JOIN information_schema.constraint_column_usage ccu
    ON tc.constraint_name = ccu.constraint_name
    AND tc.table_schema = ccu.table_schema
WHERE tc.table_schema = 'banking'
  AND tc.constraint_type = 'FOREIGN KEY'
ORDER BY child_table, tc.constraint_name;


-- ============================================================
-- SECTION 4: FOREIGN KEY DATA INTEGRITY VALIDATION
-- Purpose:
-- 1. Count NULL Foreign Key values.
-- 2. Count invalid Foreign Key values that do not match
--    any record in the parent table.
--
-- NULL FK and Invalid FK are reported separately.
-- ============================================================

SELECT
    'client -> district' AS relationship,
    COUNT(*) FILTER (
        WHERE c.district_id IS NULL
    ) AS null_fk,
    COUNT(*) FILTER (
        WHERE c.district_id IS NOT NULL
          AND d.district_id IS NULL
    ) AS invalid_fk
FROM banking.client c
LEFT JOIN banking.district d
    ON c.district_id = d.district_id

UNION ALL

SELECT
    'account -> district',
    COUNT(*) FILTER (
        WHERE a.district_id IS NULL
    ),
    COUNT(*) FILTER (
        WHERE a.district_id IS NOT NULL
          AND d.district_id IS NULL
    )
FROM banking.account a
LEFT JOIN banking.district d
    ON a.district_id = d.district_id

UNION ALL

SELECT
    'disp -> client',
    COUNT(*) FILTER (
        WHERE dp.client_id IS NULL
    ),
    COUNT(*) FILTER (
        WHERE dp.client_id IS NOT NULL
          AND c.client_id IS NULL
    )
FROM banking.disp dp
LEFT JOIN banking.client c
    ON dp.client_id = c.client_id

UNION ALL

SELECT
    'disp -> account',
    COUNT(*) FILTER (
        WHERE dp.account_id IS NULL
    ),
    COUNT(*) FILTER (
        WHERE dp.account_id IS NOT NULL
          AND a.account_id IS NULL
    )
FROM banking.disp dp
LEFT JOIN banking.account a
    ON dp.account_id = a.account_id

UNION ALL

SELECT
    'card -> disp',
    COUNT(*) FILTER (
        WHERE ca.disp_id IS NULL
    ),
    COUNT(*) FILTER (
        WHERE ca.disp_id IS NOT NULL
          AND dp.disp_id IS NULL
    )
FROM banking.card ca
LEFT JOIN banking.disp dp
    ON ca.disp_id = dp.disp_id

UNION ALL

SELECT
    'loan -> account',
    COUNT(*) FILTER (
        WHERE l.account_id IS NULL
    ),
    COUNT(*) FILTER (
        WHERE l.account_id IS NOT NULL
          AND a.account_id IS NULL
    )
FROM banking.loan l
LEFT JOIN banking.account a
    ON l.account_id = a.account_id

UNION ALL

SELECT
    'trans -> account',
    COUNT(*) FILTER (
        WHERE t.account_id IS NULL
    ),
    COUNT(*) FILTER (
        WHERE t.account_id IS NOT NULL
          AND a.account_id IS NULL
    )
FROM banking.trans t
LEFT JOIN banking.account a
    ON t.account_id = a.account_id

UNION ALL

SELECT
    'bank_order -> account',
    COUNT(*) FILTER (
        WHERE bo.account_id IS NULL
    ),
    COUNT(*) FILTER (
        WHERE bo.account_id IS NOT NULL
          AND a.account_id IS NULL
    )
FROM banking.bank_order bo
LEFT JOIN banking.account a
    ON bo.account_id = a.account_id

ORDER BY relationship;


-- ============================================================
-- SECTION 5: MISSING VALUE VALIDATION - DISTRICT
-- Purpose: Count NULL values in important district columns.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE district_name IS NULL)
        AS missing_district_name,
    COUNT(*) FILTER (WHERE region IS NULL)
        AS missing_region,
    COUNT(*) FILTER (WHERE population IS NULL)
        AS missing_population,
    COUNT(*) FILTER (WHERE municipalities_under_499 IS NULL)
        AS missing_under_499,
    COUNT(*) FILTER (WHERE municipalities_500_1999 IS NULL)
        AS missing_500_1999,
    COUNT(*) FILTER (WHERE municipalities_2000_9999 IS NULL)
        AS missing_2000_9999,
    COUNT(*) FILTER (WHERE municipalities_over_10000 IS NULL)
        AS missing_over_10000,
    COUNT(*) FILTER (WHERE number_of_cities IS NULL)
        AS missing_cities,
    COUNT(*) FILTER (WHERE urban_ratio IS NULL)
        AS missing_urban_ratio,
    COUNT(*) FILTER (WHERE average_salary IS NULL)
        AS missing_average_salary,
    COUNT(*) FILTER (WHERE unemployment_1995 IS NULL)
        AS missing_unemployment_1995,
    COUNT(*) FILTER (WHERE unemployment_1996 IS NULL)
        AS missing_unemployment_1996,
    COUNT(*) FILTER (WHERE entrepreneurs_per_1000 IS NULL)
        AS missing_entrepreneurs,
    COUNT(*) FILTER (WHERE crimes_1995 IS NULL)
        AS missing_crimes_1995,
    COUNT(*) FILTER (WHERE crimes_1996 IS NULL)
        AS missing_crimes_1996
FROM banking.district;


-- ============================================================
-- SECTION 6: MISSING VALUE VALIDATION - CLIENT
-- Purpose: Check missing customer information.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE birth_number IS NULL)
        AS missing_birth_number,
    COUNT(*) FILTER (WHERE district_id IS NULL)
        AS missing_district_id
FROM banking.client;


-- ============================================================
-- SECTION 7: MISSING VALUE VALIDATION - ACCOUNT
-- Purpose: Check missing account information.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE district_id IS NULL)
        AS missing_district_id,
    COUNT(*) FILTER (WHERE frequency IS NULL)
        AS missing_frequency,
    COUNT(*) FILTER (WHERE date IS NULL)
        AS missing_date
FROM banking.account;


-- ============================================================
-- SECTION 8: MISSING VALUE VALIDATION - DISP
-- Purpose: Check missing client-account relationship data.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE client_id IS NULL)
        AS missing_client_id,
    COUNT(*) FILTER (WHERE account_id IS NULL)
        AS missing_account_id,
    COUNT(*) FILTER (WHERE type IS NULL)
        AS missing_type
FROM banking.disp;


-- ============================================================
-- SECTION 9: MISSING VALUE VALIDATION - CARD
-- Purpose: Check missing card information.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE disp_id IS NULL)
        AS missing_disp_id,
    COUNT(*) FILTER (WHERE type IS NULL)
        AS missing_type,
    COUNT(*) FILTER (WHERE issued IS NULL)
        AS missing_issued
FROM banking.card;


-- ============================================================
-- SECTION 10: MISSING VALUE VALIDATION - LOAN
-- Purpose: Check missing loan information.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE account_id IS NULL)
        AS missing_account_id,
    COUNT(*) FILTER (WHERE date IS NULL)
        AS missing_date,
    COUNT(*) FILTER (WHERE amount IS NULL)
        AS missing_amount,
    COUNT(*) FILTER (WHERE duration IS NULL)
        AS missing_duration,
    COUNT(*) FILTER (WHERE payments IS NULL)
        AS missing_payments,
    COUNT(*) FILTER (WHERE status IS NULL)
        AS missing_status
FROM banking.loan;


-- ============================================================
-- SECTION 11: MISSING VALUE VALIDATION - TRANSACTION
-- Purpose: Check missing transaction information.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE account_id IS NULL)
        AS missing_account_id,
    COUNT(*) FILTER (WHERE date IS NULL)
        AS missing_date,
    COUNT(*) FILTER (WHERE type IS NULL)
        AS missing_type,
    COUNT(*) FILTER (WHERE operation IS NULL)
        AS missing_operation,
    COUNT(*) FILTER (WHERE amount IS NULL)
        AS missing_amount,
    COUNT(*) FILTER (WHERE balance IS NULL)
        AS missing_balance,
    COUNT(*) FILTER (WHERE k_symbol IS NULL)
        AS missing_k_symbol,
    COUNT(*) FILTER (WHERE bank IS NULL)
        AS missing_bank,
    COUNT(*) FILTER (WHERE account IS NULL)
        AS missing_partner_account
FROM banking.trans;


-- ============================================================
-- SECTION 12: MISSING VALUE VALIDATION - BANK ORDER
-- Purpose: Check missing standing order information.
-- ============================================================

SELECT
    COUNT(*) FILTER (WHERE account_id IS NULL)
        AS missing_account_id,
    COUNT(*) FILTER (WHERE bank_to IS NULL)
        AS missing_bank_to,
    COUNT(*) FILTER (WHERE account_to IS NULL)
        AS missing_account_to,
    COUNT(*) FILTER (WHERE amount IS NULL)
        AS missing_amount,
    COUNT(*) FILTER (WHERE k_symbol IS NULL)
        AS missing_k_symbol
FROM banking.bank_order;