-- STORE PROCEDURES
DELIMITER $$
create procedure monthly_sales_by_customer(customer_code int)
begin 
select 
	monthname(s.date) as month,year(s.date) as year,sum(s.sold_quantity*g.gross_price) as total_gross_price
from fact_sales_monthly s
join fact_gross_price g
on
s.product_code=g.product_code and 
g.fiscal_year=fy(s.date)
where customer_code=customer_code
group by month,year;
END $$