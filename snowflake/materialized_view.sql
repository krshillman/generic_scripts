
-- ----------------------------------------------------------------------------
-- MATERIALIZED VIEWS
-- ----------------------------------------------------------------------------

-- Create materialized view
CREATE OR REPLACE MATERIALIZED VIEW your_schema.mv_customer_summary AS
SELECT 
    customer_id,
    COUNT(*) AS order_count,
    SUM(order_amount) AS total_spent,
    MAX(order_date) AS last_order_date
FROM 
    your_schema.orders
GROUP BY 
    customer_id;

-- Refresh materialized view (automatic in Snowflake, but can force)
-- Snowflake automatically refreshes based on base table changes

-- Check materialized view status
SHOW MATERIALIZED VIEWS IN SCHEMA your_schema;

-- Drop materialized view
DROP MATERIALIZED VIEW IF EXISTS your_schema.mv_customer_summary;