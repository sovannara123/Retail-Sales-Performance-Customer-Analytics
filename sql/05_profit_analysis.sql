-- ================================================================
-- Profitability Analysis
-- Business Questions: Discount impact, loss drivers, margin analysis
-- Uses star schema: fact_sales JOIN dim_product, dim_location, dim_order
-- ================================================================

-- E1: Profit by Discount Band
SELECT
    f.discount_band,
    COUNT(*)                           AS transactions,
    ROUND(SUM(f.sales)::numeric, 2)    AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_profit,
    ROUND(AVG(f.profit_margin)::numeric, 2) AS avg_margin_pct,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount_rate
FROM fact_sales f
GROUP BY f.discount_band
ORDER BY MIN(f.discount);

-- E2: Profit by Category & Discount Band (pivot-style)
SELECT
    p.category,
    f.discount_band,
    COUNT(*)                           AS transactions,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_profit,
    ROUND(AVG(f.profit_margin)::numeric, 2) AS avg_margin_pct
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
GROUP BY p.category, f.discount_band
ORDER BY p.category, MIN(f.discount);

-- E3: Loss-Making Transactions by Region
SELECT
    l.region,
    COUNT(*)                           AS loss_transactions,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_loss,
    ROUND(SUM(f.sales)::numeric, 2)    AS total_sales_affected,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount
FROM fact_sales f
JOIN dim_location l ON f.location_sk = l.location_sk
WHERE f.profit < 0
GROUP BY l.region
ORDER BY total_loss ASC;

-- E4: Loss-Making Transactions by Category
SELECT
    p.category,
    COUNT(*)                           AS loss_transactions,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_loss,
    ROUND(AVG(f.discount)::numeric, 3) AS avg_discount,
    ROUND(AVG(f.profit_margin)::numeric, 2) AS avg_margin_pct
FROM fact_sales f
JOIN dim_product p ON f.product_sk = p.product_sk
WHERE f.profit < 0
GROUP BY p.category
ORDER BY total_loss ASC;

-- E5: Does Discount Reduce Profit? (correlation-style bucketing)
SELECT
    CASE
        WHEN f.discount = 0 THEN 'No Discount'
        WHEN f.discount <= 0.2 THEN 'Low (1-20%)'
        WHEN f.discount <= 0.5 THEN 'Medium (21-50%)'
        ELSE 'High (51-80%)'
    END AS discount_tier,
    COUNT(*)                           AS transactions,
    ROUND(SUM(f.sales)::numeric, 2)    AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_profit,
    ROUND(AVG(f.profit_margin)::numeric, 2) AS avg_margin_pct,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales), 0) * 100)::numeric, 2) AS weighted_margin_pct
FROM fact_sales f
GROUP BY discount_tier
ORDER BY MIN(f.discount);

-- E6: Regions with Low Profit Despite High Sales
SELECT
    l.region,
    ROUND(SUM(f.sales)::numeric, 2)      AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2)     AS total_profit,
    ROUND((SUM(f.profit) / NULLIF(SUM(f.sales), 0) * 100)::numeric, 2) AS margin_pct,
    ROUND(AVG(f.discount)::numeric, 3)   AS avg_discount,
    ROUND(AVG(f.quantity)::numeric, 2)   AS avg_quantity,
    ROUND(AVG(f.shipping_days)::numeric, 2) AS avg_shipping_days
FROM fact_sales f
JOIN dim_location l ON f.location_sk = l.location_sk
GROUP BY l.region
ORDER BY margin_pct ASC;

-- E7: Impact of Shipping Days on Profitability
SELECT
    CASE
        WHEN f.shipping_days <= 2 THEN 'Fast (0-2 days)'
        WHEN f.shipping_days <= 4 THEN 'Standard (3-4 days)'
        ELSE 'Slow (5-7 days)'
    END AS shipping_speed,
    COUNT(*)                           AS transactions,
    ROUND(SUM(f.sales)::numeric, 2)    AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_profit,
    ROUND(AVG(f.profit_margin)::numeric, 2) AS avg_margin_pct
FROM fact_sales f
GROUP BY shipping_speed
ORDER BY MIN(f.shipping_days);

-- E8: Profitability by Sales Band
SELECT
    f.sales_band,
    COUNT(*)                           AS transactions,
    ROUND(SUM(f.sales)::numeric, 2)    AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2)   AS total_profit,
    ROUND(AVG(f.profit_margin)::numeric, 2) AS avg_margin_pct
FROM fact_sales f
GROUP BY f.sales_band
ORDER BY MIN(f.sales);
