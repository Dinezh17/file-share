SET NOCOUNT ON;
GO

------------------------------------------------------------
-- HRMS DATABASE SCHEMA GENERATION SCRIPT (T-SQL)
-- Platform: Microsoft SQL Server 2019+
------------------------------------------------------------

IF NOT EXISTS (SELECT 1 FROM sys.schemas WHERE name = 'dbo')
BEGIN
    EXEC('CREATE SCHEMA dbo');
END
GO

------------------------------------------------------------
-- DROP EXISTING OBJECTS (optional)
------------------------------------------------------------
IF OBJECT_ID(N'dbo.EmployeePayrollDeduction', N'U') IS NOT NULL DROP TABLE dbo.EmployeePayrollDeduction;
IF OBJECT_ID(N'dbo.EmployeePayrollEarning', N'U') IS NOT NULL DROP TABLE dbo.EmployeePayrollEarning;
IF OBJECT_ID(N'dbo.DeductionComponent', N'U') IS NOT NULL DROP TABLE dbo.DeductionComponent;
IF OBJECT_ID(N'dbo.EarningComponent', N'U') IS NOT NULL DROP TABLE dbo.EarningComponent;
IF OBJECT_ID(N'dbo.EmployeePayroll', N'U') IS NOT NULL DROP TABLE dbo.EmployeePayroll;
IF OBJECT_ID(N'dbo.Payroll', N'U') IS NOT NULL DROP TABLE dbo.Payroll;
IF OBJECT_ID(N'dbo.LeaveLedger', N'U') IS NOT NULL DROP TABLE dbo.LeaveLedger;
IF OBJECT_ID(N'dbo.LeaveType', N'U') IS NOT NULL DROP TABLE dbo.LeaveType;
IF OBJECT_ID(N'dbo.HolidayCalendarDetail', N'U') IS NOT NULL DROP TABLE dbo.HolidayCalendarDetail;
IF OBJECT_ID(N'dbo.DepartmentHolidayCalendar', N'U') IS NOT NULL DROP TABLE dbo.DepartmentHolidayCalendar;
IF OBJECT_ID(N'dbo.HolidayCalendar', N'U') IS NOT NULL DROP TABLE dbo.HolidayCalendar;
IF OBJECT_ID(N'dbo.Employee', N'U') IS NOT NULL DROP TABLE dbo.Employee;
IF OBJECT_ID(N'dbo.Job', N'U') IS NOT NULL DROP TABLE dbo.Job;
IF OBJECT_ID(N'dbo.Role', N'U') IS NOT NULL DROP TABLE dbo.Role;
IF OBJECT_ID(N'dbo.Department', N'U') IS NOT NULL DROP TABLE dbo.Department;
IF OBJECT_ID(N'dbo.[User]', N'U') IS NOT NULL DROP TABLE dbo.[User];
IF OBJECT_ID(N'dbo.Company', N'U') IS NOT NULL DROP TABLE dbo.Company;
GO

------------------------------------------------------------
-- CREATE TABLES
------------------------------------------------------------
CREATE TABLE dbo.Company (
    CompanyId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CompanyCode NVARCHAR(20) NOT NULL UNIQUE,
    CompanyName NVARCHAR(200) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.[User] (
    UserId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CompanyId INT NOT NULL,
    Username NVARCHAR(100) NOT NULL UNIQUE,
    Email NVARCHAR(255) NOT NULL UNIQUE,
    PasswordHash NVARCHAR(255) NOT NULL,
    Status NVARCHAR(20) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_User_Company FOREIGN KEY (CompanyId) REFERENCES dbo.Company(CompanyId)
);

CREATE TABLE dbo.Department (
    DepartmentId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DepartmentCode NVARCHAR(20) NOT NULL UNIQUE,
    DepartmentName NVARCHAR(200) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.[Role] (
    RoleId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    RoleName NVARCHAR(100) NOT NULL UNIQUE,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.Job (
    JobId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DepartmentId INT NOT NULL,
    RoleId INT NOT NULL,
    ReportingJobId BIGINT NULL,
    JobTitle NVARCHAR(200) NOT NULL,
    Grade NVARCHAR(50) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Job_Department FOREIGN KEY (DepartmentId) REFERENCES dbo.Department(DepartmentId),
    CONSTRAINT FK_Job_Role FOREIGN KEY (RoleId) REFERENCES dbo.[Role](RoleId),
    CONSTRAINT FK_Job_Parent FOREIGN KEY (ReportingJobId) REFERENCES dbo.Job(JobId),
    CONSTRAINT CK_Job_NoSelfReference CHECK (ReportingJobId IS NULL OR ReportingJobId <> JobId)
);

CREATE TABLE dbo.Employee (
    EmployeeId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    UserId BIGINT NOT NULL UNIQUE,
    JobId BIGINT NOT NULL UNIQUE,
    EmployeeCode NVARCHAR(50) NOT NULL UNIQUE,
    FirstName NVARCHAR(100) NOT NULL,
    MiddleName NVARCHAR(100) NULL,
    LastName NVARCHAR(100) NOT NULL,
    Gender NVARCHAR(20) NOT NULL,
    DOB DATE NOT NULL,
    JoiningDate DATE NOT NULL,
    EmployeeStatus NVARCHAR(30) NOT NULL,
    Phone NVARCHAR(20) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_Employee_User FOREIGN KEY (UserId) REFERENCES dbo.[User](UserId),
    CONSTRAINT FK_Employee_Job FOREIGN KEY (JobId) REFERENCES dbo.Job(JobId)
);

CREATE TABLE dbo.HolidayCalendar (
    HolidayCalendarId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    CalendarName NVARCHAR(200) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.DepartmentHolidayCalendar (
    DepartmentHolidayCalendarId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    DepartmentId INT NOT NULL,
    HolidayCalendarId INT NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_DHC_Department FOREIGN KEY (DepartmentId) REFERENCES dbo.Department(DepartmentId),
    CONSTRAINT FK_DHC_HolidayCalendar FOREIGN KEY (HolidayCalendarId) REFERENCES dbo.HolidayCalendar(HolidayCalendarId)
);

CREATE TABLE dbo.HolidayCalendarDetail (
    HolidayCalendarDetailId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    HolidayCalendarId INT NOT NULL,
    HolidayDate DATE NOT NULL,
    HolidayName NVARCHAR(200) NOT NULL,
    HolidayType NVARCHAR(20) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_HCD_HolidayCalendar FOREIGN KEY (HolidayCalendarId) REFERENCES dbo.HolidayCalendar(HolidayCalendarId)
);

CREATE TABLE dbo.LeaveType (
    LeaveTypeId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    LeaveTypeName NVARCHAR(100) NOT NULL UNIQUE,
    MaxPerYear INT NOT NULL,
    CarryForward BIT NOT NULL DEFAULT 0,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.LeaveLedger (
    LeaveLedgerId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    EmployeeId BIGINT NOT NULL,
    LeaveTypeId INT NOT NULL,
    TransactionDate DATE NOT NULL,
    TransactionType NVARCHAR(20) NOT NULL,
    Days DECIMAL(5,2) NOT NULL,
    Remarks NVARCHAR(500) NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_LeaveLedger_Employee FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(EmployeeId),
    CONSTRAINT FK_LeaveLedger_LeaveType FOREIGN KEY (LeaveTypeId) REFERENCES dbo.LeaveType(LeaveTypeId)
);

CREATE TABLE dbo.Payroll (
    PayrollId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    PayrollMonth INT NOT NULL,
    PayrollYear INT NOT NULL,
    PayrollStatus NVARCHAR(30) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.EmployeePayroll (
    EmployeePayrollId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    PayrollId INT NOT NULL,
    EmployeeId BIGINT NOT NULL,
    GrossSalary DECIMAL(12,2) NOT NULL,
    NetSalary DECIMAL(12,2) NOT NULL,
    TotalEarnings DECIMAL(12,2) NOT NULL,
    TotalDeductions DECIMAL(12,2) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_EmployeePayroll_Payroll FOREIGN KEY (PayrollId) REFERENCES dbo.Payroll(PayrollId),
    CONSTRAINT FK_EmployeePayroll_Employee FOREIGN KEY (EmployeeId) REFERENCES dbo.Employee(EmployeeId)
);

CREATE TABLE dbo.EarningComponent (
    EarningComponentId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ComponentName NVARCHAR(100) NOT NULL UNIQUE,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.DeductionComponent (
    DeductionComponentId INT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    ComponentName NVARCHAR(100) NOT NULL UNIQUE,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0
);

CREATE TABLE dbo.EmployeePayrollEarning (
    EmployeePayrollEarningId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    EmployeePayrollId BIGINT NOT NULL,
    EarningComponentId INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_EPE_EmployeePayroll FOREIGN KEY (EmployeePayrollId) REFERENCES dbo.EmployeePayroll(EmployeePayrollId),
    CONSTRAINT FK_EPE_EarningComponent FOREIGN KEY (EarningComponentId) REFERENCES dbo.EarningComponent(EarningComponentId)
);

CREATE TABLE dbo.EmployeePayrollDeduction (
    EmployeePayrollDeductionId BIGINT IDENTITY(1,1) NOT NULL PRIMARY KEY,
    EmployeePayrollId BIGINT NOT NULL,
    DeductionComponentId INT NOT NULL,
    Amount DECIMAL(12,2) NOT NULL,
    CreatedOn DATETIME2 NOT NULL DEFAULT SYSUTCDATETIME(),
    ModifiedOn DATETIME2 NULL,
    IsDeleted BIT NOT NULL DEFAULT 0,
    CONSTRAINT FK_EPD_EmployeePayroll FOREIGN KEY (EmployeePayrollId) REFERENCES dbo.EmployeePayroll(EmployeePayrollId),
    CONSTRAINT FK_EPD_DeductionComponent FOREIGN KEY (DeductionComponentId) REFERENCES dbo.DeductionComponent(DeductionComponentId)
);
GO

------------------------------------------------------------
-- INDEXES
------------------------------------------------------------
CREATE NONCLUSTERED INDEX IX_User_CompanyId ON dbo.[User](CompanyId);
CREATE NONCLUSTERED INDEX IX_Job_DepartmentId ON dbo.Job(DepartmentId);
CREATE NONCLUSTERED INDEX IX_Job_RoleId ON dbo.Job(RoleId);
CREATE NONCLUSTERED INDEX IX_Job_ReportingJobId ON dbo.Job(ReportingJobId);
CREATE NONCLUSTERED INDEX IX_Employee_UserId ON dbo.Employee(UserId);
CREATE NONCLUSTERED INDEX IX_Employee_JobId ON dbo.Employee(JobId);
CREATE NONCLUSTERED INDEX IX_DHC_DepartmentId ON dbo.DepartmentHolidayCalendar(DepartmentId);
CREATE NONCLUSTERED INDEX IX_DHC_HolidayCalendarId ON dbo.DepartmentHolidayCalendar(HolidayCalendarId);
CREATE NONCLUSTERED INDEX IX_HCD_HolidayCalendarId ON dbo.HolidayCalendarDetail(HolidayCalendarId);
CREATE NONCLUSTERED INDEX IX_LeaveLedger_EmployeeId ON dbo.LeaveLedger(EmployeeId);
CREATE NONCLUSTERED INDEX IX_LeaveLedger_LeaveTypeId ON dbo.LeaveLedger(LeaveTypeId);
CREATE NONCLUSTERED INDEX IX_EmployeePayroll_PayrollId ON dbo.EmployeePayroll(PayrollId);
CREATE NONCLUSTERED INDEX IX_EmployeePayroll_EmployeeId ON dbo.EmployeePayroll(EmployeeId);
CREATE NONCLUSTERED INDEX IX_EPE_EmployeePayrollId ON dbo.EmployeePayrollEarning(EmployeePayrollId);
CREATE NONCLUSTERED INDEX IX_EPD_EmployeePayrollId ON dbo.EmployeePayrollDeduction(EmployeePayrollId);
GO

------------------------------------------------------------
-- MASTER DATA INSERTS
------------------------------------------------------------
INSERT INTO dbo.Company (CompanyCode, CompanyName)
VALUES
('C001','Contoso Corp'),
('C002','Northwind Ltd'),
('C003','Adventure Works'),
('C004','Fabrikam Inc'),
('C005','Litware LLC'),
('C006','Blue Yonder'),
('C007','Woodgrove Bank'),
('C008','Apex Systems'),
('C009','Wide World Importers'),
('C010','Fourth Coffee'),
('C011','City Power'),
('C012','Global Logistics'),
('C013','Wingtip Toys'),
('C014','Tailspin Games'),
('C015','Lucerne Publishing'),
('C016','Proseware'),
('C017','Margie Travel'),
('C018','VanArsdel'),
('C019','Sagewood'),
('C020','Teston Labs');

INSERT INTO dbo.Department (DepartmentCode, DepartmentName)
VALUES
('D001','Engineering'),
('D002','Sales'),
('D003','Marketing'),
('D004','HR'),
('D005','Finance'),
('D006','Operations'),
('D007','Support'),
('D008','IT'),
('D009','Procurement'),
('D010','Legal'),
('D011','Customer Success'),
('D012','R&D'),
('D013','Quality Assurance'),
('D014','Administration'),
('D015','Security'),
('D016','Training'),
('D017','Supply Chain'),
('D018','Public Relations'),
('D019','Analytics'),
('D020','Compliance'),
('D021','Facilities'),
('D022','Product'),
('D023','Business Development'),
('D024','Payroll'),
('D025','Executive Office');

INSERT INTO dbo.[Role] (RoleName)
VALUES
('Director'),
('Manager'),
('Senior Engineer'),
('Engineer'),
('Analyst'),
('Specialist'),
('Consultant'),
('Coordinator'),
('Lead'),
('Officer'),
('Supervisor'),
('Administrator'),
('Technician'),
('Associate'),
('Associate Manager'),
('Principal Engineer'),
('Principal Consultant'),
('Business Partner'),
('Product Manager'),
('Project Manager'),
('Architect'),
('Developer'),
('Designer'),
('Operations Lead'),
('HR Partner'),
('Finance Analyst'),
('Sales Executive'),
('Account Manager'),
('Support Engineer'),
('QA Engineer'),
('Data Scientist'),
('Researcher'),
('Compliance Officer'),
('Procurement Specialist'),
('Recruiter'),
('Trainer'),
('Executive Assistant'),
('Security Officer'),
('Facilities Manager'),
('Customer Success Lead'),
('Product Owner'),
('Business Analyst'),
('Program Manager'),
('Strategy Analyst'),
('Operations Manager'),
('Legal Counsel'),
('Payroll Specialist'),
('Executive Director'),
('VP'),
('EVP'),
('CEO');

INSERT INTO dbo.HolidayCalendar (CalendarName)
SELECT CONCAT('Calendar ', n)
FROM (VALUES (1),(2),(3),(4),(5),(6),(7),(8),(9),(10),(11),(12),(13),(14),(15),(16),(17),(18),(19),(20),(21),(22),(23),(24),(25),(26),(27),(28),(29),(30)) AS x(n);

INSERT INTO dbo.LeaveType (LeaveTypeName, MaxPerYear, CarryForward)
VALUES
('Annual Leave', 24, 1),
('Sick Leave', 12, 0),
('Casual Leave', 8, 0),
('Maternity Leave', 180, 0),
('Paternity Leave', 15, 0),
('Compensatory Leave', 12, 1);

INSERT INTO dbo.EarningComponent (ComponentName)
VALUES
('Basic Salary'),
('House Rent Allowance'),
('Conveyance Allowance'),
('Medical Allowance'),
('Special Allowance'),
('Bonus'),
('Overtime'),
('Incentive'),
('Performance Pay'),
('Shift Allowance');

INSERT INTO dbo.DeductionComponent (ComponentName)
VALUES
('Provident Fund'),
('Professional Tax'),
('Income Tax'),
('Insurance Premium'),
('Loan EMI'),
('Meal Deduction'),
('Advance Recovery'),
('Attendance Shortfall'),
('Uniform Deduction'),
('Other Deduction');
GO

------------------------------------------------------------
-- RANDOMIZED DATA GENERATION
------------------------------------------------------------

-- Users (120,000)
;WITH nums AS (
    SELECT TOP (120000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.[User] (CompanyId, Username, Email, PasswordHash, Status)
SELECT
    1 + ((n - 1) % 20),
    CONCAT('user', RIGHT('000000' + CAST(n AS NVARCHAR(6)), 6)),
    CONCAT('user', RIGHT('000000' + CAST(n AS NVARCHAR(6)), 6), '@example.com'),
    CONVERT(NVARCHAR(255), HASHBYTES('SHA2_256', CONCAT('pwd', n, '@2026'))),
    CASE WHEN (n % 10) = 0 THEN 'Inactive' ELSE 'Active' END
FROM nums;
GO

-- Create one unique job per employee by generating 100,000 jobs
;WITH nums AS (
    SELECT TOP (100000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.Job (DepartmentId, RoleId, ReportingJobId, JobTitle, Grade)
SELECT
    1 + ((n - 1) % 25),
    1 + ((n - 1) % 50),
    NULL,
    CONCAT('Job ', RIGHT('000000' + CAST(n AS NVARCHAR(6)), 6)),
    CASE (n % 4)
        WHEN 0 THEN 'A'
        WHEN 1 THEN 'B'
        WHEN 2 THEN 'C'
        ELSE 'D'
    END
FROM nums;
GO

-- Employees (100,000)
;WITH nums AS (
    SELECT TOP (100000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.Employee (UserId, JobId, EmployeeCode, FirstName, MiddleName, LastName, Gender, DOB, JoiningDate, EmployeeStatus, Phone)
SELECT
    n,
    n,
    CONCAT('EMP', RIGHT('000000' + CAST(n AS NVARCHAR(6)), 6)),
    CASE (n % 5)
        WHEN 0 THEN 'Aarav'
        WHEN 1 THEN 'Mia'
        WHEN 2 THEN 'Noah'
        WHEN 3 THEN 'Riya'
        ELSE 'Arjun'
    END,
    CASE (n % 3)
        WHEN 0 THEN 'K'
        WHEN 1 THEN 'M'
        ELSE 'S'
    END,
    CASE (n % 6)
        WHEN 0 THEN 'Sharma'
        WHEN 1 THEN 'Patel'
        WHEN 2 THEN 'Kumar'
        WHEN 3 THEN 'Singh'
        WHEN 4 THEN 'Verma'
        ELSE 'Rao'
    END,
    CASE (n % 2) WHEN 0 THEN 'Male' ELSE 'Female' END,
    DATEADD(DAY, 1 - (n % 10000), '1980-01-01'),
    DATEADD(DAY, 1 - (n % 4000), '2015-01-01'),
    CASE (n % 4)
        WHEN 0 THEN 'Active'
        WHEN 1 THEN 'Probation'
        WHEN 2 THEN 'OnLeave'
        ELSE 'Inactive'
    END,
    CONCAT('+91', RIGHT('0000000000' + CAST(9000000000 + n % 100000000 AS NVARCHAR(10)), 10))
FROM nums;
GO

-- Department to holiday calendar mapping (one calendar per department)
INSERT INTO dbo.DepartmentHolidayCalendar (DepartmentId, HolidayCalendarId)
SELECT DepartmentId, 1 + ((DepartmentId - 1) % 30)
FROM dbo.Department;
GO

-- Holiday calendar details (52 weekoffs + 15 holidays per calendar)
;WITH cte AS (
    SELECT HolidayCalendarId FROM dbo.HolidayCalendar
),
nums AS (
    SELECT TOP (30 * 67)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.HolidayCalendarDetail (HolidayCalendarId, HolidayDate, HolidayName, HolidayType)
SELECT
    1 + ((n - 1) % 30),
    DATEADD(DAY, ((n - 1) % 365), '2026-01-01'),
    CASE WHEN (n % 67) = 0 THEN 'National Holiday' ELSE CONCAT('Holiday ', n) END,
    CASE WHEN (n % 7) = 0 THEN 'WeekOff' ELSE 'Holiday' END
FROM nums;
GO

-- Leave ledger (roughly 20-80 rows per employee)
;WITH nums AS (
    SELECT TOP (2000000)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.LeaveLedger (EmployeeId, LeaveTypeId, TransactionDate, TransactionType, Days, Remarks)
SELECT
    1 + ((n - 1) % 100000),
    1 + ((n - 1) % 6),
    DATEADD(DAY, ((n - 1) % 365), '2024-01-01'),
    CASE (n % 3)
        WHEN 0 THEN 'Credit'
        WHEN 1 THEN 'Debit'
        ELSE 'Adjustment'
    END,
    CAST(1 + ((n % 5)) AS DECIMAL(5,2)),
    CONCAT('Auto generated ', n)
FROM nums;
GO

-- Payroll months (36 months)
INSERT INTO dbo.Payroll (PayrollMonth, PayrollYear, PayrollStatus)
SELECT
    1 + ((n - 1) % 12),
    2024 + ((n - 1) / 12),
    CASE WHEN (n % 3) = 0 THEN 'Closed' ELSE 'Open' END
FROM (SELECT TOP (36) ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n FROM sys.all_objects) x;
GO

-- Employee payroll (1 row per employee for each payroll month)
;WITH nums AS (
    SELECT TOP (100000 * 36)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.EmployeePayroll (PayrollId, EmployeeId, GrossSalary, NetSalary, TotalEarnings, TotalDeductions)
SELECT
    1 + ((n - 1) % 36),
    1 + ((n - 1) / 36),
    CAST(50000 + ((n % 1000) * 100) AS DECIMAL(12,2)),
    CAST(45000 + ((n % 700) * 50) AS DECIMAL(12,2)),
    CAST(52000 + ((n % 800) * 100) AS DECIMAL(12,2)),
    CAST(3000 + ((n % 300) * 10) AS DECIMAL(12,2))
FROM nums;
GO

-- Employee payroll earning components (3-8 per employee payroll row)
;WITH nums AS (
    SELECT TOP (100000 * 36 * 5)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.EmployeePayrollEarning (EmployeePayrollId, EarningComponentId, Amount)
SELECT
    1 + ((n - 1) / 5),
    1 + ((n - 1) % 10),
    CAST(1000 + ((n % 100) * 10) AS DECIMAL(12,2))
FROM nums;
GO

-- Employee payroll deduction components (2-6 per employee payroll row)
;WITH nums AS (
    SELECT TOP (100000 * 36 * 4)
        ROW_NUMBER() OVER (ORDER BY (SELECT NULL)) AS n
    FROM sys.all_objects a
    CROSS JOIN sys.all_objects b
)
INSERT INTO dbo.EmployeePayrollDeduction (EmployeePayrollId, DeductionComponentId, Amount)
SELECT
    1 + ((n - 1) / 4),
    1 + ((n - 1) % 10),
    CAST(200 + ((n % 50) * 5) AS DECIMAL(12,2))
FROM nums;
GO

------------------------------------------------------------
-- VERIFICATION QUERIES
------------------------------------------------------------
SELECT 'Company' AS TableName, COUNT(*) AS RowCount FROM dbo.Company
UNION ALL
SELECT 'User', COUNT(*) FROM dbo.[User]
UNION ALL
SELECT 'Department', COUNT(*) FROM dbo.Department
UNION ALL
SELECT 'Role', COUNT(*) FROM dbo.[Role]
UNION ALL
SELECT 'Job', COUNT(*) FROM dbo.Job
UNION ALL
SELECT 'Employee', COUNT(*) FROM dbo.Employee
UNION ALL
SELECT 'HolidayCalendar', COUNT(*) FROM dbo.HolidayCalendar
UNION ALL
SELECT 'DepartmentHolidayCalendar', COUNT(*) FROM dbo.DepartmentHolidayCalendar
UNION ALL
SELECT 'HolidayCalendarDetail', COUNT(*) FROM dbo.HolidayCalendarDetail
UNION ALL
SELECT 'LeaveType', COUNT(*) FROM dbo.LeaveType
UNION ALL
SELECT 'LeaveLedger', COUNT(*) FROM dbo.LeaveLedger
UNION ALL
SELECT 'Payroll', COUNT(*) FROM dbo.Payroll
UNION ALL
SELECT 'EmployeePayroll', COUNT(*) FROM dbo.EmployeePayroll
UNION ALL
SELECT 'EarningComponent', COUNT(*) FROM dbo.EarningComponent
UNION ALL
SELECT 'DeductionComponent', COUNT(*) FROM dbo.DeductionComponent
UNION ALL
SELECT 'EmployeePayrollEarning', COUNT(*) FROM dbo.EmployeePayrollEarning
UNION ALL
SELECT 'EmployeePayrollDeduction', COUNT(*) FROM dbo.EmployeePayrollDeduction;
GO

SELECT TOP 10 * FROM dbo.Employee ORDER BY EmployeeId;
GO

SELECT TOP 10 * FROM dbo.Job ORDER BY JobId;
GO

SELECT COUNT(*) AS OrphanEmployees
FROM dbo.Employee e
LEFT JOIN dbo.Job j ON e.JobId = j.JobId
WHERE j.JobId IS NULL;
GO

Hi [TL Name] and [Manager Name],

I’m planning to take up the following tasks over the weekend:

* **Form 6** – Saturday
* **Support: Long Absent Report and Custom Reports** – Saturday
* **Policy Chatbot – Integra and testing** – Saturday
* **LTA Summary – Backend Development** – Saturday & Sunday
* **Leave Request Screen – LTA-related changes** – Sunday

Regards,
Dinesh

