with stages as (
    select * from {{ source('csv','stages') }}
),

staged as
(
    Select stage_id::int as stage_id,
           TRIM(stage_name) as stage_name
    from stages
)

Select *
from staged
