-- Delivered merchandise only. Margin is ratio of sums; profit excludes overhead.
WITH product_sales AS (SELECT p.category,p.product_name,p.product_id,o.delivery_state,SUM(i.item_revenue) AS merchandise,
SUM(i.profit) AS profit,SUM(CASE WHEN i.profit<0 THEN -i.profit ELSE 0 END) AS shortfall
FROM dbo.order_items i JOIN dbo.orders o ON o.order_id=i.order_id JOIN dbo.products p ON p.product_id=i.product_id
WHERE o.order_status='Delivered' GROUP BY p.category,p.product_name,p.product_id,o.delivery_state)
SELECT *,profit/NULLIF(merchandise,0) AS margin,DENSE_RANK() OVER(PARTITION BY delivery_state ORDER BY profit DESC) AS state_rank
FROM product_sales ORDER BY delivery_state,state_rank;
