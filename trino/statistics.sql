
-- ----------------------------------------------------------------------------
-- MAINTENANCE OPERATIONS
-- ----------------------------------------------------------------------------

-- Update table statistics (for query optimization)
ANALYZE catalog_name.schema_name.table_name;

-- Update statistics for specific columns
ANALYZE catalog_name.schema_name.table_name 
WITH (
    columns = ARRAY['column1', 'column2']
);

-- Drop table statistics
DROP STATS catalog_name.schema_name.table_name;

-- Refresh table metadata (useful after external writes)
CALL system.sync_partition_metadata(
    schema_name => 'schema_name',
    table_name => 'table_name',
    mode => 'FULL'
);