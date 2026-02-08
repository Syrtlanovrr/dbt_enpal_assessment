
  create view "postgres"."intermediate"."int_crm__deal_changes_joined_fields__dbt_tmp"
    
    
  as (
    with deals as
(   select 
        deal_id,
        modified_datetime,
        changed_field_key,
        new_value_field_key
    from "postgres"."staging"."stg_crm__deal_changes"
),

fields as 
(
    select 
        option_unique_id,
        field_id,
        field_key,
        field_name,
        option_id::text as field_option_id,
        option_name as field_option_name
    from "postgres"."staging"."stg_crm__fields"
)


Select 
    deals.deal_id,
    deals.modified_datetime,
    deals.changed_field_key,
    deals.new_value_field_key,
    fields.field_name,
    fields.field_option_name
from deals
left join fields
on deals.changed_field_key = fields.field_key
and deals.new_value_field_key = fields.field_option_id
  );