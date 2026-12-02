--- Transaction & Customer Behavior Analysis
--- Step 1: Transaction Activity by Customer

SELECT
	dp.client_id,
	COUNT(t.trans_id) AS total_transactions,

	ROUND(
		SUM(t.amount)::NUMERIC,
		2
	) AS total_transaction_amount,

	ROUND(
		AVG(t.amount)::NUMERIC,
		2
	) AS avg_transaction_amount

FROM banking.disp dp
JOIN banking.trans t
	ON dp.account_id = t.account_id

WHERE dp.type = 'OWNER'

GROUP BY dp.client_id

ORDER BY total_transactions DESC;

---Step 2 : Customer Transaction Ranking

SELECT
	dp.client_id,
	COUNT(t.trans_id) AS total_transactions,

	DENSE_RANK() OVER(
		ORDER BY COUNT(t.trans_id) DESC
	) AS customer_rank

FROM banking.disp dp
JOIN banking.trans t
	ON dp.account_id = t.account_id

WHERE dp.type = 'OWNER'

GROUP BY dp.client_id

ORDER BY customer_rank;

---Step 3 : Customer Transaction Value Ranking

SELECT
	dp.client_id,
	COUNT(t.trans_id) AS total_transactions,

	ROUND(
		SUM(t.amount)::NUMERIC,2
	) AS total_transaction_amount,
	
	DENSE_RANK() OVER(
		ORDER BY SUM(t.amount)::NUMERIC DESC
	) AS amount_rank

FROM banking.disp dp
JOIN banking.trans t
	ON dp.account_id = t.account_id

WHERE dp.type = 'OWNER'

GROUP BY dp.client_id

ORDER BY amount_rank;

--- Step 4 : Customer Activity Segmentation

WITH customer_activity AS(
	SELECT
		dp.client_id,
		COUNT(t.trans_id) AS total_transactions
	FROM banking.disp dp
	JOIN banking.trans t
		ON dp.account_id = t.account_id
	WHERE dp.type = 'OWNER'
	GROUP BY dp.client_id
),
customer_segment AS(
	SELECT
		client_id,
		total_transactions,
		CASE
			WHEN total_transactions >= 500 THEN 'High Activity'
			WHEN total_transactions >= 200 THEN 'Medium Activity'
			ELSE 'Low Activity'
		END AS activity_segment
	FROM customer_activity
)

SELECT 
	activity_segment,
	
	COUNT(*) AS total_customers,
	
	ROUND(
		COUNT(*) *100.0/
		SUM(COUNT(*)) OVER (),2
	) AS customer_percentage,

	ROUND(
		AVG(total_transactions)::NUMERIC, 2
	) AS avg_transactions
FROM customer_segment
GROUP BY activity_segment
ORDER BY avg_transactions DESC;

---Step 5 : Customer Transaction Behavior By Type

SELECT
    t.type AS transaction_type,

    COUNT(*) AS total_transactions,

    COUNT(DISTINCT dp.client_id) AS active_customers,

    ROUND(
        COUNT(*) * 100.0 /
        SUM(COUNT(*)) OVER (),
        2
    ) AS transaction_percentage,

    ROUND(
        SUM(t.amount)::NUMERIC,
        2
    ) AS total_amount,

    ROUND(
        AVG(t.amount)::NUMERIC,
        2
    ) AS average_transaction_amount

FROM banking.disp dp

JOIN banking.trans t
    ON dp.account_id = t.account_id

WHERE dp.type = 'OWNER'

GROUP BY t.type

ORDER BY total_transactions DESC;