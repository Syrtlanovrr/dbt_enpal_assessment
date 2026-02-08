
  
    

  create  table "postgres"."reporting"."fct__deal_stages_history__dbt_tmp"
  
  
    as
  
  (
    with deal_stages_hist as 
(
    select
        deal_id,
        stage_name,
        stage_date_from,
        stage_date_to,
        is_actual_stage
    from "postgres"."intermediate"."int_crm__deal_stages_filtered"
)

select *
from deal_stages_hist
  );
  