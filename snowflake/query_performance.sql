
-- ----------------------------------------------------------------------------
-- QUERY PERFORMANCE MONITORING
-- ----------------------------------------------------------------------------

-- View query history
SELECT 
    query_id,
    query_text,
    user_name,
    warehouse_name,
    database_name,
    schema_name,
    execution_status,
    start_time,
    end_time,
    DATEDIFF('second', start_time, end_time) AS duration_seconds,
    total_elapsed_time / 1000 AS elapsed_seconds,
    bytes_scanned / POWER(1024, 3) AS gb_scanned,
    rows_produced,
    compilation_time / 1000 AS compile_seconds,
    execution_time / 1000 AS exec_seconds
FROM 
    snowflake.account_usage.query_history
WHERE 
    start_time >= DATEADD('day', -7, CURRENT_TIMESTAMP())
    AND warehouse_name = 'YOUR_WAREHOUSE'
ORDER BY 
    total_elapsed_time DESC
LIMIT 100;

-- Find expensive queries
SELECT 
    query_id,
    LEFT(query_text, 100) AS query_snippet,
    user_name,
    warehouse_name,
    total_elapsed_time / 1000 AS elapsed_seconds,
    bytes_scanned / POWER(1024, 3) AS gb_scanned,
    credits_used_cloud_services
FROM 
    snowflake.account_usage.query_history
WHERE 
    start_time >= DATEADD('day', -7, CURRENT_TIMESTAMP())
    AND execution_status = 'SUCCESS'
ORDER BY 
    total_elapsed_time DESC
LIMIT 50;
