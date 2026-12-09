-- Tạo lại schema dwh từ đầu mỗi lần chạy
DROP SCHEMA IF EXISTS dwh CASCADE;
CREATE SCHEMA dwh;

-- ========== DIMENSION: NGÀY ==========
CREATE TABLE dwh.dim_date AS
SELECT
  to_char(d, 'YYYYMMDD')::int  AS date_key,
  d::date                      AS full_date,
  EXTRACT(year  FROM d)::int   AS year,
  EXTRACT(month FROM d)::int   AS month,
  EXTRACT(day   FROM d)::int   AS day,
  trim(to_char(d, 'Day'))      AS weekday_name
FROM generate_series('2016-01-01'::date, '2018-12-31'::date, interval '1 day') AS d;

ALTER TABLE dwh.dim_date ADD PRIMARY KEY (date_key);

-- ========== DIMENSION: KHÁCH HÀNG ==========
CREATE TABLE dwh.dim_customer AS
SELECT
  row_number() OVER (ORDER BY customer_id) AS customer_key,
  customer_id,
  customer_unique_id,
  customer_city,
  customer_state
FROM staging.customers;

ALTER TABLE dwh.dim_customer ADD PRIMARY KEY (customer_key);

-- ========== DIMENSION: SẢN PHẨM ==========
CREATE TABLE dwh.dim_product AS
SELECT
  row_number() OVER (ORDER BY p.product_id) AS product_key,
  p.product_id,
  COALESCE(t.product_category_name_english,
           p.product_category_name,
           'unknown')                        AS category,
  p.product_weight_g
FROM staging.products p
LEFT JOIN staging.product_category_name_translation t
       ON t.product_category_name = p.product_category_name;

ALTER TABLE dwh.dim_product ADD PRIMARY KEY (product_key);

-- ========== DIMENSION: NGƯỜI BÁN ==========
CREATE TABLE dwh.dim_seller AS
SELECT
  row_number() OVER (ORDER BY seller_id) AS seller_key,
  seller_id,
  seller_city,
  seller_state
FROM staging.sellers;

ALTER TABLE dwh.dim_seller ADD PRIMARY KEY (seller_key);

-- ========== FACT: CHI TIẾT ĐƠN HÀNG ==========
CREATE TABLE dwh.fact_order_items AS
SELECT
  oi.order_id,
  oi.order_item_id,
  c.customer_key,
  p.product_key,
  s.seller_key,
  to_char(o.order_purchase_timestamp::timestamp, 'YYYYMMDD')::int AS purchase_date_key,
  o.order_status,
  oi.price::numeric(10,2)          AS price,
  oi.freight_value::numeric(10,2)  AS freight_value,
  (o.order_delivered_customer_date::timestamp
     - o.order_purchase_timestamp::timestamp) AS delivery_time
FROM staging.order_items oi
JOIN staging.orders o     ON o.order_id    = oi.order_id
JOIN dwh.dim_customer c   ON c.customer_id = o.customer_id
JOIN dwh.dim_product p    ON p.product_id  = oi.product_id
JOIN dwh.dim_seller s     ON s.seller_id   = oi.seller_id;

-- Index giúp truy vấn nhanh hơn
CREATE INDEX idx_fact_customer ON dwh.fact_order_items (customer_key);
CREATE INDEX idx_fact_product  ON dwh.fact_order_items (product_key);
CREATE INDEX idx_fact_seller   ON dwh.fact_order_items (seller_key);
CREATE INDEX idx_fact_date     ON dwh.fact_order_items (purchase_date_key);