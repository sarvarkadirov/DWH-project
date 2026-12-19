select prd_id, count(*) from bronze.crm_prd_info
GROUP BY prd_id
HAVING count(*) > 1

select prd_key, count(*) from bronze.crm_prd_info
GROUP BY prd_key
HAVING count(*) > 1


select prd_id,

prd_key,
REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') as category_id,
SUBSTRING(prd_key,7, LENGTH(prd_key)) as prd_key,
prd_nm,
prd_cost,
prd_line,
prd_start_date,
prd_end_date

from bronze.crm_prd_info

select * from bronze.crm_prd_info
where prd_end_date < prd_start_date



--- crm sales data cleaning


select 
sls_ord_num,
sls_prd_key,
sls_cust_id,

CASE WHEN sls_ord_dt <= 0 OR LENGTH(sls_ord_dt::text) != 8 THEN NULL
ELSE TO_DATE(sls_ord_dt::text, 'YYYYMMDD')
END as sls_ord_dt,
sls_ship_dt,
sls_due_dt,
sls_sales as old_sales,

CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price) 
    THEN sls_quantity * sls_price
    ELSE sls_sales
END as sls_sales,
sls_quantity,
CASE WHEN sls_price IS NULL  OR sls_price <= 0
     THEN sls_sales / NULLIF(sls_quantity, 0)
     ELSE sls_price
END as sls_price

FROM bronze.crm_sales_details

---where sls_ord_dt <= 0 OR LENGTH(sls_ord_dt::text) != 8

where sls_sales != sls_quantity * sls_price
OR sls_sales IS NULL OR sls_quantity IS NULL OR sls_price IS NULL
OR sls_sales <= 0 OR  sls_quantity <=0



---- Cleaning ERP source
---erp_cust_az12

select
CASE WHEN cid LIKE 'NAS%' THEN SUBSTRING(cid, 4, LENGTH(cid))
     ELSE cid
END as cid,

CASE WHEN bdate > NOW() THEN NULL
    ELSE bdate
END AS bdate,

CASE WHEN UPPER(TRIM(gen)) IN ('F', 'FEMALE') THEN 'Female'
     WHEN UPPER(TRIM(gen)) IN ('M', 'MALE') THEN 'Male'
     ELSE 'n/a'
END as gen

from bronze.erp_cust_az12

---bdate
SELECT DISTINCT bdate FROM bronze.erp_cust_az12
WHERE bdate < '1924-01-01' OR bdate > NOW()

---gen
select DISTINCT gen from bronze.erp_cust_az12
---location


select 
REPLACE(cid, '-', '') cid,


CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
     WHEN TRIM(cntry) IN ('USA', 'US') THEN 'United States'
     WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
ELSE TRIM(cntry)
END AS cntry

from bronze.erp_loc_a101;



select 
id,
cat,
subcat,
maintenance from bronze.erp_px_cat_g1v2;    

SELECT
    schemaname,
    tablename
FROM pg_tables
WHERE schemaname NOT IN ('pg_catalog', 'information_schema')
ORDER BY schemaname, tablename;



