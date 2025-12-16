# GROSS MONTHLY TOTAL SALES REPORT FOR CROMA

-- As per product owner , I need an aggregate monthly gross sales report for Croma India customer
-- so that i can track how much sales this particular customer is generating for AtliQ and manage our relationship accrodingly 

-- the report should have the following fields
-- 1.month
-- 2.total gross sales amount for Croma India in this month


select 
	monthname(s.date) as month,year(s.date) as year,sum(s.sold_quantity*g.gross_price) as total_gross_price
from fact_sales_monthly s
join fact_gross_price g
on
s.product_code=g.product_code and 
g.fiscal_year=fy(s.date)
where customer_code=90002002
group by month,year;

-- Excersice 
-- Generatea yearly report for Croma India where there are two columns 
-- 1.Fiscal Year 
-- 2.Total Gross Sale amount in that year from Croma
 select 
 year(s.date) as year,round(sum(s.sold_quantity*g.gross_price),2) as total_gross_price
 from fact_sales_monthly s
 join fact_gross_price g 
 where customer_code=90002002
 group by year ;
