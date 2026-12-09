select
  to_char(d, 'YYYYMMDD')::int as date_key,
  d::date                     as full_date,
  extract(year  from d)::int  as year,
  extract(month from d)::int  as month,
  extract(day   from d)::int  as day,
  trim(to_char(d, 'Day'))     as weekday_name
from generate_series('2016-01-01'::date, '2018-12-31'::date, interval '1 day') as d