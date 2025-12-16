create table fact_act_est(
select
	s.date,
    s.fiscal_year,
    s.product_code,
    s.customer_code,
    s.sold_quantity,
    f.forecast_quantity
from fact_sales_monthly s
join fact_forecast_monthly f
using (date,fiscal_year,product_code,customer_code)
union
select
	s.date,
    s.fiscal_year,
    s.product_code,
    s.customer_code,
    s.sold_quantity,
    f.forecast_quantity
from fact_sales_monthly s
right join fact_forecast_monthly f
using (date,fiscal_year,product_code,customer_code)
where f.forecast_quantity is null
);