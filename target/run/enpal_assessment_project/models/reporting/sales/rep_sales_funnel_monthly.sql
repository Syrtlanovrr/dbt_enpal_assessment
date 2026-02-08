
  
    

  create  table "postgres"."reporting"."rep_sales_funnel_monthly__dbt_tmp"
  
  
    as
  
  (
    with deal_stages as 
(
    select
        deal_id,
        stage_id,
        stage_name,
        stage_date_from::date as stage_date_from
    from "postgres"."intermediate"."int_crm__deal_stages_filtered"
),

deal_activities as 
(
    select
        deal_id,
        activity_type,
        activity_type_name,
        activity_due_to_date::date as activity_due_to_date
    from "postgres"."intermediate"."int_crm__activity_joined_activity_types"
    where activity_is_done_flag = 'Y'
),

calendar as 
(
    select 
        date_day,
        year_number,
        year_number::text as year_number_text,
        month_of_year,
        month_of_year::text as month_number_text,
        month_name,
        day_of_month
    from "postgres"."reporting"."dim__calendar"    
),

deal_stages_transformed as 
(
    select 
        concat(calendar.year_number_text, '.', calendar.month_name) as month,
        deal_stages.stage_name as kpi_name,
        concat('Step ', deal_stages.stage_id) as funnel_step,
        count(deal_id) as deals_count
    from deal_stages
    left join calendar
    on calendar.date_day = deal_stages.stage_date_from
    group by 
        concat(calendar.year_number_text, '.', calendar.month_name),
        deal_stages.stage_name,
        concat('Step ', deal_stages.stage_id)
),

deal_activities_transformed as 
(
        select 
        concat(calendar.year_number_text, '.', calendar.month_name) as month,
        case when deal_activities.activity_type_name = 'Sales Call 1' then 'Sales Call 1'
             when deal_activities.activity_type_name = 'Sales Call 2' then 'Sales Call 2'
             else '' 
        end as kpi_name,
        case when deal_activities.activity_type_name = 'Sales Call 1' then 'Step 2.1'
             when deal_activities.activity_type_name = 'Sales Call 2' then 'Step 3.1'
             else '' 
        end as funnel_step,
        count(distinct deal_id) as deals_count --several actions for 1 deal in 1 month - counts as 1 deal at stage
    from deal_activities
    left join calendar
    on calendar.date_day = deal_activities.activity_due_to_date
    where deal_activities.activity_type_name in ('Sales Call 1', 'Sales Call 2') 
    group by 
        concat(calendar.year_number_text, '.', calendar.month_name),
        case when deal_activities.activity_type_name = 'Sales Call 1' then 'Sales Call 1'
             when deal_activities.activity_type_name = 'Sales Call 2' then 'Sales Call 2'
             else '' 
        end,
        case when deal_activities.activity_type_name = 'Sales Call 1' then 'Step 2.1'
             when deal_activities.activity_type_name = 'Sales Call 2' then 'Step 3.1'
             else '' 
        end
),

funnel_steps as 
(
    select 
        month,
        kpi_name,
        funnel_step,
        deals_count
    from deal_stages_transformed

    union all

    select
        month,
        kpi_name,
        funnel_step,
        deals_count
    from deal_activities_transformed
)


select 
    month,
    kpi_name,
    funnel_step,
    deals_count
from funnel_steps
order by month,
        funnel_step
  );
  