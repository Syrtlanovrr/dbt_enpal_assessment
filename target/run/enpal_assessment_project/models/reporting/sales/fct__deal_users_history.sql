
  
    

  create  table "postgres"."reporting"."fct__deal_users_history__dbt_tmp"
  
  
    as
  
  (
    with deal_users_hist as 
(
    select
        deal_id,
        owner_id,
        owner_name,
        owner_email,
        date_from,
        date_to,
        is_actual_owner
    from "postgres"."intermediate"."int_crm__deal_users_filtered"
)


select *
from deal_users_hist
  );
  