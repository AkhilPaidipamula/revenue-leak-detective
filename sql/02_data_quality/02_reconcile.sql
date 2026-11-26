-- One row per order before comparing line and header amounts. Zero exceptions expected.
WITH lines AS (SELECT order_id,SUM(item_revenue) AS merchandise FROM dbo.order_items GROUP BY order_id)
SELECT COUNT(*) AS unmatched_or_different FROM dbo.orders o LEFT JOIN lines l ON l.order_id=o.order_id
WHERE l.order_id IS NULL OR ABS(o.subtotal-l.merchandise)>0.01 OR ABS(o.final_amount-o.subtotal-o.shipping_fee-o.tax_amount)>0.01;
-- Synthetic timeline anomaly: retain lines for finance, exclude launch-based inferences.
SELECT COUNT(*) AS prelaunch_lines FROM dbo.order_items i JOIN dbo.orders o ON i.order_id=o.order_id
JOIN dbo.products p ON p.product_id=i.product_id WHERE o.order_date<p.product_launch_date;
SELECT COUNT(*) AS invalid_lines FROM dbo.order_items WHERE quantity<=0 OR discount_percentage NOT BETWEEN 0 AND 100 OR ABS(profit-item_revenue+item_cost)>0.01;
SELECT COUNT(*) AS invalid_ratings FROM dbo.customer_reviews WHERE rating NOT BETWEEN 1 AND 5;
