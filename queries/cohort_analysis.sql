
WITH first_purchases AS (
    -- Identify the first purchase date for each customer
    SELECT 
        customer_id, 
        order_date AS first_purchase_date,
        DATE_TRUNC('month', order_date) AS cohort_month
    FROM (
        SELECT 
            customer_id, 
            order_date,
            ROW_NUMBER() OVER (PARTITION BY customer_id ORDER BY order_date ASC) as rn
        FROM orders
    ) t
    WHERE rn = 1
),
retention_data AS (
    -- Join all orders back to their cohort to see repeat behavior
    SELECT 
        f.customer_id,
        f.cohort_month,
        o.order_date,
        (o.order_date - f.first_purchase_date) AS days_since_first
    FROM first_purchases f
    JOIN orders o ON f.customer_id = o.customer_id
)
SELECT 
    cohort_month,
    COUNT(DISTINCT customer_id) AS cohort_size,
    ROUND(COUNT(DISTINCT CASE WHEN days_since_first > 0 AND days_since_first <= 30 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 2) AS pct_retention_30d,
    ROUND(COUNT(DISTINCT CASE WHEN days_since_first > 30 AND days_since_first <= 60 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 2) AS pct_retention_60d,
    ROUND(COUNT(DISTINCT CASE WHEN days_since_first > 60 AND days_since_first <= 90 THEN customer_id END) * 100.0 / COUNT(DISTINCT customer_id), 2) AS pct_retention_90d
FROM retention_data
GROUP BY cohort_month
ORDER BY cohort_month;
