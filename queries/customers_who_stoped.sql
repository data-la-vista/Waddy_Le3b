WITH churned_users AS (
    SELECT
        u.user_id,
        u.name,
        u.phone,
        MAX(b.booked_at) AS last_booking_date
    FROM users u
             JOIN booking_match b ON u.user_id = b.user_id
    WHERE u.role = 'player'
      AND b.payment_status <> 'refunded'
    GROUP BY u.user_id, u.name, u.phone
    HAVING SUM(CASE WHEN b.booked_at >= '2026-09-01' AND b.booked_at < '2026-11-01' THEN 1 ELSE 0 END) > 0
       AND SUM(CASE WHEN b.booked_at >= '2026-11-01' AND b.booked_at < '2027-01-01' THEN 1 ELSE 0 END) = 0
),
     lifetime_spend AS (
         SELECT
             user_id,
             SUM(price_paid) AS total_lifetime_spend
         FROM payments
         WHERE status = 'completed'
         GROUP BY user_id
     )
SELECT
    c.user_id,
    c.name,
    c.phone,
    c.last_booking_date,
    COALESCE(l.total_lifetime_spend, 0.00) AS total_lifetime_spend
FROM churned_users c
         LEFT JOIN lifetime_spend l ON c.user_id = l.user_id
ORDER BY total_lifetime_spend DESC;