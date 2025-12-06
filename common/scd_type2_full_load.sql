
-- ----------------------------------------------------------------------------
-- PATTERN 2: Full SCD Type 2 Merge (Snowflake)
-- ----------------------------------------------------------------------------

-- Stage 1: Close expired records
MERGE INTO target_schema.dimension_table AS tgt
USING (
    SELECT 
        src.natural_key,
        src.attribute1,
        src.attribute2,
        src.effective_date,
        MD5(CONCAT_WS('|', src.attribute1, src.attribute2)) AS row_hash
    FROM 
        source_schema.source_table src
) AS src
ON tgt.natural_key = src.natural_key
    AND tgt.is_current = TRUE

-- When attributes changed: close the current record
WHEN MATCHED 
    AND tgt.row_hash <> src.row_hash
THEN UPDATE SET
    end_date = src.effective_date,
    is_current = FALSE;

-- Stage 2: Insert new versions for changed records
INSERT INTO target_schema.dimension_table (
    natural_key,
    attribute1,
    attribute2,
    start_date,
    end_date,
    is_current,
    row_hash,
    created_timestamp
)
SELECT 
    src.natural_key,
    src.attribute1,
    src.attribute2,
    src.effective_date AS start_date,
    DATE '9999-12-31' AS end_date,
    TRUE AS is_current,
    MD5(CONCAT_WS('|', src.attribute1, src.attribute2)) AS row_hash,
    CURRENT_TIMESTAMP() AS created_timestamp
FROM 
    source_schema.source_table src
    INNER JOIN target_schema.dimension_table tgt
        ON src.natural_key = tgt.natural_key
WHERE 
    tgt.is_current = FALSE
    AND tgt.end_date = src.effective_date;

-- Stage 3: Insert completely new natural keys
INSERT INTO target_schema.dimension_table (
    natural_key,
    attribute1,
    attribute2,
    start_date,
    end_date,
    is_current,
    row_hash,
    created_timestamp
)
SELECT 
    src.natural_key,
    src.attribute1,
    src.attribute2,
    src.effective_date AS start_date,
    DATE '9999-12-31' AS end_date,
    TRUE AS is_current,
    MD5(CONCAT_WS('|', src.attribute1, src.attribute2)) AS row_hash,
    CURRENT_TIMESTAMP() AS created_timestamp
FROM 
    source_schema.source_table src
WHERE 
    NOT EXISTS (
        SELECT 1 
        FROM target_schema.dimension_table tgt
        WHERE tgt.natural_key = src.natural_key
    );
