-- ============================================================================
-- Olist E-Commerce DBMS Mini Project (MySQL 8.0+)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS olist_ecommerce;
USE olist_ecommerce;

-- 1. Categories (Parent table: maps Portuguese category names to English)
CREATE TABLE IF NOT EXISTS Categories (
    product_category_name VARCHAR(100) PRIMARY KEY,
    product_category_name_english VARCHAR(100)
);

-- 2. Customers (Parent table)
CREATE TABLE IF NOT EXISTS Customers (
    customer_id VARCHAR(32) PRIMARY KEY,
    customer_unique_id VARCHAR(32) NOT NULL,
    customer_zip_code_prefix VARCHAR(10),
    customer_city VARCHAR(100),
    customer_state CHAR(2)
);

-- 3. Products
CREATE TABLE IF NOT EXISTS Products (
    product_id VARCHAR(32) PRIMARY KEY,
    product_category_name VARCHAR(100),
    product_name_length INT,
    product_description_length INT,
    product_photos_qty INT,
    product_weight_g INT,
    product_length_cm INT,
    product_height_cm INT,
    product_width_cm INT
);

-- 4. Orders (References Customers)
CREATE TABLE IF NOT EXISTS Orders (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_id VARCHAR(32) NOT NULL,
    order_status VARCHAR(20) NOT NULL,
    order_purchase_timestamp DATETIME,
    order_approved_at DATETIME,
    order_delivered_carrier_date DATETIME,
    order_delivered_customer_date DATETIME,
    order_estimated_delivery_date DATETIME,
    FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
);

-- 5. Order_Items (References Orders & Products)
CREATE TABLE IF NOT EXISTS Order_Items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_id VARCHAR(32) NOT NULL,
    seller_id VARCHAR(32) NOT NULL,
    shipping_limit_date DATETIME,
    price DECIMAL(10, 2) NOT NULL,
    freight_value DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, order_item_id),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id),
    FOREIGN KEY (product_id) REFERENCES Products(product_id)
);

-- 6. Payments (References Orders)
CREATE TABLE IF NOT EXISTS Payments (
    order_id VARCHAR(32) NOT NULL,
    payment_sequential INT NOT NULL,
    payment_type VARCHAR(30),
    payment_installments INT,
    payment_value DECIMAL(10, 2) NOT NULL,
    PRIMARY KEY (order_id, payment_sequential),
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- 7. Reviews (References Orders)
CREATE TABLE IF NOT EXISTS Reviews (
    review_id VARCHAR(32),
    order_id VARCHAR(32) NOT NULL,
    review_score INT,
    review_comment_title TEXT,
    review_comment_message TEXT,
    review_creation_date DATETIME,
    review_answer_timestamp DATETIME,
    FOREIGN KEY (order_id) REFERENCES Orders(order_id)
);

-- ============================================================================
-- Data Loading (Requires OPT_LOCAL_INFILE=1 in MySQL Workbench Advanced tab)
-- Replace the folder path below with your local dataset folder path.
-- ============================================================================
SET GLOBAL local_infile = 1;
SET FOREIGN_KEY_CHECKS = 0;

-- 1. Categories (\r\n line endings)
LOAD DATA LOCAL INFILE 'C:/Users/Archit/OneDrive/Desktop/dataset/product_category_name_translation.csv'
INTO TABLE Categories
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

-- 2. Customers (\n line endings)
LOAD DATA LOCAL INFILE 'C:/Users/Archit/OneDrive/Desktop/dataset/olist_customers_dataset.csv'
INTO TABLE Customers
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 3. Products (\n line endings)
LOAD DATA LOCAL INFILE 'C:/Users/Archit/OneDrive/Desktop/dataset/olist_products_dataset.csv'
INTO TABLE Products
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 4. Orders (\n line endings)
LOAD DATA LOCAL INFILE 'C:/Users/Archit/OneDrive/Desktop/dataset/olist_orders_dataset.csv'
INTO TABLE Orders
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 5. Order_Items (\n line endings)
LOAD DATA LOCAL INFILE 'C:/Users/Archit/OneDrive/Desktop/dataset/olist_order_items_dataset.csv'
INTO TABLE Order_Items
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 6. Payments (\n line endings)
LOAD DATA LOCAL INFILE 'C:/Users/Archit/OneDrive/Desktop/dataset/olist_order_payments_dataset.csv'
INTO TABLE Payments
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- 7. Reviews (\r\n line endings)
LOAD DATA LOCAL INFILE 'C:/Users/Archit/OneDrive/Desktop/dataset/olist_order_reviews_dataset.csv'
INTO TABLE Reviews
FIELDS TERMINATED BY ','
ENCLOSED BY '"'
LINES TERMINATED BY '\r\n'
IGNORE 1 ROWS;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- Verification Query: Row Counts
-- ============================================================================
SELECT 'Categories' AS table_name, COUNT(*) AS row_count FROM Categories
UNION ALL SELECT 'Customers', COUNT(*) FROM Customers
UNION ALL SELECT 'Products', COUNT(*) FROM Products
UNION ALL SELECT 'Orders', COUNT(*) FROM Orders
UNION ALL SELECT 'Order_Items', COUNT(*) FROM Order_Items
UNION ALL SELECT 'Payments', COUNT(*) FROM Payments
UNION ALL SELECT 'Reviews', COUNT(*) FROM Reviews;

-- ============================================================================
-- Analytical Query: Monthly Sales & Month-over-Month (MoM) Growth
-- ============================================================================
WITH MonthlySales AS (
    SELECT 
        DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS order_month,
        COUNT(DISTINCT o.order_id) AS total_orders,
        ROUND(SUM(p.payment_value), 2) AS total_revenue
    FROM Orders o
    JOIN Payments p ON o.order_id = p.order_id
    WHERE o.order_status NOT IN ('canceled', 'unavailable')
    GROUP BY order_month
)
SELECT 
    order_month,
    total_orders,
    total_revenue,
    LAG(total_revenue) OVER (ORDER BY order_month) AS prev_month_revenue,
    ROUND(
        (total_revenue - LAG(total_revenue) OVER (ORDER BY order_month)) 
        / LAG(total_revenue) OVER (ORDER BY order_month) * 100, 
        2
    ) AS mom_growth_pct
FROM MonthlySales
ORDER BY order_month;
