
  create view "postgres"."staging"."stg_crm__deal_changes__dbt_tmp"
    
    
  as (
    with deal_changes as (
    select * from "postgres"."public"."deal_changes"
),

staged as
(
    Select deal_id::int as deal_id,
           change_time::timestamp as modified_datetime,
           trim(changed_field_key) as changed_field_key,
           new_value as new_value_field_key,
           row_number() over (partition by deal_id, trim(changed_field_key), new_value order by change_time desc) as appearance
           --ask about backtracking between stages - real? which one choose - first or last? calculate and show "loops" 1-5-1?
    from deal_changes
    where deal_id is not null
        and change_time is not null
        and changed_field_key is not null
)

Select *
from staged
where appearance = 1
  );