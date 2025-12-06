
-- ----------------------------------------------------------------------------
-- ICEBERG OPERATIONS
-- ----------------------------------------------------------------------------

-- Analyze table
ANALYZE catalog_name.schema_name.iceberg_table;

-- Optimize table (rewrite data files)
ALTER TABLE catalog_name.schema_name.iceberg_table 
EXECUTE optimize;

-- Optimize with target file size
ALTER TABLE catalog_name.schema_name.iceberg_table 
EXECUTE optimize(file_size_threshold => '512MB');

-- Expire old snapshots
ALTER TABLE catalog_name.schema_name.iceberg_table 
EXECUTE expire_snapshots(retention_threshold => '7d');

-- Remove orphan files
ALTER TABLE catalog_name.schema_name.iceberg_table 
EXECUTE remove_orphan_files(retention_threshold => '3d');

-- Rewrite manifests
ALTER TABLE catalog_name.schema_name.iceberg_table 
EXECUTE rewrite_manifests;

-- Show table history (snapshots)
SELECT * FROM catalog_name.schema_name."iceberg_table$snapshots"
ORDER BY committed_at DESC;

-- Show table files
SELECT * FROM catalog_name.schema_name."iceberg_table$files";

-- Show table manifests
SELECT * FROM catalog_name.schema_name."iceberg_table$manifests";

-- Show table partitions
SELECT * FROM catalog_name.schema_name."iceberg_table$partitions";

-- Time travel
SELECT * FROM catalog_name.schema_name.iceberg_table 
FOR VERSION AS OF 12345678;

SELECT * FROM catalog_name.schema_name.iceberg_table 
FOR TIMESTAMP AS OF TIMESTAMP '2024-01-01 12:00:00';