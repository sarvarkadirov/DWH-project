CREATE OR REPLACE PROCEDURE silver.create_silver()


LANGUAGE plpgsql
AS $$
BEGIN


    DROP TABLE IF EXISTS silver.crm_cst_info;
    CREATE TABLE IF NOT EXISTS silver.crm_cst_info (
        cst_id INT,
        cst_key VARCHAR(50),
        cst_firstname VARCHAR(50),
        cst_lastname VARCHAR(50),
        cst_marital_status VARCHAR(50),
        cst_gndr VARCHAR(50),
        cst_create_date DATE,
        dwh_create_date TIMESTAMP DEFAULT NOW()
    );


    DROP TABLE IF EXISTS silver.crm_prd_info;

    CREATE TABLE IF NOT EXISTS silver.crm_prd_info (
        prd_id INT,
        prd_key VARCHAR(50),
        category_id VARCHAR(50),
        prd_nm VARCHAR(50),
        prd_cost INT,
        prd_line VARCHAR(50),
        prd_start_date DATE,
        prd_end_date DATE,
        dwh_create_date TIMESTAMP DEFAULT NOW()
    );


    DROP TABLE IF EXISTS silver.crm_sales_details;

    CREATE TABLE IF NOT EXISTS silver.crm_sales_details (
        sls_ord_num VARCHAR(50),
        sls_prd_key VARCHAR(50),
        sls_cust_id INT,
        sls_ord_dt DATE,
        sls_ship_dt DATE,
        sls_due_dt DATE,
        sls_sales INT,
        sls_quantity INT,
        sls_price INT,
        dwh_create_date TIMESTAMP DEFAULT NOW()
    );

    DROP TABLE IF EXISTS silver.erp_px_cat_g1v2;
    CREATE TABLE IF NOT EXISTS silver.erp_px_cat_g1v2 (
        id VARCHAR(50),
        cat VARCHAR(50),
        subcat VARCHAR(50),
        maintenance VARCHAR(50),
        dwh_create_date TIMESTAMP DEFAULT NOW()
    );

    DROP TABLE IF EXISTS silver.erp_loc_a101;


    CREATE TABLE IF NOT EXISTS silver.erp_loc_a101 (
        cid VARCHAR(50),
        cntry VARCHAR(50),
        dwh_create_date TIMESTAMP DEFAULT NOW()
    );

    DROP TABLE IF EXISTS silver.erp_cust_az12;
    CREATE TABLE IF NOT EXISTS silver.erp_cust_az12 (
        cid VARCHAR(50),
        bdate DATE,
        gen VARCHAR(50),
        dwh_create_date TIMESTAMP DEFAULT NOW()
    );

    RAISE NOTICE 'All six silver tables created or verified successfully.';


   

END;
$$;
CALL silver.create_silver()
select * from silver.crm_prd_info
AS $$
BEGIN





---Loading clean data

--- crm data


--- crm customer

CREATE OR REPLACE PROCEDURE load_silver()
LANGUAGE plpgsql
AS $$
BEGIN

    TRUNCATE TABLE silver.crm_cst_info;
    INSERT INTO silver.crm_cst_info (
        cst_id,
        cst_key,
        cst_firstname,
        cst_lastname,
        cst_marital_status,
        cst_gndr,
        cst_create_date


    )
    select cst_id, cst_key, TRIM(cst_firstname) as cst_firstname, TRIM(cst_lastname) as cst_lastname,

    CASE WHEN UPPER(TRIM(cst_marital_status)) = 'M' THEN 'Married'
    WHEN UPPER(TRIM(cst_marital_status)) = 'S' THEN 'Single'
    ELSE 'n/a'
    END as cst_marital_status,

    CASE WHEN UPPER(TRIM(cst_gndr)) = 'M' THEN 'Male'
    WHEN UPPER(TRIM(cst_gndr)) = 'F' THEN 'Female'
    ELSE 'n/a'
    END as cst_gndr,
     cst_create_date


    from (
    select * from (
    select *, row_number() over (PARTITION BY cst_id order by cst_create_date DESC) as flag_last from bronze.crm_cst_info

    )
    where flag_last = 1);

    ---crm product
    TRUNCATE TABLE silver.crm_prd_info;
    INSERT INTO silver.crm_prd_info (

            prd_id,
            prd_key,
            category_id,
            prd_nm,
            prd_cost,
            prd_line,
            prd_start_date,
            prd_end_date
            


    )
    select
    prd_id,
    SUBSTRING(prd_key,7, LENGTH(prd_key)) as prd_key,
    REPLACE(SUBSTRING(prd_key, 1, 5), '-', '_') as category_id,

    prd_nm,
    COALESCE(prd_cost,0) as prd_cost,

    CASE WHEN UPPER(TRIM(prd_line)) = 'M' THEN 'Mountain'
        WHEN UPPER(TRIM(prd_line)) = 'R' THEN 'Road'
        WHEN UPPER(TRIM(prd_line)) = 'S' THEN 'other Sales'
        WHEN UPPER(TRIM(prd_line)) = 'T' THEN 'Touring'
        END as prd_line,

    prd_start_date,
    LEAD(prd_start_date) OVER (PARTITION BY prd_key ORDER BY prd_start_date)-1 as prd_end_date

    from bronze.crm_prd_info;

    --crm sales_details
    TRUNCATE TABLE silver.crm_sales_details;

    INSERT INTO silver.crm_sales_details (
        sls_ord_num,
        sls_prd_key,
        sls_cust_id,
        sls_ord_dt,
        sls_ship_dt,
        sls_due_dt,
        sls_quantity,
        sls_price,
        sls_sales

    )
    SELECT
    sls_ord_num,
    sls_prd_key,
    sls_cust_id,
    CASE WHEN sls_ord_dt <= 0 OR LENGTH(sls_ord_dt::text) != 8 THEN NULL
        ELSE TO_DATE(sls_ord_dt::text, 'YYYYMMDD') END AS sls_ord_dt,
    CASE WHEN sls_ship_dt <= 0 OR LENGTH(sls_ship_dt::text) != 8 THEN NULL
        ELSE TO_DATE(sls_ship_dt::text, 'YYYYMMDD') END AS sls_ship_dt,
    CASE WHEN sls_due_dt <= 0 OR LENGTH(sls_due_dt::text) != 8 THEN NULL
        ELSE TO_DATE(sls_due_dt::text, 'YYYYMMDD')
    END AS sls_due_dt,
    sls_quantity,
    CASE WHEN sls_price IS NULL  OR sls_price <= 0
        THEN sls_sales / NULLIF(sls_quantity, 0)
        ELSE sls_price
    END as sls_price,

    CASE WHEN sls_sales IS NULL OR sls_sales <= 0 OR sls_sales != sls_quantity * ABS(sls_price) 
        THEN sls_quantity * sls_price
        ELSE sls_sales
    END as sls_sales


    FROM bronze.crm_sales_details
    ;

    ---erp customers

    TRUNCATE TABLE silver.erp_cust_az12;
    INSERT INTO silver.erp_cust_az12 (
        cid,
        bdate,
        gen
    )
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

    from bronze.erp_cust_az12;


    ---cst location table

    TRUNCATE TABLE silver.erp_loc_a101;
    INSERT INTO silver.erp_loc_a101 (
        cid,
        cntry
    )

    select 
    REPLACE(cid, '-', '') cid,


    CASE WHEN TRIM(cntry) = 'DE' THEN 'Germany'
        WHEN TRIM(cntry) IN ('USA', 'US') THEN 'United States'
        WHEN TRIM(cntry) = '' OR cntry IS NULL THEN 'n/a'
    ELSE TRIM(cntry)
    END AS cntry

    from bronze.erp_loc_a101;

    ---prod category
    TRUNCATE TABLE silver.erp_px_cat_g1v2;
    INSERT INTO silver.erp_px_cat_g1v2 (
        id,
    cat,
    subcat,
    maintenance
    )
    select 
    id,
    cat,
    subcat,
    maintenance from bronze.erp_px_cat_g1v2;   
END;
$$;


CALL load_silver()

select * from silver.crm_cst_info