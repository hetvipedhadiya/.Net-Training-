-- ============================================
-- SQL SERVER SYNTAX — ALL CASCADE TESTS
-- ============================================

-- DROP (SQL Server syntax)
IF OBJECT_ID('Orders',   'U') IS NOT NULL DROP TABLE Orders;
IF OBJECT_ID('Customer', 'U') IS NOT NULL DROP TABLE Customer;

-- ============================================
-- CREATE TABLES
-- ============================================
CREATE TABLE Customer (
    cust_id  INT          PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    email    VARCHAR(100),
    city     VARCHAR(50),
    phone    VARCHAR(15)
);

CREATE TABLE Orders (
    order_id   INT            PRIMARY KEY,
    cust_id    INT,
    order_date DATE,
    total_amt  DECIMAL(10,2),
    status     VARCHAR(20),
    FOREIGN KEY (cust_id) REFERENCES Customer(cust_id)
    ON DELETE CASCADE
    ON UPDATE CASCADE
);

-- ============================================
-- INSERT DATA
-- ============================================
INSERT INTO Customer VALUES
(1,'Raj Mehta',   'raj@gmail.com',   'Ahmedabad',   '9876543210'),
(2,'Priya Shah',  'priya@yahoo.com', 'Surat',        '9823456781'),
(3,'Amit Patel',  'amit@hmail.com',  'Vadodara',     '9712345678');

INSERT INTO Orders VALUES
(101, 1, '2024-01-10', 2500.00, 'Delivered'),
(102, 1, '2024-02-14', 1800.00, 'Shipped'),
(103, 2, '2024-01-20', 3200.00, 'Delivered'),
(104, 3, '2024-03-05',  950.00, 'Pending');
GO

-- ============================================
-- TEST 1: CASCADE DELETE
-- ============================================
PRINT '--- TEST 1: CASCADE DELETE ---';

BEGIN TRANSACTION;
    DELETE FROM Customer WHERE cust_id = 1;
    -- Orders 101, 102 auto deleted by cascade
COMMIT TRANSACTION;

SELECT 'Customer After CASCADE DELETE' AS result;
SELECT * FROM Customer;

SELECT 'Orders After CASCADE DELETE (101,102 must be gone)' AS result;
SELECT * FROM Orders;
GO

-- ============================================
-- TEST 2: CASCADE UPDATE
-- ============================================
PRINT '--- TEST 2: CASCADE UPDATE ---';

-- Restore deleted data first
INSERT INTO Customer VALUES
(1,'Raj Mehta','raj@gmail.com','Ahmedabad','9876543210');

INSERT INTO Orders VALUES
(101, 1, '2024-01-10', 2500.00, 'Delivered'),
(102, 1, '2024-02-14', 1800.00, 'Shipped');

BEGIN TRANSACTION;
    UPDATE Customer SET cust_id = 300 WHERE cust_id = 3;
    -- Orders 104 cust_id auto updated to 300
COMMIT TRANSACTION;

SELECT 'Customer After CASCADE UPDATE' AS result;
SELECT * FROM Customer;

SELECT 'Orders After CASCADE UPDATE (cust_id 3 must be 300)' AS result;
SELECT * FROM Orders;
GO

-- ============================================
-- TEST 3: ROLLBACK TRANSACTION
-- ============================================
PRINT '--- TEST 3: ROLLBACK ---';

BEGIN TRANSACTION;

    -- Step 1: SUCCESS
    INSERT INTO Customer VALUES
    (1,'hetvi','demo@gmail.com','adsfhla','9634512378');

    -- Step 2: SUCCESS
    INSERT INTO Orders VALUES
    (100, 1, '2024-04-01', 760.00, 'Shipped');

    -- Step 3: SUCCESS
    UPDATE Customer SET city = 'hhhhhh' WHERE cust_id = 1;


    -- Step 4: FAILURE — cust_id 99 does not exist

	INSERT INTO Orders VALUES
    (101, 99, '2024-04-01', 760.00, 'Shipped');
    -- FK violation will cause error
    -- Manually rolling back to simulate failure
ROLLBACK TRANSACTION;

SELECT 'After ROLLBACK — Customer (Neha must NOT exist)' AS result;
SELECT * FROM Customer;

SELECT 'After ROLLBACK — Orders (105 must NOT exist)' AS result;
SELECT * FROM Orders;
GO

-- ============================================
-- TEST 4: SAVEPOINT (SQL Server = SAVE TRANSACTION)
-- ============================================
PRINT '--- TEST 4: SAVEPOINT ---';

BEGIN TRANSACTION;

    -- Step 1: Insert Customer
    INSERT INTO Customer VALUES
    (1,'Neha Joshi','neha@gmail.com','Rajkot','9634512378');

    SAVE TRANSACTION after_customer;   -- checkpoint 1 (SQL Server syntax)

    -- Step 2: Insert valid order
    INSERT INTO Orders VALUES
    (105, 1, '2024-04-01', 760.00, 'Shipped');

    SAVE TRANSACTION after_order;      -- checkpoint 2

    -- Step 3: Insert invalid order
    INSERT INTO Orders VALUES
    (106, 4, '2024-04-05', 0.00, 'Invalid');

    -- Validation fails — rollback to checkpoint 2 only
    ROLLBACK TRANSACTION after_order;  -- undo only step 3

    -- Step 4: Insert correct order instead
    INSERT INTO Orders VALUES
    (106, 4, '2024-04-05', 1500.00, 'Pending');

COMMIT TRANSACTION;

SELECT 'After SAVEPOINT — Customer (Neha must exist)' AS result;
SELECT * FROM Customer;

SELECT 'After SAVEPOINT — Orders (105=760, 106=1500)' AS result;
SELECT * FROM Orders;
GO


truncate table Orders;
truncate table Customer;
delete from Customer where cust_id = 300;



-- ============================================
-- TEST 5: RESTRICT (NO ACTION — SQL Server default)
-- ============================================
PRINT '--- TEST 5: RESTRICT / NO ACTION ---';

-- Recreate with NO ACTION (RESTRICT equivalent in SQL Server)
IF OBJECT_ID('Orders_Restrict',   'U') IS NOT NULL DROP TABLE Orders_Restrict;
IF OBJECT_ID('Customer_Restrict', 'U') IS NOT NULL DROP TABLE Customer_Restrict;

CREATE TABLE Customer_Restrict (
    cust_id  INT          PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    email    VARCHAR(100),
    city     VARCHAR(50),
    phone    VARCHAR(15)
);

CREATE TABLE Orders_Restrict (
    order_id   INT            PRIMARY KEY,
    cust_id    INT,
    order_date DATE,
    total_amt  DECIMAL(10,2),
    status     VARCHAR(20),
    FOREIGN KEY (cust_id) REFERENCES Customer_Restrict(cust_id)
    ON DELETE NO ACTION       -- RESTRICT equivalent in SQL Server
    ON UPDATE NO ACTION
);

INSERT INTO Customer_Restrict VALUES
(1,'Raj Mehta',  'raj@gmail.com', 'Ahmedabad','9876543210'),
(2,'Priya Shah', 'priya@yahoo.com','Surat',   '9823456781');

INSERT INTO Orders_Restrict VALUES
(101, 1, '2024-01-10', 2500.00, 'Delivered'),
(102, 1, '2024-02-14', 1800.00, 'Shipped'),
(103, 2, '2024-01-20', 3200.00, 'Delivered');

-- Attempt delete — will FAIL (child rows exist)
BEGIN TRANSACTION;
BEGIN TRY
    DELETE FROM Customer_Restrict WHERE cust_id = 1;
    COMMIT TRANSACTION;
    PRINT 'Deleted successfully';
END TRY
BEGIN CATCH
    ROLLBACK TRANSACTION;
    PRINT 'ERROR: ' + ERROR_MESSAGE();
    PRINT 'Delete blocked — child rows exist in Orders_Restrict';
END CATCH;

SELECT 'After RESTRICT attempt — Customer unchanged' AS result;
SELECT * FROM Customer_Restrict;

SELECT 'After RESTRICT attempt — Orders unchanged' AS result;
SELECT * FROM Orders_Restrict;
GO

-- CORRECT WAY with RESTRICT: delete children first
BEGIN TRANSACTION;
    DELETE FROM Orders_Restrict   WHERE cust_id = 1;  -- children first
    DELETE FROM Customer_Restrict WHERE cust_id = 1;  -- then parent
COMMIT TRANSACTION;

SELECT 'After manual delete — Customer (Raj gone)' AS result;
SELECT * FROM Customer_Restrict;

SELECT 'After manual delete — Orders (101,102 gone)' AS result;
SELECT * FROM Orders_Restrict;
GO

-- ============================================
-- TEST 6: SET NULL
-- ============================================
PRINT '--- TEST 6: SET NULL ---';

IF OBJECT_ID('Orders_Null',   'U') IS NOT NULL DROP TABLE Orders_Null;
IF OBJECT_ID('Customer_Null', 'U') IS NOT NULL DROP TABLE Customer_Null;

CREATE TABLE Customer_Null (
    cust_id  INT          PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    email    VARCHAR(100),
    city     VARCHAR(50),
    phone    VARCHAR(15)
);

CREATE TABLE Orders_Null (
    order_id   INT            PRIMARY KEY,
    cust_id    INT            NULL,        -- must allow NULL
    order_date DATE,
    total_amt  DECIMAL(10,2),
    status     VARCHAR(20),
    FOREIGN KEY (cust_id) REFERENCES Customer_Null(cust_id)
    ON DELETE SET NULL
    ON UPDATE SET NULL
);

INSERT INTO Customer_Null VALUES
(1,'Raj Mehta',  'raj@gmail.com', 'Ahmedabad','9876543210'),
(2,'Priya Shah', 'priya@yahoo.com','Surat',   '9823456781'),
(3,'Amit Patel', 'amit@hmail.com','Vadodara', '9712345678');

INSERT INTO Orders_Null VALUES
(101, 1, '2024-01-10', 2500.00, 'Delivered'),
(102, 1, '2024-02-14', 1800.00, 'Shipped'),
(103, 2, '2024-01-20', 3200.00, 'Delivered'),
(104, 3, '2024-03-05',  950.00, 'Pending');

BEGIN TRANSACTION;
    DELETE FROM Customer_Null WHERE cust_id = 2;
    -- Orders 103 cust_id becomes NULL automatically
COMMIT TRANSACTION;

SELECT 'After SET NULL — Customer (Priya gone)' AS result;
SELECT * FROM Customer_Null;

SELECT 'After SET NULL — Orders (103 cust_id must be NULL)' AS result;
SELECT * FROM Orders_Null;
GO

-- ============================================
-- TEST 7: SET DEFAULT
-- ============================================
PRINT '--- TEST 7: SET DEFAULT ---';

IF OBJECT_ID('Orders_Def',   'U') IS NOT NULL DROP TABLE Orders_Def;
IF OBJECT_ID('Customer_Def', 'U') IS NOT NULL DROP TABLE Customer_Def;

CREATE TABLE Customer_Def (
    cust_id  INT          PRIMARY KEY,
    name     VARCHAR(100) NOT NULL,
    email    VARCHAR(100),
    city     VARCHAR(50),
    phone    VARCHAR(15)
);

-- Insert default target row BEFORE creating FK
INSERT INTO Customer_Def VALUES
(0,'Unknown Guest','unknown@na.com','N/A','0000000000');

CREATE TABLE Orders_Def (
    order_id   INT            PRIMARY KEY,
    cust_id    INT            DEFAULT 0,   -- default = 0
    order_date DATE,
    total_amt  DECIMAL(10,2),
    status     VARCHAR(20),
    FOREIGN KEY (cust_id) REFERENCES Customer_Def(cust_id)
    ON DELETE SET DEFAULT
    ON UPDATE SET DEFAULT
);

INSERT INTO Customer_Def VALUES
(1,'Raj Mehta',  'raj@gmail.com', 'Ahmedabad','9876543210'),
(2,'Priya Shah', 'priya@yahoo.com','Surat',   '9823456781');

INSERT INTO Orders_Def VALUES
(101, 1, '2024-01-10', 2500.00, 'Delivered'),
(102, 1, '2024-02-14', 1800.00, 'Shipped'),
(103, 2, '2024-01-20', 3200.00, 'Delivered');

BEGIN TRANSACTION;
    DELETE FROM Customer_Def WHERE cust_id = 1;
    -- Orders 101,102 cust_id becomes 0 (default)
COMMIT TRANSACTION;

SELECT 'After SET DEFAULT — Customer (Raj gone)' AS result;
SELECT * FROM Customer_Def;

SELECT 'After SET DEFAULT — Orders (101,102 cust_id must be 0)' AS result;
SELECT * FROM Orders_Def;
GO