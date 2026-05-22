create schema if not exists silver ;


--First the CRM System API data


--you add drop in not exists because you want to automate this script everyday so,
--if the table exist and you create it again it gives error,

drop table if exists silver.customers;
create table silver.customers
(
cst_id int,
cst_key varchar(50),
cst_fistname varchar(50),
cst_lastname varchar(50),
cst_marital_status varchar(50),
cst_gndr varchar(50),
cst_create_date date
);
	

drop table if exists silver.products;
create table silver.products
(
prd_id int,
prd_key varchar(50),
prd_nm varchar(50),
prd_cost int,
prd_line varchar(50),
prd_start_dt date,
prd_end_dt date
);

--CRM System Data

DROP TABLE IF exists silver.customer_details;
create table silver.customer_details
(
CID int,
BDATE date,
GEN varchar(50)
);

DROP TABLE IF exists silver.customer_location;
create table silver.customer_location
(
CID int,
CNTRY varchar(50)
);

DROP TABLE IF exists silver.products_details;
create table silver.products_details
(
ID int,
CAT varchar(50),
MAINTENANCE varchar(50)
);

--Stream Data
DROP TABLE IF exists silver.sales;
create table silver.sales
(
sls_ord_num varchar(50),
sls_prd_key varchar(50),
sls_cust_id int,
sls_order_dt date,
sls_ship_dt date,
sls_due_dt date,
sls_sales float,
sls_quantity float,
sls_price float
);


--------------------insert data inot silver layer--------------------

insert into silver.customers
select 
--cst_id
--cast(cst_id as int) as cst_id if no nulls in the columns but if there nulls or ''
cast(nullif(cst_id, '') as int) as cst_id,
cst_key,
--trime delete the first and last space in the name if exist
trim(cst_firstname) as cst_firstname,
trim(cst_lastname) as cst_lastname,

case
  when upper(trim(cst_gndr)) = 'F' then 'Female'
  when upper(trim(cst_gndr)) = 'M' then 'Male'
end as cst_gndr,


case
  when upper(trim(cst_marital_status)) = 'M' then 'Maried'
  when upper(trim(cst_marital_status)) = 'S' then 'Single'
end as cst_martial_status,
cast (nullif(cst_create_date , '') as date) as cst_create_date
from bronze.customers
order by cst_id asc;







 