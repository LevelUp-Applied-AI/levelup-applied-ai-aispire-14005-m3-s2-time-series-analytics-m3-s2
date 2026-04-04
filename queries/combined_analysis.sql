--  get monthly revenue
WITH monthly_data AS (
    SELECT 
        DATE_TRUNC('month', order_date) as month,
        SUM(unit_price * quantity) as revenue
    FROM orders
    JOIN order_items ON orders.order_id = order_items.order_id
    GROUP BY 1
),
--  combine LAG and SUM OVER
combined_metrics_data AS (
    SELECT 
        month,
        revenue,
        -- using LAG to get last month revenue (for growth rate)
        LAG(revenue) OVER (ORDER BY month) as prev_month_revenue,
        -- using SUM OVER to get running total (cumulative revenue)
        SUM(revenue) OVER (ORDER BY month) as running_total_revenue
    FROM monthly_data
)
--  final results with combined lenses
SELECT 
    month,
    revenue,
    -- calculate growth rate using LAG result
    ROUND(((revenue - prev_month_revenue)::numeric / prev_month_revenue) * 100, 2) as mom_growth_pct,
    -- cumulative revenue to see total business growth
    ROUND(running_total_revenue::numeric, 2) as running_total,
    --  % of the running total is this month
    ROUND((revenue::numeric / running_total_revenue) * 100, 2) as month_contribution_pct
FROM combined_metrics_data
ORDER BY month;