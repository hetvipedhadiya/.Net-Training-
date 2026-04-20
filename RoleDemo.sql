CREATE DATABASE hetvi_db;
USE hetvi_db;

CREATE TABLE employees (
    emp_id      INT PRIMARY KEY identity(1,1),
    emp_name    VARCHAR(100) NOT NULL,
    email       VARCHAR(100) UNIQUE,
    phone       VARCHAR(15),
    salary      DECIMAL(10,2),
    dept_id     INT,
    hire_date   DATE,
    FOREIGN KEY (dept_id) REFERENCES department(dept_id)
);

-- Projects Table
CREATE TABLE projects (
    project_id   INT PRIMARY KEY identity(1,1),
    project_name VARCHAR(100),
    start_date   DATE,
    end_date     DATE,
    budget       DECIMAL(15,2)
);

-- Employee-Project Mapping
CREATE TABLE emp_project (
    emp_id      INT,
    project_id  INT,
    role        VARCHAR(50),
    PRIMARY KEY (emp_id, project_id),
    FOREIGN KEY (emp_id)     REFERENCES employees(emp_id),
    FOREIGN KEY (project_id) REFERENCES projects(project_id)
);

-- ============================================
--   STEP 3: INSERT SAMPLE DATA
-- ============================================

-- Departments
INSERT INTO department (dept_name, location) VALUES
('Human Resources', 'Ahmedabad'),
('Engineering',     'Surat'),
('Finance',         'Mumbai'),
('Marketing',       'Delhi');

-- Employees
INSERT INTO employees (emp_name, email, phone, salary, dept_id, hire_date) VALUES
('Alice Shah',   'alice@company.com',   '9876543210', 85000.00, 2, '2020-01-15'),
('Bob Patel',    'bob@company.com',     '9876543211', 60000.00, 1, '2019-03-10'),
('Charlie Mehta','charlie@company.com', '9876543212', 95000.00, 2, '2021-06-01'),
('Diana Joshi',  'diana@company.com',   '9876543213', 72000.00, 3, '2018-11-20'),
('Evan Desai',   'evan@company.com',    '9876543214', 50000.00, 4, '2022-08-05'),
('Fatima Khan',  'fatima@company.com',  '9876543215', 67000.00, 3, '2020-05-18');

-- Projects
INSERT INTO projects (project_name, start_date, end_date, budget) VALUES
('ERP System',       '2023-01-01', '2023-12-31', 500000.00),
('Mobile App',       '2023-03-01', '2024-03-01', 300000.00),
('Marketing Campaign','2023-06-01','2023-09-30',  80000.00);

-- Employee-Project Mapping
INSERT INTO emp_project (emp_id, project_id, role) VALUES
(1, 1, 'Lead Developer'),
(3, 1, 'Backend Developer'),
(1, 2, 'Tech Lead'),
(5, 3, 'Marketing Head'),
(2, 3, 'HR Coordinator');


-- First create Login, then create User
CREATE LOGIN meet_login   WITH PASSWORD = 'Alice@123';
CREATE LOGIN bob_login     WITH PASSWORD = 'Bob@4567';
CREATE LOGIN charlie_login WITH PASSWORD = 'Charlie@789';
CREATE LOGIN diana_login   WITH PASSWORD = 'Diana@321';
CREATE LOGIN hetvi_login WITH PASSWORD = 'hetvi@12345';

CREATE USER meet FOR LOGIN hetvi_login
CREATE USER bob_user     FOR LOGIN bob_login;
CREATE USER charlie_user FOR LOGIN charlie_login;
CREATE USER diana_user   FOR LOGIN diana_login;

CREATE ROLE admin_role;
CREATE ROLE developer_role;
CREATE ROLE hr_role;
CREATE ROLE viewer_role;

--Permission granted

GRANT CONTROL on DATABASE::hetvi_db to admin_role

-- Developer Role → Read/Write on employees & projects
GRANT SELECT, INSERT, UPDATE, DELETE ON employees   TO diana_user;
GRANT SELECT, INSERT, UPDATE, DELETE ON projects    TO developer_role;
GRANT SELECT, INSERT, UPDATE, DELETE ON emp_project TO developer_role;

-- HR Role → Manage employees only
GRANT SELECT, INSERT, UPDATE ON employees  TO hr_role;
GRANT SELECT                 ON department TO hr_role;

-- Viewer Role → Read only
GRANT SELECT ON department  TO viewer_role;
GRANT SELECT ON employees   TO viewer_role;
GRANT SELECT ON projects    TO viewer_role;
GRANT SELECT ON emp_project TO viewer_role;

--   STEP 7: ASSIGN ROLES TO USERS

ALTER ROLE admin_role ADD MEMBER hetvi_user
ALTER ROLE developer_role ADD MEMBER charlie_user;
ALTER ROLE hr_role        ADD MEMBER bob_user;
ALTER ROLE viewer_role    ADD MEMBER diana_user;

--TEST 

-- View all employees with department
SELECT e.emp_id, e.emp_name, e.salary, d.dept_name, e.hire_date
FROM employees e
JOIN department d ON e.dept_id = d.dept_id;

-- View employees on each project
SELECT e.emp_name, p.project_name, ep.role
FROM emp_project ep
JOIN employees e ON ep.emp_id  = e.emp_id
JOIN projects  p ON ep.project_id = p.project_id;

-- View employees in Engineering
SELECT emp_name, salary
FROM employees
WHERE dept_id = (SELECT dept_id FROM department WHERE dept_name = 'Engineering');
GO

-- View all logins in SQL Server
SELECT name, type_desc, is_disabled, create_date, modify_date
FROM sys.server_principals
WHERE type IN ('S', 'U')   -- S = SQL Login, U = Windows Login
ORDER BY name;

SELECT name, type_desc, create_date, modify_date
FROM sys.database_principals
WHERE type IN ('S', 'U')
ORDER BY name;

--role with user
SELECT 
    r.name  AS role_name,
    m.name  AS user_name
FROM sys.database_role_members rm
JOIN sys.database_principals r ON rm.role_principal_id = r.principal_id
JOIN sys.database_principals m ON rm.member_principal_id = m.principal_id
ORDER BY r.name;

--edit login
-- Change password of login
ALTER LOGIN hetvi_login WITH PASSWORD = 'hetvi@6147';

-- View ALL logins in SQL Server
SELECT 
    name            AS login_name,
    type_desc       AS login_type,
    is_disabled     AS is_disabled,
    create_date     AS created_on,
    modify_date     AS last_modified
FROM sys.server_principals
WHERE type IN ('S', 'U', 'G')
-- S = SQL Login
-- U = Windows Login
-- G = Windows Group
ORDER BY name;


SELECT IS_SRVROLEMEMBER('sysadmin')

--who is admin

SELECT name AS LoginName, type_desc AS LoginType
FROM sys.server_principals
WHERE IS_SRVROLEMEMBER('sysadmin', name) = 1;


SELECT SYSTEM_USER AS CurrentLogin;

SELECT 
    SYSTEM_USER AS LoginName,
    USER_NAME() AS DatabaseUser;


	drop role viewer_role