
  
    

  create  table "postgres"."reporting"."dim__calendar__dbt_tmp"
  
  
    as
  
  (
    with calendar as 
(
    select
        date_day,
        year_number,
        month_of_year,
        month_name,
        day_of_month,
        day_of_week,
        day_of_week_name,
        week_of_year
    from "postgres"."intermediate"."int_dbt__calendar"
)


select *
from calendar
  );
  