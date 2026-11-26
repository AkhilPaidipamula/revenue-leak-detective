-- Aggregate return records first. Refund columns represent different ledgers; never sum them together.
WITH r AS (SELECT order_id,SUM(refund_amount) AS return_amount FROM dbo.[returns] GROUP BY order_id)
SELECT o.order_status,p.payment_status,COUNT(*) AS orders,SUM(o.final_amount) AS order_value,SUM(p.amount_paid) AS charged,
SUM(p.refund_amount) AS payment_refunds,SUM(COALESCE(r.return_amount,0)) AS return_register,
SUM(CASE WHEN p.payment_status='Success' AND ABS(o.final_amount-p.amount_paid)>0.01 THEN 1 ELSE 0 END) AS collection_mismatches
FROM dbo.orders o JOIN dbo.payments p ON p.order_id=o.order_id LEFT JOIN r ON r.order_id=o.order_id
GROUP BY o.order_status,p.payment_status;
