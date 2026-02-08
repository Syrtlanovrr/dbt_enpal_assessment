
  create view "postgres"."staging"."stg_crm__stages__dbt_tmp"
    
    
  as (
    with stages as (
    select * from "postgres"."public"."stages"
),

staged as
(
    Select stage_id::int as stage_id,
           TRIM(stage_name) as stage_name
    from stages
)

Select *
from staged
  );