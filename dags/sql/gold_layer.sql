create schema if not exists gold ;
create view gold.dim_customers
as
select 

row_number() over (order by cst_id, cst_create_date) as Customer_Sk,

*
from silver.customers

