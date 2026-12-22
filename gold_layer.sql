---gold layer customer dimension table

CREATE VIEW gold.dim_customers AS

SELECT 
    ROW_NUMBER() OVER (ORDER BY cst_id) as customer_key,
ci.cst_id AS customer_id,
ci.cst_key customer_numebr,
ci.cst_firstname fist_name,
ci.cst_lastname last_name,
CASE WHEN ci.cst_gndr != 'n/a' THEN ci.cst_gndr
     ELSE COALESCE(ca.gen, 'n/a')
END AS gender,

la.cntry country,
ci.cst_marital_status marital_status,
ca.bdate birthdate,
ci.cst_create_date

FROM silver.crm_cst_info as ci
LEFT JOIN silver.erp_cust_az12 ca 
    ON ci.cst_key = ca.cid
LEFT JOIN silver.erp_loc_a101 la
    ON ci.cst_key = la.cid


---gold layer product dimension table
CREATE VIEW gold.dim_products
AS
select
ROW_NUMBER() OVER (ORDER BY prd_start_date, prd_key) as product_key,
prd_id product_id,
prd_key product_number,
category_id,
prd_nm product_name,
prd_cost cost,
prd_line product_line    ,
prd_start_date,
pc.cat,
pc.subcat,
pc.maintenance,
prd_end_date
from silver.crm_prd_info as pn
LEFT JOIN silver.erp_px_cat_g1v2 pc
     ON pn.category_id = pc.id
where prd_end_date IS NULL --- filter out historical costs


---gold layer sales fact table


CREATE VIEW gold.sales_fact
AS 
select
    sls_ord_num order_number,
    pr.product_key,
    cu.customer_key,
    sls_ord_dt order_date,
    sls_ship_dt shipping_date,
    sls_due_dt due_date,
    sls_sales sales_amount,
    sls_quantity as quantity,
    sls_price as price
from silver.crm_sales_details AS sd
LEFT JOIN gold.dim_products pr
     ON sd.sls_prd_key = pr.product_number
LEFT JOIN gold.dim_customers as cu  
     ON sd.sls_cust_id = cu.customer_id