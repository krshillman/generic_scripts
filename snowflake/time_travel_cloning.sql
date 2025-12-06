
-- ----------------------------------------------------------------------------
-- TIME TRAVEL & CLONING
-- ----------------------------------------------------------------------------

-- Query historical data (Time Travel)
SELECT * 
FROM your_schema.your_table 
AT(TIMESTAMP => '2024-01-01 00:00:00'::TIMESTAMP);

-- Query before a statement
SELECT * 
FROM your_schema.your_table 
BEFORE(STATEMENT => '01a12b34-5678-90cd-ef12-34567890abcd');

-- Clone table (zero-copy clone)
CREATE TABLE your_schema.table_clone 
CLONE your_schema.your_table;

-- Clone table at a specific time
CREATE TABLE your_schema.table_clone_historical 
CLONE your_schema.your_table 
AT(TIMESTAMP => '2024-01-01 00:00:00'::TIMESTAMP);

-- Undrop table
UNDROP TABLE your_schema.accidentally_dropped_table;

-- Show dropped tables
SHOW TABLES HISTORY IN your_schema;