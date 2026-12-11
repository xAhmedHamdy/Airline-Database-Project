<?php
header("Content-Type: application/json");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') exit;

require_once "dbconnection.php";
$con = get_db_connection();
$in = json_decode(file_get_contents("php://input"), true) ?? [];

try {
    $bookingId = (int)preg_replace('/\D/', '', (string)($in['bookingId'] ?? ''));
    $amount    = (float)($in['amount'] ?? 0);

    if (!$bookingId || $amount <= 0) {
        throw new Exception("Missing booking or amount");
    }

    // القيم المسموحة في الجدول: Cash / Credit Card / Bank Transfer
    $method = ($in['method'] ?? '') === 'PayPal' ? 'Bank Transfer' : 'Credit Card';

    $st = $con->prepare(
        "INSERT INTO Payments (booking_id, amount, payment_date, payment_method, payment_status)
         VALUES (?, ?, SYSDATETIMEOFFSET(), ?, 'Completed')"
    );
    $st->execute([$bookingId, $amount, $method]);

    echo json_encode(["paid" => true]);

} catch (Throwable $e) {
    http_response_code(400);
    echo json_encode(["error" => $e->getMessage()]);
}