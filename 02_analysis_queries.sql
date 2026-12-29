USE customer_sales_analytics;

-- 1. Total revenue from successfully delivered orders
SELECT ROUND(SUM(oi.quantity * oi.unit_price),2) AS total_revenue
FROM orders o JOIN order_items oi ON o.order_id=oi.order_id
WHERE o.order_status='Delivered';

-- 2. Total delivered orders
SELECT COUNT(*) AS delivered_orders
FROM orders WHERE order_status='Delivered';

-- 3. Total customers
SELECT COUNT(*) AS total_customers FROM customers;

-- 4. Top 10 customers by revenue
SELECT c.customer_id,c.customer_name,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS customer_revenue
FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
JOIN order_items oi ON o.order_id=oi.order_id
WHERE o.order_status='Delivered'
GROUP BY c.customer_id,c.customer_name
ORDER BY customer_revenue DESC LIMIT 10;

-- 5. Best-selling products by quantity
SELECT p.product_name,SUM(oi.quantity) AS units_sold
FROM products p
JOIN order_items oi ON p.product_id=oi.product_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status='Delivered'
GROUP BY p.product_id,p.product_name
ORDER BY units_sold DESC LIMIT 10;

-- 6. Revenue by product category
SELECT p.category,ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue
FROM products p
JOIN order_items oi ON p.product_id=oi.product_id
JOIN orders o ON oi.order_id=o.order_id
WHERE o.order_status='Delivered'
GROUP BY p.category ORDER BY revenue DESC;

-- 7. Monthly revenue
SELECT DATE_FORMAT(o.order_date,'%Y-%m') AS sales_month,
       ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue
FROM orders o JOIN order_items oi ON o.order_id=oi.order_id
WHERE o.order_status='Delivered'
GROUP BY DATE_FORMAT(o.order_date,'%Y-%m')
ORDER BY sales_month;

-- 8. City-wise sales performance
SELECT c.city,ROUND(SUM(oi.quantity*oi.unit_price),2) AS revenue,
       COUNT(DISTINCT o.order_id) AS delivered_orders
FROM customers c
JOIN orders o ON c.customer_id=o.customer_id
JOIN order_items oi ON o.order_id=oi.order_id
WHERE o.order_status='Delivered'
GROUP BY c.city ORDER BY revenue DESC;

-- 9. Repeat customers (more than one delivered order)
SELECT c.customer_id,c.customer_name,COUNT(DISTINCT o.order_id) AS order_count
FROM customers c JOIN orders o ON c.customer_id=o.customer_id
WHERE o.order_status='Delivered'
GROUP BY c.customer_id,c.customer_name
HAVING COUNT(DISTINCT o.order_id)>1
ORDER BY order_count DESC;

-- 10. Average order value (AOV)
SELECT ROUND(AVG(order_total),2) AS average_order_value
FROM (
  SELECT o.order_id,SUM(oi.quantity*oi.unit_price) AS order_total
  FROM orders o JOIN order_items oi ON o.order_id=oi.order_id
  WHERE o.order_status='Delivered'
  GROUP BY o.order_id
) x;

-- 11. Customers who have never placed an order
SELECT c.customer_id,c.customer_name
FROM customers c LEFT JOIN orders o ON c.customer_id=o.customer_id
WHERE o.order_id IS NULL;

-- 12. Cancelled order count and rate
SELECT COUNT(*) AS cancelled_orders,
       ROUND(100.0*SUM(order_status='Cancelled')/COUNT(*),2) AS cancellation_rate_pct
FROM orders;

-- 13. Each customer's lifetime delivered spend
SELECT c.customer_id,c.customer_name,
       COALESCE(ROUND(SUM(oi.quantity*oi.unit_price),2),0) AS lifetime_spend
FROM customers c
LEFT JOIN orders o ON c.customer_id=o.customer_id AND o.order_status='Delivered'
LEFT JOIN order_items oi ON o.order_id=oi.order_id
GROUP BY c.customer_id,c.customer_name
ORDER BY lifetime_spend DESC;

-- 14. Rank products within each category by revenue (MySQL 8+)
WITH product_revenue AS (
  SELECT p.product_id,p.product_name,p.category,
         SUM(oi.quantity*oi.unit_price) AS revenue
  FROM products p JOIN order_items oi ON p.product_id=oi.product_id
  JOIN orders o ON oi.order_id=o.order_id
  WHERE o.order_status='Delivered'
  GROUP BY p.product_id,p.product_name,p.category
)
SELECT category,product_name,ROUND(revenue,2) AS revenue,
       DENSE_RANK() OVER(PARTITION BY category ORDER BY revenue DESC) AS category_rank
FROM product_revenue;

-- 15. Month-over-month revenue growth
WITH monthly_sales AS (
  SELECT DATE_FORMAT(o.order_date,'%Y-%m-01') AS month_start,
         SUM(oi.quantity*oi.unit_price) AS revenue
  FROM orders o JOIN order_items oi ON o.order_id=oi.order_id
  WHERE o.order_status='Delivered'
  GROUP BY DATE_FORMAT(o.order_date,'%Y-%m-01')
),
growth AS (
  SELECT month_start,revenue,
         LAG(revenue) OVER(ORDER BY month_start) AS previous_month_revenue
  FROM monthly_sales
)
SELECT month_start,ROUND(revenue,2) AS revenue,
       ROUND(previous_month_revenue,2) AS previous_month_revenue,
       ROUND(100*(revenue-previous_month_revenue)/NULLIF(previous_month_revenue,0),2) AS mom_growth_pct
FROM growth ORDER BY month_start;

-- 16. Data quality checks
SELECT COUNT(*) AS duplicate_customer_ids, customer_id
FROM customers GROUP BY customer_id HAVING COUNT(*)>1;
SELECT * FROM orders WHERE customer_id NOT IN (SELECT customer_id FROM customers);
SELECT * FROM order_items WHERE quantity<=0 OR unit_price<0;
SELECT order_status,COUNT(*) FROM orders GROUP BY order_status;
