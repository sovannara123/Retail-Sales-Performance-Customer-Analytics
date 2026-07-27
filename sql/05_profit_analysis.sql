-- ================================================================
-- Profitability Analysis
-- Business Questions: Discount impact, loss drivers, margin analysis
-- ================================================================

-- E1: Profit by Discount Band
SELECT
    "Discount Band",
    COUNT(*) AS transactions,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(AVG("Profit Margin")::numeric, 2) AS avg_margin_pct,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount_rate
FROM retail_sales
GROUP BY "Discount Band"
ORDER BY MIN(Discount);

-- E2: Profit by Category & Discount Band (pivot-style)
SELECT
    Category,
    "Discount Band",
    COUNT(*) AS transactions,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(AVG("Profit Margin")::numeric, 2) AS avg_margin_pct
FROM retail_sales
GROUP BY Category, "Discount Band"
ORDER BY Category, MIN(Discount);

-- E3: Loss-Making Transactions by Region
SELECT
    Region,
    COUNT(*) AS loss_transactions,
    ROUND(SUM(Profit)::numeric, 2) AS total_loss,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales_affected,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount
FROM retail_sales
WHERE Profit < 0
GROUP BY Region
ORDER BY total_loss ASC;

-- E4: Loss-Making Transactions by Category
SELECT
    Category,
    COUNT(*) AS loss_transactions,
    ROUND(SUM(Profit)::numeric, 2) AS total_loss,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount,
    ROUND(AVG("Profit Margin")::numeric, 2) AS avg_margin_pct
FROM retail_sales
WHERE Profit < 0
GROUP BY Category
ORDER BY total_loss ASC;

-- E5: Does Discount Reduce Profit? (correlation-style bucketing)
SELECT
    CASE
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount <= 0.2 THEN 'Low (1-20%)'
        WHEN Discount <= 0.5 THEN 'Medium (21-50%)'
        ELSE 'High (51-80%)'
    END AS discount_tier,
    COUNT(*) AS transactions,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(AVG("Profit Margin")::numeric, 2) AS avg_margin_pct,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::numeric, 2) AS weighted_margin_pct
FROM retail_sales
GROUP BY discount_tier
ORDER BY MIN(Discount);

-- E6: Regions with Low Profit Despite High Sales
SELECT
    Region,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::numeric, 2) AS margin_pct,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount,
    ROUND(AVG(Quantity)::numeric, 2) AS avg_quantity,
    ROUND(AVG("Shipping Days")::numeric, 2) AS avg_shipping_days
FROM retail_sales
GROUP BY Region
ORDER BY margin_pct ASC;

-- E7: Impact of Shipping Days on Profitability
SELECT
    CASE
        WHEN "Shipping Days" <= 2 THEN 'Fast (0-2 days)'
        WHEN "Shipping Days" <= 4 THEN 'Standard (3-4 days)'
        ELSE 'Slow (5-7 days)'
    END AS shipping_speed,
    COUNT(*) AS transactions,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(AVG("Profit Margin")::numeric, 2) AS avg_margin_pct
FROM retail_sales
GROUP BY shipping_speed
ORDER BY MIN("Shipping Days");

-- E8: Profitability by Sales Band
SELECT
    "Sales Band",
    COUNT(*) AS transactions,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(AVG("Profit Margin")::numeric, 2) AS avg_margin_pct
FROM retail_sales
GROUP BY "Sales Band"
ORDER BY MIN(Sales);
