-- Best job x balance segments among customers NOT contacted before (cold leads).
-- Segments under 300 customers are dropped because their rates are unreliable.
WITH cold AS (
    SELECT job, converted, NTILE(4) OVER (ORDER BY balance) AS balance_quartile
    FROM customers WHERE pdays = -1
),
segments AS (
    SELECT job, balance_quartile, COUNT(*) AS customers, AVG(converted) AS rate
    FROM cold GROUP BY job, balance_quartile HAVING COUNT(*) >= 300
)
SELECT RANK() OVER (ORDER BY rate DESC)                      AS segment_rank,
       job, balance_quartile, customers,
       ROUND(100.0 * rate, 2)                                AS conversion_pct,
       ROUND(rate / (SELECT AVG(converted) FROM cold), 2)    AS lift_vs_cold_average
FROM segments
ORDER BY segment_rank
LIMIT 10;
