
-- ----------------------------------------------------------------------------
-- TABLE CLUSTERING
-- ----------------------------------------------------------------------------

-- Check clustering information
SELECT 
    table_name,
    clustering_key,
    average_depth,
    average_overlaps,
    total_constant_partition_count
FROM 
    information_schema.tables
WHERE 
    table_schema = 'YOUR_SCHEMA'
    AND clustering_key IS NOT NULL;

-- Manual reclustering (if needed)
ALTER TABLE your_schema.your_table RECLUSTER;

-- Set clustering key
ALTER TABLE your_schema.your_table 
CLUSTER BY (date_column, category_column);

-- Remove clustering
ALTER TABLE your_schema.your_table DROP CLUSTERING KEY;

-- Check if automatic clustering is enabled
SHOW PARAMETERS LIKE 'AUTOMATIC_CLUSTERING' IN TABLE your_schema.your_table;



