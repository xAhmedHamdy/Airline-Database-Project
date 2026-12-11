
USE AirlineDB;
GO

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
