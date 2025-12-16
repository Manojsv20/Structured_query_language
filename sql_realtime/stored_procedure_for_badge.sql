-- STORED PRODUCT FOR BATCH

-- If stored sold quantity > 5 million that market is considered GOLD else SILVER
-- my inputs
-- 1. market
-- 2.fiscal year
-- output
-- 1.Badge


DELIMITER $$

create procedure badge(
	in in_market varchar(45),
    in in_fiscalyear int,
    out out_badge varchar(45)
)
begin
declare qty int default 0;
#default market
if in_market="" then
set in_market="india";
end if;

# finding the total quantity
select 
sum(s.sold_quantity) into qty
from fact_sales_monthly s
join dim_customer c
on
s.customer_code=c.customer_code
where fy(s.date)=in_fiscalyear and market=in_market
group by market;

# market badge
if qty > 5000000 then
set out_badge ="GOLD";
else
set out_badge ="SILVER";
end if;
END $$
delimiter ;

drop procedure badge;