-- ================================================================
-- Portfolio KPIs
-- Business Questions: What are the top-level performance metrics?
-- ================================================================

-- A1: Total Sales Revenue
SELECT ROUND(SUM(Sales)::numeric, 2) AS total_sales
FROM retail_sales;

-- A2: Total Profit
SELECT ROUND(SUM(Profit)::numeric, 2) AS total_profit
FROM retail_sales;

-- A3: Total Orders
SELECT COUNT(DISTINCT "Order ID") AS total_orders
FROM retail_sales;

-- A4: Average Order Value
SELECT ROUND(SUM(Sales)::numeric / COUNT(DISTINCT "Order ID"), 2) AS avg_order_value
FROM retail_sales;

-- A5: Average Profit Margin
SELECT ROUND((SUM(Profit) / SUM(Sales) * 100)::numeric, 2) AS profit_margin_pct
FROM retail_sales;

-- A6: Total Customers
SELECT COUNT(DISTINCT "Customer ID") AS total_customers
FROM retail_sales;

-- A7: All KPIs in one query
SELECT
    ROUND(SUM(Sales)::numeric, 2)                         AS total_sales,
    ROUND(SUM(Profit)::numeric, 2)                        AS total_profit,
    COUNT(DISTINCT "Order ID")                             AS total_orders,
    COUNT(DISTINCT "Customer ID")                          AS total_customers,
    ROUND((SUM(Sales) / COUNT(DISTINCT "Order ID"))::numeric, 2) AS avg_order_value,
    ROUND((SUM(Profit) / SUM(Sales) * 100)::numeric, 2)         AS profit_margin_pct
FROM retail_sales;
