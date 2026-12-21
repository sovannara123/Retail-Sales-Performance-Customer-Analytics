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

-- C7: Product Pareto — cumulative revenue contribution
WITH product_revenue AS (
    SELECT
        p.product_id,
        p.product_name,
        p.category,
        ROUND(SUM(f.sales)::numeric, 2) AS total_sales
    FROM fact_sales f
    JOIN dim_product p ON f.product_sk = p.product_sk
    GROUP BY p.product_id, p.product_name, p.category
),
ranked AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY total_sales DESC) AS rank,
        product_id,
        product_name,
        category,
        total_sales,
        ROUND(100.0 * SUM(total_sales) OVER (ORDER BY total_sales DESC)
              / NULLIF(SUM(total_sales) OVER (), 0), 1) AS cumulative_pct
    FROM product_revenue
)
SELECT
    rank,
    product_id,
    product_name,
    category,
    total_sales,
    cumulative_pct AS pct_of_total_revenue
FROM ranked
WHERE rank <= 20 OR cumulative_pct <= 80
ORDER BY rank;
-- C8: Customer Pareto — cumulative revenue contribution
WITH customer_revenue AS (
    SELECT
        c.customer_id,
        c.customer_name,
        c.customer_lifetime_sales,
        ROUND(SUM(f.sales)::numeric, 2) AS total_spend
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    GROUP BY c.customer_id, c.customer_name, c.customer_lifetime_sales
),
ranked AS (
    SELECT
        ROW_NUMBER() OVER (ORDER BY total_spend DESC) AS rank,
        customer_id,
        customer_name,
        total_spend,
        ROUND(100.0 * SUM(total_spend) OVER (ORDER BY total_spend DESC)
              / SUM(total_spend) OVER (), 1) AS cumulative_pct
    FROM customer_revenue
)
SELECT
    rank,
    customer_id,
    customer_name,
    total_spend,
    cumulative_pct AS pct_of_total_revenue
FROM ranked
WHERE rank <= 20 OR cumulative_pct <= 80
ORDER BY rank;
