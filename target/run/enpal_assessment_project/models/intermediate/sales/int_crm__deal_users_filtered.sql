
  create view "postgres"."intermediate"."int_crm__deal_users_filtered__dbt_tmp"
    
    
  as (
    with deal_owner as 
(
    select 
        deal_id,
        modified_datetime as date_from,
        new_value_field_key::int as owner_id,
        coalesce(lead(case when changed_field_key = 'user_id' then modified_datetime end, 1) over (partition by deal_id order by modified_datetime), cast('9999-01-01 00:00:00' as date)) as date_to
    from  "postgres"."intermediate"."int_crm__deal_changes_joined_fields"
    where changed_field_key = 'user_id'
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
    deal_owner.deal_id,
    deal_owner.owner_id,
    coalesce(users.user_name, 'N/A') as owner_name,
    coalesce(users.user_email, 'N/A') as owner_email,
    deal_owner.date_from,
    deal_owner.date_to,
    case when deal_owner.date_to = cast('9999-01-01 00:00:00' as date) then 'Y' else 'N' end as is_actual_owner
from deal_owner
left join users
on deal_owner.owner_id = users.user_id
  );