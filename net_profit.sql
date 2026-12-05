WITH match_revenue AS (
    Select
        match_id,
        SUM(price_paid) AS direct_revenue
    FROM payments
    WHERE status = 'completed'
      AND match_id IS NOT NULL
    GROUP BY match_id
)
Select
     m.match_id,
     m.description,
     m.match_type,
     m.start_time,
     COALESCE(mr.direct_revenue, 0.00) AS total_revenue,
     (m.rental_cost + r.fee_per_match) AS total_cost,
     (COALESCE(mr.direct_revenue, 0.00) - (m.rental_cost + r.fee_per_match)) AS net_profit,
     ROUND(
             100.0 * (COALESCE(mr.direct_revenue, 0.00) - (m.rental_cost + r.fee_per_match))
                 / NULLIF(COALESCE(mr.direct_revenue, 0.00), 0),
             2
     ) AS gross_margin_pct
FROM matches m
         JOIN referees r ON m.referee_id = r.referee_id
         LEFT JOIN match_revenue mr ON m.match_id = mr.match_id
WHERE m.status = 'completed'
ORDER BY net_profit DESC;