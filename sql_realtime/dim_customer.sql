use gdb0041;
-- find the customer_code for "croma"   --90002002
select * from dim_customer where customer like "%croma%" and  market="india";