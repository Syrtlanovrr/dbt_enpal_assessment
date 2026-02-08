
  create view "postgres"."staging"."stg_crm__activity__dbt_tmp"
    
    
  as (
    with activity as (
    select * from "postgres"."public"."activity"
),

staged as
(
    Select activity_id::int as activity_id,
           trim(type) as activity_type,
           assigned_to_user::int as user_id,
           deal_id::int as deal_id,
           coalesce(trim(lower(cast(done as text))), 'false') as activity_done_flg, --need to ask - if blank - what to choose by deafult
           due_to::timestamp as activity_due_to_date,
           row_number() over (partition by activity_id, trim(type), assigned_to_user, deal_id, coalesce(trim(lower(cast(done as text))), 'false') order by due_to desc) as appearance
    from activity
    where type is not null
        and deal_id is not null

)

Select *
from staged
where appearance = 1
  );