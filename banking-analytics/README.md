# 🏦 Banking Data Analysis with SQL (PostgreSQL)

An end-to-end SQL analytics project on a relational banking database: customers, accounts, transactions, loans and credit cards. The project covers the full analyst workflow. It starts with **schema design and data quality validation**, then moves through **customer, regional, transaction, loan risk, card and segmentation analysis** to answer real business questions a retail bank would ask.

---

## 📌 Project Objectives

- Design a normalized relational schema with **primary and foreign key constraints**
- Validate imported data for **completeness and referential integrity**
- Analyze the **customer and account base** and how they relate
- Compare **regional performance** by customers, accounts, balances and transaction activity
- Assess **loan portfolio risk** by status, region and district
- Explore **credit card adoption** and issuance trends
- **Segment customers** by account balance and by transaction activity

---

## 🗂️ Dataset & Schema

The database uses the `banking` schema with 8 related tables:

| Table | Description | Key Columns |
|---|---|---|
| `district` | Demographic and economic data per district | `district_id` (PK), `district_name`, `region`, `population`, `average_salary`, `unemployment_1995/1996`, `crimes_1995/1996` |
| `client` | Bank customers | `client_id` (PK), `birth_number`, `district_id` (FK) |
| `account` | Bank accounts | `account_id` (PK), `district_id` (FK), `frequency`, `date` |
| `disp` | Bridge table linking clients to accounts (OWNER / DISPONENT) | `disp_id` (PK), `client_id` (FK), `account_id` (FK), `type` |
| `card` | Credit cards issued to account holders | `card_id` (PK), `disp_id` (FK), `type`, `issued` |
| `loan` | Loans granted to accounts | `loan_id` (PK), `account_id` (FK), `amount`, `duration`, `payments`, `status` |
| `trans` | Account transactions | `trans_id` (PK), `account_id` (FK), `date`, `type`, `operation`, `amount`, `balance` |
| `bank_order` | Standing (permanent) payment orders | `account_id` (FK), `bank_to`, `account_to`, `amount`, `k_symbol` |

### Entity Relationship Overview

```
district ──< client ──< disp >── account >── district
                         │          │
                         └──< card  ├──< loan
                                    ├──< trans
                                    └──< bank_order
```

- One **district** has many clients and many accounts
- **disp** resolves the many-to-many relationship between clients and accounts
- **card** is linked to a disposition (`disp`), not directly to an account
- **loan**, **trans** and **bank_order** are children of `account`

---

## 📁 Project Structure

| File | Purpose |
|---|---|
| `Create_Schema__Tables_and_Relationships.sql` | Creates the `banking` schema and all tables with PK/FK constraints |
| `02_Data_Cleaning.sql` | Converts empty strings, space-only values and the `'0'` account placeholder to `NULL` in `trans` and `bank_order`, with before/after checks |
| `Data_Quality_Validation.sql` | Row counts, PK/FK constraint checks, orphan/NULL FK checks, missing-value checks per table |
| `03_Customer_Account_Analysis.sql` | Total customers, accounts, client-account relationships, ownership split, multi-account customers |
| `04_Regional_Analysis.sql` | Accounts and customers by district/region, accounts-per-customer, average balance and transaction activity by region |
| `05_Transaction_Analysis.sql` | Transaction mix by type and operation, monthly transaction trends |
| `06_Loan_Risk_Analysis.sql` | Loan status breakdown, risk vs non-risk loans, risk by region/district, regional financial exposure |
| `07_Credit_Card_Analysis.sql` | Card types, card types by region, card issuance by year |
| `08_Customer_Segmentation.sql` | Balance quartiles and balance-based customer segments |
| `09_Customer_Behavior_Analysis.sql` | Per-customer transaction activity, rankings, activity segments, behavior by transaction type |

**Run order:** Schema → CSV Import → Data Cleaning → Data Quality Validation → `03` through `09`.

---

## 🔍 Analysis Breakdown

### 0. Data Cleaning
The raw CSVs hide missing values in two ways that `IS NULL` checks cannot see:
1. **Blank text:** an empty string (`''`) or a single space (`' '`)
2. **Placeholder value:** `trans.account = '0'` on 21,881 cash and card withdrawals, meaning "no partner account"

Steps:
- **Before check:** counts blank values and NULLs per column
- **Clean:** `UPDATE ... SET col = NULL WHERE TRIM(col) = ''` catches both `''` and `' '`; a separate `UPDATE` converts the `'0'` placeholder
- **After check:** confirms 0 blanks remain

| Column | Converted to NULL | Total NULL After Cleaning |
|---|---|---|
| `trans.operation` | 183,114 blanks | 183,114 |
| `trans.k_symbol` | 535,304 blanks | 535,314 |
| `trans.bank` | 21,881 blanks | 782,812 |
| `trans.account` | 21,881 `'0'` placeholders | 782,812 |
| `bank_order.k_symbol` | 1,379 blanks | 1,379 |

**How the placeholder was found:** `missing_bank` and `missing_partner_account` should match, because a transaction with no partner bank has no partner account. They differed by 21,881. Filtering those rows (`bank IS NULL AND account IS NOT NULL`) and grouping them showed every one had `account = '0'`. After cleaning, both columns have 782,812 NULLs.

The script is **safe to re-run**: once the blanks are converted, a second run updates 0 rows.

### 1. Data Quality Validation
Runs before any analysis so results can be trusted.
- **Row count validation** across all 8 tables in a single `UNION ALL` report
- **Constraint checks** via `information_schema` to confirm every expected PK and FK exists
- **Referential integrity:** NULL FKs and invalid (orphan) FKs are reported **separately** for each relationship, using `LEFT JOIN` + `COUNT(*) FILTER (WHERE ...)`
- **Missing-value profiling** for every important column in each table

### 2. Customer & Account Analysis
- How many customers, accounts and client-account links exist?
- What share of relationships are **OWNER** vs **DISPONENT**?
- How many customers **own more than one account**?

### 3. Regional Analysis
- Which districts and regions have the most **accounts** and **customers** (with % share)?
- What is the **accounts-per-customer** ratio per region?
- What is the **average latest account balance** per region?
- Which region has the highest **transaction activity** and average transaction amount?

### 4. Transaction Analysis
- Transaction mix by **type** (credit/withdrawal) and by **operation**, with count share and total amount
- **Monthly trends** in transaction volume, total value and average value

### 5. Loan Risk Analysis
Loan status mapping:

| Status | Meaning | Category |
|---|---|---|
| A | Contract finished, no problems | Non-Risk |
| B | Contract finished, loan not paid | **Risk** |
| C | Running contract, OK so far | Non-Risk |
| D | Running contract, client in debt | **Risk** |

- Loan count, total and average amount, average monthly payment and duration by status
- **Risk vs Non-Risk** share by loan count and by loan amount
- **Risk loan %** by region and by district
- **Regional financial exposure:** risk loan amount vs non-risk loan amount per region

### 6. Credit Card Analysis
- Distribution of card types (e.g. classic, junior, gold)
- Card types by region (card → disp → account → district)
- Card issuance trend by year (parsing the `issued` text field with `TO_DATE`)

### 7. Customer Segmentation (Balance-Based)
1. Compute each owner's **latest account balance** (`ROW_NUMBER()` over date and trans_id)
2. Calculate **Q1, median and Q3** using `PERCENTILE_CONT`
3. Assign segments from the quartile cut-offs:

| Segment | Rule |
|---|---|
| Low Balance | balance < Q1 (23,074.93) |
| Medium Balance | Q1 ≤ balance < Median (38,494.55) |
| High Balance | Median ≤ balance ≤ Q3 (60,589.40) |
| Very High Balance | balance > Q3 |

4. Report customer count, % share, total balance and average balance per segment

### 8. Customer Behavior Analysis
- Transaction count, total value and average value **per customer**
- Customer rankings by transaction **count** and by transaction **value** (`DENSE_RANK`)
- Activity segments: **High** (≥ 500 transactions), **Medium** (200–499), **Low** (< 200)
- Behavior by transaction type: volume, active customers, total and average amount

---

## 🛠️ SQL Techniques Used

| Technique | Where |
|---|---|
| DDL with inline `PRIMARY KEY` / `REFERENCES` | Schema creation |
| `information_schema` metadata queries | Constraint validation |
| `COUNT(*) FILTER (WHERE ...)` | Data quality, NULL / orphan FK checks |
| `LEFT JOIN` vs `INNER JOIN` | Keeping zero-count districts; orphan detection |
| Window functions: `SUM(COUNT(*)) OVER ()` | % of total calculations |
| `ROW_NUMBER() OVER (PARTITION BY ... ORDER BY ...)` | Latest balance per account |
| `DENSE_RANK()` | Customer rankings |
| `PERCENTILE_CONT ... WITHIN GROUP` | Balance quartiles |
| CTEs (`WITH`) | Multi-step segmentation logic |
| `CASE WHEN` | Risk classification and segmentation |
| Conditional aggregation (`COUNT(CASE ...)`, `SUM(CASE ...)`) | Risk vs non-risk metrics in one pass |
| `NULLIF` | Safe division |
| `DATE_TRUNC`, `EXTRACT`, `TO_DATE` | Time-based trends |
| `UNION ALL` | Consolidated validation reports |

---

## 📊 Key Findings

### Data Quality
- **8 tables loaded:** 77 districts, 5,369 clients, 4,500 accounts, 5,369 dispositions, 892 cards, 682 loans, **1,056,320 transactions** (Jan 1993 – Dec 1998), 6,471 standing orders
- **Referential integrity is clean:** 0 NULL and 0 orphan foreign keys across all 8 relationships
- **District:** only 1 district (Jesenik) is missing `unemployment_1995` and `crimes_1995`
- **Transactions:** all core columns (`account_id`, `date`, `type`, `amount`, `balance`) are complete. 183,114 rows have no `operation`, and all of them are interest credits (`k_symbol = 'UROK'`). 782,812 rows have no partner bank or account because they are cash or internal transactions. These NULLs follow business logic and are not data errors

### Customers & Accounts
- **5,369 customers** linked to **4,500 accounts**: 83.81% OWNER and 16.19% DISPONENT (authorized user)
- **No customer owns more than one account.** Each account has exactly one owner, and joint use happens through DISPONENT links instead

### Regional
| Region | Customers | Accounts | Avg Latest Balance | Transactions |
|---|---|---|---|---|
| south Moravia | 937 (17.45%) | 778 | 43,727 | 181,751 |
| north Moravia | 920 (17.14%) | 793 | 44,136 | **191,633** |
| central Bohemia | 664 (12.37%) | 574 | 43,818 | 134,543 |
| Prague | 663 (12.35%) | 554 | **44,940** | 132,613 |
| east Bohemia | 660 (12.29%) | 544 | 43,494 | 121,735 |
| north Bohemia | 561 (10.45%) | 457 | 44,128 | 107,171 |
| west Bohemia | 515 (9.59%) | 430 | 43,637 | 101,332 |
| south Bohemia | 449 (8.36%) | 370 | 41,841 | 85,542 |

- The **Moravia regions** hold about 35% of customers and generate the most transactions
- **Prague** (district Hl.m. Praha) is the single largest district, with 554 accounts (12.31%)
- Average balances are very similar across regions (41.8K–44.9K), so balance does not separate regions much

### Transactions
- **Credits (PRIJEM)** make up 38.35% of transactions but bring in the most value (3.23B). **Debits (VYDAJ)** are 60.07% of transactions (2.82B)
- **Cash withdrawal (VYBER)** is the most common operation (41.17%). Card withdrawals (VYBER KARTOU) are only 0.76%, so the customer base was still mostly cash-based
- Monthly transaction volume grew steadily from **177 (Jan 1993)** to about **25,000+ per month in 1998**

### Loan Risk
| Status | Meaning | Loans | Share | Avg Amount |
|---|---|---|---|---|
| C | Running, OK | 403 | 59.09% | 171,410 |
| A | Finished, no problems | 203 | 29.77% | 91,641 |
| D | Running, client in debt | 45 | 6.60% | **249,285** |
| B | Finished, not paid | 31 | 4.55% | 140,721 |

- **11.14% of loans are Risk (B/D)**, but they make up **15.09% of the loan value**
- Risk loans are larger on average (**205,002 vs 144,689**) and have higher monthly payments (5,331 vs 4,048)
- **Highest-risk regions:** west Bohemia (15.79%), north Moravia (15.38%), south Bohemia (15.00%)
- **north Bohemia** is the safest region: 1 risk loan out of 61 (1.64%)
- **north Moravia has the largest risk exposure** at 3.87M in risk loan amount
- District-level risk rates (e.g. 50% in Domazlice) come from very small samples (2–6 loans), so read them with caution

### Credit Cards
- **892 cards:** classic 659 (73.9%), junior 145 (16.3%), gold 88 (9.9%)
- Only about **20% of accounts have a card** (892 / 4,500)
- Card issuance grew fast: **1 (1993) → 116 (1996) → 449 (1998)**
- north Moravia has the most gold cards (20)

### Balance Segmentation
Quartile cut-offs: **Q1 = 23,074.93 · Median = 38,494.55 · Q3 = 60,589.40**

| Segment | Customers | Total Balance | Avg Balance | Share of Total Balance |
|---|---|---|---|---|
| Very High Balance | 1,125 | 90.0M | 80,006 | **45.7%** |
| High Balance | 1,125 | 55.0M | 48,928 | 27.9% |
| Medium Balance | 1,125 | 33.7M | 29,957 | 17.1% |
| Low Balance | 1,125 | 18.4M | 16,345 | 9.3% |

- Segments are equal-sized (25% each) because they are built from quartiles
- **The top 25% of customers hold almost half (45.7%) of all deposits**
- 39 accounts end with a **negative balance** (lowest: -25,821.20)

### Customer Activity
| Segment | Customers | Share | Avg Transactions |
|---|---|---|---|
| High Activity (≥ 500) | 119 | 2.64% | 562 |
| Medium Activity (200–499) | 2,236 | 49.69% | 321 |
| Low Activity (< 200) | 2,145 | 47.67% | 127 |

- The most active customer made 675 transactions. The highest-value customer moved 7.62M

---

## 💡 Business Recommendations

1. **Tighten credit checks on large loans.** Risk loans are about 42% larger on average than non-risk loans, and status D loans average 249K. Large loan applications need stricter checks, especially in west Bohemia, north Moravia and south Bohemia
2. **Prioritize north Moravia for collections.** It has the highest risk loan amount (3.87M) and the second-highest risk rate
3. **Learn from north Bohemia.** Its 1.64% risk rate is far below the 11.14% average, so its lending practices are worth reviewing
4. **Grow card adoption.** Only about 20% of accounts have a card, and card withdrawals are under 1% of transactions. Promoting cards could move customers away from cash
5. **Protect high-value depositors.** The Very High Balance segment holds 45.7% of deposits. Retention programs and premium products (e.g. gold cards) for this segment protect the bank's funding base
6. **Re-engage low-activity customers.** 47.67% of customers are Low Activity and are candidates for engagement campaigns
7. **Follow up on overdrawn accounts.** The 39 accounts with a negative latest balance need monitoring

---

## 📖 Czech Code Reference

The dataset uses Czech codes:

| Code | Meaning |
|---|---|
| `PRIJEM` | Credit (money in) |
| `VYDAJ` | Debit (money out) |
| `VYBER` (type) | Cash withdrawal |
| `VKLAD` | Cash deposit |
| `VYBER` (operation) | Cash withdrawal |
| `VYBER KARTOU` | Credit card withdrawal |
| `PREVOD Z UCTU` | Collection from another bank |
| `PREVOD NA UCET` | Remittance to another bank |
| `UROK` (k_symbol) | Interest credited |
| `POPLATEK MESICNE` | Monthly statement fee |

---

## 🧹 Data Preparation Notes

- Raw CSVs are semicolon-delimited, with dates stored as `YYMMDD` integers. Dates were converted using `TO_DATE('19' || date, 'YYYYMMDD')`
- `?` values in `district` were converted to `NULL`
- Empty strings and space-only values in `trans` (`operation`, `k_symbol`, `bank`, `account`) and in `bank_order.k_symbol` were converted to `NULL` by `02_Data_Cleaning.sql`
- The placeholder `trans.account = '0'` (no partner account) was converted to `NULL`
- `card.issued` was kept as text (e.g. `931107 00:00:00`) and parsed inside the analysis query
- `order.csv` was loaded into the `bank_order` table

---

## ▶️ How to Run

1. Install **PostgreSQL** (and optionally pgAdmin or DBeaver)
2. Run `Create_Schema__Tables_and_Relationships.sql` to create the schema and tables
3. Import the CSV data into each table (parent tables first: `district` → `client` → `account` → `disp` → `card`, `loan`, `trans`, `bank_order`)
4. Run `02_Data_Cleaning.sql` to convert blank values to `NULL`
5. Run `Data_Quality_Validation.sql` and confirm there are no unexpected NULL or orphan keys
6. Run the analysis files `03` through `09` in order

---

## 🚀 Future Improvements

- Calculate segmentation thresholds dynamically in a CTE instead of hard-coding quartile values
- Join `district` demographics (salary, unemployment, crime) with loan risk to test correlations
- Derive customer **age and gender** from `birth_number` for demographic segmentation
- Build a **Power BI / Tableau dashboard** on top of these queries
- Add indexes on frequently joined FK columns (`trans.account_id`, `disp.client_id`) for performance

---

## 👤 Author

**Myat Min Paing**, Data Analyst
GitHub: [MyatMinPaing221](https://github.com/MyatMinPaing221)
