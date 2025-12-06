
-- ----------------------------------------------------------------------------
-- DELTA LAKE OPERATIONS
-- ----------------------------------------------------------------------------

-- Analyze table statistics
ANALYZE catalog_name.schema_name.table_name;

-- Show table statistics
SHOW STATS FOR catalog_name.schema_name.table_name;

-- Optimize table (compaction)
ALTER TABLE catalog_name.schema_name.table_name 
EXECUTE optimize;

-- Optimize with file size target
ALTER TABLE catalog_name.schema_name.table_name 
EXECUTE optimize(file_size_threshold => '128MB');

-- Optimize specific partition
ALTER TABLE catalog_name.schema_name.table_name 
EXECUTE optimize 
WHERE year = 2024 AND month = 1;

-- Vacuum old files (remove files no longer referenced)
ALTER TABLE catalog_name.schema_name.table_name 
EXECUTE vacuum(retention_threshold => '7d');

-- Show table history
SELECT * FROM catalog_name.schema_name."table_name$history"
ORDER BY version DESC;

-- Show table properties
SELECT * FROM catalog_name.schema_name."table_name$properties";

-- Time travel queries
SELECT * FROM catalog_name.schema_name.table_name 
FOR VERSION AS OF 5;

SELECT * FROM catalog_name.schema_name.table_name 
FOR TIMESTAMP AS OF TIMESTAMP '2024-01-01 00:00:00';