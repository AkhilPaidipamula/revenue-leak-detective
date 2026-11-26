-- Run after import. Compare counts with expected_rows; orphan counts should be zero.
SELECT 'customer_reviews' AS table_name, COUNT_BIG(*) AS actual_rows, 77530 AS expected_rows FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customers' AS table_name, COUNT_BIG(*) AS actual_rows, 25000 AS expected_rows FROM dbo.[customers]
UNION ALL
SELECT 'data_dictionary' AS table_name, COUNT_BIG(*) AS actual_rows, 106 AS expected_rows FROM dbo.[data_dictionary]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, COUNT_BIG(*) AS actual_rows, 151 AS expected_rows FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'order_items' AS table_name, COUNT_BIG(*) AS actual_rows, 254331 AS expected_rows FROM dbo.[order_items]
UNION ALL
SELECT 'orders' AS table_name, COUNT_BIG(*) AS actual_rows, 100000 AS expected_rows FROM dbo.[orders]
UNION ALL
SELECT 'payments' AS table_name, COUNT_BIG(*) AS actual_rows, 100000 AS expected_rows FROM dbo.[payments]
UNION ALL
SELECT 'products' AS table_name, COUNT_BIG(*) AS actual_rows, 550 AS expected_rows FROM dbo.[products]
UNION ALL
SELECT 'returns' AS table_name, COUNT_BIG(*) AS actual_rows, 12075 AS expected_rows FROM dbo.[returns]
UNION ALL
SELECT 'shipments' AS table_name, COUNT_BIG(*) AS actual_rows, 89681 AS expected_rows FROM dbo.[shipments];
SELECT 'customer_reviews.order_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[customer_reviews] x LEFT JOIN dbo.[orders] p ON x.[order_id]=p.[order_id] WHERE x.[order_id] IS NOT NULL AND p.[order_id] IS NULL
UNION ALL
SELECT 'customer_reviews.customer_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[customer_reviews] x LEFT JOIN dbo.[customers] p ON x.[customer_id]=p.[customer_id] WHERE x.[customer_id] IS NOT NULL AND p.[customer_id] IS NULL
UNION ALL
SELECT 'customer_reviews.product_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[customer_reviews] x LEFT JOIN dbo.[products] p ON x.[product_id]=p.[product_id] WHERE x.[product_id] IS NOT NULL AND p.[product_id] IS NULL
UNION ALL
SELECT 'order_items.order_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[order_items] x LEFT JOIN dbo.[orders] p ON x.[order_id]=p.[order_id] WHERE x.[order_id] IS NOT NULL AND p.[order_id] IS NULL
UNION ALL
SELECT 'order_items.product_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[order_items] x LEFT JOIN dbo.[products] p ON x.[product_id]=p.[product_id] WHERE x.[product_id] IS NOT NULL AND p.[product_id] IS NULL
UNION ALL
SELECT 'orders.customer_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[orders] x LEFT JOIN dbo.[customers] p ON x.[customer_id]=p.[customer_id] WHERE x.[customer_id] IS NOT NULL AND p.[customer_id] IS NULL
UNION ALL
SELECT 'orders.campaign_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[orders] x LEFT JOIN dbo.[marketing_campaigns] p ON x.[campaign_id]=p.[campaign_id] WHERE x.[campaign_id] IS NOT NULL AND p.[campaign_id] IS NULL
UNION ALL
SELECT 'payments.order_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[payments] x LEFT JOIN dbo.[orders] p ON x.[order_id]=p.[order_id] WHERE x.[order_id] IS NOT NULL AND p.[order_id] IS NULL
UNION ALL
SELECT 'returns.order_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[returns] x LEFT JOIN dbo.[orders] p ON x.[order_id]=p.[order_id] WHERE x.[order_id] IS NOT NULL AND p.[order_id] IS NULL
UNION ALL
SELECT 'returns.customer_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[returns] x LEFT JOIN dbo.[customers] p ON x.[customer_id]=p.[customer_id] WHERE x.[customer_id] IS NOT NULL AND p.[customer_id] IS NULL
UNION ALL
SELECT 'returns.product_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[returns] x LEFT JOIN dbo.[products] p ON x.[product_id]=p.[product_id] WHERE x.[product_id] IS NOT NULL AND p.[product_id] IS NULL
UNION ALL
SELECT 'shipments.order_id orphan' AS test, COUNT_BIG(*) AS exceptions FROM dbo.[shipments] x LEFT JOIN dbo.[orders] p ON x.[order_id]=p.[order_id] WHERE x.[order_id] IS NOT NULL AND p.[order_id] IS NULL;
-- NULL and cardinality profile for every loaded column.
SELECT 'customer_reviews' AS table_name, 'review_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([review_id]) AS nulls, COUNT(DISTINCT [review_id]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customer_reviews' AS table_name, 'order_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_id]) AS nulls, COUNT(DISTINCT [order_id]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customer_reviews' AS table_name, 'customer_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([customer_id]) AS nulls, COUNT(DISTINCT [customer_id]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customer_reviews' AS table_name, 'product_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([product_id]) AS nulls, COUNT(DISTINCT [product_id]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customer_reviews' AS table_name, 'review_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([review_date]) AS nulls, COUNT(DISTINCT [review_date]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customer_reviews' AS table_name, 'rating' AS column_name, COUNT_BIG(*)-COUNT_BIG([rating]) AS nulls, COUNT(DISTINCT [rating]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customer_reviews' AS table_name, 'review_sentiment' AS column_name, COUNT_BIG(*)-COUNT_BIG([review_sentiment]) AS nulls, COUNT(DISTINCT [review_sentiment]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customer_reviews' AS table_name, 'verified_purchase' AS column_name, COUNT_BIG(*)-COUNT_BIG([verified_purchase]) AS nulls, COUNT(DISTINCT [verified_purchase]) AS distinct_values FROM dbo.[customer_reviews]
UNION ALL
SELECT 'customers' AS table_name, 'customer_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([customer_id]) AS nulls, COUNT(DISTINCT [customer_id]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'customer_signup_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([customer_signup_date]) AS nulls, COUNT(DISTINCT [customer_signup_date]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'gender' AS column_name, COUNT_BIG(*)-COUNT_BIG([gender]) AS nulls, COUNT(DISTINCT [gender]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'age' AS column_name, COUNT_BIG(*)-COUNT_BIG([age]) AS nulls, COUNT(DISTINCT [age]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'age_group' AS column_name, COUNT_BIG(*)-COUNT_BIG([age_group]) AS nulls, COUNT(DISTINCT [age_group]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'state' AS column_name, COUNT_BIG(*)-COUNT_BIG([state]) AS nulls, COUNT(DISTINCT [state]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'city' AS column_name, COUNT_BIG(*)-COUNT_BIG([city]) AS nulls, COUNT(DISTINCT [city]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'pincode_prefix' AS column_name, COUNT_BIG(*)-COUNT_BIG([pincode_prefix]) AS nulls, COUNT(DISTINCT [pincode_prefix]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'customer_segment' AS column_name, COUNT_BIG(*)-COUNT_BIG([customer_segment]) AS nulls, COUNT(DISTINCT [customer_segment]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'preferred_device' AS column_name, COUNT_BIG(*)-COUNT_BIG([preferred_device]) AS nulls, COUNT(DISTINCT [preferred_device]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'preferred_payment_method' AS column_name, COUNT_BIG(*)-COUNT_BIG([preferred_payment_method]) AS nulls, COUNT(DISTINCT [preferred_payment_method]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'acquisition_channel' AS column_name, COUNT_BIG(*)-COUNT_BIG([acquisition_channel]) AS nulls, COUNT(DISTINCT [acquisition_channel]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'total_orders' AS column_name, COUNT_BIG(*)-COUNT_BIG([total_orders]) AS nulls, COUNT(DISTINCT [total_orders]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'total_spend' AS column_name, COUNT_BIG(*)-COUNT_BIG([total_spend]) AS nulls, COUNT(DISTINCT [total_spend]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'last_order_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([last_order_date]) AS nulls, COUNT(DISTINCT [last_order_date]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'average_order_value' AS column_name, COUNT_BIG(*)-COUNT_BIG([average_order_value]) AS nulls, COUNT(DISTINCT [average_order_value]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'customer_status' AS column_name, COUNT_BIG(*)-COUNT_BIG([customer_status]) AS nulls, COUNT(DISTINCT [customer_status]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'customers' AS table_name, 'loyalty_tier' AS column_name, COUNT_BIG(*)-COUNT_BIG([loyalty_tier]) AS nulls, COUNT(DISTINCT [loyalty_tier]) AS distinct_values FROM dbo.[customers]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'table_name' AS column_name, COUNT_BIG(*)-COUNT_BIG([table_name]) AS nulls, COUNT(DISTINCT [table_name]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'column_name' AS column_name, COUNT_BIG(*)-COUNT_BIG([column_name]) AS nulls, COUNT(DISTINCT [column_name]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'data_type' AS column_name, COUNT_BIG(*)-COUNT_BIG([data_type]) AS nulls, COUNT(DISTINCT [data_type]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'description' AS column_name, COUNT_BIG(*)-COUNT_BIG([description]) AS nulls, COUNT(DISTINCT [description]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'example' AS column_name, COUNT_BIG(*)-COUNT_BIG([example]) AS nulls, COUNT(DISTINCT [example]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'allowed_values' AS column_name, COUNT_BIG(*)-COUNT_BIG([allowed_values]) AS nulls, COUNT(DISTINCT [allowed_values]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'nullable' AS column_name, COUNT_BIG(*)-COUNT_BIG([nullable]) AS nulls, COUNT(DISTINCT [nullable]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'data_dictionary' AS table_name, 'business_meaning' AS column_name, COUNT_BIG(*)-COUNT_BIG([business_meaning]) AS nulls, COUNT(DISTINCT [business_meaning]) AS distinct_values FROM dbo.[data_dictionary]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'campaign_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([campaign_id]) AS nulls, COUNT(DISTINCT [campaign_id]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'campaign_name' AS column_name, COUNT_BIG(*)-COUNT_BIG([campaign_name]) AS nulls, COUNT(DISTINCT [campaign_name]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'channel' AS column_name, COUNT_BIG(*)-COUNT_BIG([channel]) AS nulls, COUNT(DISTINCT [channel]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'campaign_start_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([campaign_start_date]) AS nulls, COUNT(DISTINCT [campaign_start_date]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'campaign_end_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([campaign_end_date]) AS nulls, COUNT(DISTINCT [campaign_end_date]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'campaign_type' AS column_name, COUNT_BIG(*)-COUNT_BIG([campaign_type]) AS nulls, COUNT(DISTINCT [campaign_type]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'target_segment' AS column_name, COUNT_BIG(*)-COUNT_BIG([target_segment]) AS nulls, COUNT(DISTINCT [target_segment]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'discount_percentage' AS column_name, COUNT_BIG(*)-COUNT_BIG([discount_percentage]) AS nulls, COUNT(DISTINCT [discount_percentage]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'conversions' AS column_name, COUNT_BIG(*)-COUNT_BIG([conversions]) AS nulls, COUNT(DISTINCT [conversions]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'revenue_generated' AS column_name, COUNT_BIG(*)-COUNT_BIG([revenue_generated]) AS nulls, COUNT(DISTINCT [revenue_generated]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'impressions' AS column_name, COUNT_BIG(*)-COUNT_BIG([impressions]) AS nulls, COUNT(DISTINCT [impressions]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'clicks' AS column_name, COUNT_BIG(*)-COUNT_BIG([clicks]) AS nulls, COUNT(DISTINCT [clicks]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'campaign_cost' AS column_name, COUNT_BIG(*)-COUNT_BIG([campaign_cost]) AS nulls, COUNT(DISTINCT [campaign_cost]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'marketing_campaigns' AS table_name, 'roi' AS column_name, COUNT_BIG(*)-COUNT_BIG([roi]) AS nulls, COUNT(DISTINCT [roi]) AS distinct_values FROM dbo.[marketing_campaigns]
UNION ALL
SELECT 'order_items' AS table_name, 'order_item_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_item_id]) AS nulls, COUNT(DISTINCT [order_item_id]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'order_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_id]) AS nulls, COUNT(DISTINCT [order_id]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'product_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([product_id]) AS nulls, COUNT(DISTINCT [product_id]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'quantity' AS column_name, COUNT_BIG(*)-COUNT_BIG([quantity]) AS nulls, COUNT(DISTINCT [quantity]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'unit_price' AS column_name, COUNT_BIG(*)-COUNT_BIG([unit_price]) AS nulls, COUNT(DISTINCT [unit_price]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'discount_percentage' AS column_name, COUNT_BIG(*)-COUNT_BIG([discount_percentage]) AS nulls, COUNT(DISTINCT [discount_percentage]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'item_revenue' AS column_name, COUNT_BIG(*)-COUNT_BIG([item_revenue]) AS nulls, COUNT(DISTINCT [item_revenue]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'item_cost' AS column_name, COUNT_BIG(*)-COUNT_BIG([item_cost]) AS nulls, COUNT(DISTINCT [item_cost]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'order_items' AS table_name, 'profit' AS column_name, COUNT_BIG(*)-COUNT_BIG([profit]) AS nulls, COUNT(DISTINCT [profit]) AS distinct_values FROM dbo.[order_items]
UNION ALL
SELECT 'orders' AS table_name, 'order_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_id]) AS nulls, COUNT(DISTINCT [order_id]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'customer_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([customer_id]) AS nulls, COUNT(DISTINCT [customer_id]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'order_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_date]) AS nulls, COUNT(DISTINCT [order_date]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'order_time' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_time]) AS nulls, COUNT(DISTINCT [order_time]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'order_status' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_status]) AS nulls, COUNT(DISTINCT [order_status]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'shipping_method' AS column_name, COUNT_BIG(*)-COUNT_BIG([shipping_method]) AS nulls, COUNT(DISTINCT [shipping_method]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'delivery_city' AS column_name, COUNT_BIG(*)-COUNT_BIG([delivery_city]) AS nulls, COUNT(DISTINCT [delivery_city]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'delivery_state' AS column_name, COUNT_BIG(*)-COUNT_BIG([delivery_state]) AS nulls, COUNT(DISTINCT [delivery_state]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'coupon_code' AS column_name, COUNT_BIG(*)-COUNT_BIG([coupon_code]) AS nulls, COUNT(DISTINCT [coupon_code]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'discount_percentage' AS column_name, COUNT_BIG(*)-COUNT_BIG([discount_percentage]) AS nulls, COUNT(DISTINCT [discount_percentage]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'marketing_channel' AS column_name, COUNT_BIG(*)-COUNT_BIG([marketing_channel]) AS nulls, COUNT(DISTINCT [marketing_channel]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'subtotal' AS column_name, COUNT_BIG(*)-COUNT_BIG([subtotal]) AS nulls, COUNT(DISTINCT [subtotal]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'shipping_fee' AS column_name, COUNT_BIG(*)-COUNT_BIG([shipping_fee]) AS nulls, COUNT(DISTINCT [shipping_fee]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'tax_amount' AS column_name, COUNT_BIG(*)-COUNT_BIG([tax_amount]) AS nulls, COUNT(DISTINCT [tax_amount]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'final_amount' AS column_name, COUNT_BIG(*)-COUNT_BIG([final_amount]) AS nulls, COUNT(DISTINCT [final_amount]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'orders' AS table_name, 'campaign_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([campaign_id]) AS nulls, COUNT(DISTINCT [campaign_id]) AS distinct_values FROM dbo.[orders]
UNION ALL
SELECT 'payments' AS table_name, 'payment_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([payment_id]) AS nulls, COUNT(DISTINCT [payment_id]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'payments' AS table_name, 'order_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_id]) AS nulls, COUNT(DISTINCT [order_id]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'payments' AS table_name, 'payment_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([payment_date]) AS nulls, COUNT(DISTINCT [payment_date]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'payments' AS table_name, 'payment_method' AS column_name, COUNT_BIG(*)-COUNT_BIG([payment_method]) AS nulls, COUNT(DISTINCT [payment_method]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'payments' AS table_name, 'payment_status' AS column_name, COUNT_BIG(*)-COUNT_BIG([payment_status]) AS nulls, COUNT(DISTINCT [payment_status]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'payments' AS table_name, 'amount_paid' AS column_name, COUNT_BIG(*)-COUNT_BIG([amount_paid]) AS nulls, COUNT(DISTINCT [amount_paid]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'payments' AS table_name, 'transaction_fee' AS column_name, COUNT_BIG(*)-COUNT_BIG([transaction_fee]) AS nulls, COUNT(DISTINCT [transaction_fee]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'payments' AS table_name, 'refund_amount' AS column_name, COUNT_BIG(*)-COUNT_BIG([refund_amount]) AS nulls, COUNT(DISTINCT [refund_amount]) AS distinct_values FROM dbo.[payments]
UNION ALL
SELECT 'products' AS table_name, 'product_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([product_id]) AS nulls, COUNT(DISTINCT [product_id]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'product_name' AS column_name, COUNT_BIG(*)-COUNT_BIG([product_name]) AS nulls, COUNT(DISTINCT [product_name]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'category' AS column_name, COUNT_BIG(*)-COUNT_BIG([category]) AS nulls, COUNT(DISTINCT [category]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'subcategory' AS column_name, COUNT_BIG(*)-COUNT_BIG([subcategory]) AS nulls, COUNT(DISTINCT [subcategory]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'brand' AS column_name, COUNT_BIG(*)-COUNT_BIG([brand]) AS nulls, COUNT(DISTINCT [brand]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'price' AS column_name, COUNT_BIG(*)-COUNT_BIG([price]) AS nulls, COUNT(DISTINCT [price]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'cost_price' AS column_name, COUNT_BIG(*)-COUNT_BIG([cost_price]) AS nulls, COUNT(DISTINCT [cost_price]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'discount_range' AS column_name, COUNT_BIG(*)-COUNT_BIG([discount_range]) AS nulls, COUNT(DISTINCT [discount_range]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'rating_average' AS column_name, COUNT_BIG(*)-COUNT_BIG([rating_average]) AS nulls, COUNT(DISTINCT [rating_average]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'rating_count' AS column_name, COUNT_BIG(*)-COUNT_BIG([rating_count]) AS nulls, COUNT(DISTINCT [rating_count]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'stock_quantity' AS column_name, COUNT_BIG(*)-COUNT_BIG([stock_quantity]) AS nulls, COUNT(DISTINCT [stock_quantity]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'product_launch_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([product_launch_date]) AS nulls, COUNT(DISTINCT [product_launch_date]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'product_type' AS column_name, COUNT_BIG(*)-COUNT_BIG([product_type]) AS nulls, COUNT(DISTINCT [product_type]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'products' AS table_name, 'return_rate_baseline' AS column_name, COUNT_BIG(*)-COUNT_BIG([return_rate_baseline]) AS nulls, COUNT(DISTINCT [return_rate_baseline]) AS distinct_values FROM dbo.[products]
UNION ALL
SELECT 'returns' AS table_name, 'return_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([return_id]) AS nulls, COUNT(DISTINCT [return_id]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'returns' AS table_name, 'order_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_id]) AS nulls, COUNT(DISTINCT [order_id]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'returns' AS table_name, 'customer_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([customer_id]) AS nulls, COUNT(DISTINCT [customer_id]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'returns' AS table_name, 'product_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([product_id]) AS nulls, COUNT(DISTINCT [product_id]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'returns' AS table_name, 'return_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([return_date]) AS nulls, COUNT(DISTINCT [return_date]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'returns' AS table_name, 'return_reason' AS column_name, COUNT_BIG(*)-COUNT_BIG([return_reason]) AS nulls, COUNT(DISTINCT [return_reason]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'returns' AS table_name, 'refund_amount' AS column_name, COUNT_BIG(*)-COUNT_BIG([refund_amount]) AS nulls, COUNT(DISTINCT [refund_amount]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'returns' AS table_name, 'return_status' AS column_name, COUNT_BIG(*)-COUNT_BIG([return_status]) AS nulls, COUNT(DISTINCT [return_status]) AS distinct_values FROM dbo.[returns]
UNION ALL
SELECT 'shipments' AS table_name, 'shipment_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([shipment_id]) AS nulls, COUNT(DISTINCT [shipment_id]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'order_id' AS column_name, COUNT_BIG(*)-COUNT_BIG([order_id]) AS nulls, COUNT(DISTINCT [order_id]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'warehouse_city' AS column_name, COUNT_BIG(*)-COUNT_BIG([warehouse_city]) AS nulls, COUNT(DISTINCT [warehouse_city]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'delivery_city' AS column_name, COUNT_BIG(*)-COUNT_BIG([delivery_city]) AS nulls, COUNT(DISTINCT [delivery_city]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'shipping_method' AS column_name, COUNT_BIG(*)-COUNT_BIG([shipping_method]) AS nulls, COUNT(DISTINCT [shipping_method]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'dispatch_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([dispatch_date]) AS nulls, COUNT(DISTINCT [dispatch_date]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'expected_delivery_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([expected_delivery_date]) AS nulls, COUNT(DISTINCT [expected_delivery_date]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'actual_delivery_date' AS column_name, COUNT_BIG(*)-COUNT_BIG([actual_delivery_date]) AS nulls, COUNT(DISTINCT [actual_delivery_date]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'delivery_days' AS column_name, COUNT_BIG(*)-COUNT_BIG([delivery_days]) AS nulls, COUNT(DISTINCT [delivery_days]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'delivery_status' AS column_name, COUNT_BIG(*)-COUNT_BIG([delivery_status]) AS nulls, COUNT(DISTINCT [delivery_status]) AS distinct_values FROM dbo.[shipments]
UNION ALL
SELECT 'shipments' AS table_name, 'delayed_flag' AS column_name, COUNT_BIG(*)-COUNT_BIG([delayed_flag]) AS nulls, COUNT(DISTINCT [delayed_flag]) AS distinct_values FROM dbo.[shipments];
