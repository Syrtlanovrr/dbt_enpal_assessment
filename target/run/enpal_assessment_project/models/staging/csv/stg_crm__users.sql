
  create view "postgres"."staging"."stg_crm__users__dbt_tmp"
    
    
  as (
    with users as (
    select * from "postgres"."public"."users"
),

staged as
(
    Select id::int as user_id,
           trim(name) as user_name,
           trim(email) as user_email,
           modified::timestamp as last_modified,
           row_number() over (partition by id order by modified desc) as appearance
    from users
    where id is not null
)

Select *
from staged
where appearance = 1
  );