use gdb0041;
select 
	*
from fact_sales_monthly s 
join fact_gross_price g
on s.product_code=g.product_code and g.fiscal_year=fy(s.date)
join fact_pre_invoice_deductions pre
on pre.customer_code=s.customer_code and pre.fiscal_year=fy(s.date)
where fy(s.date)=2021;

-- creating a new table - dim_date
create table dim_date(date date ,fiscal_year int);
alter table dim_date  add column date date primary key;

-- using a sample function
WITH RECURSIVE month_dates AS (
    SELECT DATE('2017-09-01') AS dt
    UNION ALL
    SELECT DATE_ADD(dt, INTERVAL 1 MONTH)
    FROM month_dates
    WHERE dt < '2022-09-01'
)
SELECT * FROM month_dates;

-- inserting the date into the dim_date table 
INSERT INTO dim_date (date, fiscal_year)
WITH RECURSIVE month_dates AS (
    SELECT DATE('2017-09-01') AS dt
    UNION ALL
    SELECT DATE_ADD(dt, INTERVAL 1 MONTH)
    FROM month_dates
    WHERE dt < '2022-09-01'
)
SELECT
    dt AS date,
    CASE
        WHEN MONTH(dt) >= 9 THEN YEAR(dt) + 1
        ELSE YEAR(dt)
    END AS fiscal_year
FROM month_dates;

select * from dim_date;


-- adding a new column in the fact_sales_monthly
alter table fact_sales_monthly add column fiscal_year int ;
set sql_safe_updates =0;
update fact_sales_monthly set fiscal_year=year(date_add(date,interval 4 month));

-- creating the view for the long expression and joining the net_invoice_sales
create view v_sales as 
select 
	s.date,s.product_code,s.customer_code,
    s.sold_quantity,s.fiscal_year,g.gross_price,pre.pre_invoice_discount_pct,
    c.market
from fact_sales_monthly s 
join fact_gross_price g
on s.product_code=g.product_code and g.fiscal_year=s.fiscal_year
join fact_pre_invoice_deductions pre
on pre.customer_code=s.customer_code and pre.fiscal_year=s.fiscal_year
join dim_customer c 
on c.customer_code=s.customer_code ;

-- printing net_invoice sales
create view net_sale as
SELECT 
    s.date,
    s.product_code,
    s.customer_code,
    s.sold_quantity,
    s.fiscal_year,

    g.gross_price,
    pre.pre_invoice_discount_pct,

    -- Net Invoice after pre-invoice discount
    ROUND(
        g.gross_price - (g.gross_price * pre.pre_invoice_discount_pct),
        2
    ) AS net_invoice,

    c.market,

    -- Total post-invoice deductions percentage
    (po.discounts_pct + po.other_deductions_pct) AS post_deductions,

    -- Final net sales per item
    ROUND(
        (
            g.gross_price - (g.gross_price * pre.pre_invoice_discount_pct)
        ) * 
        (
            1 - (po.discounts_pct + po.other_deductions_pct)
        ),
        2
    ) AS gross_price_per_item

FROM fact_sales_monthly s 
JOIN fact_gross_price g
    ON s.product_code = g.product_code
   AND g.fiscal_year = s.fiscal_year
JOIN fact_pre_invoice_deductions pre
    ON pre.customer_code = s.customer_code
   AND pre.fiscal_year = s.fiscal_year
JOIN dim_customer c 
    ON c.customer_code = s.customer_code 
JOIN fact_post_invoice_deductions po
    ON po.customer_code = s.customer_code
   AND po.date = s.date
   AND po.product_code = s.product_code;



-- gross sale
create view gross_sales as 
select *,
(sold_quantity*gross_price_per_item) as net_sale
from net_sale;

select * from gross_sales;

use gdb0041;
-- top market
select
market,sum(net_sale) 
from gross_sales
where fiscal_year=2021 group by market
limit 5;