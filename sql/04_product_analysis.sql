-- ================================================================
-- Product Analysis
-- Business Questions: Product revenue, profit, loss leaders
-- ================================================================

-- C1: Top 15 Products by Sales
SELECT
    "Product Name",
    Category,
    "Sub-Category",
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    SUM(Quantity) AS units_sold,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount
FROM retail_sales
GROUP BY "Product Name", Category, "Sub-Category"
ORDER BY total_sales DESC
LIMIT 15;

-- C2: Top 15 Products by Profit
SELECT
    "Product Name",
    Category,
    "Sub-Category",
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::numeric, 2) AS margin_pct
FROM retail_sales
GROUP BY "Product Name", Category, "Sub-Category"
ORDER BY total_profit DESC
LIMIT 15;

-- C3: Bottom 10 Products (Biggest Losses)
SELECT
    "Product Name",
    Category,
    "Sub-Category",
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount,
    SUM(Quantity) AS units_sold
FROM retail_sales
GROUP BY "Product Name", Category, "Sub-Category"
HAVING SUM(Profit) < 0
ORDER BY total_profit ASC
LIMIT 10;

-- C4: Profit Margin by Category
SELECT
    Category,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::numeric, 2) AS margin_pct,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount
FROM retail_sales
GROUP BY Category
ORDER BY margin_pct DESC;

-- C5: Categories to Invest In (Top Margin)
SELECT
    Category,
    "Sub-Category",
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::numeric, 2) AS margin_pct,
    COUNT(DISTINCT "Order ID") AS orders,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount
FROM retail_sales
GROUP BY Category, "Sub-Category"
ORDER BY margin_pct DESC
LIMIT 15;

-- C6: Sales Performance by Profit Band
SELECT
    "Profit Band",
    COUNT(*) AS transactions,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount
FROM retail_sales
GROUP BY "Profit Band"
ORDER BY MIN(Profit);
