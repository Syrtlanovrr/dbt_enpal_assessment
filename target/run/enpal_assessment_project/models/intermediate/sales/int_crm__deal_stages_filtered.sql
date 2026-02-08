
  create view "postgres"."intermediate"."int_crm__deal_stages_filtered__dbt_tmp"
    
    
  as (
    with deal_stages as 
(
    select 
        deal_id,
        modified_datetime,
        changed_field_key,
        new_value_field_key,
        field_name,
        field_option_name,
        coalesce(lead(case when changed_field_key in ('stage_id', 'lost_reason') then modified_datetime end, 1) over (partition by deal_id order by modified_datetime), cast('9999-01-01 00:00:00' as date)) as date_to     
    from  "postgres"."intermediate"."int_crm__deal_changes_joined_fields"
    where changed_field_key in ('stage_id', 'lost_reason')
)


select
    deal_id,
    new_value_field_key as stage_id,
    field_option_name as stage_name,
    modified_datetime as stage_date_from,
    date_to as stage_date_to,
    case when date_to = cast('9999-01-01 00:00:00' as date) then 'Y' else 'N' end as is_actual_stage
from deal_stages
where changed_field_key = 'stage_id'
  );