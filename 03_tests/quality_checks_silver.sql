-- =========== silver.pos_lines ===========

-- Line key is unique and complete. Expect: no rows
SELECT store_number, receipt_number, line_number
FROM silver.pos_lines
GROUP BY store_number, receipt_number, line_number
HAVING COUNT(*) > 1 OR store_number IS NULL OR receipt_number IS NULL OR line_number IS NULL;

-- Every store exists in store_master. Expect: no rows
SELECT store_number
FROM silver.pos_lines AS pos_lines
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.store_master AS store_master
    WHERE store_master.store_number = pos_lines.store_number
);

-- WARNING: SKUs missing from erp_products. Expect: 36 known rows (3 SKUs)
SELECT sku
FROM silver.pos_lines AS pos_lines
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.erp_products AS erp_products
    WHERE erp_products.sku = pos_lines.sku
);

-- Unit price is not negative. Expect: no rows
SELECT unit_price
FROM silver.pos_lines
WHERE unit_price < 0;

-- Unit cost is not negative. Expect: no rows
SELECT unit_cost
FROM silver.pos_lines
WHERE unit_cost < 0;

-- WARNING: promo codes missing from promotions. Expect: 24 known rows (2 codes)
SELECT promo_code
FROM silver.pos_lines AS pos_lines
WHERE promo_code IS NOT NULL AND NOT EXISTS (
    SELECT 1
    FROM silver.promotions AS promotions
    WHERE promotions.promo_code = pos_lines.promo_code
);

-- Discount matches the promotion percentage (0.01 tolerance). Expect: no rows
SELECT
    pos.discount_amount,
    ROUND(pos.unit_price * pos.quantity * promo.percent_off / 100.0, 2) AS calculated_discount_amount
FROM silver.pos_lines AS pos
    JOIN silver.promotions AS promo ON promo.promo_code = pos.promo_code
WHERE ABS(pos.discount_amount - ROUND(pos.unit_price * pos.quantity * promo.percent_off / 100.0, 2)) > 0.01;

-- Every original sale reference points to an existing line. Expect: no rows
SELECT
    store_number,
    receipt_number,
    line_number,
    original_receipt_number,
    original_line_number
FROM silver.pos_lines AS return_line
WHERE original_receipt_number IS NOT NULL
  AND NOT EXISTS (
      SELECT 1
      FROM silver.pos_lines AS original_line
      WHERE original_line.store_number = return_line.store_number
        AND original_line.receipt_number = return_line.original_receipt_number
        AND original_line.line_number = return_line.original_line_number
  );

-- =========== silver.erp_products ===========
-- Product ID is unique and not null. Expect: no rows
SELECT product_id
FROM silver.erp_products
GROUP BY product_id
HAVING COUNT(*) > 1 OR product_id IS NULL;

-- SKU is unique and not null. Expect: no rows
SELECT sku
FROM silver.erp_products
GROUP BY sku
HAVING COUNT(*) > 1 OR sku IS NULL;

-- Costs and prices are not negative. Expect: no rows
SELECT *
FROM silver.erp_products
WHERE std_cost < 0 OR list_price < 0;


-- =========== silver.promotions ===========
-- Promo code is unique and not null. Expect: no rows
SELECT promo_code
FROM silver.promotions
GROUP BY promo_code
HAVING COUNT(*) > 1 OR promo_code IS NULL;

-- A promotion does not end before it starts. Expect: no rows
SELECT
    promo_code,
    end_date,
    start_date
FROM silver.promotions
WHERE end_date < start_date;

-- Discount percentage is between 0 and 100. Expect: no rows
SELECT
    promo_code,
    percent_off
FROM silver.promotions
WHERE percent_off < 0 OR percent_off > 100;


-- =========== silver.store_master ===========
-- Store number is unique and not null. Expect: no rows
SELECT store_number
FROM silver.store_master
GROUP BY store_number
HAVING COUNT(*) > 1 OR store_number IS NULL;

-- Store type is trimmed and in title case. Expect: no rows
SELECT store_type
FROM silver.store_master
WHERE INITCAP(TRIM(store_type)) != store_type;


-- =========== silver.promotion_products ===========
-- Each promo code and SKU pair is unique and complete. Expect: no rows
SELECT
    promo_code,
    sku
FROM silver.promotion_products
GROUP BY promo_code, sku
HAVING COUNT(*) > 1 OR promo_code IS NULL OR sku IS NULL;

-- Every SKU exists in erp_products. Expect: no rows
SELECT *
FROM silver.promotion_products AS promotion_products
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.erp_products AS erp_products
    WHERE erp_products.sku = promotion_products.sku
);

-- Every promo code exists in promotions. Expect: no rows
SELECT promo_code
FROM silver.promotion_products AS promotion_products
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.promotions AS promotions
    WHERE promotions.promo_code = promotion_products.promo_code
);


-- =========== silver.promotion_stores ===========
-- Each promo code and store pair is unique and complete. Expect: no rows
SELECT
    promo_code,
    store_number
FROM silver.promotion_stores
GROUP BY promo_code, store_number
HAVING COUNT(*) > 1 OR promo_code IS NULL OR store_number IS NULL;

-- Every store exists in store_master. Expect: no rows
SELECT store_number
FROM silver.promotion_stores AS promotion_stores
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.store_master AS store_master
    WHERE store_master.store_number = promotion_stores.store_number
);

-- Every promo code exists in promotions. Expect: no rows
SELECT promo_code
FROM silver.promotion_stores AS promotion_stores
WHERE NOT EXISTS (
    SELECT 1
    FROM silver.promotions AS promotions
    WHERE promotions.promo_code = promotion_stores.promo_code
);