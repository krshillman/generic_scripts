
-- ----------------------------------------------------------------------------
-- PATTERN 4: Audit and Validation Queries
-- ----------------------------------------------------------------------------

-- Check for multiple current records (data quality issue)
SELECT 
    natural_key,
    COUNT(*) AS current_count
FROM 
    your_schema.dimension_table
WHERE 
    is_current = TRUE
GROUP BY 
    natural_key
HAVING 
    COUNT(*) > 1;

-- Check for gaps in history
SELECT 
    t1.natural_key,
    t1.end_date AS version1_end,
    t2.start_date AS version2_start,
    DATEDIFF('day', t1.end_date, t2.start_date) AS gap_days
FROM 
    your_schema.dimension_table t1
    INNER JOIN your_schema.dimension_table t2
        ON t1.natural_key = t2.natural_key
        AND t1.end_date < t2.start_date
WHERE 
    NOT EXISTS (
        SELECT 1 
        FROM your_schema.dimension_table t3
        WHERE t3.natural_key = t1.natural_key
            AND t3.start_date > t1.end_date
            AND t3.start_date < t2.start_date
    )
    AND DATEDIFF('day', t1.end_date, t2.start_date) > 1;

-- Check for overlapping periods
SELECT 
    t1.natural_key,
    t1.start_date AS period1_start,
    t1.end_date AS period1_end,
    t2.start_date AS period2_start,
    t2.end_date AS period2_end
FROM 
    your_schema.dimension_table t1
    INNER JOIN your_schema.dimension_table t2
        ON t1.natural_key = t2.natural_key
        AND t1.start_date < t2.start_date
        AND t1.end_date > t2.start_date;

-- Count versions per natural key
SELECT 
    natural_key,
    COUNT(*) AS version_count,
    MIN(start_date) AS first_seen,
    MAX(CASE WHEN is_current THEN start_date END) AS current_since
FROM 
    your_schema.dimension_table
GROUP BY 
    natural_key
ORDER BY 
    version_count DESC;
