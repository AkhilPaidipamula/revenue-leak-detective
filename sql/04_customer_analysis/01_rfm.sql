-- Score all registered customers as of the day after the last order. Median uses buyers only.
WITH buyers AS (SELECT customer_id,MAX(order_date) AS last_order,COUNT(*) AS frequency,SUM(final_amount) AS monetary
FROM dbo.orders WHERE order_status='Delivered' GROUP BY customer_id),
scored AS (SELECT *,PERCENTILE_CONT(0.5) WITHIN GROUP(ORDER BY monetary) OVER() AS median_spend,
DATEDIFF(day,last_order,(SELECT DATEADD(day,1,MAX(order_date)) FROM dbo.orders)) AS recency FROM buyers)
SELECT c.customer_id,s.recency,COALESCE(s.frequency,0) AS frequency,COALESCE(s.monetary,0) AS monetary,
CASE WHEN s.customer_id IS NULL THEN 'No delivered order' WHEN s.recency>180 THEN 'Inactive >180d'
WHEN s.frequency>=3 AND s.monetary>=s.median_spend AND s.recency<=90 THEN 'Recent high value'
WHEN s.frequency>=2 THEN 'Other repeat' ELSE 'Other one-time' END AS segment
FROM dbo.customers c LEFT JOIN scored s ON s.customer_id=c.customer_id;
