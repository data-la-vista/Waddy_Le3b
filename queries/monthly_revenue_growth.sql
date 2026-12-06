WITH monthly AS (
    SELECT DATE_FORMAT(transaction_time, '%Y-%m') AS month,
           SUM(price_paid) AS revenue
    FROM payments
    WHERE status = 'completed'
    GROUP BY month
)
SELECT month,
       revenue,
       LAG(revenue) OVER (ORDER BY month) AS prev_month_revenue,
       ROUND(100 * (revenue - LAG(revenue) OVER (ORDER BY month))
             / NULLIF(LAG(revenue) OVER (ORDER BY month), 0),2) AS growth_pct
FROM monthly
ORDER BY month;