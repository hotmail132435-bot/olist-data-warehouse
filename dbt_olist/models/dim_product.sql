select
  row_number() over (order by p.product_id) as product_key,
  p.product_id,
  coalesce(t.product_category_name_english,
           p.product_category_name,
           'unknown')                        as category,
  p.product_weight_g
from {{ source('staging', 'products') }} p
left join {{ source('staging', 'product_category_name_translation') }} t
  on t.product_category_name = p.product_category_name