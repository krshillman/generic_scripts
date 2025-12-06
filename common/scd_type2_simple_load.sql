------------------------------------------------------------

-- Step 1: Identify changes (create temp table or CTE)
CREATE TABLE temp_schema.scd_changes AS
WITH current_records AS (
    SELECT 
        natural_key,
        attribute1,
        attribute2,
        MD5(CONCAT(attribute1, '|', attribute2)) AS current_hash
    FROM 
        target_schema.dimension_table
    WHERE 
        is_current = TRUE
),
source_records AS (
    SELECT 
        natural_key,
        attribute1,
        attribute2,
        effective_date,
        MD5(CONCAT(attribute1, '|', attribute2)) AS source_hash
    FROM 
        source_schema.source_table
)
SELECT 
    s.natural_key,
    s.attribute1,
    s.attribute2,
    s.effective_date,
    CASE 
        WHEN c.natural_key IS NULL THEN 'INSERT'
        WHEN c.current_hash <> s.source_hash THEN 'UPDATE'
        ELSE 'NO_CHANGE'
    END AS change_type
FROM 
    source_records s
    LEFT JOIN current_records c ON s.natural_key = c.natural_key;

-- Step 2: Close changed records
UPDATE target_schema.dimension_table
SET 
    end_date = (
        SELECT effective_date 
        FROM temp_schema.scd_changes 
        WHERE natural_key = target_schema.dimension_table.natural_key
    ),
    is_current = FALSE
WHERE 
    natural_key IN (
        SELECT natural_key 
        FROM temp_schema.scd_changes 
        WHERE change_type = 'UPDATE'
    )
    AND is_current = TRUE;

-- Step 3: Insert new versions
INSERT INTO target_schema.dimension_table (
    natural_key,
    attribute1,
    attribute2,
    start_date,
    end_date,
    is_current,
    created_timestamp
)
SELECT 
    natural_key,
    attribute1,
    attribute2,
    effective_date AS start_date,
    DATE '9999-12-31' AS end_date,
    TRUE AS is_current,
    CURRENT_TIMESTAMP AS created_timestamp
FROM 
    temp_schema.scd_changes
WHERE 
    change_type IN ('INSERT', 'UPDATE');

-- Step 4: Cleanup
DROP TABLE IF EXISTS temp_schema.scd_changes;
