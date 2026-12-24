-- Do repeat calls keep paying off?
-- A customer with n calls "reached" attempts 1..n. A subscription is credited to the last attempt.
WITH RECURSIVE attempts(attempt) AS (
    SELECT 1 UNION ALL SELECT attempt + 1 FROM attempts WHERE attempt < 10
)
SELECT a.attempt,
       COUNT(*)                                                         AS calls_made,
       SUM(c.calls = a.attempt AND c.converted = 1)                     AS subscriptions,
       ROUND(100.0 * SUM(c.calls = a.attempt AND c.converted = 1)
             / COUNT(*), 2)                                             AS success_per_100_calls
FROM attempts a
JOIN customers c ON c.calls >= a.attempt
GROUP BY a.attempt
ORDER BY a.attempt;
