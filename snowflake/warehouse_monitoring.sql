
-- ----------------------------------------------------------------------------
-- WAREHOUSE MONITORING
-- ----------------------------------------------------------------------------

-- Warehouse credit usage
SELECT 
    warehouse_name,
    DATE_TRUNC('day', start_time) AS usage_date,
    SUM(credits_used) AS daily_credits,
    COUNT(*) AS query_count,
    AVG(total_elapsed_time / 1000) AS avg_query_seconds
FROM 
    snowflake.account_usage.query_history
WHERE 
    start_time >= DATEADD('day', -30, CURRENT_TIMESTAMP())
GROUP BY 
    warehouse_name, DATE_TRUNC('day', start_time)
ORDER BY 
    usage_date DESC, daily_credits DESC;

-- Current warehouse load
SHOW WAREHOUSES;

SELECT 
    warehouse_name,
    state,
    size,
    min_cluster_count,
    max_cluster_count,
    started_clusters,
    running,
    queued
FROM 
    snowflake.account_usage.warehouse_load_history
WHERE 
    start_time >= DATEADD('hour', -24, CURRENT_TIMESTAMP())
ORDER BY 
    start_time DESC;