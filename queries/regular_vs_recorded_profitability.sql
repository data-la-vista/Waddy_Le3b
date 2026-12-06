WITH per_match AS (
    SELECT m.match_id,
           m.match_type,
           COALESCE(SUM(b.amount_paid),0) AS revenue,
           m.rental_cost + r.fee_per_match AS cost
    FROM matches m
    JOIN referees r ON r.referee_id = m.referee_id
    JOIN booking_match b ON b.match_id = m.match_id AND b.payment_status = 'paid'
    WHERE m.status = 'completed'
    GROUP BY m.match_id
)
SELECT match_type,
       COUNT(*) AS matches_played,
       SUM(revenue) AS total_revenue,
       SUM(cost) AS total_cost,
       SUM(revenue-cost) AS total_profit,
       ROUND(AVG(revenue-cost),2) AS avg_profit_per_match
FROM per_match
GROUP BY match_type;