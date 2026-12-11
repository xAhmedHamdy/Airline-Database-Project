<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once "dbconnection.php";
$con = get_db_connection();

try {
    // "FLY-5" -> 5
    $id = (int)preg_replace('/\D/', '', (string)($_GET['booking_id'] ?? ''));
    if (!$id) {
        throw new Exception("Missing booking number");
    }

    // أول حجز (الرقم اللي اتعرض للمستخدم)
    $st = $con->prepare("SELECT passenger_id, flight_id FROM Bookings WHERE booking_id = ?");
    $st->execute([$id]);
    $first = $st->fetch();
    $st->closeCursor();

    if (!$first) {
        http_response_code(404);
        echo json_encode(["error" => "Booking not found"]);
        exit;
    }

    // كل مقاعد نفس الراكب على نفس الرحلة
    $st = $con->prepare(
        "SELECT p.first_name, p.last_name,
                f.flight_number, f.departure_time,
                da.iata_code AS from_code, da.city AS from_city,
                aa.iata_code AS to_code,   aa.city AS to_city,
                b.seat_number, s.seat_class
         FROM Bookings b
         JOIN Passengers p ON p.passenger_id = b.passenger_id
         JOIN Flights f    ON f.flight_id = b.flight_id
         JOIN Airports da  ON da.airport_id = f.departure_airport_id
         JOIN Airports aa  ON aa.airport_id = f.arrival_airport_id
         JOIN Seats s      ON s.aircraft_id = b.aircraft_id AND s.seat_number = b.seat_number
         WHERE b.passenger_id = ? AND b.flight_id = ?
           AND b.booking_status <> 'Cancelled'
         ORDER BY b.booking_id"
    );
    $st->execute([$first['passenger_id'], $first['flight_id']]);
    $rows = $st->fetchAll(PDO::FETCH_ASSOC);

    if (!$rows) {
        http_response_code(404);
        echo json_encode(["error" => "Booking is cancelled"]);
        exit;
    }

    $r = $rows[0];
    $dep = (string)$r['departure_time'];
    $last = $r['last_name'] === '-' ? '' : $r['last_name'];

    echo json_encode([
        "bookingId" => "FLY-" . $id,
        "passenger" => trim($r['first_name'] . ' ' . $last),
        "from"      => $r['from_code'],
        "to"        => $r['to_code'],
        "fromCity"  => $r['from_city'],
        "toCity"    => $r['to_city'],
        "date"      => substr($dep, 0, 10),
        "time"      => substr($dep, 11, 5),
        "gate"      => "B2",
        "seats"     => implode(", ", array_column($rows, 'seat_number')),
        "flightNo"  => $r['flight_number'],
        "cabin"     => $r['seat_class']
    ]);

} catch (Throwable $e) {
    http_response_code(400);
    echo json_encode(["error" => $e->getMessage()]);
}