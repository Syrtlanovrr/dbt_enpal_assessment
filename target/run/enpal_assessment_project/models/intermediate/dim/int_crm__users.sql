
  
    

  create  table "postgres"."intermediate"."int_crm__users__dbt_tmp"
  
  
    as
  
  (
    with users as (

    select
        user_id, 
        user_name, 
        user_email, 
        last_modified
    from "postgres"."staging"."stg_crm__users"

)

select * 
from users
order by user_id
  );
  