
  create view "postgres"."staging"."stg_crm__activity_types__dbt_tmp"
    
    
  as (
    with activity_types as (
    select * from "postgres"."public"."activity_types"
),

staged as
(
    Select id::int as activity_type_id,
           trim(name) as activity_type_name,
           coalesce(trim(lower(active)), 'no') as activity_active_flg, --if blank - what option choose?
           lower(trim(type)) as activity_type
    from activity_types
    where type is not null
        and id is not null
        and name is not null
)

Select *
from staged
  );