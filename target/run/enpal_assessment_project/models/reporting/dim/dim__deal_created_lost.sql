
  
    

  create  table "postgres"."reporting"."dim__deal_created_lost__dbt_tmp"
  
  
    as
  
  (
    with deals_created_lost as 
(
    select
        deal_id,
        deal_date_created,
        is_deal_lost,
        deal_date_lost,
        deal_lost_name,
        deal_lost_last_stage_id,
        deal_lost_last_stage_name
    from "postgres"."intermediate"."int_crm__deal_created_lost_filtered"
)

select *
from deals_created_lost
  );
  