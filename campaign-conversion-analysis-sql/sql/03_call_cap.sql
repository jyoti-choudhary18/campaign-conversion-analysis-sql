-- If calling had stopped after 3, 5 or 8 attempts: calls saved vs subscriptions lost.
WITH caps(cap) AS (VALUES (3), (5), (8))
SELECT cap                                                              AS max_calls,
       SUM(MAX(calls - cap, 0))                                         AS calls_saved,
       ROUND(100.0 * SUM(MAX(calls - cap, 0)) / SUM(calls), 1)          AS calls_saved_pct,
       SUM(calls > cap AND converted = 1)                               AS subscriptions_lost,
       ROUND(100.0 * SUM(calls > cap AND converted = 1)
             / SUM(converted), 1)                                       AS subscriptions_lost_pct
FROM caps CROSS JOIN customers
GROUP BY cap
ORDER BY cap;
