SELECT
    o.offer_id,
    o.name AS offer_name,
    o.discount_percent,
    o.bonus_matches,
    COUNT(pay.payment_id) AS packs_sold,
    COALESCE(SUM(pay.price_paid), 0.00) AS total_discounted_revenue,
    COALESCE(
            SUM(CASE WHEN pay.payment_id IS NOT NULL THEN pk.base_price - pay.price_paid ELSE 0 END),
            0.00
    ) AS total_discount_given
FROM offers o
         LEFT JOIN user_packs up ON o.offer_id = up.offer_id
         LEFT JOIN packs pk ON up.pack_id = pk.pack_id
         LEFT JOIN payments pay
                   ON up.user_pack_id = pay.user_pack_id
                       AND pay.status = 'completed'
GROUP BY o.offer_id, o.name, o.discount_percent, o.bonus_matches
ORDER BY total_discounted_revenue DESC;