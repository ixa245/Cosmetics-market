-- Project: Makeup Blush Market Analysis
-- Author: IAhmer
-- Dataset Source: Sephora Products and Skincare Reviews (2023) Kaggle, Nady Inky, Dataset licence: CC BY 4.0
-- Main aim: Analyse competitive pricing, product range, customer ratings and ingredients across the blush products.


USE cosmetics_analysis;
DESCRIBE sephora_products;
SELECT *
FROM sephora_products
LIMIT 10;
SELECT
    COUNT(*) AS total_products,
    COUNT(DISTINCT product_id) AS unique_products
FROM sephora_products;
-- to explore the product categories and their sizes
SELECT primary_category, COUNT(*) AS product_count
FROM sephora_products
GROUP BY primary_category
ORDER BY product_count DESC;
-- identifying blush products
SELECT product_name, brand_name, price_usd, rating
FROM sephora_products
WHERE primary_category = 'Makeup'
AND tertiary_category = 'Blush';
-- viewing blush products 
CREATE OR REPLACE VIEW blush_products AS
SELECT *
FROM sephora_products
WHERE primary_category = 'Makeup'
AND tertiary_category = 'Blush';
SELECT COUNT(*) AS blush_count
FROM blush_products;
-- Assessing if data complete
SELECT
    COUNT(*) AS total_products,
    COUNT(*) - COUNT(price_usd) AS missing_prices,
    COUNT(*) - COUNT(rating) AS missing_ratings,
    COUNT(*) - COUNT(ingredients) AS missing_ingredients,
    COUNT(*) - COUNT(size) AS missing_sizes
FROM blush_products;
-- Calculating the price summary for the blush category only
SELECT
    MIN(price_usd) AS minimum_price,
    MAX(price_usd) AS maximum_price,
    ROUND(AVG(price_usd), 2) AS average_price
FROM blush_products;
-- Compare price and ranges across different brands
SELECT
    brand_name,
    COUNT(*) AS product_count,
    ROUND(AVG(price_usd), 2) AS average_price,
    MIN(price_usd) AS minimum_price,
    MAX(price_usd) AS maximum_price
FROM blush_products
GROUP BY brand_name
ORDER BY average_price DESC;
-- Categorise makeup blush products into price ranges or segment
SELECT
    CASE
        WHEN price_usd < 20 THEN 'Affordable'
        WHEN price_usd < 35 THEN 'Mid-range'
        ELSE 'Premium'
    END AS price_segment,
    COUNT(*) AS product_count,
    ROUND(AVG(rating), 2) AS average_rating
FROM blush_products
GROUP BY price_segment
ORDER BY MIN(price_usd);
-- list makeup competitors by their product ranges
SELECT
    brand_name,
    COUNT(*) AS product_count,
    SUM(child_count) AS linked_variations,
    ROUND(AVG(price_usd), 2) AS average_price
FROM blush_products
GROUP BY brand_name
ORDER BY product_count DESC;
-- five expensive blush products
SELECT
    brand_name,
    product_name,
    price_usd,
    rating,
    reviews
FROM blush_products
ORDER BY price_usd DESC
LIMIT 5;
-- Highly rated or ranked products with at least 100 reviews
SELECT
    brand_name,
    product_name,
    price_usd,
    rating,
    reviews
FROM blush_products
WHERE reviews >= 100
ORDER BY rating DESC
LIMIT 10;
-- Identify the common ingredients across makeup blushes
SELECT
    COUNT(*) AS products_analysed,
    SUM(LOWER(ingredients) LIKE '%mica%') AS mica,
    SUM(LOWER(ingredients) LIKE '%iron oxide%') AS iron_oxides,
    SUM(LOWER(ingredients) LIKE '%talc%') AS talc,
    SUM(LOWER(ingredients) LIKE '%dimethicone%') AS dimethicone,
    SUM(LOWER(ingredients) LIKE '%glycerin%') AS glycerin
FROM blush_products
WHERE ingredients IS NOT NULL;
-- Compare ingredient levels across pricing range and segment
SELECT
    CASE
        WHEN price_usd < 20 THEN 'Affordable'
        WHEN price_usd < 35 THEN 'Mid-range'
        ELSE 'Premium'
    END AS price_segment,
    COUNT(*) AS products_analysed,
    ROUND(100 * AVG(LOWER(ingredients) LIKE '%mica%'), 1) AS mica_pct,
    ROUND(100 * AVG(LOWER(ingredients) LIKE '%talc%'), 1) AS talc_pct,
    ROUND(100 * AVG(LOWER(ingredients) LIKE '%dimethicone%'), 1) AS dimethicone_pct,
    ROUND(100 * AVG(LOWER(ingredients) LIKE '%glycerin%'), 1) AS glycerin_pct
FROM blush_products
WHERE ingredients IS NOT NULL
GROUP BY price_segment
ORDER BY MIN(price_usd);