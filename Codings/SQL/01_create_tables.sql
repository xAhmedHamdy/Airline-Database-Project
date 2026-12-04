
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

