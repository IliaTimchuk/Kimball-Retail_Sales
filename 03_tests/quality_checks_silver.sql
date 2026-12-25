-- =========== silver.erp_products ===========
SELECT product_id
FROM silver.erp_products
GROUP BY product_id
HAVING COUNT(*) > 1 OR product_id IS NULL;

SELECT sku
FROM silver.erp_products
GROUP BY sku
HAVING COUNT(*) > 1 OR sku IS NULL;

SELECT *
FROM silver.erp_products
WHERE std_cost < 0 OR list_price < 0;


-- =========== silver.promotions ===========
SELECT promo_code
FROM silver.promotions
GROUP BY promo_code
HAVING COUNT(*) > 1 OR promo_code IS NULL;

SELECT
    promo_code,
    end_date,
    start_date
FROM silver.promotions
WHERE end_date < start_date;

SELECT
    promo_code,
    percent_off
FROM silver.promotions
WHERE percent_off < 0 OR percent_off > 100;

-- =========== silver.store_master ===========
SELECT store_number
FROM silver.store_master
GROUP BY store_number
HAVING COUNT(*) > 1 OR store_number IS NULL;

SELECT store_type
FROM silver.store_master
WHERE INITCAP(TRIM(store_type)) != store_type;

-- =========== silver.promotion_products ===========
SELECT
    promo_code,
    sku
FROM silver.promotion_products
GROUP BY promo_code, sku
HAVING COUNT(*) > 1 OR promo_code IS NULL OR sku IS NULL;

SELECT *
FROM silver.promotion_products AS promotion_products
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.erp_products AS erp_products
    WHERE erp_products.sku = promotion_products.sku
);

SELECT promo_code
FROM silver.promotion_products AS promotion_products
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.promotions AS promotions
    WHERE promotions.promo_code = promotion_products.promo_code
);

-- =========== silver.promotion_stores ===========
SELECT
    promo_code,
    store_number
FROM silver.promotion_stores
GROUP BY promo_code, store_number
HAVING COUNT(*) > 1 OR promo_code IS NULL OR store_number IS NULL;

SELECT store_number
FROM silver.promotion_stores AS promotion_stores
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.store_master AS store_master
    WHERE store_master.store_number = promotion_stores.store_number
);

SELECT promo_code
FROM silver.promotion_stores AS promotion_stores
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.promotions AS promotions
    WHERE promotions.promo_code = promotion_stores.promo_code
);

-- =========== silver.pos_lines ===========
SELECT * FROM silver.pos_lines;

SELECT store_number, receipt_number, line_number
FROM silver.pos_lines
GROUP BY store_number, receipt_number, line_number
HAVING COUNT(*) > 1 OR store_number IS NULL OR receipt_number IS NULL OR line_number IS NULL;

SELECT store_number
FROM silver.pos_lines AS pos_lines
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.store_master AS store_master
    WHERE store_master.store_number = pos_lines.store_number
);

SELECT sku
FROM silver.pos_lines AS pos_lines
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.erp_products AS erp_products
    WHERE erp_products.sku = pos_lines.sku
);

SELECT unit_price
FROM silver.pos_lines
WHERE unit_price < 0;

SELECT unit_cost
FROM silver.pos_lines
WHERE unit_cost < 0;

SELECT promo_code
FROM silver.pos_lines AS pos_lines
WHERE promo_code IS NOT NULL AND NOT EXISTS (
    SELECT 1
    FROM silver.promotions AS promotions
    WHERE promotions.promo_code = pos_lines.promo_code
);

SELECT
    pos.discount_amount,
    ROUND(pos.unit_price * pos.quantity * promo.percent_off / 100.0, 2) AS calculated_discount_amount
FROM silver.pos_lines AS pos
    JOIN silver.promotions AS promo ON promo.promo_code = pos.promo_code
WHERE ABS(pos.discount_amount- ROUND(pos.unit_price * pos.quantity * promo.percent_off / 100.0, 2)) > 0.01;