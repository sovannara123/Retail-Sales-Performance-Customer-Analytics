-- ================================================================
-- Product Analysis
-- Business Questions: Product revenue, profit, loss leaders
-- Uses star schema: fact_sales JOIN dim_product, dim_order
-- ================================================================

-- C1: Top 15 Products by Sales
SELECT
    p.product_name,
    p.category,
    p.sub_category,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    SUM(f.quantity)                  AS units_sold,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
GROUP BY p.product_name, p.category, p.sub_category
ORDER BY total_sales DESC
LIMIT 15;

-- C2: Top 15 Products by Profit
SELECT
    p.product_name,
    p.category,
    p.sub_category,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales), 0) * 100)::numeric, 2) AS margin_pct
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
GROUP BY p.product_name, p.category, p.sub_category
ORDER BY total_profit DESC
LIMIT 15;

-- C3: Bottom 10 Products (Biggest Losses)
SELECT
    p.product_name,
    p.category,
    p.sub_category,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount,
    SUM(f.quantity)                  AS units_sold
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
GROUP BY p.product_name, p.category, p.sub_category
HAVING SUM(f.profit) < 0
ORDER BY total_profit ASC
LIMIT 10;

-- C4: Profit Margin by Category
SELECT
    p.category,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales), 0) * 100)::numeric, 2) AS margin_pct,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
GROUP BY p.category
ORDER BY margin_pct DESC;

-- C5: Categories to Invest In (Top Margin)
SELECT
    p.category,
    p.sub_category,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales), 0) * 100)::numeric, 2) AS margin_pct,
    COUNT(DISTINCT o.order_id)       AS orders,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
JOIN dim_order o ON f.order_sk = o.order_sk
GROUP BY p.category, p.sub_category
ORDER BY margin_pct DESC
LIMIT 15;

-- C6: Sales Performance by Profit Band
SELECT
    f.profit_band,
    COUNT(*)                           AS transactions,
    ROUND(SUM(f.sales)::numeric, 2)    AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_profit,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount
FROM fact_sales f
GROUP BY f.profit_band
ORDER BY MIN(f.profit);
