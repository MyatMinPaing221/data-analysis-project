--- Loan Portfolio Analysis
--- Step 1: Loan Status Analysis

SELECT
	status,
	COUNT(*) AS total_loans,
	ROUND(
		COUNT(*) * 100.0 /
		SUM(COUNT(*)) OVER(),2
	) AS loan_percentage,
	ROUND(
		SUM(amount)::NUMERIC,2
	) AS total_loan_amount,
	ROUND(
		AVG(amount)::NUMERIC,2
	) AS average_loan_amount
FROM banking.loan
GROUP BY status
ORDER BY total_loans DESC;

---Step 2: Loan Amount & Repayment Analysis

SELECT
	status,
	COUNT(*) AS total_loans,
	ROUND(AVG(amount)::NUMERIC,2) AS avg_loan_amount,
	ROUND(AVG(payments)::NUMERIC,2) AS avg_monthly_payment,
	ROUND(
		AVG(duration)::NUMERIC,2
	) AS avg_loan_duration
FROM banking.loan
GROUP BY status
ORDER BY total_loans DESC;

--- Step 3 : Loan Status Mapping
-- Status	Meaning
--	A		Contract finished, no problems
--	B		Contract finished, loan not paid
--	C		Running contract, OK so far
--	D		Running contract, client in debt

--- Loan Risk Analysis
--- Step 1 : 
SELECT
	CASE 
		WHEN status IN ('B', 'D') THEN 'Risk'
		ELSE 'Non-Risk'
	END AS loan_category,
	COUNT (*) AS total_loans,
	ROUND(SUM(amount)::NUMERIC,2) AS total_loan_amount,
	ROUND(
		COUNT(*) * 100.0 / SUM(COUNT(*)) OVER(),
		2
	) AS loan_percentage
FROM banking.loan
GROUP BY loan_category
ORDER BY total_loans DESC;

--- Step 2 : Risk Amount Percentage

SELECT 
	CASE
		WHEN status IN ('B','D') THEN 'Risk'
		ELSE 'Non-Risk'
	END AS loan_category,
	ROUND(
		SUM(amount)::NUMERIC * 100.0 / SUM(SUM(amount)) OVER(), 2
	) AS amount_percentage
FROM banking.loan
GROUP BY loan_category
ORDER BY amount_percentage DESC;

---Step 3 : Average Loan Comparison

SELECT 
	CASE
		WHEN status IN ('B','D') THEN 'Risk'
		ELSE 'Non-Risk'
	END AS loan_category,
	COUNT(*) AS total_loans,
	ROUND(
		AVG(amount)::NUMERIC,2
	) AS avg_loan_amount,
	ROUND(
		AVG(payments)::NUMERIC,2
	) AS avg_monthly_payment
FROM banking.loan
GROUP BY loan_category
ORDER BY avg_loan_amount;

---  Risk & Financial Analysis

--- Step 1 : Loan Risk by Region

SELECT
	d.region,
	COUNT(l.loan_id) AS total_loans,
	COUNT(
		CASE
			WHEN l.status IN ('B', 'D') THEN l.loan_id
		END
		) AS risk_loans,
	COUNT(
		CASE
			WHEN l.status IN ('A','C') THEN l.loan_id
			END
		) AS non_risk_loans,
	ROUND(
		COUNT(
		CASE
			WHEN l.status IN ('B', 'D') THEN l.loan_id
		END) * 100.0 /
		COUNT(l.loan_id), 2
		) AS risk_loan_percentage
FROM banking.loan l
JOIN banking.account a
	ON l.account_id = a.account_id
JOIN banking.district d
	ON a.district_id = d.district_id

GROUP BY d.region

ORDER BY risk_loan_percentage DESC;

--- Step 2 : Loan Risk By District
SELECT
	d.district_id,
	d.district_name,
	d.region,
	COUNT(l.loan_id) AS total_loans,
	COUNT(
		CASE
			WHEN l.status IN ('B', 'D') THEN l.loan_id
		END
		) AS risk_loans,
	ROUND(
		COUNT(
		CASE
			WHEN l.status IN ('B', 'D') THEN l.loan_id
		END) * 100.0 /
		COUNT(l.loan_id), 2
		) AS risk_loan_percentage
FROM banking.loan l
JOIN banking.account a
	ON l.account_id = a.account_id
JOIN banking.district d
	ON a.district_id = d.district_id

GROUP BY d.district_id, d.district_name, d.region

ORDER BY risk_loan_percentage DESC;

--- Step 3 : Risk Loan Amount Vs Non-Risk Loan Amount

SELECT
	CASE
		WHEN status IN ('B', 'D') THEN 'Risk'
		ELSE 'Non-Risk'
		END AS loan_category,

	COUNT(*) AS total_loans,

	ROUND(SUM(amount)::NUMERIC,2) AS total_loan_amount,

	ROUND(
		SUM(amount) * 100.0 / 
		SUM(SUM(amount)) OVER(), 2
	) AS loan_amount_percentage,

	ROUND (AVG(amount)::NUMERIC,2) AS avg_loan_amount

FROM banking.loan

GROUP BY loan_category

ORDER BY total_loan_amount DESC;

---Step 4 : Regional Financial Exposure

SELECT
	d.region,
	COUNT(l.loan_id) AS total_loans,
	COUNT(
		CASE
			WHEN l.status IN ('B', 'D') THEN l.loan_id
			END
	) AS risk_loans,

	ROUND(
		SUM(
			CASE WHEN l.status IN ('B','D') THEN l.amount
			ELSE 0
			END
		)::NUMERIC,
		2
	) AS risk_loan_amount,

	ROUND(
		SUM(
			CASE WHEN l.status IN ('A', 'C')
			THEN l.amount
			ELSE 0
			END
		)::NUMERIC,
		2
	) AS non_risk_loan_amount
FROM banking.loan l
JOIN banking.account a
	ON l.account_id = a.account_id
JOIN banking.district d
	ON a.district_id = d.district_id

GROUP BY d.region

ORDER BY risk_loan_amount DESC;