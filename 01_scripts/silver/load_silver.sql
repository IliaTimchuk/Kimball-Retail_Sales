CREATE OR REPLACE PROCEDURE silver.load_silver_proc()
LANGUAGE plpgsql
AS $$
    BEGIN
    RAISE NOTICE '=========== LOADING SILVER LAYER ===========';
    RAISE NOTICE '>> Truncating table: silver.erp_products';
    TRUNCATE TABLE silver.erp_products;
    RAISE NOTICE '>> Loading silver.erp_products';
    INSERT INTO silver.erp_products
    SELECT
        prd_id AS product_id,
        TRIM(UPPER(sku)) AS sku,
        NULLIF(TRIM(upc), '') AS upc,
        INITCAP(TRIM(prd_nm)) AS product_name,
        INITCAP(TRIM(brand)) AS brand,
        INITCAP(TRIM(category)) AS category,
        INITCAP(TRIM(department)) AS department,
        pack_size,
        std_cost,
        list_price,
        CASE
            WHEN UPPER(organic_flg) = 'Y' THEN TRUE
            WHEN UPPER(organic_flg) = 'N' THEN FALSE
        END AS is_organic
    FROM bronze.erp_products;

    RAISE NOTICE '>> Truncating table: silver.pos_lines';
    TRUNCATE TABLE silver.pos_lines;
    RAISE NOTICE '>> Loading silver.pos_lines';
    INSERT INTO silver.pos_lines
    SELECT
        store_no AS store_number,
        register_no AS register_number,
        receipt_no AS receipt_number,
        txn_date AS transaction_date,
        txn_time AS transaction_time,
        line_no AS line_number,
        TRIM(UPPER(sku)) AS sku,
        NULLIF(UPPER(TRIM(promo_code)), '') AS promo_code,
        qty AS quantity,
        unit_price,
        unit_cost,
        discount_amt AS discount_amount,
        net_amt AS net_amount,
        NULLIF(TRIM(orig_receipt_no), '') AS original_receipt_number,
        NULLIF(TRIM(orig_line_no), '') AS original_line_number,
        loaded_at
    FROM
        (SELECT *,
            ROW_NUMBER() OVER (PARTITION BY store_no, receipt_no, line_no) AS record_num
        FROM bronze.pos_lines) AS duplicates
    WHERE record_num = 1;

    RAISE NOTICE '>> Truncating table: silver.promotions';
    TRUNCATE TABLE silver.promotions;
    RAISE NOTICE '>> Loading silver.promotions';
    INSERT INTO silver.promotions
    SELECT
        UPPER(TRIM(promo_code)) AS promo_code,
        TRIM(campaign_name) AS campaign_name,
        INITCAP(TRIM(eligible_dept)) AS eligible_dept,
        start_date,
        end_date,
        pct_off AS percent_off,
        NULLIF(INITCAP(TRIM(display_type)), '') AS display_type,
        NULLIF(INITCAP(TRIM(media)), '') AS media
    FROM bronze.promotions;

    RAISE NOTICE '>> Truncating table: silver.store_master';
    TRUNCATE TABLE silver.store_master;
    RAISE NOTICE '>> Loading silver.store_master';
    INSERT INTO silver.store_master
    SELECT
        store_no AS store_number,
        INITCAP(TRIM(store_name)) AS store_name,
        INITCAP(TRIM(store_type)) AS store_type,
        INITCAP(TRIM(city)) AS city,
        UPPER(TRIM(state_cd)) AS state_code,
        UPPER(TRIM(district_no)) AS district_number,
        INITCAP(TRIM(region)) AS region,
        selling_sqft AS selling_square_footage,
        opened_on,
        CASE
           WHEN has_pharmacy = 'Y' THEN TRUE
           WHEN has_pharmacy = 'N' THEN FALSE
        END AS has_pharmacy
    FROM bronze.store_master;

    RAISE NOTICE '>> Truncating table: silver.promotion_products';
    TRUNCATE TABLE silver.promotion_products;
    RAISE NOTICE '>> Loading silver.promotion_products';
    INSERT INTO silver.promotion_products (promo_code, sku)
    SELECT
        UPPER(TRIM(promo_code)) AS promo_code,
        TRIM(sku) AS sku
    FROM
        (SELECT *,
            ROW_NUMBER() OVER (PARTITION BY promo_code, sku) AS record_num
        FROM bronze.promotion_products) AS duplicates
    WHERE record_num = 1;

    RAISE NOTICE '>> Truncating table: silver.promotion_stores';
    TRUNCATE TABLE silver.promotion_stores;
    RAISE NOTICE '>> Loading silver.promotion_stores';
    INSERT INTO silver.promotion_stores
    SELECT
        UPPER(TRIM(promo_code)) AS promo_code,
        store_no AS store_number
    FROM
        (SELECT *,
            ROW_NUMBER() OVER (PARTITION BY promo_code, store_no) AS record_num
        FROM bronze.promotion_stores) AS duplicates
    WHERE record_num = 1;
    END
$$