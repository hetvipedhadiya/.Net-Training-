-- 1. CREATE DATABASE
CREATE DATABASE movie_booking_system;
USE movie_booking_system_hetvi;


-- 2. USERS TABLE (Stores user details)
CREATE TABLE users (
    user_id INT IDENTITY(1,1) PRIMARY KEY,
    name VARCHAR(100),
    email VARCHAR(100) UNIQUE,
    phone VARCHAR(15),
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);


-- 3. MOVIES TABLE (Stores movie info)
CREATE TABLE movies (
    movie_id INT IDENTITY(1,1) PRIMARY KEY,
    title VARCHAR(200),
    duration INT,
    language VARCHAR(50)
);


-- 4. SHOWS TABLE (Each movie has multiple shows)
CREATE TABLE shows (
    show_id INT IDENTITY(1,1) PRIMARY KEY,
    movie_id INT,
    theatre_name VARCHAR(200),
    show_time DATETIME,
    FOREIGN KEY (movie_id) REFERENCES movies(movie_id)
);


-- 5. SEATS TABLE (Seat layout per show)
CREATE TABLE seats (
    seat_id INT IDENTITY(1,1) PRIMARY KEY,
    show_id INT,
    seat_number VARCHAR(10),
    price DECIMAL(10,2),
    FOREIGN KEY (show_id) REFERENCES shows(show_id)
);


-- 6. SEAT INVENTORY (Core table for locking & booking)
CREATE TABLE seat_inventory (
    id INT IDENTITY(1,1) PRIMARY KEY,
    show_id INT,
    seat_id INT,
    locked_by INT NULL,

    status VARCHAR(20) 
        DEFAULT 'AVAILABLE'
        CHECK (status IN ('AVAILABLE', 'LOCKED', 'BOOKED')),

    lock_time DATETIME NULL,
    lock_expiry DATETIME NULL,
    updated_at DATETIME DEFAULT GETDATE(),

    FOREIGN KEY (show_id) REFERENCES shows(show_id),
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id),
    FOREIGN KEY (locked_by) REFERENCES users(user_id)
);


-- 7. BOOKINGS TABLE
CREATE TABLE bookings (
    booking_id INT IDENTITY(1,1) PRIMARY KEY,
    user_id INT,
    show_id INT,
    total_amount DECIMAL(10,2),

    status VARCHAR(20)
    DEFAULT 'PENDING'
    CHECK (status IN ('PENDING','CONFIRMED','FAILED')),

    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id) REFERENCES users(user_id),
    FOREIGN KEY (show_id) REFERENCES shows(show_id)
);


-- 8. BOOKING SEATS TABLE
CREATE TABLE booking_seats (
    id INT IDENTITY(1,1) PRIMARY KEY,
    booking_id INT,
    seat_id INT,

    FOREIGN KEY (booking_id) REFERENCES bookings(booking_id),
    FOREIGN KEY (seat_id) REFERENCES seats(seat_id)
);


-- 9. INSERT SAMPLE DATA

INSERT INTO users(name,email,phone)
VALUES ('Rahul','rahul@gmail.com','9876543210');

INSERT INTO movies(title,duration,language)
VALUES ('Avengers Endgame',181,'English');

INSERT INTO shows(movie_id,theatre_name,show_time)
VALUES (1,'PVR Gandhidham','2026-04-15 19:00:00');

INSERT INTO seats(show_id,seat_number,price)
VALUES 
(2,'B1',500);,
(1,'A2',200),
(1,'A3',200);

INSERT INTO seat_inventory(show_id,seat_id,status)
VALUES 
(1,1,'AVAILABLE'),
(1,2,'AVAILABLE'),
(1,3,'AVAILABLE');


-- 10. CHECK AVAILABLE SEAT
SELECT * FROM seat_inventory
WHERE seat_id = 1 AND show_id = 1 AND status = 'AVAILABLE';


-- 11. LOCK SEAT
UPDATE seat_inventory
SET status = 'LOCKED',
    locked_by = 1,
    lock_time = GETDATE(),
    lock_expiry = DATEADD(MINUTE, 10, GETDATE())
WHERE seat_id = 1
AND show_id = 1
AND (
    status = 'AVAILABLE'
    OR (status = 'LOCKED' AND lock_expiry < GETDATE())
);



-- 12. CREATE BOOKING
INSERT INTO bookings(user_id,show_id,total_amount,status)
VALUES (1,1,400,'CONFIRMED');


-- 13. MAP SEATS
INSERT INTO booking_seats(booking_id, seat_id)
VALUES 
(1,1),
(1,2);


-- 14. MARK AS BOOKED
UPDATE seat_inventory
SET status = 'BOOKED'
WHERE seat_id IN (1,2)
AND show_id = 1
AND locked_by = 1;


-- 15. RELEASE EXPIRED LOCKS
UPDATE seat_inventory
SET status = 'AVAILABLE',
    locked_by = NULL,
    lock_time = NULL,
    lock_expiry = NULL
WHERE status = 'LOCKED'
AND lock_expiry < GETDATE();


-- 16. FETCH AVAILABLE SEATS
SELECT s.seat_number, s.price
FROM seats s
JOIN seat_inventory si ON s.seat_id = si.seat_id
WHERE si.show_id = 1
AND si.status = 'AVAILABLE';


-- 17. CHECK LOCKED SEAT
SELECT *
FROM seat_inventory
WHERE seat_id = 1
AND show_id = 1
AND status = 'LOCKED'
AND lock_expiry > GETDATE();


-- 18. UNIQUE CONSTRAINT
ALTER TABLE seat_inventory
ADD UNIQUE (show_id, seat_id);


-- 19. INDEX
CREATE INDEX idx_seat_status
ON seat_inventory(status, lock_expiry);


-- 20. STORED PROCEDURE
CREATE OR ALTER PROCEDURE pr_LockSeat
    @user_id INT,
    @seat_id INT,
    @show_id INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 🔥 STEP 1: AUTO RELEASE EXPIRED LOCKS
    EXEC pr_ReleaseExpiredLocks;

    BEGIN TRAN;

    UPDATE seat_inventory WITH (UPDLOCK, HOLDLOCK)
    SET status = 'LOCKED',
        locked_by = @user_id,
        lock_time = GETDATE(),
        lock_expiry = DATEADD(MINUTE, 10, GETDATE())
    WHERE seat_id = @seat_id
      AND show_id = @show_id
      AND status = 'AVAILABLE';

    IF @@ROWCOUNT = 0
    BEGIN
        ROLLBACK TRAN;

        SELECT 
            'FAILED' AS status,
            'Seat already booked or locked' AS message;

        RETURN;
    END

    COMMIT TRAN;

    SELECT 
        'SUCCESS' AS status,
        @user_id AS locked_by,
        @seat_id AS seat_id,
        @show_id AS show_id,
        FORMAT(GETDATE(),'dd-MM-yyyy HH:mm:ss') AS lock_time,
        FORMAT(DATEADD(MINUTE,10,GETDATE()),'dd-MM-yyyy HH:mm:ss') AS lock_expiry;
END;

CREATE OR ALTER PROCEDURE pr_ReleaseExpiredLocks
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE seat_inventory
    SET 
        status = 'AVAILABLE',
        locked_by = NULL,
        lock_time = NULL,
        lock_expiry = NULL,
        updated_at = GETDATE()
    WHERE status = 'LOCKED'
      AND lock_expiry < GETDATE();
END;

CREATE OR ALTER PROCEDURE pr_GetAvailableSeats 1
    @show_id INT
AS
BEGIN
    SET NOCOUNT ON;

    -- 🔥 AUTO RELEASE FIRST
    EXEC pr_ReleaseExpiredLocks;

    SELECT 
        s.seat_id,
        s.seat_number,
        s.price,
        si.status
    FROM seats s
    JOIN seat_inventory si ON s.seat_id = si.seat_id
    WHERE si.show_id = @show_id
      AND si.status = 'AVAILABLE';

    SELECT 
        COUNT(*) AS available_seat_count
    FROM seat_inventory
    WHERE show_id = @show_id
      AND status = 'AVAILABLE';
END;



select * from seats
select * from shows

-- 21. EXECUTE PROCEDURE
EXEC pr_LockSeat 1, 3, 1;

EXEC pr_GetAvailableSeats 1;



-- 22. CHECK DATA
SELECT * FROM users;

SELECT seat_id, status, locked_by, lock_expiry
FROM seat_inventory
WHERE seat_id = 2 AND show_id = 1;


-- 23. FINAL BOOKING
UPDATE seat_inventory
SET status = 'BOOKED'
WHERE seat_id = 2
AND show_id = 1
AND locked_by = 1;


-- 24. AUDIT TABLE
CREATE TABLE seat_inventory_audit (
    audit_id INT IDENTITY(1,1) PRIMARY KEY,
    seat_id INT,
    old_status VARCHAR(20),
    new_status VARCHAR(20),
    changed_at DATETIME DEFAULT GETDATE()
);


-- 25. AUDIT TRIGGER
CREATE OR ALTER TRIGGER trg_seat_audit
ON seat_inventory
AFTER UPDATE
AS
BEGIN
    INSERT INTO seat_inventory_audit(
        seat_id,
        old_status,
        new_status,
        changed_at
    )
    SELECT 
        d.seat_id,
        d.status,
        i.status,
        GETDATE()
    FROM deleted d
    JOIN inserted i ON d.id = i.id;
END;


-- CHECK AUDIT LOG
SELECT * FROM seat_inventory_audit
ORDER BY changed_at DESC;