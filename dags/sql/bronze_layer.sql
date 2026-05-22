create schema if not exists bronze ;


--First the CRM System API data


--you add drop in not exists because you want to automate this script everyday so,
--if the table exist and you create it again it gives error,

drop table if exists bronze.customers;
create table bronze.customers
(
cst_id varchar(50),
cst_key varchar(50),
cst_firstname varchar(50),
cst_lastname varchar(50),
cst_marital_status varchar(50),
cst_gndr varchar(50),
cst_create_date varchar(50)
);
	

drop table if exists bronze.products;
create table bronze.products
(
prd_id varchar(50),
prd_key varchar(50),
prd_nm varchar(50),
prd_cost varchar(50),
prd_line varchar(50),
prd_start_dt varchar(50),
prd_end_dt varchar(50)
);

--CRM System Data

DROP TABLE IF exists bronze.customer_details;
create table bronze.customer_details
(
CID varchar(50),
BDATE varchar(50),
GEN varchar(50)
);

DROP TABLE IF exists bronze.customer_location;
create table bronze.customer_location
(
CID varchar(50),
CNTRY varchar(50)
);

DROP TABLE IF exists bronze.products_details;
create table bronze.products_details
(
ID varchar(50),
CAT varchar(50),
MAINTENANCE varchar(50)
);

--Stream Data
DROP TABLE IF exists bronze.sales;
create table bronze.sales
(
sls_ord_num varchar(50),
sls_prd_key varchar(50),
sls_cust_id varchar(50),
sls_order_dt varchar(50),
sls_ship_dt varchar(50),
sls_due_dt varchar(50),
sls_sales varchar(50),
sls_quantity varchar(50),
sls_price varchar(50)
);





 