select
  row_number() over (order by seller_id) as seller_key,
  seller_id,
  seller_city,
  seller_state
from {{ source('staging', 'sellers') }}