CREATE TABLE Patients (
    Id INT PRIMARY KEY IDENTITY,
    Name NVARCHAR(100),
    Email NVARCHAR(100)
);

CREATE SEQUENCE student_seq
START WITH 1
INCREMENT BY 1;

CREATE TABLE Students (
    Id INT PRIMARY KEY DEFAULT NEXT VALUE FOR student_seq,
    Name NVARCHAR(100)
);

INSERT INTO Patients (Name, Email)
VALUES 
('Alice', 'alice@gmail.com'),
('Bob', 'bob@gmail.com'),
('Charlie', 'charlie@gmail.com');

CREATE USER user1 WITHOUT LOGIN;
CREATE USER user2 WITHOUT LOGIN;

create role view_role

alter role view_role add member user1

GRANT SELECT ON Patients TO user1;
GRANT SELECT ON Patients TO user2;

alter FUNCTION dbo.fn_securitypredicate(@Email AS NVARCHAR(100))
RETURNS TABLE
WITH SCHEMABINDING
AS
RETURN 
    SELECT 1 AS fn_result
    WHERE @Email = USER_NAME();  -- match email with username


	CREATE SECURITY POLICY PatientSecurityPolicy
ADD FILTER PREDICATE dbo.fn_securitypredicate(Email)
ON dbo.Patients
WITH (STATE = ON);

EXECUTE AS USER = 'user2';
SELECT * FROM Patients;
REVERT;

UPDATE Patients SET Email = 'user1' WHERE Name = 'Alice';
UPDATE Patients SET Email = 'user2' WHERE Name = 'Bob';

-- This will return all log records for the current database
SELECT * FROM sys.fn_dblog(NULL, NULL);

DBCC SQLPERF(LOGSPACE)

SELECT name, type_desc 
FROM sys.database_files;

DBCC SHRINKFILE (hetvi_db_log, 100) --100MB

BACKUP DATABASE hetvi_db
TO DISK = 'C:\Users\hetvi-multiicon\AspNet\Backup\hetvi_db_full.bak'
WITH INIT;

ALTER DATABASE hetvi_db
SET RECOVERY FULL;

BACKUP DATABASE hetvi_db
TO DISK = 'C:\SQLBackup\hetvi_db_full.bak'
WITH INIT;

BACKUP DATABASE hetvi_db
TO DISK = '/var/opt/mssql/data/hetvi_db_full.bak'
WITH INIT;

--TRANSACTION LOG DEMO AND RECOVER FROM LOG FILE

ALTER DATABASE hetvi_db
SET RECOVERY FULL;