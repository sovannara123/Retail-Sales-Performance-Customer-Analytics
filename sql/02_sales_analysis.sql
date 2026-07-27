-- ================================================================
-- Sales Analysis
-- Business Questions: Sales performance across time, region, product
-- ================================================================

-- B1: Monthly Sales (top 12 months)
SELECT
    "Order Year",
    "Order Month",
    "Month Name",
    ROUND(SUM(Sales)::numeric, 2) AS monthly_sales
FROM retail_sales
GROUP BY "Order Year", "Order Month", "Month Name"
ORDER BY monthly_sales DESC
LIMIT 12;

-- B2: Sales by Region
SELECT
    Region,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    ROUND((SUM(Profit) / NULLIF(SUM(Sales), 0) * 100)::numeric, 2) AS margin_pct,
    COUNT(DISTINCT "Order ID") AS orders,
    ROUND(SUM(Sales)::numeric / COUNT(DISTINCT "Order ID"), 2) AS avg_order_value
FROM retail_sales
GROUP BY Region
ORDER BY total_sales DESC;

-- B3: Top 10 States by Revenue
SELECT
    State,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    COUNT(DISTINCT "Customer ID") AS customers
FROM retail_sales
GROUP BY State
ORDER BY total_sales DESC
LIMIT 10;

-- B4: Year-over-Year Sales Trend
SELECT
    "Order Year",
    ROUND(SUM(Sales)::numeric, 2) AS yearly_sales,
    ROUND(SUM(Profit)::numeric, 2) AS yearly_profit,
    COUNT(DISTINCT "Order ID") AS orders,
    ROUND((SUM(Sales) - LAG(SUM(Sales)) OVER (ORDER BY "Order Year"))
          / NULLIF(LAG(SUM(Sales)) OVER (ORDER BY "Order Year"), 0) * 100, 2) AS yoy_growth_pct
FROM retail_sales
GROUP BY "Order Year"
ORDER BY "Order Year";

-- B5: Sales by Product Category
SELECT
    Category,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    COUNT(DISTINCT "Order ID") AS orders,
    ROUND(SUM(Quantity)::numeric, 0) AS units_sold,
    ROUND(AVG(Discount)::numeric, 3) AS avg_discount
FROM retail_sales
GROUP BY Category
ORDER BY total_sales DESC;

-- B6: Sales by Sub-Category (top 15)
SELECT
    Category,
    "Sub-Category",
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit
FROM retail_sales
GROUP BY Category, "Sub-Category"
ORDER BY total_sales DESC
LIMIT 15;

-- B7: Quarterly Sales
SELECT
    "Order Year",
    "Order Quarter",
    ROUND(SUM(Sales)::numeric, 2) AS quarterly_sales
FROM retail_sales
GROUP BY "Order Year", "Order Quarter"
ORDER BY "Order Year", "Order Quarter";
