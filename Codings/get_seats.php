<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once "dbconnection.php";

$con = get_db_connection();

try {
    $flightId = (int)($_GET['flight_id'] ?? 0);

    if (!$flightId) {
        throw new Exception("Missing flight_id");
    }

    $st = $con->prepare(
        "SELECT seat_number
         FROM Bookings
         WHERE flight_id = :flight_id
           AND booking_status <> 'Cancelled'"
    );
    $st->execute([':flight_id' => $flightId]);

    echo json_encode(["unavailable" => $st->fetchAll(PDO::FETCH_COLUMN)]);

} catch (Throwable $e) {
    http_response_code(400);
    echo json_encode(["error" => $e->getMessage()]);
}
