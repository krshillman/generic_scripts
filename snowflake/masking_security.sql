
-- ----------------------------------------------------------------------------
-- MASKING & SECURITY
-- ----------------------------------------------------------------------------

-- Create masking policy
CREATE OR REPLACE MASKING POLICY mask_pii AS (val STRING) 
RETURNS STRING ->
    CASE
        WHEN CURRENT_ROLE() IN ('ADMIN_ROLE', 'PII_VIEWER_ROLE') THEN val
        WHEN val IS NULL THEN NULL
        ELSE CONCAT(
            LEFT(val, 2),
            REPEAT('*', GREATEST(LENGTH(val) - 4, 0)),
            RIGHT(val, 2)
        )
    END;

-- Apply masking policy
ALTER TABLE your_schema.your_table 
MODIFY COLUMN sensitive_column 
SET MASKING POLICY mask_pii;

-- View applied masking policies
SELECT 
    policy_name,
    policy_kind,
    policy_owner,
    policy_comment,
    policy_body
FROM 
    snowflake.account_usage.masking_policies
WHERE 
    deleted IS NULL;

-- Show which columns use masking
SELECT 
    object_database,
    object_schema,
    object_name AS table_name,
    column_name,
    policy_name
FROM 
    snowflake.account_usage.policy_references
WHERE 
    policy_kind = 'MASKING_POLICY'
    AND deleted IS NULL;

-- Create row access policy
CREATE OR REPLACE ROW ACCESS POLICY department_filter AS (dept STRING) 
RETURNS BOOLEAN ->
    CASE
        WHEN CURRENT_ROLE() = 'ADMIN_ROLE' THEN TRUE
        WHEN CURRENT_ROLE() = 'SALES_ROLE' AND dept = 'Sales' THEN TRUE
        WHEN CURRENT_ROLE() = 'IT_ROLE' AND dept = 'IT' THEN TRUE
        ELSE FALSE
    END;

-- Apply row access policy
ALTER TABLE your_schema.your_table 
ADD ROW ACCESS POLICY department_filter ON (department_column);
