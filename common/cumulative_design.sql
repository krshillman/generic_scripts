-- ============================================================================
-- JSON CUMULATIVE TABLE DESIGN PATTERNS
-- Works on: Snowflake (VARIANT), Athena/Trino (VARCHAR with JSON functions)
-- ============================================================================

-- Use Case: Store daily/detailed data as JSON within monthly/aggregated records
-- Benefits: Reduces row count, enables atomic updates, simplifies partitioning

-- ----------------------------------------------------------------------------
-- TABLE CREATION
-- ----------------------------------------------------------------------------

-- SNOWFLAKE VERSION (using VARIANT type)
/*
CREATE OR REPLACE TABLE schema.account_balances (
    account_id VARCHAR,
    month_date DATE,
    account_name VARCHAR,
    daily_balances VARIANT,  -- Native JSON support
    total_transactions INTEGER,
    month_starting_balance DECIMAL(18,2),
    month_ending_balance DECIMAL(18,2)
)
PARTITION BY (month_date);
*/

-- ATHENA/TRINO VERSION (Delta Lake with VARCHAR JSON)
/*
CREATE TABLE catalog.schema.account_balances (
    account_id VARCHAR,
    month_date DATE,
    account_name VARCHAR,
    daily_balances VARCHAR,  -- JSON stored as string
    total_transactions INTEGER,
    month_starting_balance DECIMAL(18,2),
    month_ending_balance DECIMAL(18,2)
)
WITH (
    partitioned_by = ARRAY['month_date']
);
*/

-- ----------------------------------------------------------------------------
-- INITIAL DATA LOAD
-- ----------------------------------------------------------------------------

-- Insert initial month record
INSERT INTO schema.account_balances VALUES
(
    'ACC001',
    DATE '2024-01-01',
    'John Smith Account',
    -- JSON structure for day 1
    JSON_FORMAT(JSON '{
        "balances": [
            {
                "day": 1,
                "balance": 1000.00,
                "transactions": []
            }
        ]
    }'),
    0,
    1000.00,
    1000.00
);

-- ----------------------------------------------------------------------------
-- PATTERN 1: Append New Day (Snowflake with VARIANT)
-- ----------------------------------------------------------------------------

-- Snowflake approach using VARIANT manipulation
/*
UPDATE schema.account_balances
SET 
    daily_balances = OBJECT_INSERT(
        daily_balances,
        'balances',
        ARRAY_APPEND(
            daily_balances:balances,
            OBJECT_CONSTRUCT(
                'day', 2,
                'balance', 1150.00,
                'transactions', ARRAY_CONSTRUCT(
                    OBJECT_CONSTRUCT('type', 'deposit', 'amount', 200.00, 'desc', 'Salary'),
                    OBJECT_CONSTRUCT('type', 'payment', 'amount', -50.00, 'desc', 'Bill')
                )
            )
        )
    ),
    total_transactions = total_transactions + 2,
    month_ending_balance = 1150.00
WHERE 
    account_id = 'ACC001'
    AND month_date = DATE '2024-01-01';
*/

-- ----------------------------------------------------------------------------
-- PATTERN 2: Replace Entire JSON (Works on both platforms)
-- ----------------------------------------------------------------------------

-- This is more explicit and works reliably on both Snowflake and Trino
UPDATE schema.account_balances
SET 
    daily_balances = JSON_FORMAT(JSON '{
        "balances": [
            {"day": 1, "balance": 1000.00, "transactions": []},
            {"day": 2, "balance": 1150.00, "transactions": [
                {"type": "deposit", "amount": 200.00, "description": "Salary"},
                {"type": "payment", "amount": -50.00, "description": "Utility bill"}
            ]},
            {"day": 3, "balance": 1350.00, "transactions": [
                {"type": "deposit", "amount": 300.00, "description": "Bonus"},
                {"type": "payment", "amount": -100.00, "description": "Shopping"}
            ]}
        ]
    }'),
    total_transactions = 4,
    month_ending_balance = 1350.00
WHERE 
    account_id = 'ACC001'
    AND month_date = DATE '2024-01-01';

-- ----------------------------------------------------------------------------
-- PATTERN 3: Batch Update Multiple Accounts
-- ----------------------------------------------------------------------------

-- Update multiple accounts in single statement using CASE
UPDATE schema.account_balances
SET 
    daily_balances = CASE account_id
        WHEN 'ACC001' THEN JSON_FORMAT(JSON '{
            "balances": [
                {"day": 1, "balance": 1000.00, "transactions": []},
                {"day": 7, "balance": 1425.50, "transactions": [
                    {"type": "interest", "amount": 75.50, "description": "Weekly interest"}
                ]}
            ]
        }')
        WHEN 'ACC002' THEN JSON_FORMAT(JSON '{
            "balances": [
                {"day": 1, "balance": 2500.00, "transactions": []},
                {"day": 7, "balance": 2200.00, "transactions": [
                    {"type": "payment", "amount": -300.00, "description": "Rent"}
                ]}
            ]
        }')
    END,
    total_transactions = CASE account_id
        WHEN 'ACC001' THEN 1
        WHEN 'ACC002' THEN 1
    END,
    month_ending_balance = CASE account_id
        WHEN 'ACC001' THEN 1425.50
        WHEN 'ACC002' THEN 2200.00
    END
WHERE 
    account_id IN ('ACC001', 'ACC002')
    AND month_date = DATE '2024-01-01';

-- ----------------------------------------------------------------------------
-- QUERYING PATTERN 1: Extract Daily Timeline (Snowflake)
-- ----------------------------------------------------------------------------

-- Snowflake version using VARIANT
/*
SELECT 
    a.account_id,
    a.account_name,
    a.month_date,
    balance.value:day::INTEGER AS day_of_month,
    balance.value:balance::DECIMAL(18,2) AS balance,
    DATE_ADD('day', balance.value:day::INTEGER - 1, a.month_date) AS actual_date
FROM 
    schema.account_balances a,
    LATERAL FLATTEN(input => a.daily_balances:balances) balance
WHERE 
    a.month_date = DATE '2024-01-01'
ORDER BY 
    a.account_id, day_of_month;
*/

-- ----------------------------------------------------------------------------
-- QUERYING PATTERN 2: Extract Daily Timeline (Athena/Trino)
-- ----------------------------------------------------------------------------

SELECT 
    a.account_id,
    a.account_name,
    a.month_date,
    CAST(JSON_EXTRACT_SCALAR(day_item, '$.day') AS INTEGER) AS day_of_month,
    CAST(JSON_EXTRACT_SCALAR(day_item, '$.balance') AS DECIMAL(18,2)) AS balance,
    DATE_ADD('day', 
        CAST(JSON_EXTRACT_SCALAR(day_item, '$.day') AS INTEGER) - 1, 
        a.month_date
    ) AS actual_date
FROM 
    schema.account_balances a
CROSS JOIN 
    UNNEST(
        CAST(JSON_EXTRACT(JSON_PARSE(a.daily_balances), '$.balances') AS ARRAY(JSON))
    ) AS t(day_item)
WHERE 
    a.month_date = DATE '2024-01-01'
ORDER BY 
    a.account_id, day_of_month;

-- ----------------------------------------------------------------------------
-- QUERYING PATTERN 3: Extract All Transactions (Snowflake)
-- ----------------------------------------------------------------------------

-- Snowflake version
/*
SELECT 
    a.account_id,
    a.account_name,
    a.month_date,
    day_data.value:day::INTEGER AS day,
    txn.value:type::VARCHAR AS transaction_type,
    txn.value:amount::DECIMAL(18,2) AS amount,
    txn.value:description::VARCHAR AS description
FROM 
    schema.account_balances a,
    LATERAL FLATTEN(input => a.daily_balances:balances) day_data,
    LATERAL FLATTEN(input => day_data.value:transactions) txn
WHERE 
    a.account_id = 'ACC001'
    AND a.month_date = DATE '2024-01-01'
ORDER BY 
    day, amount DESC;
*/

-- ----------------------------------------------------------------------------
-- QUERYING PATTERN 4: Extract All Transactions (Athena/Trino)
-- ----------------------------------------------------------------------------

WITH extracted_days AS (
    SELECT 
        a.account_id,
        a.account_name,
        a.month_date,
        CAST(JSON_EXTRACT_SCALAR(day_item, '$.day') AS INTEGER) AS day,
        day_item
    FROM 
        schema.account_balances a
    CROSS JOIN 
        UNNEST(
            CAST(JSON_EXTRACT(JSON_PARSE(a.daily_balances), '$.balances') AS ARRAY(JSON))
        ) AS d(day_item)
    WHERE 
        a.account_id = 'ACC001'
        AND a.month_date = DATE '2024-01-01'
)
SELECT 
    ed.account_id,
    ed.account_name,
    ed.month_date,
    ed.day,
    JSON_EXTRACT_SCALAR(txn_item, '$.type') AS transaction_type,
    CAST(JSON_EXTRACT_SCALAR(txn_item, '$.amount') AS DECIMAL(18,2)) AS amount,
    JSON_EXTRACT_SCALAR(txn_item, '$.description') AS description
FROM 
    extracted_days ed
CROSS JOIN 
    UNNEST(
        CAST(JSON_EXTRACT(ed.day_item, '$.transactions') AS ARRAY(JSON))
    ) AS t(txn_item)
ORDER BY 
    ed.day, amount DESC;

-- ----------------------------------------------------------------------------
-- QUERYING PATTERN 5: Balance Changes Between Days
-- ----------------------------------------------------------------------------

WITH daily_balances AS (
    SELECT 
        a.account_id,
        a.account_name,
        a.month_date,
        CAST(JSON_EXTRACT_SCALAR(day_item, '$.day') AS INTEGER) AS day_of_month,
        CAST(JSON_EXTRACT_SCALAR(day_item, '$.balance') AS DECIMAL(18,2)) AS balance
    FROM 
        schema.account_balances a
    CROSS JOIN 
        UNNEST(
            CAST(JSON_EXTRACT(JSON_PARSE(a.daily_balances), '$.balances') AS ARRAY(JSON))
        ) AS t(day_item)
)
SELECT 
    account_id,
    account_name,
    month_date,
    day_of_month,
    balance AS current_balance,
    LAG(balance) OVER (
        PARTITION BY account_id, month_date 
        ORDER BY day_of_month
    ) AS previous_balance,
    balance - LAG(balance) OVER (
        PARTITION BY account_id, month_date 
        ORDER BY day_of_month
    ) AS balance_change
FROM 
    daily_balances
ORDER BY 
    account_id, month_date, day_of_month;

-- ----------------------------------------------------------------------------
-- QUERYING PATTERN 6: Transaction Summary by Type
-- ----------------------------------------------------------------------------

WITH extracted_transactions AS (
    SELECT 
        a.account_id,
        a.month_date,
        CAST(JSON_EXTRACT_SCALAR(day_item, '$.day') AS INTEGER) AS day,
        JSON_EXTRACT_SCALAR(txn_item, '$.type') AS transaction_type,
        CAST(JSON_EXTRACT_SCALAR(txn_item, '$.amount') AS DECIMAL(18,2)) AS amount
    FROM 
        schema.account_balances a
    CROSS JOIN 
        UNNEST(
            CAST(JSON_EXTRACT(JSON_PARSE(a.daily_balances), '$.balances') AS ARRAY(JSON))
        ) AS d(day_item)
    CROSS JOIN 
        UNNEST(
            CAST(JSON_EXTRACT(day_item, '$.transactions') AS ARRAY(JSON))
        ) AS t(txn_item)
)
SELECT 
    account_id,
    month_date,
    transaction_type,
    COUNT(*) AS transaction_count,
    SUM(amount) AS total_amount,
    AVG(amount) AS avg_amount,
    MIN(amount) AS min_amount,
    MAX(amount) AS max_amount
FROM 
    extracted_transactions
GROUP BY 
    account_id, month_date, transaction_type
ORDER BY 
    account_id, month_date, transaction_type;

-- ----------------------------------------------------------------------------
-- ADVANCED PATTERN: Nested JSON with Multiple Levels
-- ----------------------------------------------------------------------------

-- Example: Store product catalog with categories and subcategories
/*
{
    "product_id": "PROD001",
    "product_name": "Laptop",
    "categories": [
        {
            "category": "Electronics",
            "subcategories": [
                {
                    "name": "Computers",
                    "attributes": [
                        {"key": "brand", "value": "Dell"},
                        {"key": "screen_size", "value": "15 inch"}
                    ]
                }
            ]
        }
    ],
    "pricing_history": [
        {"date": "2024-01-01", "price": 999.99},
        {"date": "2024-01-15", "price": 899.99}
    ]
}
*/

-- Query nested JSON (Athena/Trino)
/*
WITH flattened AS (
    SELECT 
        product_id,
        product_name,
        cat_item,
        subcat_item
    FROM 
        schema.products
    CROSS JOIN 
        UNNEST(
            CAST(JSON_EXTRACT(JSON_PARSE(product_data), '$.categories') AS ARRAY(JSON))
        ) AS c(cat_item)
    CROSS JOIN 
        UNNEST(
            CAST(JSON_EXTRACT(cat_item, '$.subcategories') AS ARRAY(JSON))
        ) AS sc(subcat_item)
)
SELECT 
    product_id,
    product_name,
    JSON_EXTRACT_SCALAR(cat_item, '$.category') AS category,
    JSON_EXTRACT_SCALAR(subcat_item, '$.name') AS subcategory,
    JSON_EXTRACT_SCALAR(attr_item, '$.key') AS attribute_key,
    JSON_EXTRACT_SCALAR(attr_item, '$.value') AS attribute_value
FROM 
    flattened
CROSS JOIN 
    UNNEST(
        CAST(JSON_EXTRACT(subcat_item, '$.attributes') AS ARRAY(JSON))
    ) AS a(attr_item);
*/

-- ----------------------------------------------------------------------------
-- BEST PRACTICES
-- ----------------------------------------------------------------------------

/*
1. WHEN TO USE CUMULATIVE JSON DESIGN:
   - Many detail records per parent (e.g., daily data within months)
   - Atomic updates needed (all-or-nothing changes)
   - Reduce partition count and improve query locality
   - Trade query flexibility for storage efficiency

2. WHEN NOT TO USE:
   - Need to frequently query/filter on nested attributes
   - Very large JSON documents (>10MB per row)
   - Highly normalized access patterns
   - Frequent partial updates to nested data

3. JSON STRUCTURE GUIDELINES:
   - Keep JSON reasonably sized (< 1-5MB per row)
   - Use consistent structure across rows
   - Include version/schema info if evolving
   - Consider compression for large JSON

4. PERFORMANCE TIPS:
   - Use summary columns for common aggregations
   - Index on parent-level columns
   - Cache parsed JSON in views if queried frequently
   - Consider materialized views for common JSON queries

5. MAINTENANCE:
   - Document JSON schema clearly
   - Version your JSON structure
   - Test with full month of data before production
   - Monitor JSON document sizes
   - Plan for schema evolution

6. PLATFORM DIFFERENCES:
   - Snowflake: Native VARIANT type, better performance
   - Trino: VARCHAR with JSON functions, more verbose
   - Both support similar operations, syntax differs
   - Test JSON operations on target platform

7. ALTERNATIVE APPROACHES:
   - Separate detail table with partition alignment
   - Array columns for simple repeated values
   - Nested struct types (Iceberg, BigQuery)
   - Combination: JSON for unstructured, columns for structured
*/
