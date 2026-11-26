-- EXPERIMENT 9
-- Aim: Create at least 5000 railway booking records. Compare query plans
-- before and after single-column and composite indexes using EXPLAIN.

DROP PROCEDURE IF EXISTS InsertBookings;
DROP TABLE IF EXISTS Railway_Booking;

CREATE TABLE Railway_Booking (
    Booking_ID INT PRIMARY KEY,
    Passenger_Name VARCHAR(50),
    Train_No INT,
    Source VARCHAR(50),
    Destination VARCHAR(50),
    Journey_Date DATE,
    Seat_No INT,
    Fare DECIMAL(10,2)
);

-- Generate 5000 sample bookings.
DELIMITER //
CREATE PROCEDURE InsertBookings()
BEGIN
    DECLARE i INT DEFAULT 1;

    WHILE i <= 5000 DO
        INSERT INTO Railway_Booking VALUES (
            i,
            CONCAT('Passenger_', i),
            12000 + (i % 20),
            'Delhi',
            'Lucknow',
            DATE_ADD('2026-01-01', INTERVAL (i % 365) DAY),
            i % 100,
            500 + (i % 1500)
        );

        SET i = i + 1;
    END WHILE;
END//
DELIMITER ;

CALL InsertBookings();

SELECT COUNT(*) AS Total_Bookings FROM Railway_Booking;
SELECT * FROM Railway_Booking LIMIT 20;

-- 1. Query plan before indexing.
EXPLAIN
SELECT * FROM Railway_Booking
WHERE Train_No = 12005;

-- 2. Create a single-column index and inspect the plan.
CREATE INDEX idx_train
ON Railway_Booking(Train_No);

EXPLAIN
SELECT * FROM Railway_Booking
WHERE Train_No = 12005;

-- 3. Create a composite index and inspect a two-condition query.
CREATE INDEX idx_train_date
ON Railway_Booking(Train_No, Journey_Date);

EXPLAIN
SELECT * FROM Railway_Booking
WHERE Train_No = 12005
  AND Journey_Date = '2026-03-15';

-- 4. Performance comparison queries.
SELECT * FROM Railway_Booking
WHERE Train_No = 12005;

SELECT * FROM Railway_Booking
WHERE Train_No = 12005
  AND Journey_Date = '2026-03-15';

-- Optional: MySQL 8.0.18+ supports EXPLAIN ANALYZE for actual timing.
-- EXPLAIN ANALYZE
-- SELECT * FROM Railway_Booking
-- WHERE Train_No = 12005 AND Journey_Date = '2026-03-15';