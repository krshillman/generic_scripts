
-- ----------------------------------------------------------------------------
-- PARTITIONING STRATEGIES
-- ----------------------------------------------------------------------------

-- Create table with date-based partitioning (Delta Lake)
CREATE TABLE catalog_name.schema_name.events (
    event_id BIGINT,
    event_type VARCHAR,
    event_timestamp TIMESTAMP,
    user_id BIGINT,
    year INTEGER,
    month INTEGER,
    day INTEGER
)
WITH (
    location = 's3://bucket/path/events/',
    partitioned_by = ARRAY['year', 'month', 'day']
);

-- Create table with Iceberg transform partitioning
CREATE TABLE catalog_name.schema_name.events_iceberg (
    event_id BIGINT,
    event_type VARCHAR,
    event_timestamp TIMESTAMP,
    user_id BIGINT
)
WITH (
    format = 'PARQUET',
    partitioning = ARRAY['month(event_timestamp)', 'bucket(user_id, 100)'],
    sorted_by = ARRAY['event_timestamp', 'event_id']
);

-- Add partitions (Hive-style tables)
ALTER TABLE catalog_name.schema_name.events 
ADD IF NOT EXISTS 
    PARTITION (year=2024, month=1, day=15)
    LOCATION 's3://bucket/path/events/year=2024/month=1/day=15/';

-- Drop partition
ALTER TABLE catalog_name.schema_name.events 
DROP IF EXISTS PARTITION (year=2023, month=12, day=31);

-- Show partitions
SHOW PARTITIONS FROM catalog_name.schema_name.events;