-- Count each customer once per active month. Cohort zero is the first observed delivered order.
WITH activity AS (SELECT DISTINCT customer_id,DATEFROMPARTS(YEAR(order_date),MONTH(order_date),1) AS m
FROM dbo.orders WHERE order_status='Delivered'), tagged AS (SELECT *,MIN(m) OVER(PARTITION BY customer_id) AS cohort FROM activity),
counts AS (SELECT cohort,m,COUNT(*) AS active FROM tagged GROUP BY cohort,m)
SELECT *,DATEDIFF(month,cohort,m) AS age_months,1.0*active/FIRST_VALUE(active) OVER(PARTITION BY cohort ORDER BY m) AS retention
FROM counts ORDER BY cohort,m;
