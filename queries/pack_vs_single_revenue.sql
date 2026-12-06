SELECT DATE_FORMAT(transaction_time, '%Y-%m') as month,
       SUM(Case when match_id is not null then price_paid else 0 END) as single_revenue,
       SUM(CASE when user_pack_id is not null then price_paid else 0 END) as pack_revenue,
       SUM(price_paid) as total_price,
       ROUND(100*  SUM(Case when match_id is not null then price_paid else 0 END) / SUM(price_paid),2) as single_pct,
       ROUND(100* SUM(CASE when user_pack_id is not null then price_paid else 0 END)/ SUM(price_paid) ,2) as pack_pct
From payments
Where status='completed'
GROUP BY month