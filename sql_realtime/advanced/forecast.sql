with cte1 as(
select 
	customer_code,
    product_code,
    date,
    sum(forecast_quantity-sold_quantity) as net_error,
    sum(abs(forecast_quantity-sold_quantity)) as absolute_error,
	(sum(forecast_quantity-sold_quantity)*100/sum(forecast_quantity)) as net_error_pct,
   sum( abs(forecast_quantity-sold_quantity))*100/ sum(forecast_quantity) as absolute_error_pct
from fact_act_est 
where fiscal_year=2021
group by customer_code,product_code,date)

select * ,
	(100-absolute_error_pct) as forecastaccuracy
from cte1; 
