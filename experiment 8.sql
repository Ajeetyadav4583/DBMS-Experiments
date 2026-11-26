-- EXPERIMENT 8
-- Aim: Demonstrate BEGIN/COMMIT, ROLLBACK, SAVEPOINT, partial failure,
-- isolation levels and a two-session concurrency example.

DROP TABLE IF EXISTS Accounts;

CREATE TABLE Accounts (
    Account_ID INT PRIMARY KEY,
    Holder_Name VARCHAR(50),
    Balance DECIMAL(10,2)
);

INSERT INTO Accounts VALUES
(101, 'Amit', 10000.00),
(102, 'Rahul', 8000.00);

SELECT * FROM Accounts;

-- 1. BEGIN / COMMIT: transfer 2000 from account 101 to 102.
START TRANSACTION;

UPDATE Accounts
SET Balance = Balance - 2000
WHERE Account_ID = 101;

UPDATE Accounts
SET Balance = Balance + 2000
WHERE Account_ID = 102;

COMMIT;

SELECT * FROM Accounts;

-- 2. ROLLBACK: the debit is undone.
START TRANSACTION;

UPDATE Accounts
SET Balance = Balance - 5000
WHERE Account_ID = 101;

ROLLBACK;

SELECT * FROM Accounts;

-- 3. SAVEPOINT: keep the first update and undo the second update.
START TRANSACTION;

UPDATE Accounts
SET Balance = Balance - 1000
WHERE Account_ID = 101;

SAVEPOINT sp1;

UPDATE Accounts
SET Balance = Balance - 20000
WHERE Account_ID = 102;

ROLLBACK TO SAVEPOINT sp1;
COMMIT;

SELECT * FROM Accounts;

-- 4. Partial failure simulation.
-- The second UPDATE matches no account (Account_ID 999).
-- The explicit ROLLBACK undoes the first UPDATE as well.
START TRANSACTION;

UPDATE Accounts
SET Balance = Balance - 500
WHERE Account_ID = 101;

UPDATE Accounts
SET Balance = Balance + 500
WHERE Account_ID = 999;

ROLLBACK;

SELECT * FROM Accounts;

-- 5. Isolation level examples.
-- Run each SET TRANSACTION statement before starting its transaction.
SET TRANSACTION ISOLATION LEVEL READ COMMITTED;
START TRANSACTION;
SELECT * FROM Accounts;
COMMIT;

SET TRANSACTION ISOLATION LEVEL REPEATABLE READ;
START TRANSACTION;
SELECT * FROM Accounts;
COMMIT;

SET TRANSACTION ISOLATION LEVEL SERIALIZABLE;
START TRANSACTION;
SELECT * FROM Accounts;
COMMIT;

-- 6. Concurrency anomaly demonstration.
-- Open TWO SQL sessions connected to the same database.
--
-- SESSION 1:
-- START TRANSACTION;
-- SELECT Balance FROM Accounts WHERE Account_ID = 101;
--
-- SESSION 2 (while Session 1 is still open):
-- START TRANSACTION;
-- UPDATE Accounts
-- SET Balance = Balance - 500
-- WHERE Account_ID = 101;
-- COMMIT;
--
-- SESSION 1 (run again before committing Session 1):
-- SELECT Balance FROM Accounts WHERE Account_ID = 101;
-- COMMIT;
--
-- Under the default InnoDB REPEATABLE READ isolation level, Session 1's
-- consistent read normally sees its original snapshot. Under READ
-- COMMITTED, the second read can see Session 2's committed update.
-- To observe the READ COMMITTED behavior, set that isolation level
-- for Session 1 before starting its transaction.

SELECT * FROM Accounts;