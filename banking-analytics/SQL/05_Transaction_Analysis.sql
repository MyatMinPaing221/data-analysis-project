--- SECTION 13 : Transaction Type Analysis

SELECT
	type,
	COUNT(*) AS total_transactions,
	ROUND(
		COUNT(*) * 100.0 / SUM(COUNT(*))OVER(),2
	) AS transaction_percentage,
	ROUND(
		SUM(amount)::NUMERIC,2
	) AS total_amount
FROM banking.trans

GROUP BY type

ORDER BY total_transactions DESC;


--- SECTION 14 : Transaction Operation Analysis

SELECT
	operation,
	COUNT(*) AS total_transactions,
	ROUND(
		COUNT(*) * 100.0 /
		SUM(COUNT(*)) OVER(), 2
	) AS transaction_percentage,
	ROUND(
		SUM(amount)::NUMERIC,2
	) AS total_amount
FROM banking.trans
GROUP BY operation
ORDER BY total_transactions DESC;

--- Monthly Transaction Trends
SELECT
	DATE_TRUNC('month', date)::DATE AS transaction_month,

	COUNT(*) AS total_transactions,

	ROUND(
		SUM(amount)::NUMERIC,2
	) AS total_transaction_amount,

	ROUND(
		AVG(amount)::NUMERIC,2
	) AS avg_transaction_amount
FROM banking.trans
GROUP BY DATE_TRUNC('month', date)
ORDER BY transaction_month;