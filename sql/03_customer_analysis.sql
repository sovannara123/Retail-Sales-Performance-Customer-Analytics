-- ================================================================
-- Customer Analysis
-- Business Questions: Customer value, segmentation, geography
-- Uses star schema: fact_sales JOIN dim_customer, dim_location, dim_order
-- ================================================================

-- D1: Sales by Customer Segment
SELECT
    c.segment,
    ROUND(SUM(f.sales)::numeric, 2)  AS total_sales,
    ROUND(SUM(f.profit)::numeric, 2) AS total_profit,
    COUNT(DISTINCT c.customer_id)    AS customer_count,
    ROUND(SUM(f.sales)::numeric / COUNT(DISTINCT c.customer_id), 2) AS sales_per_customer,
    ROUND(COUNT(DISTINCT o.order_id)::numeric / COUNT(DISTINCT c.customer_id), 2) AS orders_per_customer
FROM fact_sales f
JOIN dim_customer c ON f.customer_sk = c.customer_sk
JOIN dim_order o ON f.order_sk = o.order_sk
GROUP BY c.segment
ORDER BY total_sales DESC;

-- D2: Top 10 Customers by Lifetime Sales
SELECT
    c.customer_id,
    c.customer_name,
    c.segment,
    l.region,
    ROUND(c.customer_lifetime_sales::numeric, 2) AS lifetime_sales,
    COUNT(DISTINCT o.order_id) AS order_count
FROM fact_sales f
JOIN dim_customer c ON f.customer_sk = c.customer_sk
JOIN dim_location l ON f.location_sk = l.location_sk
JOIN dim_order o ON f.order_sk = o.order_sk
GROUP BY c.customer_id, c.customer_name, c.segment, l.region, c.customer_lifetime_sales
ORDER BY lifetime_sales DESC
LIMIT 10;

-- D3: Customer Lifetime Sales by Region
SELECT
    l.region,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(SUM(c.customer_lifetime_sales)::numeric, 2) AS total_lifetime_sales,
    ROUND(AVG(c.customer_lifetime_sales)::numeric, 2) AS avg_lifetime_sales
FROM fact_sales f
JOIN dim_customer c ON f.customer_sk = c.customer_sk
JOIN dim_location l ON f.location_sk = l.location_sk
GROUP BY l.region
ORDER BY avg_lifetime_sales DESC;

-- D4: Customer Order Frequency Distribution
SELECT
    order_count,
    COUNT(*) AS customer_count
FROM (
    SELECT
        c.customer_id,
        COUNT(DISTINCT o.order_id) AS order_count
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    JOIN dim_order o ON f.order_sk = o.order_sk
    GROUP BY c.customer_id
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
        c.customer_id,
        COUNT(DISTINCT o.order_id) AS order_count,
        MAX(c.customer_lifetime_sales) AS lifetime_sales
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    JOIN dim_order o ON f.order_sk = o.order_sk
    GROUP BY c.customer_id
) AS tiers
GROUP BY customer_tier
ORDER BY MIN(order_count);

-- D6: Top 10 Cities by Customer Value
SELECT
    l.city,
    l.state,
    l.region,
    COUNT(DISTINCT c.customer_id) AS customers,
    ROUND(SUM(f.sales)::numeric, 2) AS total_sales,
    ROUND(SUM(f.sales)::numeric / COUNT(DISTINCT c.customer_id), 2) AS sales_per_customer
FROM fact_sales f
JOIN dim_customer c ON f.customer_sk = c.customer_sk
JOIN dim_location l ON f.location_sk = l.location_sk
GROUP BY l.city, l.state, l.region
ORDER BY total_sales DESC
LIMIT 10;
