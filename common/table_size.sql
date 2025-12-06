
-- ----------------------------------------------------------------------------
-- SNOWFLAKE: Table Size and Row Counts
-- ----------------------------------------------------------------------------
-- Uncomment for Snowflake:

SELECT 
    table_catalog,
    table_schema,
    table_name,
    row_count,
    bytes / POWER(1024, 3) AS size_gb,
    active_bytes / POWER(1024, 3) AS active_size_gb,
    time_travel_bytes / POWER(1024, 3) AS time_travel_gb,
    failsafe_bytes / POWER(1024, 3) AS failsafe_gb
FROM 
    information_schema.table_storage_metrics
WHERE 
    table_schema = 'YOUR_SCHEMA'
ORDER BY 
    bytes DESC;


    -- ----------------------------------------------------------------------------
-- ATHENA/TRINO: Table File Statistics
-- ----------------------------------------------------------------------------
-- Uncomment for Athena/Trino Delta Lake:
/*
SELECT 
    "$path" AS file_path,
    "$file_size" / POWER(1024, 3) AS file_size_gb,
    "$file_modified_time" AS modified_time
FROM 
    "catalog"."schema"."table$files"
ORDER BY 
    "$file_size" DESC;
*/

