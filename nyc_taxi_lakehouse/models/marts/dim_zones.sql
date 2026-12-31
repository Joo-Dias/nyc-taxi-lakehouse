with zones as (
    select * from {{ ref('stg_tlc__taxi_zones')}}
)

select 
    zone_id,
    borough,
    zone_name,
    service_zone,
    service_zone in ('Airports', 'EWR') as is_airport
from zones