-- How well did the campaign convert, and how many calls did each subscription take?
SELECT COUNT(*)                                          AS customers,
       SUM(converted)                                    AS subscriptions,
       ROUND(100.0 * AVG(converted), 2)                  AS conversion_pct,
       SUM(calls)                                        AS total_calls,
       ROUND(1.0 * SUM(calls) / SUM(converted), 1)       AS calls_per_subscription
FROM customers;
