-- Expected: one payment per order; at most one shipment per order.
-- Return requests and reviews may legitimately have repeated order IDs.
SELECT 'payments' AS table_name,COUNT(*)-COUNT(DISTINCT order_id) AS extra_rows FROM dbo.payments
UNION ALL SELECT 'shipments',COUNT(*)-COUNT(DISTINCT order_id) FROM dbo.shipments
UNION ALL SELECT 'returns',COUNT(*)-COUNT(DISTINCT order_id) FROM dbo.[returns]
UNION ALL SELECT 'reviews',COUNT(*)-COUNT(DISTINCT order_id) FROM dbo.customer_reviews;

-- Inspect the event and category combinations; a Failed payment can belong to a Cancelled order.
SELECT o.order_status,p.payment_status,COUNT_BIG(*) AS payments
FROM dbo.orders o JOIN dbo.payments p ON p.order_id=o.order_id
GROUP BY o.order_status,p.payment_status ORDER BY o.order_status,p.payment_status;

-- Detect whitespace and case differences with a binary collation to preserve raw label distinctions.
WITH labels AS (
 SELECT 'orders' AS source_table, order_status AS label FROM dbo.orders
 UNION ALL SELECT 'payments',payment_status FROM dbo.payments
 UNION ALL SELECT 'shipments',delivery_status FROM dbo.shipments
 UNION ALL SELECT 'returns',return_status FROM dbo.[returns]
)
SELECT source_table,LOWER(TRIM(label)) AS canonical_label,
COUNT(DISTINCT label COLLATE Latin1_General_100_BIN2) AS spellings,
SUM(CASE WHEN DATALENGTH(label)<>DATALENGTH(TRIM(label)) THEN 1 ELSE 0 END) AS padded_rows
FROM labels GROUP BY source_table,LOWER(TRIM(label));

-- Date chronology and value bounds. Non-zero exceptions require investigation.
SELECT 'order before signup' AS issue,COUNT_BIG(*) AS exceptions FROM dbo.orders o JOIN dbo.customers c ON c.customer_id=o.customer_id WHERE o.order_date<c.customer_signup_date
UNION ALL SELECT 'dispatch before order',COUNT_BIG(*) FROM dbo.shipments s JOIN dbo.orders o ON o.order_id=s.order_id WHERE s.dispatch_date<o.order_date
UNION ALL SELECT 'arrival before dispatch',COUNT_BIG(*) FROM dbo.shipments WHERE actual_delivery_date<dispatch_date
UNION ALL SELECT 'payment before order',COUNT_BIG(*) FROM dbo.payments p JOIN dbo.orders o ON p.order_id=o.order_id WHERE p.payment_date<o.order_date
UNION ALL SELECT 'negative item amounts',COUNT_BIG(*) FROM dbo.order_items WHERE item_cost<0 OR item_revenue<0
UNION ALL SELECT 'negative payment or refund',COUNT_BIG(*) FROM dbo.payments WHERE amount_paid<0 OR refund_amount<0;

-- Verify that request product and customer can be linked to the original basket.
SELECT COUNT_BIG(*) AS unmatched_request_baskets FROM dbo.[returns] r
WHERE NOT EXISTS (SELECT 1 FROM dbo.orders o JOIN dbo.order_items i ON i.order_id=o.order_id
WHERE o.order_id=r.order_id AND o.customer_id=r.customer_id AND i.product_id=r.product_id);
