-- stored procedure for top n markets
Delimiter $$
create procedure top_n_market(
	in_fiscal_year int,
    in_top_n int
)
begin 
	 select market, round(sum(net_sales )/1000000,2) as Net_sales_in_million
	from net_sales
	where fiscal_year=in_fiscal_year
	group by market
	order by net_sales_in_million desc
	limit in_top_n;
end $$
delimiter ;

-- stored procedure for top n custom
delimiter $$
create procedure top_n_customer(
	in_market varchar(45),
    in_fiscal_year int,
    in_n int
) 

begin
	select c.customer, round(sum(n.net_sales )/1000000,2) as Net_sales_in_million
	from net_sales n
	join dim_customer c on n.customer_code=c.customer_code 
	where n.fiscal_year=in_fiscal_year and n.market=in_market
	group by c.customer
	order by net_sales_in_million desc
	limit in_n;
 end $$
 delimiter ;
