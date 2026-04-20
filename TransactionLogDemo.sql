create database RecoveryLabHetvi;
go

Alter database RecoveryLabHetvi set RECOVERY full;
go

use RecoveryLabHetvi;
go


create table Employee
(
	Id int identity(1,1),
	Name varchar(50),
	Salary Decimal(7,2)
);



INSERT INTO Employee (Name, Salary)
VALUES 
('Ankur', 50000.00),
('Hetvi', 60000.00),
('Nency', 70000.00),
('Dhruvisa', 80000.00),
('Jensi', 80000.00),
('Janvi', 90000.00);


--following commands is used to check the path where backup can be stored ( linux -default)
EXEC xp_instance_regread
    N'HKEY_LOCAL_MACHINE',
    N'Software\Microsoft\MSSQLServer\MSSQLServer',
    N'BackupDirectory';


--Linux backup path this will take the full bakup of the db
BACKUP DATABASE RecoveryLabHetvi
TO DISK = '/var/opt/mssql/data/full.bak'
WITH INIT;

select * from Employee;




--Run before the delete to take the backup log 
BACKUP LOG RecoveryLabHetvi
TO DISK = '/var/opt/mssql/data/log_before_delete.trn'
WITH INIT;

--Capture the delete time 
SELECT GETDATE() AS DeleteStartTime;

--Delete the data
DELETE FROM Employee
WHERE Id = 4;

--verify that data has been deleted successfully
SELECT * FROM Employee;

--Take backup again after delete 
BACKUP LOG RecoveryLabHetvi
TO DISK = '/var/opt/mssql/data/log_after_delete.trn'
WITH INIT;

--Restore the full db from the backup files
RESTORE DATABASE RecoveryLabHetvi_Copy
FROM DISK = '/var/opt/mssql/data/full.bak'
WITH 
    MOVE 'RecoveryLabHetvi' TO '/var/opt/mssql/data/RecoveryLabHetvi_Copy.mdf',
    MOVE 'RecoveryLabHetvi_log' TO '/var/opt/mssql/data/RecoveryLabHetvi_Copy.ldf',
    NORECOVERY;

--Restore the first logs that will replay everything before delete
RESTORE LOG RecoveryLabHetvi_Copy
FROM DISK = '/var/opt/mssql/data/log_before_delete.trn'
WITH NORECOVERY;

--Restore the second logs and add the STOPAT time when you deleted the data..
RESTORE LOG RecoveryLabHetvi_Copy
FROM DISK = '/var/opt/mssql/data/log_after_delete.trn'
WITH 
    STOPAT = '2026-04-09 06:21:38.570', --use your deleted time 
    RECOVERY;


--Now verify that your deleted data also present in the new DB's table

SELECT * FROM RecoveryLabHetvi_Copy.dbo.Employee;


    RESTORE HEADERONLY
FROM DISK = '/var/opt/mssql/data/log_before_delete.trn';

select * from dbo.Employee;


-- for checking the sql account name associated with the sql server

SELECT servicename, service_account
FROM sys.dm_server_services
WHERE servicename LIKE 'SQL Server (%';

SELECT name, state_desc
FROM sys.databases
WHERE name = 'RecoveryLab_Copy';