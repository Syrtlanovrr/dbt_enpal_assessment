
  
    

  create  table "postgres"."staging"."stg_crm__fields__dbt_tmp"
  
  
    as
  
  (
    

with raw_data as (
    select * from "postgres"."public"."fields"
),


filtered_fields as (
    select
        id::int as field_id,
        field_key,
        name as field_name,
        case when substring(field_value_options::text,1,2) = '[{' then  field_value_options::jsonb
             else null
        end  as options_json
    from raw_data
    where id is not null 
        and field_key is not null
),

expanded_options_preparation as (
    select
        field_id,
        field_key,
        field_name,
        jsonb_array_elements(options_json) as option_row
    from filtered_fields
),

expanded_options as (
    select
        field_id,
        field_key,
        field_name,
        option_row,
        (option_row->>'id') as option_id_raw
    from expanded_options_preparation
),

staged as (
select
    md5(cast(coalesce(cast(cast(field_id as text) as TEXT), '_dbt_utils_surrogate_key_null_') || '-' || coalesce(cast(option_id_raw as TEXT), '_dbt_utils_surrogate_key_null_') as TEXT)) as option_unique_id,
    field_id,
    field_key,
    field_name,
    option_id_raw::int as option_id,
    cast((option_row->>'label') as varchar) as option_name
from expanded_options
)


Select *
from staged
  );
  