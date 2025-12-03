SELECT u.user_id, b.room_no
FROM users u
JOIN bookings b ON u.user_id = b.user_id
WHERE b.booking_date = (
   SELECT MAX(booking_date) 
   FROM bookings b2 WHERE b2.user_id = u.user_id
);
SELECT bc.booking_id,
       SUM(bc.item_quantity * i.item_rate) AS total_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 11
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.booking_id;
SELECT bc.bill_id,
       SUM(bc.item_quantity * i.item_rate) AS bill_amount
FROM booking_commercials bc
JOIN items i ON bc.item_id = i.item_id
WHERE MONTH(bc.bill_date) = 10
  AND YEAR(bc.bill_date) = 2021
GROUP BY bc.bill_id
HAVING bill_amount > 1000;
WITH monthly_orders AS (
  SELECT 
      MONTH(bc.bill_date) AS month,
      bc.item_id,
      SUM(bc.item_quantity) AS total_qty
  FROM booking_commercials bc
  WHERE YEAR(bc.bill_date) = 2021
  GROUP BY month, bc.item_id
),
ranked AS (
  SELECT *,
     RANK() OVER (PARTITION BY month ORDER BY total_qty DESC) AS rnk_desc,
     RANK() OVER (PARTITION BY month ORDER BY total_qty ASC) AS rnk_asc
  FROM monthly_orders
)
SELECT month, item_id,
       CASE 
          WHEN rnk_desc = 1 THEN 'Most Ordered'
          WHEN rnk_asc = 1 THEN 'Least Ordered'
       END AS status
FROM ranked
WHERE rnk_desc = 1 OR rnk_asc = 1;
WITH bills AS (
    SELECT bill_id,
           MONTH(bill_date) AS month,
           SUM(item_quantity * item_rate) AS amount
    FROM booking_commercials bc
    JOIN items i ON bc.item_id = i.item_id
    GROUP BY bill_id, month
),
ranked AS (
    SELECT *,
    DENSE_RANK() OVER (PARTITION BY month ORDER BY amount DESC) AS bill_rank
    FROM bills
)
SELECT month, bill_id, amount
FROM ranked
WHERE bill_rank = 2;
