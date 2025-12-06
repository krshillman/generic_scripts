
-- ----------------------------------------------------------------------------
-- QUERY PERFORMANCE
-- ----------------------------------------------------------------------------

-- Explain query plan
EXPLAIN SELECT * 
FROM catalog_name.schema_name.table_name 
WHERE year = 2024 AND month = 1;

-- Explain analyze (actual execution stats)
EXPLAIN ANALYZE SELECT 
    customer_id,
    SUM(order_amount) AS total_spent
FROM 
    catalog_name.schema_name.orders
WHERE 
    year = 2024
GROUP BY 
    customer_id;

-- Show query statistics
SHOW STATS FOR catalog_name.schema_name.table_name;