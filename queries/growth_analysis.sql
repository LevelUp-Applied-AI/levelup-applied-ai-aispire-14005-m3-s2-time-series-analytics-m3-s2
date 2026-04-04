-- clculate monthly totals for revenue and orders
WITH monthly_data AS (
    SELECT 
        DATE_TRUNC('month', order_date) as month,
        SUM(unit_price * quantity) as revenue,
        COUNT(DISTINCT orders.order_id) as order_count
    FROM orders
    JOIN order_items ON orders.order_id = order_items.order_id
    GROUP BY 1
),
-- get previous values using LAG
growth_data AS (
    SELECT 
        month,
        revenue,
        order_count,
        LAG(revenue) OVER (ORDER BY month) as last_month_revenue,
        LAG(order_count) OVER (ORDER BY month) as last_month_orders,
        LAG(revenue, 3) OVER (ORDER BY month) as last_quarter_revenue
    FROM monthly_data
)
-- Sfinal result with basic growth formulas
SELECT 
    month,
    revenue,
    -- Added ::numeric here to ensure decimals are calculated correctly
    ROUND(((revenue - last_month_revenue)::numeric / last_month_revenue) * 100, 2) as revenue_growth_pct,
    -- Added ::numeric here to fix the 0.00 issue you had
    ROUND(((order_count - last_month_orders)::numeric / last_month_orders) * 100, 2) as order_growth_pct,
    ROUND(((revenue - last_quarter_revenue)::numeric / last_quarter_revenue) * 100, 2) as quarter_growth_pct,
    -- why Average spent per order
    ROUND((revenue::numeric / order_count), 2) as avg_order_value
FROM growth_data
ORDER BY month;