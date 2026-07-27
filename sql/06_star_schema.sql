-- ================================================================
-- Star Schema: Physical Dimensional Model for Retail Sales Analysis
--
-- Builds the star schema as physical PostgreSQL tables.
-- Run in order: flat table → dimensions → fact → constraints.
--
-- Schema:
--
--   dim_customer ──┐
--   dim_product  ──┤
--   dim_location ──┤── fact_sales
--   dim_date     ──┤
--   dim_order    ──┘
-- ================================================================

-- ── 1. Staging: Flat retail_sales table ─────────────────────────

DROP TABLE IF EXISTS retail_sales CASCADE;

CREATE TABLE retail_sales (
    "Row ID" INTEGER,
    "Order ID" TEXT,
    "Order Date" DATE,
    "Ship Date" DATE,
    "Ship Mode" TEXT,
    "Customer ID" TEXT,
    "Customer Name" TEXT,
    Segment TEXT,
    Country TEXT,
    City TEXT,
    State TEXT,
    "Postal Code" INTEGER,
    Region TEXT,
    "Product ID" TEXT,
    Category TEXT,
    "Sub-Category" TEXT,
    "Product Name" TEXT,
    Sales DECIMAL(10,2),
    Quantity INTEGER,
    Discount DECIMAL(4,3),
    Profit DECIMAL(10,4),
    "Order Year" INTEGER,
    "Order Quarter" INTEGER,
    "Order Month" INTEGER,
    "Month Name" TEXT,
    "Order Week" INTEGER,
    "Day of Week" TEXT,
    "Shipping Days" INTEGER,
    "Profit Margin" DECIMAL(8,4),
    "Order Value" DECIMAL(10,4),
    "Customer Lifetime Sales" DECIMAL(10,4),
    "Discount Band" TEXT,
    "Sales Band" TEXT,
    "Profit Band" TEXT
);

-- Load CSV (adjust path to your environment)
-- \COPY retail_sales FROM 'data/retail_sales_cleaned.csv' WITH CSV HEADER;

-- ── 2. Dimension Tables ────────────────────────────────────────

DROP TABLE IF EXISTS dim_customer CASCADE;
CREATE TABLE dim_customer (
    customer_sk SERIAL PRIMARY KEY,
    customer_id TEXT NOT NULL,
    customer_name TEXT,
    segment TEXT,
    customer_lifetime_sales DECIMAL(10,4)
);

INSERT INTO dim_customer (customer_id, customer_name, segment, customer_lifetime_sales)
SELECT
    "Customer ID",
    MAX("Customer Name"),
    MAX(Segment),
    MAX("Customer Lifetime Sales")
FROM retail_sales
GROUP BY "Customer ID";

DROP TABLE IF EXISTS dim_product CASCADE;
CREATE TABLE dim_product (
    product_sk SERIAL PRIMARY KEY,
    product_id TEXT NOT NULL,
    product_name TEXT,
    category TEXT,
    sub_category TEXT
);

INSERT INTO dim_product (product_id, product_name, category, sub_category)
SELECT
    "Product ID",
    MAX("Product Name"),
    MAX(Category),
    MAX("Sub-Category")
FROM retail_sales
GROUP BY "Product ID";

DROP TABLE IF EXISTS dim_location CASCADE;
CREATE TABLE dim_location (
    location_sk SERIAL PRIMARY KEY,
    country TEXT,
    city TEXT NOT NULL,
    state TEXT NOT NULL,
    postal_code INTEGER,
    region TEXT,
    UNIQUE (city, state)
);

INSERT INTO dim_location (country, city, state, postal_code, region)
SELECT DISTINCT ON (City, State)
    Country, City, State, "Postal Code", Region
FROM retail_sales
ORDER BY City, State;

DROP TABLE IF EXISTS dim_date CASCADE;
CREATE TABLE dim_date (
    date_sk SERIAL PRIMARY KEY,
    order_date DATE NOT NULL,
    year INTEGER,
    quarter INTEGER,
    month INTEGER,
    month_name TEXT,
    week INTEGER,
    day_of_week TEXT
);

INSERT INTO dim_date (order_date, year, quarter, month, month_name, week, day_of_week)
SELECT DISTINCT
    "Order Date", "Order Year", "Order Quarter",
    "Order Month", "Month Name", "Order Week", "Day of Week"
FROM retail_sales;

DROP TABLE IF EXISTS dim_order CASCADE;
CREATE TABLE dim_order (
    order_sk SERIAL PRIMARY KEY,
    order_id TEXT NOT NULL,
    order_date DATE,
    ship_date DATE,
    ship_mode TEXT,
    order_value DECIMAL(10,4)
);

INSERT INTO dim_order (order_id, order_date, ship_date, ship_mode, order_value)
SELECT
    "Order ID",
    MAX("Order Date"), MAX("Ship Date"),
    MAX("Ship Mode"), MAX("Order Value")
FROM retail_sales
GROUP BY "Order ID";

-- ── 3. Fact Table ──────────────────────────────────────────────

DROP TABLE IF EXISTS fact_sales CASCADE;
CREATE TABLE fact_sales (
    sales_sk SERIAL PRIMARY KEY,
    customer_sk INTEGER NOT NULL,
    product_sk INTEGER NOT NULL,
    location_sk INTEGER NOT NULL,
    date_sk INTEGER NOT NULL,
    order_sk INTEGER NOT NULL,
    sales DECIMAL(10,2) NOT NULL,
    quantity INTEGER NOT NULL,
    discount DECIMAL(4,3) NOT NULL,
    profit DECIMAL(10,4) NOT NULL,
    shipping_days INTEGER NOT NULL,
    profit_margin DECIMAL(8,4),
    discount_band TEXT,
    sales_band TEXT,
    profit_band TEXT
);

INSERT INTO fact_sales (
    customer_sk, product_sk, location_sk, date_sk, order_sk,
    sales, quantity, discount, profit, shipping_days, profit_margin,
    discount_band, sales_band, profit_band
)
SELECT
    c.customer_sk, p.product_sk, l.location_sk,
    d.date_sk, o.order_sk,
    s.Sales, s.Quantity, s.Discount, s.Profit,
    s."Shipping Days", s."Profit Margin",
    s."Discount Band", s."Sales Band", s."Profit Band"
FROM retail_sales s
JOIN dim_customer c ON s."Customer ID" = c.customer_id
JOIN dim_product p ON s."Product ID" = p.product_id
JOIN dim_location l ON s.City = l.city AND s.State = l.state
JOIN dim_date d ON s."Order Date" = d.order_date
JOIN dim_order o ON s."Order ID" = o.order_id;

-- ── 4. Foreign Key Constraints ──────────────────────────────────

ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_customer
    FOREIGN KEY (customer_sk) REFERENCES dim_customer (customer_sk);
ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_product
    FOREIGN KEY (product_sk) REFERENCES dim_product (product_sk);
ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_location
    FOREIGN KEY (location_sk) REFERENCES dim_location (location_sk);
ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_date
    FOREIGN KEY (date_sk) REFERENCES dim_date (date_sk);
ALTER TABLE fact_sales ADD CONSTRAINT fk_fact_order
    FOREIGN KEY (order_sk) REFERENCES dim_order (order_sk);

-- ── 5. Indexes ─────────────────────────────────────────────────

CREATE INDEX idx_dim_customer_id ON dim_customer (customer_id);
CREATE INDEX idx_dim_product_id ON dim_product (product_id);
CREATE INDEX idx_dim_location_city_state ON dim_location (city, state);
CREATE INDEX idx_dim_date_order_date ON dim_date (order_date);
CREATE INDEX idx_dim_order_id ON dim_order (order_id);

CREATE INDEX idx_fact_customer_sk ON fact_sales (customer_sk);
CREATE INDEX idx_fact_product_sk ON fact_sales (product_sk);
CREATE INDEX idx_fact_location_sk ON fact_sales (location_sk);
CREATE INDEX idx_fact_date_sk ON fact_sales (date_sk);
CREATE INDEX idx_fact_order_sk ON fact_sales (order_sk);
