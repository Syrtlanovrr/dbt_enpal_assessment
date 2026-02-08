
  
    

  create  table "postgres"."reporting"."dim__users__dbt_tmp"
  
  
    as
  
  (
    with users as (

    select

        user_id, 
        user_name, 
        user_email, 
        last_modified

    from "postgres"."intermediate"."int_crm__users"

)

select * 
from users
order by user_id
  );
  