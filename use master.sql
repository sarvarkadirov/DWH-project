CREATE OR REPLACE PROCEDURE bronze.load_bronze()

BEGIN

--- 

    CREATE TABLE IF NOT EXISTS bronze.crm_cst_info (
        cst_id INT,
        cst_key VARCHAR(50),
        cst_firstname VARCHAR(50),
        cst_lastname VARCHAR(50),
        cst_material_status VARCHAR(50),
        cst_gndr VARCHAR(50),
        cst_create_date DATE
    );

    CREATE TABLE IF NOT EXISTS bronze.crm_prd_info (
        prd_id INT,
        prd_key VARCHAR(50),
        prd_nm VARCHAR(50),
        prd_cost INT,
        prd_line VARCHAR(10),
        prd_start_date DATE,
        prd_end_date DATE
    );

    CREATE TABLE IF NOT EXISTS bronze.crm_sales_details (
        sls_ord_num VARCHAR(50),
        sls_prd_key VARCHAR(50),
        sls_cust_id INT,
        sls_ord_dt INT,
        sls_ship_dt INT,
        sls_due_dt INT,
        sls_sales INT,
        sls_quantity INT,
        sls_price INT
    );

    CREATE TABLE IF NOT EXISTS bronze.erp_px_cat_g1v2 (
        id VARCHAR(50),
        cat VARCHAR(50),
        subcat VARCHAR(50),
        maintenance VARCHAR(50)
    );

    CREATE TABLE IF NOT EXISTS bronze.erp_loc_a101 (
        cid VARCHAR(50),
        cntry VARCHAR(50)
    );

    CREATE TABLE IF NOT EXISTS bronze.erp_cust_az12 (
        cid VARCHAR(50),
        bdate DATE,
        gen VARCHAR(50)
    );

    RAISE NOTICE 'All six Bronze tables created or verified successfully.';


    -- Load CRM data

    EXECUTE $copy$
        COPY bronze.crm_cst_info
        FROM '/datasets/source_crm/cust_info.csv'
        WITH (FORMAT CSV, HEADER TRUE)
    $copy$;

    RAISE NOTICE 'CRM customer information loaded successfully.';

    EXECUTE $copy$
        COPY bronze.crm_prd_info
        FROM '/datasets/source_crm/prd_info.csv'
        WITH (FORMAT CSV, HEADER TRUE)
    $copy$;

    RAISE NOTICE 'CRM product information loaded successfully.';

    EXECUTE $copy$
        COPY bronze.crm_sales_details
        FROM '/datasets/source_crm/sales_details.csv'
        WITH (FORMAT CSV, HEADER TRUE)
    $copy$;

    RAISE NOTICE 'CRM sales details loaded successfully.';

    -- Load ERP data

    EXECUTE $copy$
        COPY bronze.erp_px_cat_g1v2
        FROM '/datasets/source_erp/PX_CAT_G1V2.csv'
        WITH (FORMAT CSV, HEADER TRUE)
    $copy$;

    RAISE NOTICE 'ERP product categories loaded successfully.';

    EXECUTE $copy$
        COPY bronze.erp_loc_a101
        FROM '/datasets/source_erp/LOC_A101.csv'
        WITH (FORMAT CSV, HEADER TRUE)
    $copy$;

    RAISE NOTICE 'ERP locations loaded successfully.';

    EXECUTE $copy$
        COPY bronze.erp_cust_az12
        FROM '/datasets/source_erp/CUST_AZ12.csv'
        WITH (FORMAT CSV, HEADER TRUE)
    $copy$;

    RAISE NOTICE 'ERP customer information loaded successfully.';

    RAISE NOTICE 'Bronze layer loading completed successfully!';

END;
$$;