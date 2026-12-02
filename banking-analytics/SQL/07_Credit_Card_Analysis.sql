---CREDIT CARD ANALYSIS

SELECT
	type AS card_type,
	COUNT(*) AS total_cards
FROM banking.card
GROUP BY type
ORDER BY total_cards DESC;

--- Step 2 : Card Type by Region

SELECT
	d.region,
	c.type AS card_type,
	COUNT(*) AS total_cards
FROM banking.card c
JOIN banking.disp dp
	ON c.disp_id = dp.disp_id
JOIN banking.account a
	ON a.account_id = dp.account_id
JOIN banking.district d
	ON d.district_id = a.district_id
GROUP BY d.region, c.type
ORDER BY total_cards DESC;


--- Step 3 : Card Issuance by Year

SELECT
	EXTRACT(
		YEAR FROM TO_DATE(LEFT(issued,6), 'YYMMDD')
	) AS issue_year,
	COUNT(*) AS total_cards
FROM banking.card
GROUP BY issue_year
ORDER BY issue_year;