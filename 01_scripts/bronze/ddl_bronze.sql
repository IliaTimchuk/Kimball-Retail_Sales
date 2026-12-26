/*
===============================================================================
DDL Script: Create Bronze Tables
===============================================================================
Script Purpose:
    This script creates tables in the 'bronze' schema, dropping existing tables.
===============================================================================
*/

DROP TABLE IF EXISTS bronze.promotion_products;
DROP TABLE IF EXISTS bronze.promotion_stores;
DROP TABLE IF EXISTS bronze.erp_products;
DROP TABLE IF EXISTS bronze.pos_lines;
DROP TABLE IF EXISTS bronze.promotions;
DROP TABLE IF EXISTS bronze.store_master;

CREATE TABLE bronze.erp_products (
    prd_id       INT,
    sku          TEXT,
    upc          TEXT,
    prd_nm       TEXT,
    brand        TEXT,
    category     TEXT,
    department   TEXT,
    pack_size    TEXT,
    std_cost     DECIMAL,
    list_price   DECIMAL,
    organic_flg  TEXT
);

CREATE TABLE bronze.pos_lines (
    store_no         TEXT,
    register_no      TEXT,
    receipt_no       TEXT,
    txn_date         DATE,
    txn_time         TIME,
    line_no          TEXT,
    sku              TEXT,
    promo_code       TEXT NULL,
    qty              INT,
    unit_price       DECIMAL,
    unit_cost        DECIMAL,
    discount_amt     DECIMAL,
    net_amt          DECIMAL,
    orig_receipt_no  TEXT NULL,
    orig_line_no     TEXT NULL,
    loaded_at        TIMESTAMP
);

CREATE TABLE bronze.promotions (
    promo_code     TEXT,
    campaign_name  TEXT,
    eligible_dept  TEXT,
    start_date     DATE,
    end_date       DATE,
    pct_off        INT,
    media          TEXT,
    display_type   TEXT
);

CREATE TABLE bronze.store_master (
    store_no      TEXT,
    store_name    TEXT,
    store_type    TEXT,
    city          TEXT,
    state_cd      TEXT,
    district_no   TEXT,
    region        TEXT,
    selling_sqft  INT,
    opened_on     DATE,
    has_pharmacy  TEXT
);

CREATE TABLE bronze.promotion_products (
    promo_code  TEXT,
    sku         TEXT
);

CREATE TABLE bronze.promotion_stores (
    promo_code  TEXT,
    store_no    TEXT
);
