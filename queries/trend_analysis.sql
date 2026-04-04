-- calculate daily totals for revenue and orders
WITH daily_data AS (
    SELECT 
        DATE_TRUNC('day', order_date) as day,
        SUM(unit_price * quantity) as revenue,
        COUNT(DISTINCT orders.order_id) as order_count
    FROM orders
    JOIN order_items ON orders.order_id = order_items.order_id
    GROUP BY 1
),
-- apply moving averages using window frames
trend_data AS (
    SELECT 
        day,
        revenue,
        order_count,
        -- 7-day revenue average 
        AVG(revenue) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as moving_avg_rev_7d,
        -- 30-day revenue average 
        AVG(revenue) OVER (ORDER BY day ROWS BETWEEN 29 PRECEDING AND CURRENT ROW) as moving_avg_rev_30d,
        -- 7-day order count average
        AVG(order_count) OVER (ORDER BY day ROWS BETWEEN 6 PRECEDING AND CURRENT ROW) as moving_avg_orders_7d
    FROM daily_data
)
-- final result with smoothed trends
SELECT 
    day,
    revenue,
    ROUND(moving_avg_rev_7d::numeric, 2) as moving_avg_rev_7d,
    ROUND(moving_avg_rev_30d::numeric, 2) as moving_avg_rev_30d,
    ROUND(moving_avg_orders_7d::numeric, 2) as moving_avg_orders_7d
FROM trend_data
ORDER BY day;