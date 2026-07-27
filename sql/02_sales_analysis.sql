-- ================================================================
-- Sales Analysis
-- Business Questions: Sales performance across time, region, product
-- Uses star schema: fact_sales JOIN dim_date, dim_location, dim_product
-- ================================================================

-- B1: Monthly Sales (top 12 months)
SELECT
    d.year,
    d.month,
    d.month_name,
    ROUND(SUM(f.sales)::numeric, 2) AS monthly_sales
FROM fact_sales f
JOIN dim_date d ON f.date_sk = d.date_sk
GROUP BY d.year, d.month, d.month_name
ORDER BY monthly_sales DESC
LIMIT 12;

-- B2: Sales by Region
SELECT
    l.region,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales), 0) * 100)::numeric, 2) AS margin_pct,
    COUNT(DISTINCT o.order_id)       AS orders,
    ROUND(SUM(f.sales)::numeric / COUNT(DISTINCT o.order_id), 2) AS avg_order_value
FROM fact_sales f
JOIN dim_location l ON f.location_sk = l.location_sk
JOIN dim_order o ON f.order_sk = o.order_sk
GROUP BY l.region
ORDER BY total_sales DESC;

-- B3: Top 10 States by Revenue
SELECT
    l.state,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    COUNT(DISTINCT c.customer_id)    AS customers
FROM fact_sales f
JOIN dim_location l ON f.location_sk = l.location_sk
JOIN dim_customer c ON f.customer_sk = c.customer_sk
GROUP BY l.state
ORDER BY total_sales DESC
LIMIT 10;

-- B4: Year-over-Year Sales Trend
SELECT
    d.year,
    ROUND(SUM(f.sales)::numeric, 2)  AS yearly_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS yearly_profit,
    COUNT(DISTINCT o.order_id)       AS orders,
    ROUND((SUM(f.sales) - LAG(SUM(f.sales)) OVER (ORDER BY d.year))
          / NULLIF(LAG(SUM(f.sales)) OVER (ORDER BY d.year), 0) * 100, 2) AS yoy_growth_pct
FROM fact_sales f
JOIN dim_date d ON f.date_sk = d.date_sk
JOIN dim_order o ON f.order_sk = o.order_sk
GROUP BY d.year
ORDER BY d.year;

-- B5: Sales by Product Category
SELECT
    p.category,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    COUNT(DISTINCT o.order_id)       AS orders,
    ROUND(SUM(f.quantity)::numeric, 0) AS units_sold,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
JOIN dim_order o ON f.order_sk = o.order_sk
GROUP BY p.category
ORDER BY total_sales DESC;

-- B6: Sales by Sub-Category (top 15)
SELECT
    p.category,
    p.sub_category,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
GROUP BY p.category, p.sub_category
ORDER BY total_sales DESC
LIMIT 15;

-- B7: Quarterly Sales
SELECT
    d.year,
    d.quarter,
    ROUND(SUM(f.sales)::numeric, 2) AS quarterly_sales
FROM fact_sales f
JOIN dim_date d ON f.date_sk = d.date_sk
GROUP BY d.year, d.quarter
ORDER BY d.year, d.quarter;
