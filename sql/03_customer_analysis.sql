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

-- D3: Customer Lifetime Sales by Region (deduplicated per customer-region)
WITH customer_region AS (
    SELECT DISTINCT
        c.customer_id,
        l.region,
        c.customer_lifetime_sales
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    JOIN dim_location l ON f.location_sk = l.location_sk
)
SELECT
    region,
    COUNT(*) AS customers,
    ROUND(SUM(customer_lifetime_sales)::numeric, 2) AS total_lifetime_sales,
    ROUND(AVG(customer_lifetime_sales)::numeric, 2) AS avg_lifetime_sales
FROM customer_region
GROUP BY region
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

-- D7: Yearly Cohort Analysis — Revenue and Active Customers by Period
WITH first_purchase AS (
    SELECT
        c.customer_id,
        MIN(d.year) AS cohort_year
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    JOIN dim_date d ON f.date_sk = d.date_sk
    GROUP BY c.customer_id
),
customer_yearly AS (
    SELECT
        c.customer_id,
        d.year,
        ROUND(SUM(f.sales)::numeric, 2) AS yearly_spend
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    JOIN dim_date d ON f.date_sk = d.date_sk
    GROUP BY c.customer_id, d.year
)
SELECT
    fp.cohort_year,
    cy.year - fp.cohort_year AS period_offset,
    COUNT(DISTINCT cy.customer_id) AS active_customers,
    ROUND(SUM(cy.yearly_spend)::numeric, 2) AS total_revenue,
    ROUND(AVG(cy.yearly_spend)::numeric, 2) AS avg_revenue_per_customer
FROM first_purchase fp
JOIN customer_yearly cy ON fp.customer_id = cy.customer_id
GROUP BY fp.cohort_year, cy.year
ORDER BY fp.cohort_year, cy.year;

-- D8: Yearly Cohort Analysis — Retention Rates
WITH first_purchase AS (
    SELECT
        c.customer_id,
        MIN(d.year) AS cohort_year
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    JOIN dim_date d ON f.date_sk = d.date_sk
    GROUP BY c.customer_id
),
cohort_sizes AS (
    SELECT cohort_year, COUNT(*) AS total_customers
    FROM first_purchase
    GROUP BY cohort_year
),
customer_years AS (
    SELECT DISTINCT
        fp.customer_id,
        fp.cohort_year,
        d.year
    FROM fact_sales f
    JOIN dim_customer c ON f.customer_sk = c.customer_sk
    JOIN dim_date d ON f.date_sk = d.date_sk
    JOIN first_purchase fp ON c.customer_id = fp.customer_id
)
SELECT
    cy.cohort_year,
    cy.year - cy.cohort_year AS period_offset,
    COUNT(DISTINCT cy.customer_id) AS active_customers,
    cs.total_customers,
    ROUND(100.0 * COUNT(DISTINCT cy.customer_id) / cs.total_customers, 2) AS retention_pct
FROM customer_years cy
JOIN cohort_sizes cs ON cy.cohort_year = cs.cohort_year
GROUP BY cy.cohort_year, cy.year, cs.total_customers
ORDER BY cy.cohort_year, cy.year;
