create database clinic_management_system;
use clinic_management_system;
CREATE TABLE clinics (
  cid VARCHAR(50) PRIMARY KEY,
  clinic_name VARCHAR(100),
  city VARCHAR(100),
  state VARCHAR(100),
  country VARCHAR(100)
);
CREATE TABLE customer (
  uid VARCHAR(50) PRIMARY KEY,
  name VARCHAR(100),
  mobile VARCHAR(20)
);
CREATE TABLE clinic_sales (
  oid VARCHAR(50) PRIMARY KEY,
  uid VARCHAR(50),
  cid VARCHAR(50),
  amount DECIMAL(10,2),
  datetime DATETIME,
  sales_channel VARCHAR(50),
  FOREIGN KEY (uid) REFERENCES customer(uid),
  FOREIGN KEY (cid) REFERENCES clinics(cid)
);
CREATE TABLE expenses (
  eid VARCHAR(50) PRIMARY KEY,
  cid VARCHAR(50),
  description TEXT,
  amount DECIMAL(10,2),
  datetime DATETIME,
  FOREIGN KEY (cid) REFERENCES clinics(cid)
);
INSERT INTO clinics (cid, clinic_name, city, state, country) VALUES
('cnc-0100001', 'XYZ Clinic', 'lorem', 'ipsum', 'dolor'),
('cnc-0100002', 'Sunrise Health Center', 'Mumbai', 'Maharashtra', 'India'),
('cnc-0100003', 'HealWell Clinic', 'Delhi', 'Delhi', 'India'),
('cnc-0100004', 'CarePlus Clinic', 'Bangalore', 'Karnataka', 'India'),
('cnc-0100005', 'MediPoint Clinic', 'Hyderabad', 'Telangana', 'India');
INSERT INTO customer (uid, name, mobile) VALUES
('bk-09f3e-95hj', 'Jon Doe', '97XXXXXXXX'),
('bk-09f3e-95ab', 'Alice Johnson', '98XXXXXXXX'),
('bk-09f3e-95cd', 'Rahul Singh', '99XXXXXXXX'),
('bk-09f3e-95ef', 'Priya Sharma', '96XXXXXXXX'),
('bk-09f3e-95gh', 'David Miller', '95XXXXXXXX');
INSERT INTO clinic_sales (oid, uid, cid, amount, datetime, sales_channel) VALUES
('ord-00100-00100', 'bk-09f3e-95hj', 'cnc-0100001', 24999, '2021-09-23 12:03:22', 'sodat'),

('ord-00100-00101', 'bk-09f3e-95ab', 'cnc-0100002', 18000, '2021-11-11 14:20:10', 'online'),
('ord-00100-00102', 'bk-09f3e-95cd', 'cnc-0100003', 30000, '2021-10-05 10:12:50', 'walk-in'),
('ord-00100-00103', 'bk-09f3e-95ef', 'cnc-0100004', 12000, '2021-09-18 16:45:35', 'online'),
('ord-00100-00104', 'bk-09f3e-95gh', 'cnc-0100005', 22000, '2021-12-21 09:33:12', 'sodat');
INSERT INTO expenses (eid, cid, description, amount, datetime) VALUES
('exp-0100-00100', 'cnc-0100001', 'first-aid supplies', 557, '2021-09-23 07:36:48'),

('exp-0100-00101', 'cnc-0100002', 'medical equipment repair', 1200, '2021-11-10 11:20:30'),
('exp-0100-00102', 'cnc-0100003', 'electricity bill', 800, '2021-10-03 09:11:10'),
('exp-0100-00103', 'cnc-0100004', 'staff training workshop', 1500, '2021-09-17 14:50:00'),
('exp-0100-00104', 'cnc-0100005', 'sanitizer purchase', 450, '2021-12-19 08:20:45');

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




