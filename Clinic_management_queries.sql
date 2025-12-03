
SELECT sales_channel, SUM(amount) AS revenue
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY sales_channel;
SELECT uid, SUM(amount) AS total_value
FROM clinic_sales
WHERE YEAR(datetime) = 2021
GROUP BY uid
ORDER BY total_value DESC
LIMIT 10;
WITH r AS (
  SELECT MONTH(datetime) AS month, SUM(amount) AS revenue
  FROM clinic_sales
  WHERE YEAR(datetime) = 2021
  GROUP BY month
),
e AS (
  SELECT MONTH(datetime) AS month, SUM(amount) AS expense
  FROM expenses
  WHERE YEAR(datetime) = 2021
  GROUP BY month
)
SELECT r.month,
       r.revenue,
       e.expense,
       (r.revenue - e.expense) AS profit,
       CASE WHEN r.revenue > e.expense THEN 'Profitable'
            ELSE 'Not Profitable' END AS status
FROM r
LEFT JOIN e ON r.month = e.month;
WITH profit AS (
  SELECT c.city, s.cid,
         SUM(s.amount) - IFNULL(SUM(e.amount),0) AS profit
  FROM clinics c
  LEFT JOIN clinic_sales s ON c.cid = s.cid
  LEFT JOIN expenses e ON c.cid = e.cid
  WHERE MONTH(s.datetime) = 9 AND YEAR(s.datetime) = 2021
  GROUP BY c.city, s.cid
),
ranked AS (
  SELECT *, 
         RANK() OVER (PARTITION BY city ORDER BY profit DESC) AS rn
  FROM profit
)
SELECT city, cid, profit
FROM ranked
WHERE rn = 1;
WITH profit AS (
  SELECT c.state, s.cid,
         SUM(s.amount) - IFNULL(SUM(e.amount),0) AS profit
  FROM clinics c
  LEFT JOIN clinic_sales s ON c.cid = s.cid
  LEFT JOIN expenses e ON c.cid = e.cid
  WHERE MONTH(s.datetime) = 9 AND YEAR(s.datetime) = 2021
  GROUP BY c.state, s.cid
),
ranked AS (
  SELECT *,
         RANK() OVER (PARTITION BY state ORDER BY profit ASC) AS rn
  FROM profit
)
SELECT state, cid, profit
FROM ranked
WHERE rn = 2;
