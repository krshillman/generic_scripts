
-- ----------------------------------------------------------------------------
-- PATTERN 1: Reload/Reprocess from a Specific Date
-- ----------------------------------------------------------------------------
-- Use Case: When you need to reprocess dimension history from a specific point

-- Step 1: Delete records after the reload point
DELETE FROM your_schema.dimension_table
WHERE start_date > DATE '2021-08-27';

-- Step 2: Close the open records at the cutoff date
UPDATE your_schema.dimension_table
SET 
    end_date = DATE '9999-12-31',
    is_current = TRUE
WHERE 
    end_date = DATE '2021-08-27';

-- Step 3: Verify the tail-end records
SELECT 
    natural_key,
    start_date,
    end_date,
    is_current,
    COUNT(*) AS record_count
FROM 
    your_schema.dimension_table
WHERE 
    start_date >= DATE '2021-08-20'  -- Check a few days before
GROUP BY 
    natural_key, start_date, end_date, is_current
ORDER BY 
    natural_key, start_date;