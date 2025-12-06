-- ----------------------------------------------------------------------------
-- PATTERN 1: Churn Analysis with Running Totals
-- ----------------------------------------------------------------------------
-- Use Case: Track daily inflow, outflow, and net changes with running totals

WITH daily_metrics AS (
    SELECT
        DATE_TRUNC('day', created_datetime) AS day,
        
        -- New cases/customers/items
        COUNT(CASE 
            WHEN created_datetime >= CURRENT_DATE - INTERVAL '1' DAY 
            THEN case_id 
        END) AS new_items,
        
        -- Closed/churned items
        COUNT(CASE 
            WHEN status IN ('Resolved', 'Closed', 'Completed', 'Cancelled') 
            THEN case_id 
        END) AS closed_items,
        
        -- Active/in-progress items
        COUNT(CASE 
            WHEN created_datetime < CURRENT_DATE - INTERVAL '1' DAY
                AND status NOT IN ('Resolved', 'Closed', 'Completed', 'Cancelled')
            THEN case_id 
        END) AS active_items
    FROM 
        your_schema.events_table
    WHERE 
        created_datetime >= CURRENT_DATE - INTERVAL '90' DAY
    GROUP BY 
        DATE_TRUNC('day', created_datetime)
),
net_changes AS (
    SELECT
        day,
        new_items,
        closed_items,
        active_items,
        new_items - closed_items AS net_change
    FROM 
        daily_metrics
),
running_totals AS (
    SELECT
        day,
        new_items,
        closed_items,
        active_items,
        net_change,
        SUM(net_change) OVER (ORDER BY day) AS cumulative_total,
        AVG(net_change) OVER (
            ORDER BY day 
            ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
        ) AS moving_avg_7day
    FROM 
        net_changes
)
SELECT
    day,
    new_items,
    closed_items,
    active_items,
    net_change,
    cumulative_total,
    moving_avg_7day,
    LAG(cumulative_total, 1, 0) OVER (ORDER BY day) AS previous_total,
    cumulative_total - LAG(cumulative_total, 1, 0) OVER (ORDER BY day) AS daily_delta,
    CASE 
        WHEN net_change > 0 THEN 'Growth'
        WHEN net_change < 0 THEN 'Decline'
        ELSE 'Stable'
    END AS trend,
    -- Churn rate calculation
    CASE 
        WHEN LAG(cumulative_total, 1, 0) OVER (ORDER BY day) > 0
        THEN CAST(closed_items AS DOUBLE) / 
             LAG(cumulative_total, 1, 0) OVER (ORDER BY day) * 100
        ELSE 0
    END AS churn_rate_pct
FROM 
    running_totals
ORDER BY 
    day DESC;