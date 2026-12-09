-- Doanh thu theo tháng
SELECT d.year, d.month, ROUND(SUM(f.price), 2) AS revenue
FROM dwh.fact_order_items f
JOIN dwh.dim_date d ON d.date_key = f.purchase_date_key
WHERE f.order_status = 'delivered'
GROUP BY d.year, d.month
ORDER BY d.year, d.month;

-- Top 10 danh mục theo doanh thu
SELECT p.category, ROUND(SUM(f.price), 2) AS revenue
FROM dwh.fact_order_items f
JOIN dwh.dim_product p ON p.product_key = f.product_key
GROUP BY p.category
ORDER BY revenue DESC
LIMIT 10;