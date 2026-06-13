/*
  Database Management with SQL Server - Exam Paper
  Solution script for Student / Subject / StudentSubject.
*/

IF DB_ID(N'MDSS_StudentMarks') IS NULL
BEGIN
    CREATE DATABASE MDSS_StudentMarks;
END;
GO

USE MDSS_StudentMarks;
GO

IF OBJECT_ID(N'dbo.StudentInfo', N'V') IS NOT NULL
    DROP VIEW dbo.StudentInfo;
GO

DROP TABLE IF EXISTS dbo.StudentSubject;
DROP TABLE IF EXISTS dbo.[Subject];
DROP TABLE IF EXISTS dbo.Student;
GO

CREATE TABLE dbo.Student
(
    StudentID INT IDENTITY(1, 1) NOT NULL,
    [Name] NVARCHAR(100) NOT NULL,
    Email VARCHAR(255) NOT NULL,
    Gender BIT NULL,

    CONSTRAINT PK_Student PRIMARY KEY (StudentID),
    CONSTRAINT UQ_Student_Email UNIQUE (Email),
    CONSTRAINT CK_Student_Email_Format CHECK (Email LIKE '%_@_%._%')
);

CREATE TABLE dbo.[Subject]
(
    SubjectID INT IDENTITY(1, 1) NOT NULL,
    sName NVARCHAR(100) NOT NULL,

    CONSTRAINT PK_Subject PRIMARY KEY (SubjectID),
    CONSTRAINT UQ_Subject_sName UNIQUE (sName)
);

CREATE TABLE dbo.StudentSubject
(
    StudentID INT NOT NULL,
    SubjectID INT NOT NULL,
    Mark DECIMAL(4, 2) NOT NULL,
    [Date] DATE NOT NULL,

    CONSTRAINT PK_StudentSubject PRIMARY KEY (StudentID, SubjectID),
    CONSTRAINT FK_StudentSubject_Student
        FOREIGN KEY (StudentID) REFERENCES dbo.Student(StudentID),
    CONSTRAINT FK_StudentSubject_Subject
        FOREIGN KEY (SubjectID) REFERENCES dbo.[Subject](SubjectID),
    CONSTRAINT CK_StudentSubject_Mark CHECK (Mark >= 0 AND Mark <= 10)
);
GO

INSERT INTO dbo.Student ([Name], Email, Gender)
VALUES
    (N'Nguyen Van An', 'an.nguyen@example.com', 0),
    (N'Tran Thi Binh', 'binh.tran@example.com', 1),
    (N'Le Minh Chau', 'chau.le@example.com', NULL);

INSERT INTO dbo.[Subject] (sName)
VALUES
    (N'Database Management with SQL Server'),
    (N'Web Design'),
    (N'Programming Fundamentals'),
    (N'Cloud Computing');

INSERT INTO dbo.StudentSubject (StudentID, SubjectID, Mark, [Date])
VALUES
    (1, 1, 8.50, '2026-06-01'),
    (2, 1, 6.75, '2026-06-02'),
    (3, 2, 4.50, '2026-06-03'),
    (1, 3, 7.25, '2026-06-04');
GO

-- Question 2a: Show all Student Name, Email, Subject Name, Mark where Mark > 5.
SELECT
    s.[Name] AS [Student Name],
    s.Email,
    sub.sName AS [Subject Name],
    ss.Mark
FROM dbo.StudentSubject AS ss
INNER JOIN dbo.Student AS s
    ON ss.StudentID = s.StudentID
INNER JOIN dbo.[Subject] AS sub
    ON ss.SubjectID = sub.SubjectID
WHERE ss.Mark > 5;

-- Question 2b: Show all subjects in which there is no mark for any students.
SELECT
    sub.SubjectID,
    sub.sName AS [Subject Name]
FROM dbo.[Subject] AS sub
LEFT JOIN dbo.StudentSubject AS ss
    ON sub.SubjectID = ss.SubjectID
WHERE ss.SubjectID IS NULL;

-- Question 2c: Show the subjects with at least 2 marks.
SELECT
    sub.SubjectID,
    sub.sName AS [Subject Name],
    COUNT(ss.Mark) AS [Number Of Marks]
FROM dbo.[Subject] AS sub
INNER JOIN dbo.StudentSubject AS ss
    ON sub.SubjectID = ss.SubjectID
GROUP BY
    sub.SubjectID,
    sub.sName
HAVING COUNT(ss.Mark) >= 2;
GO

-- Question 3: Create view StudentInfo.
CREATE VIEW dbo.StudentInfo
AS
SELECT
    s.StudentID,
    ss.SubjectID,
    s.[Name] AS [Student Name],
    s.Email,
    CASE
        WHEN s.Gender = 0 THEN 'Male'
        WHEN s.Gender = 1 THEN 'Female'
        ELSE 'Unknow'
    END AS Gender,
    sub.sName AS [SubjectName],
    ss.Mark,
    ss.[Date]
FROM dbo.Student AS s
LEFT JOIN dbo.StudentSubject AS ss
    ON s.StudentID = ss.StudentID
LEFT JOIN dbo.[Subject] AS sub
    ON ss.SubjectID = sub.SubjectID;
GO

SELECT *
FROM dbo.StudentInfo;
GO
