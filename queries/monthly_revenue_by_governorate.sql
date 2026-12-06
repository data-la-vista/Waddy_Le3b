SELECT DATE_FORMAT(p.transaction_time, '%Y-%m') AS month,
       g.name AS governorate,
       COUNT(*) AS paid_bookings,
       SUM(p.price_paid) AS revenue
FROM payments p
JOIN matches m ON m.match_id = p.match_id
JOIN stadiums s ON s.stadium_id = m.stadium_id
JOIN governorates g ON g.governorate_id = s.governorate_id
WHERE p.status = 'completed'
      AND p.match_id IS NOT NULL
GROUP BY month, g.governorate_id, g.name
ORDER BY month, revenue DESC;