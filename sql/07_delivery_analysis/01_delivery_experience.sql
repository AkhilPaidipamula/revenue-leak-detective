-- Reduce reviews to one mean per order before joining. Undated in-transit cancellations are ineligible.
WITH rated AS (SELECT order_id,AVG(CAST(rating AS float)) AS stars FROM dbo.customer_reviews GROUP BY order_id),
sample AS (SELECT s.shipping_method,CASE WHEN s.actual_delivery_date>s.expected_delivery_date THEN 'Late' ELSE 'On time' END AS timing,
r.stars FROM dbo.shipments s LEFT JOIN rated r ON r.order_id=s.order_id WHERE s.actual_delivery_date IS NOT NULL)
SELECT shipping_method,timing,COUNT(*) AS shipments,COUNT(stars) AS rated_orders,AVG(stars) AS mean_order_rating
FROM sample GROUP BY shipping_method,timing;
