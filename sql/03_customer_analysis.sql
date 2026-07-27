-- ================================================================
-- Customer Analysis
-- Business Questions: Customer value, segmentation, geography
-- ================================================================

-- D1: Sales by Customer Segment
SELECT
    Segment,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Profit)::numeric, 2) AS total_profit,
    COUNT(DISTINCT "Customer ID") AS customer_count,
    ROUND(SUM(Sales)::numeric / COUNT(DISTINCT "Customer ID"), 2) AS sales_per_customer,
    ROUND(COUNT(DISTINCT "Order ID")::numeric / COUNT(DISTINCT "Customer ID"), 2) AS orders_per_customer
FROM retail_sales
GROUP BY Segment
ORDER BY total_sales DESC;

-- D2: Top 10 Customers by Lifetime Sales
SELECT
    "Customer ID",
    "Customer Name",
    Segment,
    Region,
    ROUND(MAX("Customer Lifetime Sales")::numeric, 2) AS lifetime_sales,
    COUNT(DISTINCT "Order ID") AS order_count
FROM retail_sales
GROUP BY "Customer ID", "Customer Name", Segment, Region
ORDER BY lifetime_sales DESC
LIMIT 10;

-- D3: Customer Lifetime Sales by Region
SELECT
    Region,
    COUNT(DISTINCT "Customer ID") AS customers,
    ROUND(SUM("Customer Lifetime Sales")::numeric, 2) AS total_lifetime_sales,
    ROUND(AVG("Customer Lifetime Sales")::numeric, 2) AS avg_lifetime_sales
FROM retail_sales
GROUP BY Region
ORDER BY avg_lifetime_sales DESC;

-- D4: Customer Order Frequency Distribution
SELECT
    order_count,
    COUNT(*) AS customer_count
FROM (
    SELECT
        "Customer ID",
        COUNT(DISTINCT "Order ID") AS order_count
    FROM retail_sales
    GROUP BY "Customer ID"
) AS customer_orders
GROUP BY order_count
ORDER BY order_count;

-- D5: Repeat vs One-Time Customers
SELECT
    CASE WHEN order_count = 1 THEN 'One-Time'
         WHEN order_count BETWEEN 2 AND 3 THEN 'Repeat (2-3)'
         WHEN order_count BETWEEN 4 AND 6 THEN 'Frequent (4-6)'
         ELSE 'Loyal (7+)'
    END AS customer_tier,
    COUNT(*) AS customers,
    ROUND(AVG(lifetime_sales)::numeric, 2) AS avg_lifetime_sales
FROM (
    SELECT
        "Customer ID",
        COUNT(DISTINCT "Order ID") AS order_count,
        MAX("Customer Lifetime Sales") AS lifetime_sales
    FROM retail_sales
    GROUP BY "Customer ID"
) AS tiers
GROUP BY customer_tier
ORDER BY MIN(order_count);

-- D6: Top 10 Cities by Customer Value
SELECT
    City,
    State,
    Region,
    COUNT(DISTINCT "Customer ID") AS customers,
    ROUND(SUM(Sales)::numeric, 2) AS total_sales,
    ROUND(SUM(Sales)::numeric / COUNT(DISTINCT "Customer ID"), 2) AS sales_per_customer
FROM retail_sales
GROUP BY City, State, Region
ORDER BY total_sales DESC
LIMIT 10;
