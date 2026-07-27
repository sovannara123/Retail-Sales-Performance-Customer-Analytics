-- ================================================================
-- Portfolio KPIs
-- Business Questions: What are the top-level performance metrics?
-- Uses star schema: fact_sales JOIN dim_order, dim_customer
-- ================================================================

-- A1: Total Sales Revenue
SELECT ROUND(SUM(sales)::numeric, 2) AS total_sales
FROM fact_sales;

-- A2: Total Profit
SELECT ROUND(SUM(profit)::numeric, 2) AS total_profit
FROM fact_sales;

-- A3: Total Orders
SELECT COUNT(DISTINCT o.order_id) AS total_orders
FROM fact_sales f
JOIN dim_order o ON f.order_sk = o.order_sk;

-- A4: Average Order Value
SELECT ROUND(SUM(f.sales)::numeric / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM fact_sales f
JOIN dim_order o ON f.order_sk = o.order_sk;

-- A5: Average Profit Margin
SELECT ROUND((SUM(profit) / SUM(sales) * 100)::numeric, 2) AS profit_margin_pct
FROM fact_sales;

-- A6: Total Customers
SELECT COUNT(DISTINCT c.customer_id) AS total_customers
FROM fact_sales f
JOIN dim_customer c ON f.customer_sk = c.customer_sk;

-- A7: All KPIs in one query
SELECT
    ROUND(SUM(f.sales)::numeric, 2)                                    AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2)                                   AS total_profit,
    COUNT(DISTINCT o.order_id)                                          AS total_orders,
    COUNT(DISTINCT c.customer_id)                                       AS total_customers,
    ROUND((SUM(f.sales) / COUNT(DISTINCT o.order_id))::numeric, 2)      AS avg_order_value,
    ROUND((SUM(f.profit) / SUM(f.sales) * 100)::numeric, 2)             AS profit_margin_pct
FROM fact_sales f
JOIN dim_order o ON f.order_sk = o.order_sk
JOIN dim_customer c ON f.customer_sk = c.customer_sk;
