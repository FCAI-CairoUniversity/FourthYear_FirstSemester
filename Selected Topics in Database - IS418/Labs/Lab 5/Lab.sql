/* ==============================================================================
CAIRO UNIVERSITY - FACULTY OF COMPUTING AND ARTIFICIAL INTELLIGENCE (FCAI)
Information Systems Department
SIS418: Selected Topics in Data Engineering - Spring 2026
Lab 5: SQL Server Auditing
============================================================================== */

/* Prerequisites:
   - SQL Server 2019 or later & AdventureWorks2022 database
   - sysadmin role required to create Server Audits
   - Directory 'D:\Auditing\SQLAuditLogs\' must exist with Write permissions
     granted to the SQL Server Service Account
*/

-- ==============================================================================
-- PART 1: NATIVE SQL SERVER AUDITING (BEST PRACTICE)
-- ==============================================================================

-- Step 1: Create and Enable the Server Audit Object
-- Defines central parameters for event logging, target location, and file management
USE master;
GO

CREATE SERVER AUDIT AW_SensitiveDataFileAudit
TO FILE
(
    FILEPATH = 'D:\Auditing\SQLAuditLogs\', -- Secure folder location
    MAXSIZE = 50 MB,                       -- Maximum size per audit file
    MAX_ROLLOVER_FILES = 5,                -- Maximum number of archive files
    RESERVE_DISK_SPACE = ON                -- Pre-allocate disk space
)
WITH
(
    QUEUE_DELAY = 1000,                    -- Collects events every 1 second
    ON_FAILURE = CONTINUE                  -- If audit fails, continue SQL operations
);
GO

-- Enable Server Audit
ALTER SERVER AUDIT AW_SensitiveDataFileAudit WITH (STATE = ON);
GO

-- Step 2: Server Audit Specification (Tracking Logins)
-- Defines server-level login/logout events linked to the Server Audit Object
USE master;
GO

CREATE SERVER AUDIT SPECIFICATION AW_LoginSecuritySpec
FOR SERVER AUDIT AW_SensitiveDataFileAudit
ADD (SUCCESSFUL_LOGIN_GROUP),
ADD (FAILED_LOGIN_GROUP),
ADD (LOGOUT_GROUP);
GO

-- Enable Server Audit Specification
ALTER SERVER AUDIT SPECIFICATION AW_LoginSecuritySpec WITH (STATE = ON);
GO

-- Step 3: Database Audit Specification (Tracking DML)
-- Defines database-level events on Person.Person within AdventureWorks2022
USE AdventureWorks2022;
GO

CREATE DATABASE AUDIT SPECIFICATION AW_PersonAuditSpec
FOR SERVER AUDIT AW_SensitiveDataFileAudit
ADD (SELECT, INSERT, UPDATE, DELETE ON OBJECT::Person.Person BY PUBLIC)
WITH (STATE = ON);
GO

-- Step 4: Testing the Audit Logs

-- A. Trigger tracked DML operations (rolled back so original data remains intact)
BEGIN TRANSACTION;

UPDATE Person.Person
SET FirstName = 'TestName'
WHERE BusinessEntityID = 1;

INSERT INTO Person.Person (BusinessEntityID, PersonType, FirstName, LastName)
VALUES (1800, 'EM', 'AuditTest', 'User');

ROLLBACK TRANSACTION;
GO

-- B. Access an untracked table (should NOT generate logs)
SELECT * 
FROM Production.Product 
WHERE ProductID = 1;
GO

-- Step 5: Reading Audit Logs
-- Query the generated .sqlaudit files using sys.fn_get_audit_file (adjust path if needed)
SELECT
    event_time,
    action_id,
    succeeded,
    server_principal_name,
    database_name,
    statement
FROM sys.fn_get_audit_file('D:\Auditing\SQLAuditLogs\AW_SensitiveDataFileAudit_*.sqlaudit', DEFAULT, DEFAULT)
ORDER BY event_time DESC;
GO


-- ==============================================================================
-- PART 2: CUSTOM TRIGGER-BASED AUDIT
-- ==============================================================================

-- Step 6: Custom Trigger-Based Audit Setup

-- 6.1 Create a Dedicated Audit Database and Log Table
IF NOT EXISTS (SELECT * FROM sys.databases WHERE name = 'AuditDB')
BEGIN
    CREATE DATABASE AuditDB;
END
GO

USE AuditDB;
GO

CREATE TABLE dbo.PersonAuditLog (
    AuditID INT IDENTITY(1,1) PRIMARY KEY,
    ChangeType NVARCHAR(10),
    BusinessEntityID INT,
    ChangedBy NVARCHAR(128),
    ChangeDate DATETIME DEFAULT GETDATE()
);
GO

-- 6.2 Create the Audit Trigger on AdventureWorks2022.Person.Person
USE AdventureWorks2022;
GO

CREATE TRIGGER Person.trg_PersonAudit
ON Person.Person
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    DECLARE @ChangeType NVARCHAR(10);

    IF EXISTS (SELECT 1 FROM inserted) AND EXISTS (SELECT 1 FROM deleted)
        SET @ChangeType = 'UPDATE';
    ELSE IF EXISTS (SELECT 1 FROM inserted)
        SET @ChangeType = 'INSERT';
    ELSE IF EXISTS (SELECT 1 FROM deleted)
        SET @ChangeType = 'DELETE';
    ELSE
        RETURN;

    INSERT INTO AuditDB.dbo.PersonAuditLog (ChangeType, BusinessEntityID, ChangedBy)
    SELECT
        @ChangeType,
        COALESCE(i.BusinessEntityID, d.BusinessEntityID),
        SYSTEM_USER
    FROM inserted i
    FULL OUTER JOIN deleted d 
        ON i.BusinessEntityID = d.BusinessEntityID;
END;
GO

-- Step 7: Test the Trigger and Compare

-- 1. Trigger Test
USE AdventureWorks2022;
GO

UPDATE Person.Person
SET FirstName = 'ModifiedByTrigger'
WHERE BusinessEntityID = 2; -- Use an existing ID

SELECT * 
FROM Person.Person 
WHERE BusinessEntityID = 1;

INSERT INTO Person.Person (BusinessEntityID, PersonType, FirstName, LastName)
VALUES (1900, 'EM', 'AuditTest', 'User');
GO

-- 2. Review the AuditDB Log
SELECT * 
FROM AuditDB.dbo.PersonAuditLog
ORDER BY ChangeDate DESC;
GO


-- ==============================================================================
-- CLEANUP (Optional drop operations)
-- ==============================================================================
/*
USE AdventureWorks2022;
GO
DROP TRIGGER Person.trg_PersonAudit;
ALTER DATABASE AUDIT SPECIFICATION AW_PersonAuditSpec WITH (STATE = OFF);
DROP DATABASE AUDIT SPECIFICATION AW_PersonAuditSpec;
GO

USE master;
GO
DROP DATABASE AuditDB;
ALTER SERVER AUDIT SPECIFICATION AW_LoginSecuritySpec WITH (STATE = OFF);
DROP SERVER AUDIT SPECIFICATION AW_LoginSecuritySpec;
ALTER SERVER AUDIT AW_SensitiveDataFileAudit WITH (STATE = OFF);
DROP SERVER AUDIT AW_SensitiveDataFileAudit;
GO
*/