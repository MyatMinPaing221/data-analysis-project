-- ============================================================
-- SECTION 1: CREATE SCHEMA
-- ============================================================

CREATE SCHEMA banking;


-- ============================================================
-- SECTION 2: CREATE TABLES WITH INLINE CONSTRAINTS
-- ============================================================

-- Parent table: district
CREATE TABLE banking.district (
    district_id INTEGER PRIMARY KEY,
    district_name VARCHAR(100),
    region VARCHAR(100),
    population INTEGER,
    municipalities_under_499 INTEGER,
    municipalities_500_1999 INTEGER,
    municipalities_2000_9999 INTEGER,
    municipalities_over_10000 INTEGER,
    number_of_cities INTEGER,
    urban_ratio NUMERIC(6,2),
    average_salary NUMERIC(12,2),
    unemployment_1995 NUMERIC(6,2),
    unemployment_1996 NUMERIC(6,2),
    entrepreneurs_per_1000 NUMERIC(8,2),
    crimes_1995 INTEGER,
    crimes_1996 INTEGER
);

-- Parent table: client
CREATE TABLE banking.client (
    client_id INTEGER PRIMARY KEY,
    birth_number VARCHAR(20),
    district_id INTEGER REFERENCES banking.district(district_id)
);

-- Parent table: account
CREATE TABLE banking.account (
    account_id INTEGER PRIMARY KEY,
    district_id INTEGER REFERENCES banking.district(district_id),
    frequency VARCHAR(50),
    date DATE
);

-- Relationship table: client <-> account
CREATE TABLE banking.disp (
    disp_id INTEGER PRIMARY KEY,
    client_id INTEGER REFERENCES banking.client(client_id),
    account_id INTEGER REFERENCES banking.account(account_id),
    type VARCHAR(20)
);

-- Child table: card
CREATE TABLE banking.card (
    card_id INTEGER PRIMARY KEY,
    disp_id INTEGER REFERENCES banking.disp(disp_id),
    type VARCHAR(20),
    issued VARCHAR(20)
);

-- Child table: loan
CREATE TABLE banking.loan (
    loan_id INTEGER PRIMARY KEY,
    account_id INTEGER REFERENCES banking.account(account_id),
    date DATE,
    amount NUMERIC(12,2),
    duration INTEGER,
    payments NUMERIC(12,2),
    status VARCHAR(20)
);

-- Child table: trans
CREATE TABLE banking.trans (
    trans_id INTEGER PRIMARY KEY,
    account_id INTEGER REFERENCES banking.account(account_id),
    date DATE,
    type VARCHAR(20),
    operation VARCHAR(50),
    amount NUMERIC(12,2),
    balance NUMERIC(12,2),
    k_symbol VARCHAR(50),
    bank VARCHAR(10),
    account VARCHAR(20)
);

-- Child table: bank_order
CREATE TABLE banking.bank_order (
    order_id INTEGER PRIMARY KEY,
    account_id INTEGER REFERENCES banking.account(account_id),
    bank_to VARCHAR(10),
    account_to VARCHAR(20),
    amount NUMERIC(12,2),
    k_symbol VARCHAR(50)
);