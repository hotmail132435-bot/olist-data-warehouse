select
  oi.order_id,
  oi.order_item_id,
  c.customer_key,
  p.product_key,
  s.seller_key,
  to_char(o.order_purchase_timestamp::timestamp, 'YYYYMMDD')::int as purchase_date_key,
  o.order_status,
  oi.price::numeric(10,2)          as price,
  oi.freight_value::numeric(10,2)  as freight_value,
  (o.order_delivered_customer_date::timestamp
     - o.order_purchase_timestamp::timestamp) as delivery_time
from {{ source('staging', 'order_items') }} oi
join {{ source('staging', 'orders') }} o on o.order_id    = oi.order_id
join {{ ref('dim_customer') }} c         on c.customer_id = o.customer_id
join {{ ref('dim_product') }} p          on p.product_id  = oi.product_id
join {{ ref('dim_seller') }} s           on s.seller_id   = oi.seller_id