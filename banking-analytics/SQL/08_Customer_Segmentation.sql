--- Customer Segmentation
--- Step 1 : Find Customer Balance Quartiles
WITH latest_balance AS (
	SELECT
		account_id,
		balance,
		ROW_NUMBER () OVER (
			PARTITION BY account_id
			ORDER BY date DESC, trans_id DESC
		) AS rn
	FROM banking.trans
),
customer_balance AS (
	SELECT
		dp.client_id,
		lb.balance
	FROM banking.disp dp
	JOIN latest_balance lb
		ON dp.account_id = lb.account_id
	WHERE dp.type = 'OWNER'
	AND lb.rn = 1
)
SELECT
	ROUND(
		PERCENTILE_CONT(0.25)
		WITHIN GROUP (ORDER BY balance)::NUMERIC,2
	) AS q1_balance,
	ROUND(
		PERCENTILE_CONT(0.5)
		WITHIN GROUP (ORDER BY balance)::NUMERIC,2
	) AS median_balance,
	ROUND(
		PERCENTILE_CONT(0.75)
		WITHIN GROUP (ORDER BY balance)::NUMERIC,2
	) AS q3_balance
FROM customer_balance;

--- Step 2 : Customer Segmentation

WITH latest_balance AS (
	SELECT
		account_id,
		balance,
		ROW_NUMBER() OVER(
			PARTITION BY account_id
			ORDER BY date DESC, trans_id DESC
		) AS rn
	FROM banking.trans
),
customer_balance AS (
	SELECT
		dp.client_id,
		lb.balance
	FROM banking.disp dp
	JOIN latest_balance lb
		ON dp.account_id = lb.account_id
	WHERE dp.type = 'OWNER'
	AND lb.rn = 1
)
SELECT
	client_id,
	balance,
	CASE
		WHEN balance < 23074.93 THEN 'Low Balance'
		WHEN balance < 38494.55 THEN 'Medium Balance'
		WHEN balance <= 60589.40 THEN 'High Balance'
		ELSE 'Very High Balance'
	END AS customer_segment
FROM customer_balance
ORDER BY balance;

--- Step 3 : Customer Count by Segment

WITH latest_balance AS (
	SELECT
		account_id,
		balance,
		ROW_NUMBER() OVER(
			PARTITION BY account_id
			ORDER BY date DESC, trans_id DESC
		) AS rn
	FROM banking.trans
),
customer_balance AS (
	SELECT
		dp.client_id,
		lb.balance
	FROM banking.disp dp
	JOIN latest_balance lb
		ON dp.account_id = lb.account_id
	WHERE dp.type = 'OWNER'
	AND lb.rn = 1
),
customer_segment AS(	
	SELECT
		client_id,
		balance,
		CASE
			WHEN balance < 23074.93 THEN 'Low Balance'
			WHEN balance < 38494.55 THEN 'Medium Balance'
			WHEN balance <= 60589.40 THEN 'High Balance'
			ELSE 'Very High Balance'
		END AS segment
	FROM customer_balance
)
SELECT
	segment,
	COUNT (*) AS total_customers,
	ROUND (
		COUNT(*) * 100.0/ SUM(COUNT(*)) OVER (), 2
	) AS customer_percentage
FROM customer_segment
GROUP BY segment
ORDER BY total_customers DESC;

--- Step 4 – Total Balance by Segment

WITH latest_balance AS (
	SELECT
		account_id,
		balance,
		ROW_NUMBER() OVER(
			PARTITION BY account_id
			ORDER BY date DESC, trans_id DESC
		) AS rn
	FROM banking.trans
),
customer_balance AS (
	SELECT
		dp.client_id,
		lb.balance
	FROM banking.disp dp
	JOIN latest_balance lb
		ON dp.account_id = lb.account_id
	WHERE dp.type = 'OWNER'
	AND lb.rn = 1
),
customer_segment AS(	
	SELECT
		client_id,
		balance,
		CASE
			WHEN balance < 23074.93 THEN 'Low Balance'
			WHEN balance < 38494.55 THEN 'Medium Balance'
			WHEN balance <= 60589.40 THEN 'High Balance'
			ELSE 'Very High Balance'
		END AS segment
	FROM customer_balance
)
SELECT
	segment,
	COUNT (*) AS total_customers,
	ROUND(SUM(balance)::NUMERIC, 2) AS total_balance,
    ROUND(AVG(balance)::NUMERIC, 2) AS average_balance
FROM customer_segment
GROUP BY segment
ORDER BY total_customers DESC;
