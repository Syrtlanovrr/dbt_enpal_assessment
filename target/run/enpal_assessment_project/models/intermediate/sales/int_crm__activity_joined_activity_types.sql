
  create view "postgres"."intermediate"."int_crm__activity_joined_activity_types__dbt_tmp"
    
    
  as (
    with deal_activities as 
(
    select 
        activity_id,
        activity_type,
        user_id,
        deal_id,
        activity_done_flg,
        activity_due_to_date
    from  "postgres"."staging"."stg_crm__activity"
),

activity_type as 
(
    select
        activity_type,
        activity_type_name,
        activity_active_flg
    from "postgres"."staging"."stg_crm__activity_types"
),

users as 
(

    select
        user_id, 
        user_name, 
        user_email
    from "postgres"."intermediate"."int_crm__users"

)

select 
    d_act.deal_id,
    d_act.activity_id,
    case when d_act.activity_done_flg = 'true' then 'Y' else 'N' end as activity_is_done_flag,
    d_act.activity_type,
    act_type.activity_type_name,
    case when act_type.activity_active_flg = 'true' then 'Y' else 'N' end as activity_type_is_active_flag,
    d_act.activity_due_to_date,
    d_act.user_id,
    users.user_name,
    users.user_email    
from deal_activities d_act
left join activity_type act_type
    on d_act.activity_type = act_type.activity_type
left join users
    on d_act.user_id = users.user_id
  );