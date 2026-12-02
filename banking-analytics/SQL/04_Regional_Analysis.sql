--- SECTION 6: Account Distribution by District
--- Question : Which districts have the highest number of bank accounts?

SELECT
	d.district_id,
	d.district_name,
	d.region,
	COUNT(a.account_id) AS total_accounts,

	ROUND(
		COUNT(a.account_id) * 100.0/
		SUM(COUNT(a.account_id)) OVER (), 2
	) AS account_percentage
FROM banking.district d

LEFT JOIN banking.account a
	ON d.district_id = a.district_id

GROUP BY 
	d.district_id,
	d.district_name,
	d.region

ORDER BY 
	total_accounts DESC;


---SECTION 7 : Customer Distribution by District
--- Question : Which districts have the highest number of customers?

SELECT
	d.district_id,
	d.district_name,
	COUNT(c.client_id) AS total_customers,

	ROUND(
		COUNT(c.client_id) * 100.0/
		SUM(COUNT(c.client_id)) OVER (),2
	) AS client_percentage

FROM banking.district d

LEFT JOIN banking.client c
	ON d.district_id = c.district_id

GROUP BY 
	d.district_id,
	d.district_name,
	d.region

ORDER BY total_customers DESC;


---SECTION 8 : Customer Distribution by Region
--- Question : Which region has the highest number of customers?

SELECT
	d.region,
	COUNT(c.client_id) AS total_customers,

	ROUND(
		COUNT(c.client_id) * 100.0/
		SUM(COUNT(c.client_id)) OVER (),2
	) AS client_percentage

FROM banking.district d

LEFT JOIN banking.client c
	ON d.district_id = c.district_id

GROUP BY 
	d.region

ORDER BY total_customers DESC;

---SECTION 9 : Account Distribution by Region

SELECT
	d.region,
	COUNT(a.account_id) AS total_accounts,

	ROUND(
		COUNT(a.account_id) * 100.0/
		SUM(COUNT(a.account_id)) OVER (),2
	) AS account_percentage

FROM banking.district d

LEFT JOIN banking.account a
	ON d.district_id = a.district_id

GROUP BY 
	d.region

ORDER BY total_accounts DESC;


--- SECTION 10 : Customer Vs Account Distribution

SELECT
	d.region,
	COUNT (DISTINCT c.client_id) AS total_customers,
	COUNT (DISTINCT a.account_id) AS total_accounts,

	ROUND(
		COUNT(DISTINCT a.account_id) ::NUMERIC /
		NULLIF(COUNT(DISTINCT c.client_id),0),
		2
	) AS accounts_per_customer

FROM banking.district d

LEFT JOIN banking.client c
	ON d.district_id = c.district_id
LEFT JOIN banking.account a
	ON d.district_id = a.district_id

GROUP BY d.region

ORDER BY accounts_per_customer DESC;


---SECTION 11 : Average Account Balance by Region

WITH latest_account_balance AS(

	SELECT
		account_id,
		trans_id,
		date,
		balance,
		ROW_NUMBER() OVER(
			PARTITION BY account_id
			ORDER BY date DESC,trans_id DESC
		)AS rn
	FROM banking.trans
),

account_latest_balance AS (
	SELECT
		d.region,
		a.account_id,
		lab.balance
	
	FROM banking.account a
	
	JOIN banking.district d
		ON a.district_id = d.district_id
	
	JOIN latest_account_balance lab
		ON a.account_id = lab.account_id
	
	WHERE lab.rn = 1
)

SELECT
	region,
	COUNT(account_id) AS total_accounts,
	ROUND(
		AVG(balance)::NUMERIC, 2
	) AS average_account_balance
FROM account_latest_balance
GROUP BY region
ORDER BY average_account_balance DESC;


---SECTION 12 : Transaction Activity by Region
--- Question : How many transation in each Region?
--- Question : Which Region has Highest Transaction Activity?
--- Question : Average Transaction Amount?

SELECT
	d.region,
	COUNT(t.trans_id) AS total_transactions,
	COUNT(DISTINCT a.account_id) AS active_accounts,

	ROUND(
		AVG(t.amount)::NUMERIC,
		2
	) AS average_transaction_amount
FROM banking.district d
JOIN banking.account a
	ON d.district_id = a.district_id
JOIN banking.trans t
	ON a.account_id = t.account_id
GROUP BY region
ORDER BY total_transactions DESC;