
  create view "postgres"."intermediate"."int_crm__deal_created_lost_filtered__dbt_tmp"
    
    
  as (
    with deals as 
(
    select 
        deal_id,
        modified_datetime,
        changed_field_key,
        new_value_field_key,
        field_name,
        field_option_name,
        lag(case when changed_field_key = 'stage_id' then new_value_field_key end, 1) over (partition by deal_id order by modified_datetime) as prev_stage_id_value,
        lag(case when changed_field_key = 'stage_id' then field_option_name end, 1) over (partition by deal_id order by modified_datetime) as prev_stage_id_name
    from  "postgres"."intermediate"."int_crm__deal_changes_joined_fields"
    where changed_field_key != 'user_id'
),

deal_status as 
(
    select 
        deal_id,
        case when changed_field_key = 'add_time' then new_value_field_key end as deal_date_created,
        case when changed_field_key = 'lost_reason' then 'Y' else 'N' end as is_deal_lost_flag,
        case when changed_field_key = 'lost_reason' then modified_datetime end as deal_date_lost,
        case when changed_field_key = 'lost_reason' then field_option_name end as deal_lost_option_name,
        case when changed_field_key = 'lost_reason' then prev_stage_id_value end as deal_lost_last_stage_id,
        case when changed_field_key = 'lost_reason' then prev_stage_id_name end as deal_lost_last_stage_name
    from deals
    where changed_field_key in ('add_time', 'lost_reason')
)

select
    deal_id,
    max(deal_date_created) as deal_date_created,
    max(is_deal_lost_flag) as is_deal_lost,
    max(deal_date_lost) as deal_date_lost,
    max(deal_lost_option_name) as deal_lost_name,
    max(deal_lost_last_stage_id) as deal_lost_last_stage_id,
    max(deal_lost_last_stage_name) as deal_lost_last_stage_name
from deal_status
group by deal_id
  );