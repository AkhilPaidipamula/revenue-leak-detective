-- Header grain. Processing is open at snapshot. Growth uses the previous observed month.
WITH monthly AS (SELECT DATEFROMPARTS(YEAR(order_date),MONTH(order_date),1) AS month_start, COUNT(*) AS orders,
SUM(final_amount) AS booked,SUM(CASE WHEN order_status='Delivered' THEN final_amount ELSE 0 END) AS delivered,
SUM(CASE WHEN order_status IN ('Failed','Returned','Cancelled') THEN final_amount ELSE 0 END) AS exposure,
SUM(CASE WHEN order_status='Processing' THEN final_amount ELSE 0 END) AS open_value FROM dbo.orders
GROUP BY DATEFROMPARTS(YEAR(order_date),MONTH(order_date),1)),
trend AS (SELECT *, LAG(delivered) OVER(ORDER BY month_start) AS prior FROM monthly)
SELECT *, (delivered-prior)/NULLIF(prior,0) AS growth FROM trend ORDER BY month_start;
