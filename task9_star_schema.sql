CREATE TABLE retail_sales (
    order_id VARCHAR,
    order_date DATE,
    customer_name VARCHAR,
    product_name VARCHAR,
    category VARCHAR,
    region VARCHAR,
    country VARCHAR,
    quantity INT,
    sales_amount NUMERIC(10,2)
);


CREATE TABLE dim_customer (
    customer_id SERIAL PRIMARY KEY,
    customer_name VARCHAR
);


CREATE TABLE dim_product (
    product_id SERIAL PRIMARY KEY,
    product_name VARCHAR,
    category VARCHAR
);

CREATE TABLE dim_region (
    region_id SERIAL PRIMARY KEY,
    region_name VARCHAR,
    country VARCHAR
);

CREATE TABLE dim_date (
    date_id SERIAL PRIMARY KEY,
    order_date DATE,
    year INT,
    month INT,
    day INT
);

SELECT *FROM retail_sales;

INSERT INTO dim_customer (customer_name)
SELECT DISTINCT customer_name
FROM retail_sales;


INSERT INTO dim_product (product_name, category)
SELECT DISTINCT product_name, category
FROM retail_sales;


INSERT INTO dim_region (region_name, country)
SELECT DISTINCT region, country
FROM retail_sales;


INSERT INTO dim_date (order_date, year, month, day)
SELECT DISTINCT
    order_date,
    EXTRACT(YEAR FROM order_date),
    EXTRACT(MONTH FROM order_date),
    EXTRACT(DAY FROM order_date)
FROM retail_sales;


CREATE TABLE fact_sales (
    sales_id SERIAL PRIMARY KEY,
    customer_id INT,
    product_id INT,
    region_id INT,
    date_id INT,
    quantity INT,
    sales_amount NUMERIC(10,2),

    FOREIGN KEY (customer_id) REFERENCES dim_customer(customer_id),
    FOREIGN KEY (product_id) REFERENCES dim_product(product_id),
    FOREIGN KEY (region_id) REFERENCES dim_region(region_id),
    FOREIGN KEY (date_id) REFERENCES dim_date(date_id)
);


INSERT INTO fact_sales (
    customer_id,
    product_id,
    region_id,
    date_id,
    quantity,
    sales_amount
)
SELECT
    c.customer_id,
    p.product_id,
    r.region_id,
    d.date_id,
    rs.quantity,
    rs.sales_amount
FROM retail_sales rs
JOIN dim_customer c ON rs.customer_name = c.customer_name
JOIN dim_product p ON rs.product_name = p.product_name
JOIN dim_region r ON rs.region = r.region_name
JOIN dim_date d ON rs.order_date = d.order_date;


CREATE INDEX idx_fact_customer ON fact_sales(customer_id);
CREATE INDEX idx_fact_product ON fact_sales(product_id);
CREATE INDEX idx_fact_region ON fact_sales(region_id);
CREATE INDEX idx_fact_date ON fact_sales(date_id);

SELECT
    r.region_name,
    SUM(f.sales_amount) AS total_sales
FROM fact_sales f
JOIN dim_region r ON f.region_id = r.region_id
GROUP BY r.region_name;


SELECT
    p.category,
    SUM(f.sales_amount) AS total_sales
FROM fact_sales f
JOIN dim_product p ON f.product_id = p.product_id
GROUP BY p.category;


SELECT COUNT(*) FROM retail_sales;
SELECT COUNT(*) FROM fact_sales;

SELECT COUNT(*)
FROM fact_sales
WHERE customer_id IS NULL
   OR product_id IS NULL
   OR region_id IS NULL
   OR date_id IS NULL;




COPY (
    SELECT
        r.region_name,
        SUM(f.sales_amount) AS total_sales
    FROM fact_sales f
    JOIN dim_region r
        ON f.region_id = r.region_id
    GROUP BY r.region_name
    ORDER BY total_sales DESC
) TO 'C:/Users/Public/analysis_outputs.csv'
WITH CSV HEADER;


