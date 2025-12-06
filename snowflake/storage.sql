
-- ----------------------------------------------------------------------------
-- STORAGE MONITORING
-- ----------------------------------------------------------------------------

-- Database storage usage
SELECT 
    database_name,
    SUM(active_bytes) / POWER(1024, 3) AS active_gb,
    SUM(time_travel_bytes) / POWER(1024, 3) AS time_travel_gb,
    SUM(failsafe_bytes) / POWER(1024, 3) AS failsafe_gb,
    SUM(active_bytes + time_travel_bytes + failsafe_bytes) / POWER(1024, 3) AS total_gb
FROM 
    snowflake.account_usage.table_storage_metrics
WHERE 
    deleted IS NULL
GROUP BY 
    database_name
ORDER BY 
    total_gb DESC;

-- Table storage details
SELECT 
    table_catalog AS database_name,
    table_schema,
    table_name,
    active_bytes / POWER(1024, 3) AS active_gb,
    time_travel_bytes / POWER(1024, 3) AS time_travel_gb,
    failsafe_bytes / POWER(1024, 3) AS failsafe_gb,
    row_count,
    comment
FROM 
    snowflake.account_usage.table_storage_metrics
WHERE 
    table_catalog = 'YOUR_DATABASE'
    AND deleted IS NULL
ORDER BY 
    active_bytes DESC;