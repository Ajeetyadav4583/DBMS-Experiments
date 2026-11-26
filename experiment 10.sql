-- EXPERIMENT 10
-- Aim: Generate at least 10000 rows, inspect five query plans with EXPLAIN,
-- optimize with indexes and query rewriting, and compare execution plans.

DROP PROCEDURE IF EXISTS GenerateEmployees;
DROP TABLE IF EXISTS Employees;

CREATE TABLE Employees (
    Emp_ID INT PRIMARY KEY,
    Emp_Name VARCHAR(50),
    Department VARCHAR(30),
    City VARCHAR(30),
    Salary DECIMAL(10,2),
    Joining_Date DATE
);

-- Generate 10000 employee records.
DELIMITER //
CREATE PROCEDURE GenerateEmployees()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 10000 DO
        INSERT INTO Employees VALUES (
            i,
            CONCAT('Employee_', i),
            ELT((i % 5) + 1, 'IT', 'HR', 'Sales', 'Finance', 'Marketing'),
            ELT((i % 4) + 1, 'Delhi', 'Mumbai', 'Lucknow', 'Pune'),
            20000 + (i % 50000),
            DATE_ADD('2020-01-01', INTERVAL (i % 2000) DAY)
        );

        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL GenerateEmployees();

SELECT COUNT(*) AS Total_Records FROM Employees;
SELECT * FROM Employees LIMIT 20;

-- 1. Five query plans before optimization.
-- Query 1: Search by department.
EXPLAIN
SELECT * FROM Employees
WHERE Department = 'IT';

-- Query 2: Search by city.
EXPLAIN
SELECT * FROM Employees
WHERE City = 'Delhi';

-- Query 3: Salary filtering.
EXPLAIN
SELECT * FROM Employees
WHERE Salary > 50000;

-- Query 4: Multiple conditions.
EXPLAIN
SELECT * FROM Employees
WHERE Department = 'Sales'
  AND City = 'Mumbai';

-- Query 5: Sorting and filtering.
EXPLAIN
SELECT * FROM Employees
WHERE Department = 'HR'
ORDER BY Salary DESC;

-- 2. Create indexes.
CREATE INDEX idx_department
ON Employees(Department);

CREATE INDEX idx_city
ON Employees(City);

CREATE INDEX idx_salary
ON Employees(Salary);

CREATE INDEX idx_dept_city
ON Employees(Department, City);

CREATE INDEX idx_dept_salary
ON Employees(Department, Salary);

-- 3. Inspect the same five query plans after indexing.
EXPLAIN
SELECT * FROM Employees
WHERE Department = 'IT';

EXPLAIN
SELECT * FROM Employees
WHERE City = 'Delhi';

EXPLAIN
SELECT * FROM Employees
WHERE Salary > 50000;

EXPLAIN
SELECT * FROM Employees
WHERE Department = 'Sales'
  AND City = 'Mumbai';

EXPLAIN
SELECT * FROM Employees
WHERE Department = 'HR'
ORDER BY Salary DESC;

-- 4. Query rewriting example.
-- Before optimization: applying YEAR() to the column can prevent
-- efficient use of a normal index on Joining_Date.
SELECT * FROM Employees
WHERE YEAR(Joining_Date) = 2022;

-- After optimization: use a sargable date range.
SELECT * FROM Employees
WHERE Joining_Date >= '2022-01-01'
  AND Joining_Date < '2023-01-01';

-- Index for date-range searches.
CREATE INDEX idx_joining_date
ON Employees(Joining_Date);

EXPLAIN
SELECT * FROM Employees
WHERE Joining_Date >= '2022-01-01'
  AND Joining_Date < '2023-01-01';

-- 5. Verify final dataset size.
SELECT COUNT(*) AS Total_Records
FROM Employees;

-- Optional: MySQL 8.0.18+ supports EXPLAIN ANALYZE for actual timing.
-- Run it before and after adding indexes to compare measured execution.