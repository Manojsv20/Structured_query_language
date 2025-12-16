-- As a product owner,I want to generate a report of individual product sales (aggregated on a monthly basis at the product code level)
-- for croma india customer for  FY-2021 so that i can track individual product sales and run further analytics on it in excel

-- The report should have the  following fields 
-- 1.months
-- 2.product name 
-- 3.variants
-- 4.sold quantity
-- 5.gross price per item
-- 6.gross price total





-- find the croma  products in india
select * from fact_sales_monthly where customer_code in
(select customer_code from dim_customer where customer like "%croma%" and market="india");

-- for croma india customer for  FY-2021 so that i can track individual product
select * from fact_sales_monthly where customer_code =90002002
and year(date_add(date,interval 4 month))=2021
order by date desc; 

-- the finding the fiscal year is too length to short the query we are going with 
-- user defined function  
Delimiter $$
create function fy (x date)
returns integer
deterministic 
begin
return year(date_add(x,interval 4 month));
end$$
Delimiter ;

-- Executing the same query with user defined function
select * from fact_sales_monthly where customer_code =90002002
and fy(date)=2021
order by date asc; 

-- Function to return the quarters  
DELIMITER $$
create function quarters(x date)
returns char(2)
deterministic 
begin
	declare y char (2);
    declare m int;
	if month(x) in (9,10,11) then
		set y="Q1";
	elseif month(x) in (12,1,2) then
		set y="Q2";
	elseif month(x) in (3,4,5) then
		set y="Q3";
	elseif month(x) in (6,7,8) then
		set y="Q4";
	end if;
return y;
end $$
DELIMITER ;

-- Function to return the quarters  
DELIMITER $$
create function qt(x date)
returns char(2)
deterministic 
begin
	declare y char (2);
    declare m int;
    set m=month(x);
    case
    when m in (9,10,11) then
		set y="Q1";
	when m in (12,1,2) then
		set y="Q2";
    when m in (4,5,6) then
		set y="Q3";
    when m in (7,8,9) then
		set y="Q4";
	end case ;
return y;
end $$
DELIMITER ;

-- Executing the same query with user defined function
select * from fact_sales_monthly where customer_code =90002002
and fy(date)="2021" and quarters(date)="Q4"
order by date asc; 

-- now let us create the table which is given in the problem statement
-- we needed to find the product names from the table dim_product
select
	s.date,s.product_code,p.product,p.variant,s.sold_quantity,g.gross_price,
    round((s.sold_quantity*g.gross_price),2) as gross_price_total
from fact_sales_monthly s
join dim_product p 
join fact_gross_price g
on
s.product_code =p.product_code and 
g.product_code=s.product_code
where customer_code =90002002
and fy(date)=2021
order by date asc;
