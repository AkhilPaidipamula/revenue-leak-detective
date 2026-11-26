-- A request is one return_id. An order can have several requests.
SELECT return_reason,return_status,COUNT(*) AS requests,COUNT(DISTINCT order_id) AS affected_orders,
SUM(refund_amount) AS register_amount FROM dbo.[returns] GROUP BY return_reason,return_status ORDER BY requests DESC;
SELECT order_status,COUNT(*) AS orders,SUM(final_amount) AS value FROM dbo.orders GROUP BY order_status;
