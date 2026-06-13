/*
    DMS / MDSS Exam Practice
    SQL Server solution for the October payroll table.

    Note: salary values are stored as numbers.
    For example, "1.000" in the exam table is stored as 1000.

    Normalization summary:
    1NF:
        OctoberPayroll_1NF(
            EmployeeCode, EmployeeName, DepartmentCode,
            WorkingDays, PaidLeaveDays, UnpaidLeaveDays,
            BasicSalary, GrossSalary, NetSalary, Note
        )

    2NF:
        Employees_2NF(EmployeeCode, EmployeeName, DepartmentCode)
        Payrolls_2NF(
            EmployeeCode, PayrollMonth, WorkingDays, PaidLeaveDays,
            UnpaidLeaveDays, BasicSalary, GrossSalary, NetSalary, Note
        )

    3NF implemented below:
        Departments(DepartmentCode)
        Employees(EmployeeCode, EmployeeName, DepartmentCode)
        Payrolls(PayrollId, EmployeeCode, PayrollMonth, ...)
*/

IF DB_ID(N'MDSS_ExamPractice') IS NULL
BEGIN
    CREATE DATABASE MDSS_ExamPractice;
END;
GO

USE MDSS_ExamPractice;
GO

DROP PROCEDURE IF EXISTS dbo.usp_GetDepartmentSalaryTotals;
GO

DROP TABLE IF EXISTS dbo.Payrolls;
DROP TABLE IF EXISTS dbo.Employees;
DROP TABLE IF EXISTS dbo.Departments;
GO

CREATE TABLE dbo.Departments
(
    DepartmentCode VARCHAR(10) NOT NULL,
    CONSTRAINT PK_Departments PRIMARY KEY (DepartmentCode)
);
GO

CREATE TABLE dbo.Employees
(
    EmployeeCode VARCHAR(10) NOT NULL,
    EmployeeName NVARCHAR(100) NOT NULL,
    DepartmentCode VARCHAR(10) NOT NULL,
    CONSTRAINT PK_Employees PRIMARY KEY (EmployeeCode),
    CONSTRAINT FK_Employees_Departments
        FOREIGN KEY (DepartmentCode)
        REFERENCES dbo.Departments (DepartmentCode)
);
GO

CREATE TABLE dbo.Payrolls
(
    PayrollId INT IDENTITY(1, 1) NOT NULL,
    EmployeeCode VARCHAR(10) NOT NULL,
    PayrollMonth TINYINT NOT NULL,
    WorkingDays TINYINT NOT NULL,
    PaidLeaveDays TINYINT NOT NULL,
    UnpaidLeaveDays TINYINT NOT NULL,
    BasicSalary DECIMAL(18, 2) NOT NULL,
    GrossSalary DECIMAL(18, 2) NOT NULL,
    NetSalary DECIMAL(18, 2) NOT NULL,
    Note NVARCHAR(255) NULL,
    CONSTRAINT PK_Payrolls PRIMARY KEY (PayrollId),
    CONSTRAINT UQ_Payrolls_EmployeeMonth UNIQUE (EmployeeCode, PayrollMonth),
    CONSTRAINT FK_Payrolls_Employees
        FOREIGN KEY (EmployeeCode)
        REFERENCES dbo.Employees (EmployeeCode),
    CONSTRAINT CK_Payrolls_PayrollMonth CHECK (PayrollMonth BETWEEN 1 AND 12),
    CONSTRAINT CK_Payrolls_WorkingDays CHECK (WorkingDays >= 0),
    CONSTRAINT CK_Payrolls_PaidLeaveDays CHECK (PaidLeaveDays >= 0),
    CONSTRAINT CK_Payrolls_UnpaidLeaveDays CHECK (UnpaidLeaveDays >= 0),
    CONSTRAINT CK_Payrolls_BasicSalary CHECK (BasicSalary >= 0),
    CONSTRAINT CK_Payrolls_GrossSalary CHECK (GrossSalary >= 0),
    CONSTRAINT CK_Payrolls_NetSalary CHECK (NetSalary >= 0)
);
GO

INSERT INTO dbo.Departments (DepartmentCode)
VALUES
    ('HR'),
    ('IT'),
    ('SALE');
GO

INSERT INTO dbo.Employees (EmployeeCode, EmployeeName, DepartmentCode)
VALUES
    ('A1', N'Nguyễn Văn A', 'IT'),
    ('A2', N'Lê Thị Bình', 'IT'),
    ('B1', N'Nguyễn Lan', 'HR'),
    ('D1', N'Mai Tuấn Anh', 'HR'),
    ('C1', N'Hà Thị Lan', 'HR'),
    ('C2', N'Lê Tú Chinh', 'SALE'),
    ('D2', N'Trần Văn Toàn', 'HR'),
    ('A3', N'Trần Văn Nam', 'IT'),
    ('B2', N'Huỳnh Anh', 'SALE');
GO

INSERT INTO dbo.Payrolls
(
    EmployeeCode,
    PayrollMonth,
    WorkingDays,
    PaidLeaveDays,
    UnpaidLeaveDays,
    BasicSalary,
    GrossSalary,
    NetSalary,
    Note
)
VALUES
    ('A1', 10, 22, 0, 0, 1000, 22000, 20000, NULL),
    ('A2', 10, 21, 1, 0, 1200, 26400, 23000, NULL),
    ('B1', 10, 20, 1, 1, 600, 13200, 12000, NULL),
    ('D1', 10, 20, 1, 1, 500, 11000, 10000, NULL),
    ('C1', 10, 22, 0, 0, 500, 11000, 10000, NULL),
    ('C2', 10, 22, 0, 0, 1200, 26400, 23000, NULL),
    ('D2', 10, 22, 0, 0, 500, 11000, 10000, NULL),
    ('A3', 10, 22, 0, 0, 1200, 26400, 23000, NULL),
    ('B2', 10, 21, 1, 0, 1200, 26400, 23000, NULL);
GO

CREATE OR ALTER PROCEDURE dbo.usp_GetDepartmentSalaryTotals
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        d.DepartmentCode,
        COUNT(e.EmployeeCode) AS EmployeeCount,
        SUM(p.GrossSalary) AS TotalGrossSalary,
        SUM(p.NetSalary) AS TotalNetSalary
    FROM dbo.Departments AS d
    INNER JOIN dbo.Employees AS e
        ON e.DepartmentCode = d.DepartmentCode
    INNER JOIN dbo.Payrolls AS p
        ON p.EmployeeCode = e.EmployeeCode
    WHERE p.PayrollMonth = 10
    GROUP BY d.DepartmentCode
    ORDER BY d.DepartmentCode ASC;
END;
GO

EXEC dbo.usp_GetDepartmentSalaryTotals;
GO
