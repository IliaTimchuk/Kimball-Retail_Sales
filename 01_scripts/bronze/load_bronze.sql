/*
===============================================================================
Stored Procedure: Load Bronze Layer
===============================================================================
Script Purpose:
    This stored procedure loads data into the 'bronze' schema from external CSV files
    in 00_datasets, truncating the bronze tables before loading data.
*/

CREATE OR REPLACE PROCEDURE bronze.load_bronze_proc()
LANGUAGE plpgsql
AS $$
    BEGIN
    RAISE NOTICE '=========== LOADING BRONZE LAYER ===========';
    RAISE NOTICE '>> Truncating table: bronze.erp_products';
    TRUNCATE TABLE bronze.erp_products;
    RAISE NOTICE '>> Loading bronze.erp_products';
    COPY bronze.erp_products (prd_id, sku, upc, prd_nm, brand, category, department,
                              pack_size, std_cost, list_price, organic_flg)
    FROM '/datasets/erp_products.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');

    RAISE NOTICE '>> Truncating table: bronze.pos_lines';
    TRUNCATE TABLE bronze.pos_lines;
    RAISE NOTICE '>> Loading table: bronze.pos_lines';
    COPY bronze.pos_lines
    FROM '/datasets/pos_lines.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');

    RAISE NOTICE '>> Truncating table: bronze.promotions';
    TRUNCATE TABLE bronze.promotions;
    RAISE NOTICE '>> Loading table: bronze.promotions';
    COPY bronze.promotions (promo_code, campaign_name, eligible_dept, start_date,
                            end_date, pct_off, media, display_type)
    FROM '/datasets/promotions.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');

    RAISE NOTICE '>> Truncating table: bronze.store_master';
    TRUNCATE TABLE bronze.store_master;
    RAISE NOTICE '>> Loading table: bronze.store_master';
    COPY bronze.store_master
    FROM '/datasets/store_master.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');

    RAISE NOTICE '>> Loading bronze.promotion_products';
    TRUNCATE TABLE bronze.promotion_products;
    COPY bronze.promotion_products (promo_code, sku)
    FROM '/datasets/promotion_products.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');

    RAISE NOTICE '>> Loading bronze.promotion_stores';
    TRUNCATE TABLE bronze.promotion_stores;
    COPY bronze.promotion_stores (promo_code, store_no)
    FROM '/datasets/promotion_stores.csv'
    WITH (FORMAT csv, HEADER true, DELIMITER ',');
    END
$$;

