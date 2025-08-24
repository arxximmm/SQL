# 1
SELECT c.*, agg.avg_check, agg.avg_monthly_sum, agg.total_transactions
FROM customers c
JOIN (
    SELECT
        t.ID_client,
        AVG(t.Sum_payment) AS avg_check,
        SUM(t.Sum_payment)/12 AS avg_monthly_sum,
        COUNT(*) AS total_transactions
    FROM transactions t
    WHERE t.date_new BETWEEN '2015-06-01' AND '2016-05-31'
    GROUP BY t.ID_client
    HAVING COUNT(DISTINCT DATE_FORMAT(t.date_new, '%Y-%m')) = 12
) agg
ON c.ID_client = agg.ID_client;

# 2
# a)
SELECT DATE_FORMAT(date_new, '%Y-%m') AS month_year, AVG(Sum_payment) AS avg_check
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY month_year
ORDER BY month_year;

#b)
SELECT DATE_FORMAT(date_new, '%Y-%m') AS month_year, COUNT(*) AS total_operations
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY month_year
ORDER BY month_year;

#c)
SELECT DATE_FORMAT(date_new, '%Y-%m') AS month_year, COUNT(DISTINCT ID_client) AS unique_clients
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY month_year
ORDER BY month_year;

#d)
SELECT DATE_FORMAT(date_new, '%Y-%m') AS month_year, COUNT(*) AS total_operations, ROUND(COUNT(*) * 100.0 / (SELECT COUNT(*) 
FROM transactions 
WHERE date_new BETWEEN '2015-06-01' AND '2016-05-31'), 2) AS operations_share_pct,
    SUM(Sum_payment) AS total_sum,
    ROUND(SUM(Sum_payment) * 100.0 / (SELECT SUM(Sum_payment) 
                                      FROM transactions 
                                      WHERE date_new BETWEEN '2015-06-01' AND '2016-05-31'), 2) AS sum_share_pct
FROM transactions
WHERE date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY month_year
ORDER BY month_year;

#e)
SELECT DATE_FORMAT(t.date_new, '%Y-%m') AS month_year, c.Gender, 
COUNT(*) AS operations_count, ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')), 2) AS operations_share_pct, 
SUM(t.Sum_payment) AS total_spent, ROUND(SUM(t.Sum_payment) * 100.0 / SUM(SUM(t.Sum_payment)) OVER (PARTITION BY DATE_FORMAT(t.date_new, '%Y-%m')), 2) AS spending_share_pct
FROM transactions t
JOIN customers c ON t.ID_client = c.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY month_year, c.Gender
ORDER BY month_year, c.Gender;

# 3 
SELECT 
    CASE 
        WHEN c.Age IS NULL THEN 'Unknown'
        ELSE CONCAT(FLOOR(c.Age/10)*10, '-', FLOOR(c.Age/10)*10 + 9)
    END AS age_group,
    SUM(t.Sum_payment) AS total_sum,
    COUNT(*) AS total_operations
FROM transactions t
JOIN customers c ON t.ID_client = c.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY age_group
ORDER BY age_group;

SELECT 
    CASE 
        WHEN c.Age IS NULL THEN 'Unknown'
        ELSE CONCAT(FLOOR(c.Age/10)*10, '-', FLOOR(c.Age/10)*10 + 9)
    END AS age_group,
    QUARTER(t.date_new) AS quarter,
    ROUND(AVG(t.Sum_payment), 2) AS avg_check,
    COUNT(*) AS operations_count,
    ROUND(COUNT(*) * 100.0 / SUM(COUNT(*)) OVER (PARTITION BY QUARTER(t.date_new)), 2) AS operations_pct,
    ROUND(SUM(t.Sum_payment) * 100.0 / SUM(SUM(t.Sum_payment)) OVER (PARTITION BY QUARTER(t.date_new)), 2) AS spending_pct
FROM transactions t
JOIN customers c ON t.ID_client = c.ID_client
WHERE t.date_new BETWEEN '2015-06-01' AND '2016-05-31'
GROUP BY age_group, quarter
ORDER BY quarter, age_group;