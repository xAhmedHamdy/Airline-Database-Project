<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once "dbconnection.php";

$con = get_db_connection();
$in = json_decode(file_get_contents("php://input"), true);

try {
    $flightId = (int)($in['flight']['id'] ?? 0);
    $seats = $in['seats'] ?? [];
    $name = trim($in['passengerName'] ?? '');
    $total = (float)($in['total'] ?? 0);

    if (!$flightId || !$seats || $name === '') {
        throw new Exception("Missing data");
    }

    $con->beginTransaction();

    $st = $con->prepare("SELECT aircraft_id FROM Flights WHERE flight_id = ?");
    $st->execute([$flightId]);
    $aircraftId = $st->fetchColumn();

    if (!$aircraftId) {
        throw new Exception("Flight not found");
    }

    $parts = explode(' ', $name, 2);

    $st = $con->prepare(
        "INSERT INTO Passengers (first_name, last_name, passport_number)
         OUTPUT INSERTED.passenger_id
         VALUES (?, ?, ?)"
    );
    $st->execute([$parts[0], $parts[1] ?? '-', 'TMP-' . strtoupper(uniqid())]);
    $passengerId = $st->fetchColumn();
    $st->closeCursor();

    $perSeat = round($total / count($seats), 2);
    $firstId = null;

    $st = $con->prepare(
        "INSERT INTO Bookings
            (passenger_id, flight_id, aircraft_id, seat_number,
             booking_date, ticket_price, booking_status)
         OUTPUT INSERTED.booking_id
         VALUES (?, ?, ?, ?, SYSDATETIMEOFFSET(), ?, 'Confirmed')"
    );

    foreach ($seats as $seat) {
        $st->execute([$passengerId, $flightId, $aircraftId, $seat, $perSeat]);
        $id = $st->fetchColumn();
        $st->closeCursor();

        if ($firstId === null) {
            $firstId = $id;
        }
    }

    $con->commit();
    echo json_encode(["bookingId" => "FLY-" . $firstId]);

} catch (Throwable $e) {
    if ($con->inTransaction()) {
        $con->rollBack();
    }
    http_response_code(400);
    echo json_encode(["error" => $e->getMessage()]);
}
