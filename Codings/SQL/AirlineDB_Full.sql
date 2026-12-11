USE master;
GO
IF DB_ID('AirlineDB') IS NOT NULL
BEGIN
    ALTER DATABASE AirlineDB SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE AirlineDB;
END
GO
CREATE DATABASE AirlineDB;
GO
USE AirlineDB;
GO

-- 2.1 Airports
CREATE TABLE Airports (
    airport_id    INT IDENTITY(1,1) NOT NULL,
    airport_name  VARCHAR(100)      NOT NULL,
    city          VARCHAR(80)       NOT NULL,
    country       VARCHAR(80)       NOT NULL,
    iata_code     CHAR(3)           NOT NULL,
    CONSTRAINT PK_Airports       PRIMARY KEY (airport_id),
    CONSTRAINT UQ_Airports_iata  UNIQUE (iata_code)
);
GO

-- 2.2 Aircrafts
CREATE TABLE Aircrafts (
    aircraft_id         INT IDENTITY(1,1) NOT NULL,
    registration_number VARCHAR(20)       NOT NULL,
    manufacturer        VARCHAR(50)       NOT NULL,
    model               VARCHAR(50)       NOT NULL,
    manufacturing_year  SMALLINT          NULL,
    capacity            INT               NOT NULL,
    CONSTRAINT PK_Aircrafts      PRIMARY KEY (aircraft_id),
    CONSTRAINT UQ_Aircrafts_reg  UNIQUE (registration_number),
    CONSTRAINT CK_Aircrafts_year CHECK (manufacturing_year BETWEEN 1900 AND 2100),
    CONSTRAINT CK_Aircrafts_cap  CHECK (capacity > 0)
);
GO

-- 2.3 Employees
CREATE TABLE Employees (
    employee_id INT IDENTITY(1,1) NOT NULL,
    first_name  VARCHAR(50)       NOT NULL,
    last_name   VARCHAR(50)       NOT NULL,
    job_role    VARCHAR(30)       NOT NULL,
    hire_date   DATE              NOT NULL,
    salary      DECIMAL(10,2)     NULL,
    CONSTRAINT PK_Employees      PRIMARY KEY (employee_id),
    CONSTRAINT CK_Employees_role CHECK (job_role IN ('Captain','Co-Pilot','Flight Attendant')),
    CONSTRAINT CK_Employees_sal  CHECK (salary >= 0)
);
GO

-- 2.4 Passengers
CREATE TABLE Passengers (
    passenger_id    INT IDENTITY(1,1) NOT NULL,
    first_name      VARCHAR(50)       NOT NULL,
    last_name       VARCHAR(50)       NOT NULL,
    passport_number VARCHAR(20)       NOT NULL,
    nationality     VARCHAR(50)       NULL,
    date_of_birth   DATE              NULL,
    email           VARCHAR(254)      NULL,
    phone           VARCHAR(20)       NULL,
    CONSTRAINT PK_Passengers          PRIMARY KEY (passenger_id),
    CONSTRAINT UQ_Passengers_passport UNIQUE (passport_number)
);
GO

CREATE TABLE Flights (
    flight_id            INT IDENTITY(1,1) NOT NULL,
    flight_number        VARCHAR(10)       NOT NULL,
    departure_airport_id INT               NOT NULL,
    arrival_airport_id   INT               NOT NULL,
    aircraft_id          INT               NOT NULL,
    departure_time       DATETIMEOFFSET    NOT NULL,
    arrival_time         DATETIMEOFFSET    NOT NULL,
    current_status       VARCHAR(20)       NOT NULL,
    CONSTRAINT PK_Flights          PRIMARY KEY (flight_id),
    CONSTRAINT FK_Flights_DepAp    FOREIGN KEY (departure_airport_id) REFERENCES Airports(airport_id),
    CONSTRAINT FK_Flights_ArrAp    FOREIGN KEY (arrival_airport_id)   REFERENCES Airports(airport_id),
    CONSTRAINT FK_Flights_Aircraft FOREIGN KEY (aircraft_id)          REFERENCES Aircrafts(aircraft_id),
    CONSTRAINT UQ_Flights_flight_aircraft UNIQUE (flight_id, aircraft_id),
    CONSTRAINT CK_Flights_route    CHECK (departure_airport_id <> arrival_airport_id),
    CONSTRAINT CK_Flights_times    CHECK (arrival_time > departure_time),
    CONSTRAINT CK_Flights_status   CHECK (current_status IN
        ('Scheduled','Delayed','Boarding','Departed','Arrived','Cancelled'))
);
GO
-- 3.1 Seats 
CREATE TABLE Seats (
    aircraft_id INT         NOT NULL,
    seat_number VARCHAR(5)  NOT NULL,
    seat_class  VARCHAR(20) NOT NULL,
    CONSTRAINT PK_Seats          PRIMARY KEY (aircraft_id, seat_number),
    CONSTRAINT FK_Seats_Aircraft FOREIGN KEY (aircraft_id) REFERENCES Aircrafts(aircraft_id),
    CONSTRAINT CK_Seats_class    CHECK (seat_class IN ('Economy','Business','First'))
);
GO

-- 3.2 Aircraft_Maintenance 
CREATE TABLE Aircraft_Maintenance (
    aircraft_id      INT           NOT NULL,
    maintenance_no   INT           NOT NULL,
    maintenance_date DATE          NOT NULL,
    maintenance_type VARCHAR(50)   NOT NULL,
    description      VARCHAR(255)  NULL,
    cost             DECIMAL(10,2) NULL,
    CONSTRAINT PK_AircraftMaint       PRIMARY KEY (aircraft_id, maintenance_no),
    CONSTRAINT FK_AircraftMaint_Air   FOREIGN KEY (aircraft_id) REFERENCES Aircrafts(aircraft_id)
        ON DELETE CASCADE,
    CONSTRAINT CK_AircraftMaint_no    CHECK (maintenance_no > 0),
    CONSTRAINT CK_AircraftMaint_cost  CHECK (cost >= 0)
);
GO

-- 3.3 Flight_Status_History 
CREATE TABLE Flight_Status_History (
    flight_id   INT            NOT NULL,
    status_time DATETIMEOFFSET NOT NULL,
    status      VARCHAR(20)    NOT NULL,
    reason      VARCHAR(255)   NULL,
    CONSTRAINT PK_FlightStatusHist   PRIMARY KEY (flight_id, status_time),
    CONSTRAINT FK_FlightStatusHist_F FOREIGN KEY (flight_id) REFERENCES Flights(flight_id)
        ON DELETE CASCADE,
    CONSTRAINT CK_FlightStatusHist_s CHECK (status IN
        ('Scheduled','Delayed','Boarding','Departed','Arrived','Cancelled'))
);
GO

/* ---------------------------------------------------------------------
   4) Bookings 
   --------------------------------------------------------------------- */
CREATE TABLE Bookings (
    booking_id     INT IDENTITY(1,1) NOT NULL,
    passenger_id   INT               NOT NULL,
    flight_id      INT               NOT NULL,
    aircraft_id    INT               NOT NULL,
    seat_number    VARCHAR(5)        NOT NULL,
    booking_date   DATETIMEOFFSET    NOT NULL,
    ticket_price   DECIMAL(10,2)     NOT NULL,
    booking_status VARCHAR(20)       NOT NULL,
    CONSTRAINT PK_Bookings           PRIMARY KEY (booking_id),
    CONSTRAINT FK_Bookings_Passenger FOREIGN KEY (passenger_id) REFERENCES Passengers(passenger_id),
    CONSTRAINT FK_Bookings_Flight    FOREIGN KEY (flight_id, aircraft_id)
                                     REFERENCES Flights(flight_id, aircraft_id),
    CONSTRAINT FK_Bookings_Seat      FOREIGN KEY (aircraft_id, seat_number)
                                     REFERENCES Seats(aircraft_id, seat_number),
    CONSTRAINT CK_Bookings_price     CHECK (ticket_price >= 0),
    CONSTRAINT CK_Bookings_status    CHECK (booking_status IN ('Pending','Confirmed','Cancelled'))
);
GO
CREATE UNIQUE INDEX UX_Bookings_ActiveSeat
    ON Bookings (flight_id, seat_number)
    WHERE booking_status <> 'Cancelled';
GO

-- 5.1 Flight_Crew 
CREATE TABLE Flight_Crew (
    flight_id     INT         NOT NULL,
    employee_id   INT         NOT NULL,
    assigned_role VARCHAR(30) NOT NULL,
    CONSTRAINT PK_FlightCrew      PRIMARY KEY (flight_id, employee_id),
    CONSTRAINT FK_FlightCrew_F    FOREIGN KEY (flight_id)   REFERENCES Flights(flight_id),
    CONSTRAINT FK_FlightCrew_E    FOREIGN KEY (employee_id) REFERENCES Employees(employee_id),
    CONSTRAINT CK_FlightCrew_role CHECK (assigned_role IN ('Captain','Co-Pilot','Flight Attendant'))
);
GO

-- 5.2 Baggage 
CREATE TABLE Baggage (
    booking_id   INT          NOT NULL,
    baggage_no   INT          NOT NULL,
    weight_kg    DECIMAL(5,2) NOT NULL,
    baggage_type VARCHAR(20)  NOT NULL,
    CONSTRAINT PK_Baggage         PRIMARY KEY (booking_id, baggage_no),
    CONSTRAINT FK_Baggage_Booking FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id)
        ON DELETE CASCADE,
    CONSTRAINT CK_Baggage_no      CHECK (baggage_no > 0),
    CONSTRAINT CK_Baggage_weight  CHECK (weight_kg >= 0),
    CONSTRAINT CK_Baggage_type    CHECK (baggage_type IN ('Checked','Carry-on'))
);
GO

-- 5.3 Payments
CREATE TABLE Payments (
    payment_id     INT IDENTITY(1,1) NOT NULL,
    booking_id     INT               NOT NULL,
    amount         DECIMAL(10,2)     NOT NULL,
    payment_date   DATETIMEOFFSET    NOT NULL,
    payment_method VARCHAR(20)       NOT NULL,
    payment_status VARCHAR(20)       NOT NULL,
    CONSTRAINT PK_Payments         PRIMARY KEY (payment_id),
    CONSTRAINT FK_Payments_Booking FOREIGN KEY (booking_id) REFERENCES Bookings(booking_id),
    CONSTRAINT CK_Payments_amount  CHECK (amount > 0),
    CONSTRAINT CK_Payments_method  CHECK (payment_method IN ('Cash','Credit Card','Bank Transfer')),
    CONSTRAINT CK_Payments_status  CHECK (payment_status IN ('Pending','Completed','Failed','Refunded'))
);
GO

/* =====================================================================
   TRIGGERS & STORED PROCEDURES
   ===================================================================== */
CREATE OR ALTER TRIGGER trg_Seats_Capacity
ON Seats
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM Aircrafts a
        WHERE a.aircraft_id IN (SELECT aircraft_id FROM inserted)
          AND (SELECT COUNT(*) FROM Seats s WHERE s.aircraft_id = a.aircraft_id) > a.capacity
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50001, 'Seat count exceeds the aircraft capacity.', 1;
    END
END
GO

CREATE OR ALTER TRIGGER trg_Aircrafts_Capacity
ON Aircrafts
AFTER UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF UPDATE(capacity) AND EXISTS (
        SELECT 1
        FROM inserted i
        WHERE (SELECT COUNT(*) FROM Seats s WHERE s.aircraft_id = i.aircraft_id) > i.capacity
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50002, 'Capacity cannot be lower than the number of existing seats.', 1;
    END
END
GO

CREATE OR ALTER TRIGGER trg_Flights_AircraftOverlap
ON Flights
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Flights f
          ON f.aircraft_id = i.aircraft_id
         AND f.flight_id  <> i.flight_id
         AND f.current_status <> 'Cancelled'
         AND i.current_status <> 'Cancelled'
         AND i.departure_time < f.arrival_time
         AND i.arrival_time   > f.departure_time
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50003, 'This aircraft is already assigned to another flight at the same time.', 1;
    END
END
GO

CREATE OR ALTER TRIGGER trg_FlightCrew_Overlap
ON Flight_Crew
AFTER INSERT, UPDATE
AS
BEGIN
    SET NOCOUNT ON;
    IF EXISTS (
        SELECT 1
        FROM inserted i
        JOIN Flights fi        ON fi.flight_id   = i.flight_id
        JOIN Flight_Crew fc    ON fc.employee_id = i.employee_id
                              AND fc.flight_id  <> i.flight_id
        JOIN Flights fo        ON fo.flight_id   = fc.flight_id
        WHERE fi.current_status <> 'Cancelled'
          AND fo.current_status <> 'Cancelled'
          AND fi.departure_time < fo.arrival_time
          AND fi.arrival_time   > fo.departure_time
    )
    BEGIN
        ROLLBACK TRANSACTION;
        THROW 50004, 'This employee is already assigned to another flight at the same time.', 1;
    END
END
GO

CREATE OR ALTER PROCEDURE usp_UpdateFlightStatus
    @flight_id  INT,
    @new_status VARCHAR(20),
    @reason     VARCHAR(255) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SET XACT_ABORT ON;
    BEGIN TRY
        BEGIN TRANSACTION;

        UPDATE Flights
        SET current_status = @new_status
        WHERE flight_id = @flight_id;

        IF @@ROWCOUNT = 0
            THROW 50005, 'Flight not found.', 1;

        INSERT INTO Flight_Status_History (flight_id, status_time, status, reason)
        VALUES (@flight_id, SYSDATETIMEOFFSET(), @new_status, @reason);

        COMMIT TRANSACTION;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0 ROLLBACK TRANSACTION;
        THROW;
    END CATCH
END
GO

PRINT 'Triggers and stored procedure created successfully.';
GO

/* =====================================================================
   SAMPLE DATA & QUERIES
   ===================================================================== */

/* ---------- 1) Airports (ids 1..6) ---------- */
INSERT INTO Airports (airport_name, city, country, iata_code) VALUES
('Cairo International Airport',           'Cairo',    'Egypt',                'CAI'),  -- 1
('London Heathrow Airport',               'London',   'United Kingdom',       'LHR'),  -- 2
('Dubai International Airport',           'Dubai',    'United Arab Emirates', 'DXB'),  -- 3
('John F. Kennedy International Airport', 'New York', 'United States',        'JFK'),  -- 4
('Paris Charles de Gaulle Airport',       'Paris',    'France',               'CDG'),  -- 5
('King Abdulaziz International Airport',  'Jeddah',   'Saudi Arabia',         'JED');  -- 6
GO

/* ---------- 2) Aircrafts (ids 1..4) ---------- */
INSERT INTO Aircrafts (registration_number, manufacturer, model, manufacturing_year, capacity) VALUES
('SU-GDA', 'Airbus', 'A320',     2015, 180),  -- 1
('SU-GDB', 'Boeing', '737-800',  2012, 189),  -- 2
('SU-GDC', 'Airbus', 'A330-300', 2018, 277),  -- 3
('SU-GDD', 'Boeing', '787-9',    2020, 290);  -- 4
GO

/* ---------- 3) Employees (ids 1..10) ---------- */
INSERT INTO Employees (first_name, last_name, job_role, hire_date, salary) VALUES
('Ahmed',   'Hassan', 'Captain',          '2012-03-01', 95000.00),  -- 1
('Karim',   'Nabil',  'Captain',          '2014-07-15', 92000.00),  -- 2
('Omar',    'Said',   'Co-Pilot',         '2018-01-10', 60000.00),  -- 3
('Youssef', 'Adel',   'Co-Pilot',         '2019-05-20', 58000.00),  -- 4
('Mostafa', 'Ramy',   'Co-Pilot',         '2021-09-01', 55000.00),  -- 5
('Mona',    'Fathy',  'Flight Attendant', '2017-02-12', 28000.00),  -- 6
('Salma',   'Khaled', 'Flight Attendant', '2019-11-03', 26000.00),  -- 7
('Nour',    'Ibrahim','Flight Attendant', '2020-06-25', 25000.00),  -- 8
('Hana',    'Mahmoud','Flight Attendant', '2021-01-18', 24500.00),  -- 9
('Dina',    'Samir',  'Flight Attendant', '2022-04-09', 23000.00);  -- 10
GO

/* ---------- 4) Passengers (ids 1..10) ---------- */
INSERT INTO Passengers (first_name, last_name, passport_number, nationality, date_of_birth, email, phone) VALUES
('Said',    'Ali',      'A12345678', 'Egyptian', '1995-04-12', 'said.ali@example.com',   '+201096747701'),  -- 1
('Mariam',  'Tarek',    'A23456789', 'Egyptian', '1998-09-30', 'mariam.t@example.com',   '+201112223344'),  -- 2
('John',    'Smith',    'GB9876543', 'British',  '1985-01-22', 'john.smith@example.com', '+447700900123'),  -- 3
('Fatima',  'Alharbi',  'SA5551234', 'Saudi',    '1990-06-15', 'fatima.h@example.com',   '+966501234567'),  -- 4
('Pierre',  'Dubois',   'FR7418529', 'French',   '1979-11-02', 'pierre.d@example.com',   '+33612345678'),   -- 5
('Khaled',  'Mansour',  'A34567890', 'Egyptian', '1992-03-08', NULL,                     '+201223334455'),  -- 6
('Laila',   'Zaki',     'A45678901', 'Egyptian', '2000-12-25', 'laila.z@example.com',    NULL),             -- 7
('Michael', 'Brown',    'US1122334', 'American', '1988-07-19', 'm.brown@example.com',    '+12125550123'),   -- 8
('Aya',     'Salem',    'A56789012', 'Egyptian', NULL,         'aya.salem@example.com',  '+201555667788'),  -- 9
('Omar',    'Farouk',   'A67890123', 'Egyptian', '1983-08-05', 'omar.f@example.com',     '+201001112233');  -- 10
GO

/* ---------- 5) Flights (ids 1..6) ----------*/
INSERT INTO Flights (flight_number, departure_airport_id, arrival_airport_id, aircraft_id,
                     departure_time, arrival_time, current_status) VALUES
('SW101', 1, 2, 1, '2026-12-10 08:00:00 +02:00', '2026-12-10 11:00:00 +00:00', 'Scheduled'),  -- 1: CAI -> LHR
('SW102', 2, 1, 1, '2026-12-10 14:00:00 +00:00', '2026-12-10 21:00:00 +02:00', 'Scheduled'),  -- 2: LHR -> CAI
('SW201', 1, 3, 2, '2026-12-11 09:00:00 +02:00', '2026-12-11 14:30:00 +04:00', 'Delayed'),    -- 3: CAI -> DXB
('SW301', 1, 4, 3, '2026-12-12 10:00:00 +02:00', '2026-12-12 14:00:00 -05:00', 'Scheduled'),  -- 4: CAI -> JFK
('SW401', 1, 6, 4, '2026-12-03 06:00:00 +02:00', '2026-12-03 08:30:00 +03:00', 'Arrived'),    -- 5: CAI -> JED
('SW202', 3, 1, 2, '2026-12-11 18:00:00 +04:00', '2026-12-11 20:30:00 +02:00', 'Scheduled');  -- 6: DXB -> CAI
GO

/* ---------- 6) Seats ----------*/
INSERT INTO Seats (aircraft_id, seat_number, seat_class)
SELECT a.aircraft_id,
       CONCAT(r.n, l.letter),
       CASE WHEN r.n = 1 THEN 'First'
            WHEN r.n = 2 THEN 'Business'
            ELSE 'Economy' END
FROM Aircrafts a
CROSS JOIN (VALUES (1),(2),(3),(4),(5)) AS r(n)
CROSS JOIN (VALUES ('A'),('B'),('C'),('D'),('E'),('F')) AS l(letter)
WHERE r.n >= 3 OR l.letter IN ('A','B','C','D');
GO

/* ---------- 7) Bookings (ids 1..12) ---------- */
INSERT INTO Bookings (passenger_id, flight_id, aircraft_id, seat_number, booking_date, ticket_price, booking_status) VALUES
(1,  1, 1, '3A', '2026-11-20 10:15:00 +02:00',  8500.00, 'Confirmed'),  -- 1
(2,  1, 1, '3B', '2026-11-21 14:30:00 +02:00',  8500.00, 'Confirmed'),  -- 2
(3,  1, 1, '1A', '2026-11-22 09:00:00 +00:00', 25000.00, 'Confirmed'),  -- 3
(4,  1, 1, '3A', '2026-11-18 16:45:00 +03:00',  8500.00, 'Cancelled'),  -- 4 (نفس كرسي 3A بس ملغي فمسموح)
(5,  2, 1, '4C', '2026-11-23 11:20:00 +01:00',  8200.00, 'Confirmed'),  -- 5
(1,  2, 1, '3A', '2026-11-20 10:20:00 +02:00',  8200.00, 'Confirmed'),  -- 6
(6,  3, 2, '2A', '2026-11-25 12:00:00 +02:00',  6000.00, 'Confirmed'),  -- 7
(7,  3, 2, '5F', '2026-11-26 13:10:00 +02:00',  3500.00, 'Confirmed'),  -- 8
(8,  4, 3, '2B', '2026-11-27 08:30:00 -05:00', 22000.00, 'Confirmed'),  -- 9
(9,  4, 3, '3C', '2026-12-01 17:00:00 +02:00', 14500.00, 'Pending'),    -- 10
(10, 5, 4, '4A', '2026-11-28 09:45:00 +02:00',  2200.00, 'Confirmed'),  -- 11
(2,  6, 2, '5A', '2026-11-29 20:00:00 +02:00',  3400.00, 'Confirmed');  -- 12
GO

/* ---------- 8) Flight_Crew ---------- */
INSERT INTO Flight_Crew (flight_id, employee_id, assigned_role) VALUES
-- SW101
(1, 1, 'Captain'), (1, 3, 'Co-Pilot'), (1, 6, 'Flight Attendant'), (1, 7, 'Flight Attendant'),
-- SW102
(2, 1, 'Captain'), (2, 3, 'Co-Pilot'), (2, 6, 'Flight Attendant'), (2, 7, 'Flight Attendant'),
-- SW201
(3, 2, 'Captain'), (3, 4, 'Co-Pilot'), (3, 8, 'Flight Attendant'), (3, 9, 'Flight Attendant'),
-- SW301
(4, 2, 'Captain'), (4, 4, 'Co-Pilot'), (4, 8, 'Flight Attendant'), (4, 10, 'Flight Attendant'),
-- SW401
(5, 1, 'Captain'), (5, 3, 'Co-Pilot'), (5, 7, 'Flight Attendant'),
-- SW202
(6, 2, 'Captain'), (6, 5, 'Co-Pilot'), (6, 9, 'Flight Attendant');
GO

/* ---------- 9) Flight_Status_History ----------*/
INSERT INTO Flight_Status_History (flight_id, status_time, status, reason) VALUES
(1, '2026-11-01 09:00:00 +02:00', 'Scheduled', 'Flight created'),
(2, '2026-11-01 09:05:00 +02:00', 'Scheduled', 'Flight created'),
(3, '2026-11-05 10:00:00 +02:00', 'Scheduled', 'Flight created'),
(3, '2026-12-04 09:00:00 +02:00', 'Delayed',   'Late arrival of the aircraft'),
(4, '2026-11-05 10:30:00 +02:00', 'Scheduled', 'Flight created'),
(5, '2026-11-01 08:00:00 +02:00', 'Scheduled', 'Flight created'),
(5, '2026-12-03 05:15:00 +02:00', 'Boarding',  NULL),
(5, '2026-12-03 06:10:00 +02:00', 'Departed',  NULL),
(5, '2026-12-03 08:20:00 +03:00', 'Arrived',   NULL),
(6, '2026-11-05 11:00:00 +02:00', 'Scheduled', 'Flight created');
GO

/* ---------- 10) Baggage ---------- */
INSERT INTO Baggage (booking_id, baggage_no, weight_kg, baggage_type) VALUES
(1, 1, 23.50, 'Checked'),
(1, 2,  7.00, 'Carry-on'),
(2, 1, 20.00, 'Checked'),
(3, 1, 30.00, 'Checked'),
(3, 2, 28.50, 'Checked'),
(7, 1, 22.00, 'Checked'),
(9, 1, 25.75, 'Checked'),
(11,1,  6.50, 'Carry-on');
GO

/* ---------- 11) Payments ---------- */
INSERT INTO Payments (booking_id, amount, payment_date, payment_method, payment_status) VALUES
(1,   8500.00, '2026-11-20 10:20:00 +02:00', 'Credit Card',  'Completed'),
(2,   4000.00, '2026-11-21 14:35:00 +02:00', 'Cash',         'Completed'),   -- دفعة أولى
(2,   4500.00, '2026-11-22 12:00:00 +02:00', 'Bank Transfer','Completed'),   -- دفعة تانية لنفس الحجز
(3,  25000.00, '2026-11-22 09:05:00 +00:00', 'Credit Card',  'Completed'),
(4,   8500.00, '2026-11-18 16:50:00 +03:00', 'Credit Card',  'Refunded'),    -- الحجز الملغي
(5,   8200.00, '2026-11-23 11:25:00 +01:00', 'Credit Card',  'Completed'),
(6,   8200.00, '2026-11-20 10:25:00 +02:00', 'Credit Card',  'Completed'),
(7,   6000.00, '2026-11-25 12:05:00 +02:00', 'Bank Transfer','Completed'),
(8,   3500.00, '2026-11-26 13:15:00 +02:00', 'Credit Card',  'Failed'),      -- محاولة فاشلة
(8,   3500.00, '2026-11-26 13:20:00 +02:00', 'Credit Card',  'Completed'),   -- محاولة تانية نجحت
(9,  22000.00, '2026-11-27 08:35:00 -05:00', 'Credit Card',  'Completed'),
(10, 14500.00, '2026-12-01 17:05:00 +02:00', 'Bank Transfer','Pending'),
(11,  2200.00, '2026-11-28 09:50:00 +02:00', 'Cash',         'Completed'),
(12,  3400.00, '2026-11-29 20:05:00 +02:00', 'Credit Card',  'Completed');
GO

/* ---------- 12) Aircraft_Maintenance ---------- */
INSERT INTO Aircraft_Maintenance (aircraft_id, maintenance_no, maintenance_date, maintenance_type, description, cost) VALUES
(1, 1, '2026-06-15', 'Engine Inspection', 'Routine 500-hour engine inspection',     45000.00),
(1, 2, '2026-09-02', 'Tire Replacement',  'Replaced main landing gear tires',       18000.00),
(2, 1, '2026-07-20', 'Cabin Check',       'Seats and cabin systems inspection',     12000.00),
(3, 1, '2026-08-11', 'Engine Inspection', 'Borescope inspection of both engines',   60000.00),
(4, 1, '2026-10-05', 'Avionics Update',   'Software update for navigation system',  30000.00);
GO

PRINT 'Sample data inserted successfully into all tables.';
GO

/* =====================================================================
   عرض الجداول
   ===================================================================== */
SELECT * FROM Airports;
SELECT * FROM Aircrafts;
SELECT * FROM Employees;
SELECT * FROM Passengers;
SELECT * FROM Flights;
SELECT * FROM Seats ORDER BY aircraft_id, seat_number;
SELECT * FROM Bookings;
SELECT * FROM Flight_Crew;
SELECT * FROM Flight_Status_History ORDER BY flight_id, status_time;
SELECT * FROM Baggage;
SELECT * FROM Payments;
SELECT * FROM Aircraft_Maintenance;
GO

/* ---------- استعلام مُجمّع (JOIN) يوضح الربط بين الجداول ---------- */
SELECT  b.booking_id,
        p.first_name + ' ' + p.last_name AS passenger,
        f.flight_number,
        dep.iata_code AS from_airport,
        arr.iata_code AS to_airport,
        f.departure_time,
        b.seat_number,
        s.seat_class,
        b.ticket_price,
        b.booking_status
FROM Bookings b
JOIN Passengers p   ON p.passenger_id = b.passenger_id
JOIN Flights f      ON f.flight_id    = b.flight_id
JOIN Airports dep   ON dep.airport_id = f.departure_airport_id
JOIN Airports arr   ON arr.airport_id = f.arrival_airport_id
JOIN Seats s        ON s.aircraft_id  = b.aircraft_id AND s.seat_number = b.seat_number
ORDER BY b.booking_id;
GO
