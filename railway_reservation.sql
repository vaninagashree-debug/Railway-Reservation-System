-- ============================================================
--   RAILWAY RESERVATION SYSTEM
--   DBMS Mini Project | 2nd Year Computer Science
--   SQL Implementation File
-- ============================================================

-- ------------------------------------------------------------
-- 1. CREATE DATABASE
-- ------------------------------------------------------------
CREATE DATABASE IF NOT EXISTS railway_reservation;
USE railway_reservation;

-- ------------------------------------------------------------
-- 2. CREATE TABLES
-- ------------------------------------------------------------

-- STATION Table
CREATE TABLE Station (
    station_id      INT             PRIMARY KEY AUTO_INCREMENT,
    station_name    VARCHAR(100)    NOT NULL,
    city            VARCHAR(80)     NOT NULL,
    state           VARCHAR(80)     NOT NULL,
    platform_count  INT             DEFAULT 1 CHECK (platform_count >= 1)
);

-- TRAIN Table
CREATE TABLE Train (
    train_id        INT             PRIMARY KEY AUTO_INCREMENT,
    train_number    VARCHAR(10)     NOT NULL UNIQUE,
    train_name      VARCHAR(100)    NOT NULL,
    source_station  INT             NOT NULL,
    dest_station    INT             NOT NULL,
    departure_time  TIME            NOT NULL,
    arrival_time    TIME            NOT NULL,
    total_seats     INT             NOT NULL CHECK (total_seats > 0),
    available_seats INT             NOT NULL,
    fare_per_km     DECIMAL(6,2)    NOT NULL,
    CONSTRAINT fk_source FOREIGN KEY (source_station) REFERENCES Station(station_id),
    CONSTRAINT fk_dest   FOREIGN KEY (dest_station)   REFERENCES Station(station_id),
    CONSTRAINT chk_avail CHECK (available_seats <= total_seats)
);

-- PASSENGER Table
CREATE TABLE Passenger (
    passenger_id    INT             PRIMARY KEY AUTO_INCREMENT,
    full_name       VARCHAR(100)    NOT NULL,
    email           VARCHAR(120)    NOT NULL UNIQUE,
    phone           VARCHAR(15)     NOT NULL,
    date_of_birth   DATE            NOT NULL,
    gender          ENUM('Male','Female','Other') NOT NULL,
    address         VARCHAR(250)
);

-- TICKET Table
CREATE TABLE Ticket (
    ticket_id       INT             PRIMARY KEY AUTO_INCREMENT,
    pnr_number      VARCHAR(12)     NOT NULL UNIQUE,
    passenger_id    INT             NOT NULL,
    train_id        INT             NOT NULL,
    journey_date    DATE            NOT NULL,
    seat_number     VARCHAR(8)      NOT NULL,
    class           ENUM('Sleeper','AC-3','AC-2','AC-1','General') NOT NULL,
    fare            DECIMAL(10,2)   NOT NULL,
    booking_date    DATETIME        DEFAULT CURRENT_TIMESTAMP,
    ticket_status   ENUM('Confirmed','Waitlisted','Cancelled') DEFAULT 'Confirmed',
    CONSTRAINT fk_passenger FOREIGN KEY (passenger_id) REFERENCES Passenger(passenger_id),
    CONSTRAINT fk_train     FOREIGN KEY (train_id)     REFERENCES Train(train_id)
);

-- RESERVATION Table
CREATE TABLE Reservation (
    reservation_id  INT             PRIMARY KEY AUTO_INCREMENT,
    ticket_id       INT             NOT NULL UNIQUE,
    passenger_id    INT             NOT NULL,
    reserved_on     DATETIME        DEFAULT CURRENT_TIMESTAMP,
    cancelled_on    DATETIME        NULL,
    payment_method  ENUM('Cash','UPI','Card','NetBanking') NOT NULL,
    payment_status  ENUM('Paid','Pending','Refunded') DEFAULT 'Paid',
    CONSTRAINT fk_res_ticket    FOREIGN KEY (ticket_id)    REFERENCES Ticket(ticket_id),
    CONSTRAINT fk_res_passenger FOREIGN KEY (passenger_id) REFERENCES Passenger(passenger_id)
);

-- TRAIN_STOPS Table (Junction table: Train stops at intermediate stations)
CREATE TABLE Train_Stops (
    stop_id         INT             PRIMARY KEY AUTO_INCREMENT,
    train_id        INT             NOT NULL,
    station_id      INT             NOT NULL,
    stop_number     INT             NOT NULL,
    arrival_time    TIME,
    departure_time  TIME,
    distance_km     DECIMAL(8,2),
    CONSTRAINT fk_stop_train   FOREIGN KEY (train_id)   REFERENCES Train(train_id),
    CONSTRAINT fk_stop_station FOREIGN KEY (station_id) REFERENCES Station(station_id),
    CONSTRAINT uq_train_stop   UNIQUE (train_id, stop_number)
);

-- ------------------------------------------------------------
-- 3. INSERT SAMPLE DATA
-- ------------------------------------------------------------

-- Stations
INSERT INTO Station (station_name, city, state, platform_count) VALUES
('New Delhi Railway Station',   'New Delhi',  'Delhi',         16),
('Mumbai Central',              'Mumbai',     'Maharashtra',   10),
('Chennai Central',             'Chennai',    'Tamil Nadu',     8),
('Howrah Junction',             'Kolkata',    'West Bengal',   23),
('Bengaluru City Junction',     'Bengaluru',  'Karnataka',      8),
('Nagpur Junction',             'Nagpur',     'Maharashtra',    8),
('Bhopal Junction',             'Bhopal',     'Madhya Pradesh', 5),
('Hyderabad Deccan',            'Hyderabad',  'Telangana',      6);

-- Trains
INSERT INTO Train (train_number, train_name, source_station, dest_station, departure_time, arrival_time, total_seats, available_seats, fare_per_km) VALUES
('12951', 'Mumbai Rajdhani',     1, 2, '16:55:00', '08:15:00', 500, 120, 1.25),
('12621', 'Tamil Nadu Express',  1, 3, '22:30:00', '07:20:00', 600, 85,  1.10),
('12301', 'Howrah Rajdhani',     1, 4, '17:00:00', '09:55:00', 480, 200, 1.30),
('12657', 'Bengaluru Express',   1, 5, '21:40:00', '06:00:00', 450, 60,  1.15),
('11061', 'LTT Pawan Express',   2, 4, '05:40:00', '10:15:00', 550, 320, 0.95);

-- Passengers
INSERT INTO Passenger (full_name, email, phone, date_of_birth, gender, address) VALUES
('Arjun Sharma',    'arjun.sharma@email.com',    '9876543210', '1995-04-12', 'Male',   '12, MG Road, New Delhi'),
('Priya Patel',     'priya.patel@email.com',     '9123456789', '1998-11-23', 'Female', '45, Juhu Beach Rd, Mumbai'),
('Rahul Verma',     'rahul.verma@email.com',     '9988776655', '1990-07-08', 'Male',   '78, Anna Salai, Chennai'),
('Sneha Reddy',     'sneha.reddy@email.com',     '9765432100', '2000-02-17', 'Female', '22, Banjara Hills, Hyderabad'),
('Amit Kumar',      'amit.kumar@email.com',      '9654321098', '1987-09-30', 'Male',   '5, Park Street, Kolkata'),
('Divya Nair',      'divya.nair@email.com',      '9543210987', '1993-06-05', 'Female', '90, Residency Rd, Bengaluru'),
('Vikram Singh',    'vikram.singh@email.com',    '9432109876', '1985-12-20', 'Male',   '33, Civil Lines, Nagpur'),
('Kavita Joshi',    'kavita.joshi@email.com',    '9321098765', '2001-03-14', 'Female', '17, MP Nagar, Bhopal');

-- Tickets (PNR format: RRS + 9 digits)
INSERT INTO Ticket (pnr_number, passenger_id, train_id, journey_date, seat_number, class, fare, ticket_status) VALUES
('RRS100000001', 1, 1, '2024-12-20', 'A1-32', 'AC-2',    1875.00, 'Confirmed'),
('RRS100000002', 2, 2, '2024-12-21', 'S4-15', 'Sleeper',  990.00, 'Confirmed'),
('RRS100000003', 3, 3, '2024-12-22', 'B2-08', 'AC-3',    1430.00, 'Confirmed'),
('RRS100000004', 4, 4, '2024-12-23', 'S1-44', 'Sleeper',  862.50, 'Confirmed'),
('RRS100000005', 5, 5, '2024-12-24', 'G1-12', 'General',  380.00, 'Confirmed'),
('RRS100000006', 6, 1, '2024-12-20', 'A2-17', 'AC-1',    2500.00, 'Waitlisted'),
('RRS100000007', 7, 2, '2024-12-21', 'S2-30', 'Sleeper',  990.00, 'Cancelled'),
('RRS100000008', 8, 3, '2024-12-22', 'B1-05', 'AC-3',    1430.00, 'Confirmed');

-- Reservations
INSERT INTO Reservation (ticket_id, passenger_id, payment_method, payment_status) VALUES
(1, 1, 'UPI',        'Paid'),
(2, 2, 'Card',       'Paid'),
(3, 3, 'NetBanking', 'Paid'),
(4, 4, 'UPI',        'Paid'),
(5, 5, 'Cash',       'Paid'),
(6, 6, 'Card',       'Pending'),
(7, 7, 'UPI',        'Refunded'),
(8, 8, 'NetBanking', 'Paid');

-- Train Stops
INSERT INTO Train_Stops (train_id, station_id, stop_number, arrival_time, departure_time, distance_km) VALUES
(1, 1, 1,  NULL,       '16:55:00', 0),
(1, 7, 2, '22:10:00', '22:20:00', 705),
(1, 6, 3, '01:45:00', '01:55:00', 1093),
(1, 2, 4, '08:15:00',  NULL,      1384),
(2, 1, 1,  NULL,       '22:30:00', 0),
(2, 7, 2, '04:00:00', '04:10:00', 705),
(2, 6, 3, '07:30:00', '07:40:00', 1093),
(2, 3, 4, '07:20:00',  NULL,      2186);

-- ------------------------------------------------------------
-- 4. QUERIES
-- ------------------------------------------------------------

-- Q1: BOOK A TICKET
-- Step 1: Check seat availability
SELECT train_id, train_name, available_seats
FROM   Train
WHERE  train_id = 1 AND available_seats > 0;

-- Step 2: Insert ticket
INSERT INTO Ticket (pnr_number, passenger_id, train_id, journey_date, seat_number, class, fare)
VALUES ('RRS100000009', 1, 1, '2024-12-25', 'A3-04', 'AC-2', 1875.00);

-- Step 3: Reduce available seats
UPDATE Train
SET    available_seats = available_seats - 1
WHERE  train_id = 1;

-- Step 4: Record the reservation
INSERT INTO Reservation (ticket_id, passenger_id, payment_method)
VALUES (LAST_INSERT_ID(), 1, 'UPI');


-- Q2: CANCEL A RESERVATION
-- Step 1: Update ticket status to Cancelled
UPDATE Ticket
SET    ticket_status = 'Cancelled'
WHERE  pnr_number = 'RRS100000009';

-- Step 2: Mark reservation cancelled and refunded
UPDATE Reservation r
JOIN   Ticket t ON r.ticket_id = t.ticket_id
SET    r.payment_status = 'Refunded',
       r.cancelled_on   = NOW()
WHERE  t.pnr_number = 'RRS100000009';

-- Step 3: Free up one seat on the train
UPDATE Train t
JOIN   Ticket tk ON t.train_id = tk.train_id
SET    t.available_seats = t.available_seats + 1
WHERE  tk.pnr_number = 'RRS100000009';


-- Q3: VIEW PASSENGER BOOKING DETAILS (by PNR)
SELECT
    t.pnr_number,
    p.full_name,
    p.phone,
    tr.train_name,
    tr.train_number,
    s1.station_name   AS from_station,
    s2.station_name   AS to_station,
    t.journey_date,
    t.seat_number,
    t.class,
    t.fare,
    t.ticket_status,
    r.payment_method,
    r.payment_status
FROM        Ticket      t
JOIN        Passenger   p  ON t.passenger_id = p.passenger_id
JOIN        Train       tr ON t.train_id     = tr.train_id
JOIN        Station     s1 ON tr.source_station = s1.station_id
JOIN        Station     s2 ON tr.dest_station   = s2.station_id
JOIN        Reservation r  ON t.ticket_id    = r.ticket_id
WHERE       t.pnr_number = 'RRS100000001';


-- Q4: SHOW TRAIN SCHEDULE (with all stops)
SELECT
    tr.train_number,
    tr.train_name,
    ts.stop_number,
    st.station_name,
    st.city,
    ts.arrival_time,
    ts.departure_time,
    ts.distance_km
FROM        Train       tr
JOIN        Train_Stops ts ON tr.train_id    = ts.train_id
JOIN        Station     st ON ts.station_id  = st.station_id
WHERE       tr.train_number = '12951'
ORDER BY    ts.stop_number;


-- Q5: LIST ALL PASSENGERS ON A TRAIN (given journey date)
SELECT
    p.passenger_id,
    p.full_name,
    p.gender,
    p.phone,
    t.pnr_number,
    t.seat_number,
    t.class,
    t.ticket_status
FROM        Ticket      t
JOIN        Passenger   p ON t.passenger_id = p.passenger_id
WHERE       t.train_id     = 1
AND         t.journey_date = '2024-12-20'
AND         t.ticket_status <> 'Cancelled'
ORDER BY    t.seat_number;


-- Q6: SEARCH TRAINS BETWEEN TWO STATIONS
SELECT
    tr.train_number,
    tr.train_name,
    s1.station_name  AS source,
    s2.station_name  AS destination,
    tr.departure_time,
    tr.arrival_time,
    tr.available_seats,
    tr.fare_per_km
FROM   Train   tr
JOIN   Station s1 ON tr.source_station = s1.station_id
JOIN   Station s2 ON tr.dest_station   = s2.station_id
WHERE  s1.city = 'New Delhi'
AND    s2.city = 'Mumbai'
AND    tr.available_seats > 0;


-- Q7: REVENUE REPORT PER TRAIN
SELECT
    tr.train_number,
    tr.train_name,
    COUNT(t.ticket_id)          AS total_tickets,
    SUM(CASE WHEN t.ticket_status = 'Confirmed'  THEN 1 ELSE 0 END) AS confirmed,
    SUM(CASE WHEN t.ticket_status = 'Cancelled'  THEN 1 ELSE 0 END) AS cancelled,
    SUM(CASE WHEN t.ticket_status = 'Confirmed'  THEN t.fare ELSE 0 END) AS revenue
FROM   Train  tr
LEFT JOIN Ticket t ON tr.train_id = t.train_id
GROUP BY tr.train_id
ORDER BY revenue DESC;


-- Q8: WAITLISTED PASSENGERS (to auto-confirm on cancellation)
SELECT
    t.ticket_id,
    t.pnr_number,
    p.full_name,
    p.phone,
    t.journey_date,
    t.class
FROM   Ticket     t
JOIN   Passenger  p ON t.passenger_id = p.passenger_id
WHERE  t.train_id     = 1
AND    t.ticket_status = 'Waitlisted'
ORDER BY t.booking_date ASC;

-- ============================================================
-- END OF SQL FILE
-- ============================================================
