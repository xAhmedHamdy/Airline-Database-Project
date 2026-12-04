USE AirlineDB;
GO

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