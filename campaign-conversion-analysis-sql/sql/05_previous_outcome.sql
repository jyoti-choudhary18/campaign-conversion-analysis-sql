-- How do past customers respond compared with people never contacted before?
SELECT CASE WHEN pdays = -1 THEN 'never contacted' ELSE 'previous: ' || poutcome END AS history,
       COUNT(*)                                              AS customers,
       ROUND(100.0 * AVG(converted), 2)                      AS conversion_pct,
       ROUND(100.0 * SUM(converted) / SUM(SUM(converted)) OVER (), 1) AS share_of_subscriptions_pct
FROM customers
WHERE NOT (pdays <> -1 AND poutcome = 'unknown')  -- 5 customers with no recorded outcome
GROUP BY history
ORDER BY conversion_pct DESC;
