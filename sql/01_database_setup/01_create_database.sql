IF DB_ID('RevenueLeakDetective') IS NULL EXEC('CREATE DATABASE RevenueLeakDetective');
GO
USE RevenueLeakDetective;
GO
IF OBJECT_ID('dbo.customer_reviews','U') IS NULL
CREATE TABLE dbo.[customer_reviews] (
    [review_id] varchar(40) NOT NULL PRIMARY KEY,
    [order_id] varchar(40) NULL,
    [customer_id] varchar(40) NULL,
    [product_id] varchar(40) NULL,
    [review_date] date NULL,
    [rating] int NULL,
    [review_sentiment] nvarchar(250) NULL,
    [verified_purchase] bit NULL
);
IF OBJECT_ID('dbo.customers','U') IS NULL
CREATE TABLE dbo.[customers] (
    [customer_id] varchar(40) NOT NULL PRIMARY KEY,
    [customer_signup_date] date NULL,
    [gender] nvarchar(250) NULL,
    [age] int NULL,
    [age_group] nvarchar(250) NULL,
    [state] nvarchar(250) NULL,
    [city] nvarchar(250) NULL,
    [pincode_prefix] varchar(8) NULL,
    [customer_segment] nvarchar(250) NULL,
    [preferred_device] nvarchar(250) NULL,
    [preferred_payment_method] nvarchar(250) NULL,
    [acquisition_channel] nvarchar(250) NULL,
    [total_orders] int NULL,
    [total_spend] decimal(19,6) NULL,
    [last_order_date] date NULL,
    [average_order_value] decimal(19,6) NULL,
    [customer_status] nvarchar(250) NULL,
    [loyalty_tier] nvarchar(250) NULL
);
IF OBJECT_ID('dbo.data_dictionary','U') IS NULL
CREATE TABLE dbo.[data_dictionary] (
    [table_name] nvarchar(250) NULL,
    [column_name] nvarchar(250) NULL,
    [data_type] nvarchar(250) NULL,
    [description] nvarchar(250) NULL,
    [example] nvarchar(250) NULL,
    [allowed_values] nvarchar(250) NULL,
    [nullable] nvarchar(250) NULL,
    [business_meaning] nvarchar(250) NULL
);
IF OBJECT_ID('dbo.marketing_campaigns','U') IS NULL
CREATE TABLE dbo.[marketing_campaigns] (
    [campaign_id] varchar(40) NOT NULL PRIMARY KEY,
    [campaign_name] nvarchar(250) NULL,
    [channel] nvarchar(250) NULL,
    [campaign_start_date] date NULL,
    [campaign_end_date] date NULL,
    [campaign_type] nvarchar(250) NULL,
    [target_segment] nvarchar(250) NULL,
    [discount_percentage] decimal(19,6) NULL,
    [conversions] int NULL,
    [revenue_generated] decimal(19,6) NULL,
    [impressions] int NULL,
    [clicks] int NULL,
    [campaign_cost] decimal(19,6) NULL,
    [roi] decimal(19,6) NULL
);
IF OBJECT_ID('dbo.order_items','U') IS NULL
CREATE TABLE dbo.[order_items] (
    [order_item_id] varchar(40) NOT NULL PRIMARY KEY,
    [order_id] varchar(40) NULL,
    [product_id] varchar(40) NULL,
    [quantity] int NULL,
    [unit_price] decimal(19,6) NULL,
    [discount_percentage] decimal(19,6) NULL,
    [item_revenue] decimal(19,6) NULL,
    [item_cost] decimal(19,6) NULL,
    [profit] decimal(19,6) NULL
);
IF OBJECT_ID('dbo.orders','U') IS NULL
CREATE TABLE dbo.[orders] (
    [order_id] varchar(40) NOT NULL PRIMARY KEY,
    [customer_id] varchar(40) NULL,
    [order_date] date NULL,
    [order_time] time(0) NULL,
    [order_status] nvarchar(250) NULL,
    [shipping_method] nvarchar(250) NULL,
    [delivery_city] nvarchar(250) NULL,
    [delivery_state] nvarchar(250) NULL,
    [coupon_code] nvarchar(250) NULL,
    [discount_percentage] decimal(19,6) NULL,
    [marketing_channel] nvarchar(250) NULL,
    [subtotal] decimal(19,6) NULL,
    [shipping_fee] decimal(19,6) NULL,
    [tax_amount] decimal(19,6) NULL,
    [final_amount] decimal(19,6) NULL,
    [campaign_id] varchar(40) NULL
);
IF OBJECT_ID('dbo.payments','U') IS NULL
CREATE TABLE dbo.[payments] (
    [payment_id] varchar(40) NOT NULL PRIMARY KEY,
    [order_id] varchar(40) NULL,
    [payment_date] date NULL,
    [payment_method] nvarchar(250) NULL,
    [payment_status] nvarchar(250) NULL,
    [amount_paid] decimal(19,6) NULL,
    [transaction_fee] decimal(19,6) NULL,
    [refund_amount] decimal(19,6) NULL
);
IF OBJECT_ID('dbo.products','U') IS NULL
CREATE TABLE dbo.[products] (
    [product_id] varchar(40) NOT NULL PRIMARY KEY,
    [product_name] nvarchar(250) NULL,
    [category] nvarchar(250) NULL,
    [subcategory] nvarchar(250) NULL,
    [brand] nvarchar(250) NULL,
    [price] decimal(19,6) NULL,
    [cost_price] decimal(19,6) NULL,
    [discount_range] nvarchar(250) NULL,
    [rating_average] decimal(19,6) NULL,
    [rating_count] int NULL,
    [stock_quantity] int NULL,
    [product_launch_date] date NULL,
    [product_type] nvarchar(250) NULL,
    [return_rate_baseline] decimal(19,6) NULL
);
IF OBJECT_ID('dbo.returns','U') IS NULL
CREATE TABLE dbo.[returns] (
    [return_id] varchar(40) NOT NULL PRIMARY KEY,
    [order_id] varchar(40) NULL,
    [customer_id] varchar(40) NULL,
    [product_id] varchar(40) NULL,
    [return_date] date NULL,
    [return_reason] nvarchar(250) NULL,
    [refund_amount] decimal(19,6) NULL,
    [return_status] nvarchar(250) NULL
);
IF OBJECT_ID('dbo.shipments','U') IS NULL
CREATE TABLE dbo.[shipments] (
    [shipment_id] varchar(40) NOT NULL PRIMARY KEY,
    [order_id] varchar(40) NULL,
    [warehouse_city] nvarchar(250) NULL,
    [delivery_city] nvarchar(250) NULL,
    [shipping_method] nvarchar(250) NULL,
    [dispatch_date] date NULL,
    [expected_delivery_date] date NULL,
    [actual_delivery_date] date NULL,
    [delivery_days] decimal(19,6) NULL,
    [delivery_status] nvarchar(250) NULL,
    [delayed_flag] tinyint NULL
);
