 -- contribution of the customers
 use gdb0041;
 with cte1 as (
 select c.customer, round(sum(n.net_sales )/1000000,2) as Net_sales_in_million
 from net_sales n
 join dim_customer c on n.customer_code=c.customer_code 
 where n.fiscal_year=2021 and n.market="india"
 group by c.customer
 )
 select *,round((net_sales_in_million)*100/sum(net_sales_in_million) over(),3 )as pct from cte1
 order by net_sales_in_million desc;
 
 
 -- contribution by region APAC
  
  with cte2 as (
  select c.customer,c.region , round(sum(n.net_sales )/1000000,2) as Net_sales_in_million
 from net_sales n
 join dim_customer c on n.customer_code=c.customer_code 
 where n.fiscal_year=2021 
 group by c.customer,c.region
 )
 select *,round((net_sales_in_million)*100/sum(net_sales_in_million) over(partition by region),3 )as pct from cte2
 order by region,net_sales_in_million desc;
 
 
 