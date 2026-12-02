--- Business Question

--- SECTION 1 : TOTAL CUSTOMERS

SELECT 
	COUNT(*) AS total_customers
FROM banking.client;

--- SECTION 2 : TOTAL BANK ACCOUNTS

SELECT
	COUNT(*) AS total_accounts
FROM banking.account;

---SECTION 3 : CUSTOMER-ACCOUNT RELATIONSHIPS

SELECT
	COUNT(*) AS total_relationships,
	COUNT(DISTINCT client_id) AS linked_customers,
	COUNT(DISTINCT account_id) AS linked_accounts
FROM banking.disp;

--- SECTION 4 : ACCOUNT OWNERSHIP ANALYSIS

SELECT
	type AS relationship_type,
	COUNT (*) AS total_records,
	ROUND(
		COUNT(*) * 100.0/
		SUM(COUNT(*)) OVER (), 2
	) AS percentage
FROM banking.disp
GROUP BY type
ORDER BY total_records DESC;


---SECTION 5 : CUSTOMERS WITH MULTIPLE ACCOUNTS
---Question : How many customers have more than one bank account?
SELECT
	COUNT(*) AS customers_with_multiple_accounts
FROM (
	SELECT
		client_id,
		COUNT(DISTINCT account_id) AS total_accounts
	FROM banking.disp
	WHERE type = 'OWNER'
	GROUP BY client_id
	HAVING COUNT(DISTINCT account_id) > 1
) AS customer_accounts;