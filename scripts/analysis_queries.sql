-- =====================================================
-- E-COMMERCE SALES ANALYTICS SQL QUERIES
-- Database: sales_analytics.db
-- =====================================================


-- =====================================================
-- 1. BASIC BUSINESS METRICS
-- =====================================================

-- Total number of orders
SELECT COUNT(DISTINCT order_id) AS total_orders
FROM orders;


-- Total revenue
SELECT ROUND(SUM(price), 2) AS total_revenue
FROM order_items;


-- Average order value
SELECT ROUND(
    SUM(price) / COUNT(DISTINCT order_id),
    2
) AS average_order_value
FROM order_items;


-- Total number of customers
SELECT COUNT(DISTINCT customer_id) AS total_customers
FROM customers;


-- Total number of sellers
SELECT COUNT(DISTINCT seller_id) AS total_sellers
FROM sellers;


-- =====================================================
-- 2. SALES ANALYSIS
-- =====================================================

-- Revenue by product category
SELECT
    p.product_category_name,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY total_revenue DESC;


-- Top 10 product categories by revenue
SELECT
    p.product_category_name,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
LEFT JOIN products p
    ON oi.product_id = p.product_id
GROUP BY p.product_category_name
ORDER BY total_revenue DESC
LIMIT 10;


-- Top 10 sellers by revenue
SELECT
    oi.seller_id,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM order_items oi
GROUP BY oi.seller_id
ORDER BY total_revenue DESC
LIMIT 10;


-- Revenue by product
SELECT
    oi.product_id,
    ROUND(SUM(oi.price), 2) AS total_revenue,
    COUNT(*) AS items_sold
FROM order_items oi
GROUP BY oi.product_id
ORDER BY total_revenue DESC
LIMIT 10;


-- =====================================================
-- 3. CUSTOMER ANALYSIS
-- =====================================================

-- Orders by customer state
SELECT
    c.customer_state,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY total_orders DESC;


-- Customers by state
SELECT
    customer_state,
    COUNT(DISTINCT customer_id) AS total_customers
FROM customers
GROUP BY customer_state
ORDER BY total_customers DESC;


-- Orders by customer city
SELECT
    c.customer_city,
    COUNT(DISTINCT o.order_id) AS total_orders
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_city
ORDER BY total_orders DESC
LIMIT 10;


-- =====================================================
-- 4. PAYMENT ANALYSIS
-- =====================================================

-- Payment method usage
SELECT
    payment_type,
    COUNT(*) AS payment_count
FROM payments
GROUP BY payment_type
ORDER BY payment_count DESC;


-- Revenue by payment method
SELECT
    payment_type,
    ROUND(SUM(payment_value), 2) AS total_payment_value
FROM payments
GROUP BY payment_type
ORDER BY total_payment_value DESC;


-- Installment distribution
SELECT
    payment_installments,
    COUNT(*) AS payment_count
FROM payments
GROUP BY payment_installments
ORDER BY payment_installments;


-- =====================================================
-- 5. ORDER STATUS ANALYSIS
-- =====================================================

-- Orders by order status
SELECT
    order_status,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY order_status
ORDER BY total_orders DESC;


-- Delivered, canceled, and unavailable orders
SELECT
    order_status,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
WHERE order_status IN (
    'delivered',
    'canceled',
    'unavailable'
)
GROUP BY order_status
ORDER BY total_orders DESC;


-- =====================================================
-- 6. MONTHLY SALES ANALYSIS
-- =====================================================

-- Monthly order trend
SELECT
    purchase_year,
    purchase_month,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY purchase_year, purchase_month
ORDER BY purchase_year, purchase_month;


-- Monthly revenue trend
SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS purchase_month,
    ROUND(SUM(oi.price), 2) AS total_revenue
FROM orders o
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY purchase_month
ORDER BY purchase_month;


-- Monthly average order value
SELECT
    strftime('%Y-%m', o.order_purchase_timestamp) AS purchase_month,
    ROUND(
        SUM(oi.price) / COUNT(DISTINCT o.order_id),
        2
    ) AS average_order_value
FROM orders o
LEFT JOIN order_items oi
    ON o.order_id = oi.order_id
GROUP BY purchase_month
ORDER BY purchase_month;


-- =====================================================
-- 7. DELIVERY PERFORMANCE
-- =====================================================

-- Average delivery time in days
SELECT ROUND(
    AVG(
        julianday(order_delivered_customer_date)
        - julianday(order_purchase_timestamp)
    ),
    2
) AS average_delivery_days
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;


-- Late delivery percentage
SELECT ROUND(
    100.0 * SUM(
        CASE
            WHEN order_delivered_customer_date
                 > order_estimated_delivery_date
            THEN 1
            ELSE 0
        END
    ) / COUNT(*),
    2
) AS late_delivery_percentage
FROM orders
WHERE order_delivered_customer_date IS NOT NULL;


-- Orders by delivery status
SELECT
    CASE
        WHEN order_delivered_customer_date IS NULL
            THEN 'Not Delivered'
        WHEN order_delivered_customer_date
             > order_estimated_delivery_date
            THEN 'Late'
        ELSE 'On Time'
    END AS delivery_status,
    COUNT(DISTINCT order_id) AS total_orders
FROM orders
GROUP BY delivery_status
ORDER BY total_orders DESC;


-- Average delivery time by customer state
SELECT
    c.customer_state,
    ROUND(
        AVG(
            julianday(o.order_delivered_customer_date)
            - julianday(o.order_purchase_timestamp)
        ),
        2
    ) AS average_delivery_days
FROM orders o
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY c.customer_state
ORDER BY average_delivery_days DESC;


-- =====================================================
-- 8. CUSTOMER REVIEW ANALYSIS
-- =====================================================

-- Review score distribution
SELECT
    review_score,
    COUNT(*) AS review_count
FROM reviews
GROUP BY review_score
ORDER BY review_score;


-- Average review score
SELECT ROUND(
    AVG(review_score),
    2
) AS average_review_score
FROM reviews;


-- Review scores by order status
SELECT
    o.order_status,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    COUNT(r.review_id) AS review_count
FROM orders o
LEFT JOIN reviews r
    ON o.order_id = r.order_id
GROUP BY o.order_status
ORDER BY average_review_score DESC;


-- Average review score by customer state
SELECT
    c.customer_state,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    COUNT(r.review_id) AS review_count
FROM reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id
LEFT JOIN customers c
    ON o.customer_id = c.customer_id
GROUP BY c.customer_state
ORDER BY average_review_score DESC;


-- =====================================================
-- 9. DELIVERY AND REVIEW RELATIONSHIP
-- =====================================================

-- Average delivery delay by review score
SELECT
    r.review_score,
    ROUND(
        AVG(
            julianday(o.order_delivered_customer_date)
            - julianday(o.order_estimated_delivery_date)
        ),
        2
    ) AS average_delivery_delay_days
FROM reviews r
LEFT JOIN orders o
    ON r.order_id = o.order_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY r.review_score
ORDER BY r.review_score;


-- Review scores for late and on-time orders
SELECT
    CASE
        WHEN o.order_delivered_customer_date
             > o.order_estimated_delivery_date
            THEN 'Late'
        ELSE 'On Time'
    END AS delivery_status,
    ROUND(AVG(r.review_score), 2) AS average_review_score,
    COUNT(r.review_id) AS review_count
FROM orders o
LEFT JOIN reviews r
    ON o.order_id = r.order_id
WHERE o.order_delivered_customer_date IS NOT NULL
GROUP BY delivery_status;


-- =====================================================
-- 10. DATA QUALITY CHECKS
-- =====================================================

-- Check total order records
SELECT COUNT(*) AS order_records
FROM orders;


-- Check duplicate order IDs
SELECT
    order_id,
    COUNT(*) AS order_count
FROM orders
GROUP BY order_id
HAVING COUNT(*) > 1;


-- Check missing customer IDs
SELECT COUNT(*) AS missing_customer_ids
FROM orders
WHERE customer_id IS NULL;


-- Check missing product categories
SELECT COUNT(*) AS missing_product_categories
FROM products
WHERE product_category_name IS NULL;