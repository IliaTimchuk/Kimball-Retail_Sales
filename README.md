# Grocery Retail Sales Case Study

**Jump to:** [The case](#the-case) · [Raw / Bronze](#raw--bronze-layer) · [Silver](#silver-layer) · [Known data issues](#known-data-issues)

## The case

A regional grocery chain runs 100 stores across five states. Each store carries about 60,000 SKUs: about 55,000 from outside manufacturers with UPCs, and 5,000 that the chain numbers itself (such as meat, produce, bakery and floral).

Sales are captured by checkout scanners in the point-of-sale (POS) system. Management uses this data to make decisions about ordering, stocking, pricing and promotions.

Promotions are percentage discounts within defined dates, for selected products and stores.

## Raw / Bronze layer

Source data as received, including duplicates, stray spaces and mixed casing. The bronze procedure loads each CSV into the Bronze table with the same name, with no cleaning.

The diagram shows logical keys, which raw rows can violate.

![Raw dataset ERD](02_docs/ERD_raw_datasets.png)

## Silver layer

Cleaned and deduplicated data, loaded by `silver.load_silver_proc()`. All six tables are truncated and reloaded on each run.

![Silver dataset ERD](02_docs/ERD_silver_datasets.png)

## Known data issues

These rows are kept in Silver as received and should raise warnings in quality checks. Their foreign keys are logical, not enforced.

| Issue | Affected POS lines |
|---|---:|
| SKUs missing from `erp_products`: `BA-19-90573`, `DA-17-60189`, `PA-88-70214` | 36 |
| Campaign codes missing from `promotions`: `P25-091`, `P25-144` | 24 |