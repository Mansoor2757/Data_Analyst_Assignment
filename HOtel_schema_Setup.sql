create database hotel_management;
use hotel_management;
-- user table
CREATE TABLE users (
    user_id VARCHAR(50) PRIMARY KEY,
    name VARCHAR(100),
    phone_number VARCHAR(20),
    mail_id VARCHAR(100),
    billing_address TEXT
);
-- booking table
CREATE TABLE bookings (
    booking_id VARCHAR(50) PRIMARY KEY,
    booking_date DATETIME,
    room_no VARCHAR(50),
    user_id VARCHAR(50),
    FOREIGN KEY (user_id) REFERENCES users(user_id)
);
-- items table
CREATE TABLE items (
    item_id VARCHAR(50) PRIMARY KEY,
    item_name VARCHAR(100),
    item_rate DECIMAL(10,2)
);
-- booking_commercials
CREATE TABLE booking_commercials (
    id VARCHAR(50) PRIMARY KEY,
    booking_id VARCHAR(50),
    bill_id VARCHAR(50),
    bill_date DATETIME,
    item_id VARCHAR(50),
    item_quantity DECIMAL(10,2),
    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (item_id) REFERENCES items(item_id)
);
INSERT INTO users VALUES
('21wrcxuy-67erfn', 'John Doe', '97XXXXXXXX', 'john.doe@example.com', 'XX Street Y'),
('98cxk9-99dfg9', 'Amit Shah', '98XXXXXXXX', 'amit@gmail.com', 'Hyderabad');

INSERT INTO items VALUES
('itm-a9e8-q8fu', 'Tawa Paratha', 18),
('itm-a07vh-aer8', 'Mix Veg', 89),
('itm-w978-23u4', 'Dal Fry', 150);

INSERT INTO bookings VALUES
('bk-09f3e-95hj', '2021-09-23 07:36:48', 'rm-bhf9-aerjn', '21wrcxuy-67erfn'),
('bk-x8d2-11ks', '2021-11-10 10:05:14', 'rm-xy88-lo9s', '98cxk9-99dfg9');

INSERT INTO booking_commercials VALUES
('q34r-3q4o8-q34u', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a9e8-q8fu', 3),
('q3o4-ahf32-o2u4', 'bk-09f3e-95hj', 'bl-0a87y-q340', '2021-09-23 12:03:22', 'itm-a07vh-aer8', 1),
('134lr-oyfo8-3qk4', 'bk-x8d2-11ks', 'bl-11aaa-998s', '2021-11-10 13:00:12', 'itm-w978-23u4', 2);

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



