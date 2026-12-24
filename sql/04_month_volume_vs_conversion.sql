-- Were the busiest months also the best converting ones?
WITH monthly AS (
    SELECT month, COUNT(*) AS customers, AVG(converted) AS rate
    FROM customers GROUP BY month
)
SELECT month, customers,
       ROUND(100.0 * customers / SUM(customers) OVER (), 1)  AS share_of_customers_pct,
       ROUND(100.0 * rate, 2)                                AS conversion_pct,
       RANK() OVER (ORDER BY customers DESC)                 AS volume_rank,
       RANK() OVER (ORDER BY rate DESC)                      AS conversion_rank
FROM monthly
ORDER BY volume_rank;
