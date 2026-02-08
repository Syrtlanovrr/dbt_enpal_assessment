
  
    

  create  table "postgres"."reporting"."fct__deal_activities_history__dbt_tmp"
  
  
    as
  
  (
    with activities as 
(
    select
        deal_id,
        activity_id,
        activity_is_done_flag,
        activity_type,
        activity_type_name,
        activity_type_is_active_flag,
        user_id as activity_owner_id,
        user_name as activity_owner_name,
        user_email as activity_owner_email
    from "postgres"."intermediate"."int_crm__activity_joined_activity_types"
)

select *
from activities
  );
  