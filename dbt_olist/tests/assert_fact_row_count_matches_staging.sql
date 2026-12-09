select 1
where (select count(*) from {{ source('staging', 'order_items') }})
   <> (select count(*) from {{ ref('fact_order_items') }})