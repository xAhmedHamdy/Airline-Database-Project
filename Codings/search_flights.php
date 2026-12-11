<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once "dbconnection.php";

$con = get_db_connection();
$in = json_decode(file_get_contents("php://input"), true) ?? [];

$airlineName = "Sky Wings";

function airportCode($text) {
    if (preg_match('/\((\w{3})\)/', (string)$text, $m)) {
        return strtoupper($m[1]);
    }
    return strtoupper(substr(trim((string)$text), 0, 3));
}

function priceFromMinutes($minutes) {
    return round(80 + $minutes * 0.9, 2);
}

try {
    $from = airportCode($in['from'] ?? '');
    $to = airportCode($in['to'] ?? '');
    $date = substr((string)($in['departDate'] ?? ''), 0, 10);

    $sql = "SELECT f.flight_id, f.flight_number, f.departure_time, f.arrival_time,
                   DATEDIFF(MINUTE,
                          SWITCHOFFSET(CAST(f.departure_time AS DATETIMEOFFSET), '+00:00'),
                          SWITCHOFFSET(CAST(f.arrival_time AS DATETIMEOFFSET), '+00:00')) AS duration_min,
                   da.iata_code AS from_code, da.city AS from_city,
                   aa.iata_code AS to_code, aa.city AS to_city
            FROM Flights f
            JOIN Airports da ON da.airport_id = f.departure_airport_id
            JOIN Airports aa ON aa.airport_id = f.arrival_airport_id
            WHERE da.iata_code = :from_code
              AND aa.iata_code = :to_code
              AND f.current_status <> 'Cancelled'";

    $params = [':from_code' => $from, ':to_code' => $to];

    if ($date !== '') {
        $sql .= " AND CAST(f.departure_time AS DATE) = :flight_date";
        $params[':flight_date'] = $date;
    }

    $sql .= " ORDER BY f.departure_time ASC";

    $st = $con->prepare($sql);
    $st->execute($params);
    $rows = $st->fetchAll(PDO::FETCH_ASSOC);

    $flights = [];

    foreach ($rows as $r) {
        $dep = (string)$r['departure_time'];
        $arr = (string)$r['arrival_time'];
        $min = max(0, (int)$r['duration_min']);

        $flights[] = [
            "id" => (int)$r['flight_id'],
            "flightNo" => $r['flight_number'],
            "airline" => $airlineName,
            "fromCode" => $r['from_code'],
            "fromCity" => $r['from_city'],
            "toCode" => $r['to_code'],
            "toCity" => $r['to_city'],
            "date" => substr($dep, 0, 10),
            "departTime" => substr($dep, 11, 5),
            "arriveTime" => substr($arr, 11, 5),
            "durationMin" => $min,
            "stops" => 0,
            "price" => priceFromMinutes($min),
            "refundable" => false
        ];
    }

    echo json_encode($flights);

} catch (Throwable $e) {
    http_response_code(500);
    echo json_encode(["error" => $e->getMessage()]);
}
