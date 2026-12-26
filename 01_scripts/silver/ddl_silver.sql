/*
===============================================================================
DDL Script: Create Silver Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'silver' schema, dropping existing tables.
===============================================================================
*/

DROP TABLE IF EXISTS silver.erp_products;
CREATE TABLE silver.erp_products (
    product_id    INT,
    sku           TEXT,
    upc           TEXT,
    product_name  TEXT,
    brand         TEXT,
    category      TEXT,
    department    TEXT,
    pack_size     TEXT,
    std_cost      DECIMAL,
    list_price    DECIMAL,
    is_organic    BOOLEAN
);

DROP TABLE IF EXISTS silver.pos_lines;
CREATE TABLE silver.pos_lines (
    store_number             TEXT,
    register_number          TEXT,
    receipt_number           TEXT,
    transaction_date         DATE,
    transaction_time         TIME,
    line_number              TEXT,
    sku                      TEXT,
    promo_code               TEXT NULL,
    quantity                 INT,
    unit_price               DECIMAL,
    unit_cost                DECIMAL,
    discount_amount          DECIMAL,
    net_amount               DECIMAL,
    original_receipt_number  TEXT NULL,
    original_line_number     TEXT NULL,
    loaded_at                TIMESTAMP
);

DROP TABLE IF EXISTS silver.promotions;
CREATE TABLE silver.promotions (
    promo_code     TEXT,
    campaign_name  TEXT,
    eligible_dept  TEXT,
    start_date     DATE,
    end_date       DATE,
    percent_off    INT,
    display_type   TEXT,
    media          TEXT
);

DROP TABLE IF EXISTS silver.store_master;
CREATE TABLE silver.store_master (
    store_number            TEXT,
    store_name              TEXT,
    store_type              TEXT,
    city                    TEXT,
    state_code              TEXT,
    district_number         TEXT,
    region                  TEXT,
    selling_square_footage  INT,
    opened_on               DATE,
    has_pharmacy            BOOLEAN
);

DROP TABLE IF EXISTS silver.promotion_products;
CREATE TABLE silver.promotion_products (
    promo_code  TEXT,
    sku         TEXT
);

DROP TABLE IF EXISTS silver.promotion_stores;
CREATE TABLE silver.promotion_stores (
    promo_code    TEXT,
    store_number  TEXT
);
