WITH match_revenue AS (
    SELECT match_id, SUM(price_paid) AS revenue
    FROM payments
    WHERE status = 'completed' AND match_id IS NOT NULL
    GROUP BY match_id
)

SELECT s.stadium_id,
       s.name,
       g.name,
       SUM(case when status='cancelled' then 1 else 0 end) as total_cancelled_matches,
       SUM(case when status='completed' or status='scheduled' then 1 else 0 end) as total_sceduled_completed,
       COALESCE(SUM(mr.revenue), 0.00) as total_completed_revenue
From stadiums s
Join governorates g on s.governorate_id = g.governorate_id
LEFT JOIN matches m on m.stadium_id=s.stadium_id
Left join match_revenue mr on mr.match_id=m.match_id
GROUP BY s.stadium_id, s.name, g.name
ORDER BY total_completed_revenue DESC;