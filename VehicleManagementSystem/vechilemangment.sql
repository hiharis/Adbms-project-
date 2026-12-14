CREATE DATABASE VehicleManagementSystem;
GO
USE VehicleManagementSystem;
GO
CREATE TABLE USER_ACCOUNT (
  UserID INT IDENTITY PRIMARY KEY, Username NVARCHAR(50) UNIQUE NOT NULL,
  FullName NVARCHAR(100) NOT NULL,
  Role NVARCHAR(20) NOT NULL CHECK (Role IN ('Admin','Mechanic','Cashier','Manager')));
CREATE TABLE CUSTOMER (
  CustomerID INT IDENTITY PRIMARY KEY, FirstName NVARCHAR(50) NOT NULL,
  LastName NVARCHAR(50) NOT NULL, Email NVARCHAR(100) UNIQUE NOT NULL,
  City NVARCHAR(50), IsActive BIT DEFAULT 1);
CREATE TABLE CUSTOMER_PHONE (
  PhoneID INT IDENTITY PRIMARY KEY,
  CustomerID INT NOT NULL REFERENCES CUSTOMER(CustomerID),
  PhoneNumber NVARCHAR(20) UNIQUE NOT NULL, IsPrimary BIT DEFAULT 0);
CREATE TABLE VEHICLE (
  VehicleID INT IDENTITY PRIMARY KEY,
  CustomerID INT NOT NULL REFERENCES CUSTOMER(CustomerID),
  PlateNumber NVARCHAR(15) UNIQUE NOT NULL, Make NVARCHAR(40), Model NVARCHAR(40),
  ManufactureYear INT,
  VehicleType NVARCHAR(10) CHECK (VehicleType IN ('Car','Bike','Truck','Van','Bus')),
  FuelType NVARCHAR(10) CHECK (FuelType IN ('Petrol','Diesel','Electric','Hybrid','CNG')),
  Mileage INT DEFAULT 0,
  Status NVARCHAR(10) DEFAULT 'Active' CHECK (Status IN ('Active','InService','Sold','Scrapped')));
CREATE TABLE SERVICE_ITEM (
  ServiceItemID INT IDENTITY PRIMARY KEY, ItemName NVARCHAR(60) UNIQUE NOT NULL,
  Category NVARCHAR(30), UnitPrice DECIMAL(10,2) CHECK (UnitPrice > 0),
  IsAvailable BIT DEFAULT 1);
CREATE TABLE SERVICE_ORDER (
  OrderID INT IDENTITY PRIMARY KEY,
  VehicleID INT NOT NULL REFERENCES VEHICLE(VehicleID),
  CustomerID INT NOT NULL REFERENCES CUSTOMER(CustomerID),
  UserID INT NOT NULL REFERENCES USER_ACCOUNT(UserID),
  OrderDate DATETIME2 DEFAULT SYSDATETIME(),
  Status NVARCHAR(12) DEFAULT 'Open' CHECK (Status IN ('Open','InProgress','Completed','Cancelled')),
  Subtotal DECIMAL(12,2) DEFAULT 0, TaxAmount DECIMAL(12,2) DEFAULT 0,
  Total AS (Subtotal + TaxAmount) PERSISTED);
CREATE TABLE SERVICE_DETAIL (
  DetailID INT IDENTITY PRIMARY KEY,
  OrderID INT NOT NULL REFERENCES SERVICE_ORDER(OrderID),
  ServiceItemID INT NOT NULL REFERENCES SERVICE_ITEM(ServiceItemID),
  Quantity INT CHECK (Quantity > 0), UnitPrice DECIMAL(10,2),
  LineTotal AS (Quantity * UnitPrice) PERSISTED, UNIQUE (OrderID, ServiceItemID));
CREATE TABLE PAYMENT (
  PaymentID INT IDENTITY PRIMARY KEY,
  OrderID INT NOT NULL REFERENCES SERVICE_ORDER(OrderID),
  Amount DECIMAL(12,2) CHECK (Amount > 0),
  PaymentMethod NVARCHAR(15) CHECK (PaymentMethod IN ('Cash','Card','Bank Transfer','Online')),
  PaidAt DATETIME2 DEFAULT SYSDATETIME());
GO
INSERT USER_ACCOUNT VALUES ('admin','System Admin','Admin'),('mech1','Imran Ali','Mechanic'),
 ('mech2','Kamran Shah','Mechanic'),('cash1','Nida Aslam','Cashier'),('mgr1','Faisal Iqbal','Manager');
INSERT CUSTOMER VALUES ('Ali','Raza','ali@example.test','Rawalpindi',1),
 ('Sara','Khan','sara@example.test','Islamabad',1),('Usman','Tariq','usman@example.test','Lahore',1),
 ('Ayesha','Malik','ayesha@example.test','Karachi',1),('Bilal','Ahmed','bilal@example.test','Rawalpindi',1),
 ('Hina','Fatima','hina@example.test','Islamabad',1),('Hamza','Sheikh','hamza@example.test','Lahore',1),
 ('Zainab','Noor','zainab@example.test','Peshawar',0);
INSERT CUSTOMER_PHONE VALUES (1,'0300-1111111',1),(2,'0301-2222222',1),(3,'0302-3333333',1),
 (4,'0303-4444444',1),(5,'0304-5555555',1),(6,'0305-6666666',1),(7,'0306-7777777',1),(1,'0307-8888888',0);
INSERT VEHICLE VALUES
 (1,'RWP-1234','Toyota','Corolla',2018,'Car','Petrol',62000,'Active'),
 (1,'RWP-5678','Honda','CD70',2021,'Bike','Petrol',18000,'Active'),
 (2,'ISB-9012','Suzuki','Alto',2020,'Car','Petrol',35000,'InService'),
 (3,'LHR-3456','Toyota','Hilux',2019,'Truck','Diesel',88000,'Active'),
 (4,'KHI-7890','Hyundai','Tucson',2022,'Car','Hybrid',21000,'Active'),
 (5,'RWP-2468','Honda','Civic',2016,'Car','Petrol',110000,'InService'),
 (6,'ISB-1357','Suzuki','Bolan',2015,'Van','CNG',145000,'Active'),
 (7,'LHR-8642','MG','ZS EV',2023,'Car','Electric',9000,'Active'),
 (8,'PSH-9753','Yamaha','YBR125',2020,'Bike','Petrol',27000,'Sold'),
 (3,'LHR-1111','Toyota','Coaster',2014,'Bus','Diesel',210000,'Scrapped');
INSERT SERVICE_ITEM VALUES ('Oil Change','Maintenance',45,1),('Brake Pad Replacement','Repair',120,1),
 ('Tire Rotation','Maintenance',25,1),('Battery Replacement','Electrical',150,1),
 ('Full Inspection','Inspection',60,1),('Engine Tune-Up','Maintenance',200,1),
 ('AC Service','Repair',90,1),('Wheel Alignment','Maintenance',55,1),
 ('Car Wash','Cleaning',15,1),('Transmission Repair','Repair',600,0);
INSERT SERVICE_ORDER (VehicleID,CustomerID,UserID,OrderDate,Status) VALUES
 (1,1,2,'2026-11-02','Completed'),(3,2,2,'2026-11-20','InProgress'),
 (4,3,3,'2026-11-25','Completed'),(5,4,2,'2026-12-01','Completed'),
 (6,5,3,'2026-12-05','InProgress'),(2,1,2,'2026-12-08','Open'),
 (8,7,3,'2026-12-10','Completed'),(7,6,2,'2026-12-12','Cancelled');
INSERT SERVICE_DETAIL (OrderID,ServiceItemID,Quantity,UnitPrice) VALUES
 (1,1,1,45),(1,3,1,25),(1,9,1,15),(2,2,2,120),(2,8,1,55),
 (3,6,1,200),(3,1,1,45),(3,5,1,60),(4,5,1,60),(4,3,1,25),
 (5,2,1,120),(5,4,1,150),(5,7,1,90),(6,1,1,45),(7,5,1,60),(7,8,1,55),(8,7,1,90);
UPDATE o SET Subtotal = d.S, TaxAmount = ROUND(d.S*0.08,2)
FROM SERVICE_ORDER o JOIN (SELECT OrderID, SUM(LineTotal) S FROM SERVICE_DETAIL GROUP BY OrderID) d
ON d.OrderID = o.OrderID;
INSERT PAYMENT (OrderID,Amount,PaymentMethod) VALUES (1,91.80,'Cash'),(3,200,'Card'),
 (3,129.40,'Cash'),(4,91.80,'Online'),(7,124.20,'Card'),(2,100,'Cash');

SELECT * FROM CUSTOMER;
SELECT * FROM VEHICLE;
SELECT * FROM SERVICE_ITEM;
SELECT * FROM SERVICE_ORDER;
SELECT TOP 5 * FROM VEHICLE ORDER BY Mileage DESC;
SELECT PlateNumber, Make, Model FROM VEHICLE WHERE VehicleType = 'Car';
SELECT * FROM VEHICLE WHERE FuelType IN ('Electric','Hybrid');
SELECT * FROM VEHICLE WHERE ManufactureYear BETWEEN 2018 AND 2022;
SELECT * FROM VEHICLE WHERE Make LIKE 'T%';
SELECT * FROM VEHICLE WHERE PlateNumber LIKE 'RWP%';
SELECT * FROM VEHICLE WHERE Mileage > 100000;
SELECT * FROM VEHICLE WHERE Status = 'InService';
SELECT * FROM VEHICLE WHERE Status NOT IN ('Sold','Scrapped');
SELECT * FROM CUSTOMER WHERE City = 'Lahore';
SELECT * FROM CUSTOMER WHERE IsActive = 0;
SELECT * FROM CUSTOMER WHERE Email LIKE '%@example.test';
SELECT FirstName + ' ' + LastName AS FullName, City FROM CUSTOMER ORDER BY LastName;
SELECT DISTINCT City FROM CUSTOMER;
SELECT DISTINCT Make FROM VEHICLE ORDER BY Make;
SELECT * FROM SERVICE_ITEM WHERE IsAvailable = 1 ORDER BY UnitPrice DESC;
SELECT * FROM SERVICE_ITEM WHERE UnitPrice BETWEEN 50 AND 150;
SELECT * FROM SERVICE_ITEM WHERE Category = 'Repair';
SELECT * FROM SERVICE_ORDER WHERE Status = 'Open';
SELECT * FROM SERVICE_ORDER WHERE Status IN ('Open','InProgress');
SELECT * FROM SERVICE_ORDER WHERE OrderDate >= '2026-12-01';
SELECT * FROM SERVICE_ORDER WHERE Total > 200 ORDER BY Total DESC;
SELECT * FROM PAYMENT WHERE PaymentMethod = 'Cash';
SELECT * FROM PAYMENT WHERE Amount >= 100;
SELECT * FROM USER_ACCOUNT WHERE Role = 'Mechanic';
SELECT * FROM CUSTOMER_PHONE WHERE IsPrimary = 1;
SELECT YEAR(GETDATE()) - ManufactureYear AS AgeYears, PlateNumber FROM VEHICLE;


-- vehicles with owner
SELECT v.PlateNumber, v.Make, v.Model, c.FirstName + ' ' + c.LastName AS Owner
FROM VEHICLE v JOIN CUSTOMER c ON c.CustomerID = v.CustomerID;

-- owners with no vehicle
SELECT c.* FROM CUSTOMER c LEFT JOIN VEHICLE v ON v.CustomerID = c.CustomerID
WHERE v.VehicleID IS NULL;

-- vehicles never serviced
SELECT v.* FROM VEHICLE v LEFT JOIN SERVICE_ORDER o ON o.VehicleID = v.VehicleID
WHERE o.OrderID IS NULL;

-- customer with primary phone
SELECT c.FirstName, c.LastName, p.PhoneNumber
FROM CUSTOMER c JOIN CUSTOMER_PHONE p ON p.CustomerID = c.CustomerID AND p.IsPrimary = 1;

-- order with vehicle, owner, mechanic
SELECT o.OrderID, o.OrderDate, v.PlateNumber, c.LastName AS Owner,
       u.FullName AS Mechanic, o.Status, o.Total
FROM SERVICE_ORDER o
JOIN VEHICLE v ON v.VehicleID = o.VehicleID
JOIN CUSTOMER c ON c.CustomerID = o.CustomerID
JOIN USER_ACCOUNT u ON u.UserID = o.UserID;

-- order lines
SELECT d.OrderID, s.ItemName, d.Quantity, d.UnitPrice, d.LineTotal
FROM SERVICE_DETAIL d JOIN SERVICE_ITEM s ON s.ServiceItemID = d.ServiceItemID
ORDER BY d.OrderID;

-- full service history of one vehicle
SELECT o.OrderID, o.OrderDate, s.ItemName, d.Quantity, d.LineTotal
FROM SERVICE_ORDER o
JOIN SERVICE_DETAIL d ON d.OrderID = o.OrderID
JOIN SERVICE_ITEM s ON s.ServiceItemID = d.ServiceItemID
WHERE o.VehicleID = 1 ORDER BY o.OrderDate;

-- payments per order
SELECT o.OrderID, p.PaymentID, p.Amount, p.PaymentMethod, p.PaidAt
FROM SERVICE_ORDER o JOIN PAYMENT p ON p.OrderID = o.OrderID;

-- orders with no payment
SELECT o.* FROM SERVICE_ORDER o LEFT JOIN PAYMENT p ON p.OrderID = o.OrderID
WHERE p.PaymentID IS NULL;

-- service items never used
SELECT s.* FROM SERVICE_ITEM s LEFT JOIN SERVICE_DETAIL d ON d.ServiceItemID = s.ServiceItemID
WHERE d.DetailID IS NULL;

-- customers who own vehicles of more than one make (self join)
SELECT DISTINCT a.CustomerID FROM VEHICLE a JOIN VEHICLE b
ON a.CustomerID = b.CustomerID AND a.Make <> b.Make;

-- vehicles of the same make (self join)
SELECT a.PlateNumber, b.PlateNumber, a.Make
FROM VEHICLE a JOIN VEHICLE b ON a.Make = b.Make AND a.VehicleID < b.VehicleID;

SELECT COUNT(*) AS TotalVehicles FROM VEHICLE;
SELECT VehicleType, COUNT(*) AS Cnt FROM VEHICLE GROUP BY VehicleType;
SELECT FuelType, COUNT(*) AS Cnt FROM VEHICLE GROUP BY FuelType ORDER BY Cnt DESC;
SELECT Make, COUNT(*) AS Cnt, AVG(Mileage) AS AvgMileage FROM VEHICLE GROUP BY Make;
SELECT Status, COUNT(*) FROM VEHICLE GROUP BY Status;
SELECT City, COUNT(*) AS Customers FROM CUSTOMER GROUP BY City HAVING COUNT(*) > 1;
SELECT CustomerID, COUNT(*) AS Vehicles FROM VEHICLE GROUP BY CustomerID HAVING COUNT(*) >= 2;
SELECT MAX(Mileage) MaxMi, MIN(Mileage) MinMi, AVG(Mileage) AvgMi FROM VEHICLE;
SELECT Category, COUNT(*) Items, AVG(UnitPrice) AvgPrice FROM SERVICE_ITEM GROUP BY Category;
SELECT Status, COUNT(*) Orders, SUM(Total) Revenue FROM SERVICE_ORDER GROUP BY Status;
SELECT SUM(Amount) AS TotalCollected FROM PAYMENT;
SELECT PaymentMethod, COUNT(*) Cnt, SUM(Amount) Total FROM PAYMENT GROUP BY PaymentMethod;
SELECT CAST(PaidAt AS DATE) AS Day, SUM(Amount) AS Collected FROM PAYMENT GROUP BY CAST(PaidAt AS DATE);
SELECT FORMAT(OrderDate,'yyyy-MM') AS Month, COUNT(*) Orders, SUM(Total) Revenue
FROM SERVICE_ORDER WHERE Status <> 'Cancelled' GROUP BY FORMAT(OrderDate,'yyyy-MM');
SELECT UserID, COUNT(*) AS OrdersHandled FROM SERVICE_ORDER GROUP BY UserID;
SELECT s.ItemName, SUM(d.Quantity) AS TimesUsed, SUM(d.LineTotal) AS Revenue
FROM SERVICE_DETAIL d JOIN SERVICE_ITEM s ON s.ServiceItemID = d.ServiceItemID
GROUP BY s.ItemName ORDER BY Revenue DESC;
SELECT v.VehicleType, SUM(o.Total) AS Revenue
FROM SERVICE_ORDER o JOIN VEHICLE v ON v.VehicleID = o.VehicleID GROUP BY v.VehicleType;
SELECT c.City, SUM(o.Total) AS Revenue
FROM SERVICE_ORDER o JOIN CUSTOMER c ON c.CustomerID = o.CustomerID GROUP BY c.City;
SELECT c.CustomerID, c.FirstName, SUM(o.Total) AS Spent
FROM CUSTOMER c JOIN SERVICE_ORDER o ON o.CustomerID = c.CustomerID
GROUP BY c.CustomerID, c.FirstName HAVING SUM(o.Total) > 300;
SELECT ManufactureYear, COUNT(*) FROM VEHICLE GROUP BY ManufactureYear ORDER BY ManufactureYear;
SELECT GROUPING(VehicleType) g, VehicleType, FuelType, COUNT(*) FROM VEHICLE
GROUP BY ROLLUP (VehicleType, FuelType);

-- vehicles above average mileage
SELECT * FROM VEHICLE WHERE Mileage > (SELECT AVG(Mileage) FROM VEHICLE);

-- customers who have at least one open order
SELECT * FROM CUSTOMER c WHERE EXISTS
 (SELECT 1 FROM SERVICE_ORDER o WHERE o.CustomerID = c.CustomerID AND o.Status = 'Open');

-- customers with no orders
SELECT * FROM CUSTOMER WHERE CustomerID NOT IN (SELECT CustomerID FROM SERVICE_ORDER);

-- most expensive service item
SELECT * FROM SERVICE_ITEM WHERE UnitPrice = (SELECT MAX(UnitPrice) FROM SERVICE_ITEM);

-- orders bigger than average order
SELECT * FROM SERVICE_ORDER WHERE Total > (SELECT AVG(Total) FROM SERVICE_ORDER);

-- unpaid or partly paid orders (outstanding balance)
SELECT o.OrderID, o.Total, ISNULL(SUM(p.Amount),0) AS Paid,
       o.Total - ISNULL(SUM(p.Amount),0) AS Balance
FROM SERVICE_ORDER o LEFT JOIN PAYMENT p ON p.OrderID = o.OrderID
WHERE o.Status <> 'Cancelled'
GROUP BY o.OrderID, o.Total
HAVING o.Total - ISNULL(SUM(p.Amount),0) > 0;

-- CTE: top spending customers
WITH spend AS (
  SELECT CustomerID, SUM(Total) AS Spent FROM SERVICE_ORDER
  WHERE Status <> 'Cancelled' GROUP BY CustomerID)
SELECT c.FirstName, c.LastName, s.Spent FROM spend s
JOIN CUSTOMER c ON c.CustomerID = s.CustomerID ORDER BY s.Spent DESC;

-- CTE: vehicles serviced more than once
WITH cnt AS (SELECT VehicleID, COUNT(*) n FROM SERVICE_ORDER GROUP BY VehicleID)
SELECT v.PlateNumber, cnt.n FROM cnt JOIN VEHICLE v ON v.VehicleID = cnt.VehicleID WHERE n > 1;

-- rank vehicles by mileage inside each type
SELECT PlateNumber, VehicleType, Mileage,
  RANK() OVER (PARTITION BY VehicleType ORDER BY Mileage DESC) AS RankInType
FROM VEHICLE;

-- row number of orders per customer
SELECT OrderID, CustomerID, OrderDate,
  ROW_NUMBER() OVER (PARTITION BY CustomerID ORDER BY OrderDate) AS OrderNo
FROM SERVICE_ORDER;

-- running revenue total
SELECT OrderID, OrderDate, Total,
  SUM(Total) OVER (ORDER BY OrderDate, OrderID) AS RunningTotal
FROM SERVICE_ORDER WHERE Status <> 'Cancelled';

-- days since previous service of the same vehicle
SELECT OrderID, VehicleID, OrderDate,
  DATEDIFF(DAY, LAG(OrderDate) OVER (PARTITION BY VehicleID ORDER BY OrderDate), OrderDate) AS DaysSinceLast
FROM SERVICE_ORDER;

-- latest order per vehicle
SELECT * FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY VehicleID ORDER BY OrderDate DESC) rn
  FROM SERVICE_ORDER) t WHERE rn = 1;

-- percent share of revenue per service item
SELECT s.ItemName, SUM(d.LineTotal) AS Revenue,
  CAST(100.0 * SUM(d.LineTotal) / SUM(SUM(d.LineTotal)) OVER () AS DECIMAL(5,2)) AS PctShare
FROM SERVICE_DETAIL d JOIN SERVICE_ITEM s ON s.ServiceItemID = d.ServiceItemID
GROUP BY s.ItemName;

-- mileage bucket with CASE
SELECT PlateNumber, Mileage,
  CASE WHEN Mileage < 30000 THEN 'Low' WHEN Mileage < 100000 THEN 'Medium' ELSE 'High' END AS MileageBand
FROM VEHICLE;

-- vehicles due for service (over 10,000 km, still active)
SELECT PlateNumber, Make, Model, Mileage FROM VEHICLE
WHERE Status = 'Active' AND Mileage % 10000 BETWEEN 0 AND 1500;

-- UNION: all people in the system
SELECT FullName AS Name, 'Staff' AS Type FROM USER_ACCOUNT
UNION ALL
SELECT FirstName + ' ' + LastName, 'Customer' FROM CUSTOMER;
