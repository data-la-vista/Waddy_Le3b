SELECT u.name AS referee,
       r.fee_per_match,
       COUNT(m.match_id) AS completed_matches,
       COUNT(m.match_id) * r.fee_per_match AS total_fees_earned
FROM referees r
JOIN users u ON u.user_id = r.referee_id
JOIN matches m ON m.referee_id = r.referee_id AND m.status = 'completed'
GROUP BY r.referee_id, u.name, r.fee_per_match
ORDER BY total_fees_earned DESC;