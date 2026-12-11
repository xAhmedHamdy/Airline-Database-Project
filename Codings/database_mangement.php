
<?php
require_once "dbconnection.php";

$con = get_db_connection();

if (!($con instanceof PDO)) {
    die("Database Connection Error");
}

// SQL Server identifier quoting
function qi($name) {
    return '[' . str_replace(']', ']]', $name) . ']';
}

// Escape output
function e($value) {
    return htmlspecialchars((string)($value ?? ''), ENT_QUOTES, 'UTF-8');
}

// Database Schema
$schema = [

    'Airports' => [
        'pk' => ['airport_id'],
        'auto' => ['airport_id'],
        'fields' => [
            'airport_name' => ['label' => 'Airport Name', 'type' => 'text', 'required' => true],
            'city' => ['label' => 'City', 'type' => 'text', 'required' => true],
            'country' => ['label' => 'Country', 'type' => 'text', 'required' => true],
            'iata_code' => ['label' => 'IATA Code (3 chars)', 'type' => 'text', 'maxlength' => 3, 'required' => true],
        ],
    ],

    'Aircrafts' => [
        'pk' => ['aircraft_id'],
        'auto' => ['aircraft_id'],
        'fields' => [
            'registration_number' => ['label' => 'Registration No.', 'type' => 'text', 'required' => true],
            'manufacturer' => ['label' => 'Manufacturer', 'type' => 'text', 'required' => true],
            'model' => ['label' => 'Model', 'type' => 'text', 'required' => true],
            'manufacturing_year' => ['label' => 'Manufacturing Year', 'type' => 'number', 'min' => 1900, 'max' => 2100, 'required' => false],
            'capacity' => ['label' => 'Capacity', 'type' => 'number', 'min' => 1, 'required' => true],
        ],
    ],

    'Employees' => [
        'pk' => ['employee_id'],
        'auto' => ['employee_id'],
        'fields' => [
            'first_name' => ['label' => 'First Name', 'type' => 'text', 'required' => true],
            'last_name' => ['label' => 'Last Name', 'type' => 'text', 'required' => true],
            'job_role' => ['label' => 'Job Role', 'type' => 'select', 'options' => ['Captain', 'Co-Pilot', 'Flight Attendant'], 'required' => true],
            'hire_date' => ['label' => 'Hire Date', 'type' => 'date', 'required' => true],
            'salary' => ['label' => 'Salary', 'type' => 'number', 'step' => '0.01', 'min' => 0, 'required' => false],
        ],
    ],

    'Passengers' => [
        'pk' => ['passenger_id'],
        'auto' => ['passenger_id'],
        'fields' => [
            'first_name' => ['label' => 'First Name', 'type' => 'text', 'required' => true],
            'last_name' => ['label' => 'Last Name', 'type' => 'text', 'required' => true],
            'passport_number' => ['label' => 'Passport Number', 'type' => 'text', 'required' => true],
            'nationality' => ['label' => 'Nationality', 'type' => 'text', 'required' => false],
            'date_of_birth' => ['label' => 'Date of Birth', 'type' => 'date', 'required' => false],
            'email' => ['label' => 'Email', 'type' => 'email', 'required' => false],
            'phone' => ['label' => 'Phone', 'type' => 'text', 'required' => false],
        ],
    ],

    'Flights' => [
        'pk' => ['flight_id'],
        'auto' => ['flight_id'],
        'fields' => [
            'flight_number' => ['label' => 'Flight Number', 'type' => 'text', 'required' => true],
            'departure_airport_id' => ['label' => 'Departure Airport', 'type' => 'fk', 'table' => 'Airports', 'val' => 'airport_id', 'text' => 'iata_code', 'required' => true],
            'arrival_airport_id' => ['label' => 'Arrival Airport', 'type' => 'fk', 'table' => 'Airports', 'val' => 'airport_id', 'text' => 'iata_code', 'required' => true],
            'aircraft_id' => ['label' => 'Aircraft', 'type' => 'fk', 'table' => 'Aircrafts', 'val' => 'aircraft_id', 'text' => 'registration_number', 'required' => true],
            'departure_time' => ['label' => 'Departure Time', 'type' => 'datetime-local', 'required' => true],
            'arrival_time' => ['label' => 'Arrival Time', 'type' => 'datetime-local', 'required' => true],
            'current_status' => ['label' => 'Current Status', 'type' => 'select', 'options' => ['Scheduled', 'Delayed', 'Boarding', 'Departed', 'Arrived', 'Cancelled'], 'required' => true],
        ],
    ],

    'Seats' => [
        'pk' => ['aircraft_id', 'seat_number'],
        'auto' => [],
        'fields' => [
            'aircraft_id' => ['label' => 'Aircraft', 'type' => 'fk', 'table' => 'Aircrafts', 'val' => 'aircraft_id', 'text' => 'registration_number', 'required' => true],
            'seat_number' => ['label' => 'Seat Number (e.g. 12A)', 'type' => 'text', 'maxlength' => 5, 'required' => true],
            'seat_class' => ['label' => 'Seat Class', 'type' => 'select', 'options' => ['Economy', 'Business', 'First'], 'required' => true],
        ],
    ],

    'Bookings' => [
        'pk' => ['booking_id'],
        'auto' => ['booking_id'],
        'fields' => [
            'passenger_id' => ['label' => 'Passenger', 'type' => 'fk', 'table' => 'Passengers', 'val' => 'passenger_id', 'text' => 'passport_number', 'required' => true],
            'flight_id' => ['label' => 'Flight', 'type' => 'fk', 'table' => 'Flights', 'val' => 'flight_id', 'text' => 'flight_number', 'required' => true],
            'aircraft_id' => ['label' => 'Aircraft', 'type' => 'fk', 'table' => 'Aircrafts', 'val' => 'aircraft_id', 'text' => 'registration_number', 'required' => true],
            'seat_number' => ['label' => 'Seat Number', 'type' => 'text', 'maxlength' => 5, 'required' => true],
            'booking_date' => ['label' => 'Booking Date', 'type' => 'datetime-local', 'required' => true],
            'ticket_price' => ['label' => 'Ticket Price', 'type' => 'number', 'step' => '0.01', 'min' => 0, 'required' => true],
            'booking_status' => ['label' => 'Booking Status', 'type' => 'select', 'options' => ['Pending', 'Confirmed', 'Cancelled'], 'required' => true],
        ],
    ],

    'Flight_Crew' => [
        'pk' => ['flight_id', 'employee_id'],
        'auto' => [],
        'fields' => [
            'flight_id' => ['label' => 'Flight', 'type' => 'fk', 'table' => 'Flights', 'val' => 'flight_id', 'text' => 'flight_number', 'required' => true],
            'employee_id' => ['label' => 'Employee', 'type' => 'fk', 'table' => 'Employees', 'val' => 'employee_id', 'text' => 'display_name', 'required' => true],
            'assigned_role' => ['label' => 'Assigned Role', 'type' => 'select', 'options' => ['Captain', 'Co-Pilot', 'Flight Attendant'], 'required' => true],
        ],
    ],

    'Flight_Status_History' => [
        'pk' => ['flight_id', 'status_time'],
        'auto' => [],
        'fields' => [
            'flight_id' => ['label' => 'Flight', 'type' => 'fk', 'table' => 'Flights', 'val' => 'flight_id', 'text' => 'flight_number', 'required' => true],
            'status_time' => ['label' => 'Status Time', 'type' => 'datetime-local', 'required' => true],
            'status' => ['label' => 'Status', 'type' => 'select', 'options' => ['Scheduled', 'Delayed', 'Boarding', 'Departed', 'Arrived', 'Cancelled'], 'required' => true],
            'reason' => ['label' => 'Reason', 'type' => 'text', 'required' => false],
        ],
    ],

    'Baggage' => [
        'pk' => ['booking_id', 'baggage_no'],
        'auto' => [],
        'fields' => [
            'booking_id' => ['label' => 'Booking ID', 'type' => 'fk', 'table' => 'Bookings', 'val' => 'booking_id', 'text' => 'booking_id', 'required' => true],
            'baggage_no' => ['label' => 'Baggage No.', 'type' => 'number', 'min' => 1, 'required' => true],
            'weight_kg' => ['label' => 'Weight (kg)', 'type' => 'number', 'step' => '0.01', 'min' => 0, 'required' => true],
            'baggage_type' => ['label' => 'Baggage Type', 'type' => 'select', 'options' => ['Checked', 'Carry-on'], 'required' => true],
        ],
    ],

    'Payments' => [
        'pk' => ['payment_id'],
        'auto' => ['payment_id'],
        'fields' => [
            'booking_id' => ['label' => 'Booking ID', 'type' => 'fk', 'table' => 'Bookings', 'val' => 'booking_id', 'text' => 'booking_id', 'required' => true],
            'amount' => ['label' => 'Amount', 'type' => 'number', 'step' => '0.01', 'min' => 0.01, 'required' => true],
            'payment_date' => ['label' => 'Payment Date', 'type' => 'datetime-local', 'required' => true],
            'payment_method' => ['label' => 'Payment Method', 'type' => 'select', 'options' => ['Cash', 'Credit Card', 'Bank Transfer'], 'required' => true],
            'payment_status' => ['label' => 'Payment Status', 'type' => 'select', 'options' => ['Pending', 'Completed', 'Failed', 'Refunded'], 'required' => true],
        ],
    ],

    'Aircraft_Maintenance' => [
        'pk' => ['aircraft_id', 'maintenance_no'],
        'auto' => [],
        'fields' => [
            'aircraft_id' => ['label' => 'Aircraft', 'type' => 'fk', 'table' => 'Aircrafts', 'val' => 'aircraft_id', 'text' => 'registration_number', 'required' => true],
            'maintenance_no' => ['label' => 'Maintenance No.', 'type' => 'number', 'min' => 1, 'required' => true],
            'maintenance_date' => ['label' => 'Maintenance Date', 'type' => 'date', 'required' => true],
            'maintenance_type' => ['label' => 'Maintenance Type', 'type' => 'text', 'required' => true],
            'description' => ['label' => 'Description', 'type' => 'text', 'required' => false],
            'cost' => ['label' => 'Cost', 'type' => 'number', 'step' => '0.01', 'min' => 0, 'required' => false],
        ],
    ],
];

// Active table
$activeTable = $_GET['table'] ?? 'Airports';

if (!array_key_exists($activeTable, $schema)) {
    $activeTable = 'Airports';
}

$cfg = $schema[$activeTable];

// Convert form values to SQL Server-compatible values
function normalizeInput($type, $val) {
    if ($val === '' || $val === null) {
        return null;
    }

    if ($type === 'datetime-local') {
        $val = str_replace('T', ' ', $val);

        if (strlen($val) === 16) {
            $val .= ':00';
        }

        // Egypt winter timezone offset
        return $val . ' +02:00';
    }

    return $val;
}

// Convert SQL Server DATETIMEOFFSET to datetime-local format
function displayDateTimeLocal($value) {
    if (!$value) {
        return '';
    }

    return substr(str_replace(' ', 'T', (string)$value), 0, 16);
}

// Foreign key options
function getFkOptions(PDO $con, $table, $valCol, $txtCol) {
    try {
        if ($table === 'Employees') {
            $sql = "SELECT [employee_id],
                    CONCAT([first_name], ' ', [last_name]) AS [display_name]
                    FROM [Employees]
                    ORDER BY [employee_id] ASC";

            return $con->query($sql)->fetchAll();
        }

        $cols = ($valCol === $txtCol)
            ? qi($valCol)
            : qi($valCol) . ', ' . qi($txtCol);

        $sql = "SELECT $cols FROM " . qi($table) .
               " ORDER BY " . qi($valCol) . " ASC";

        return $con->query($sql)->fetchAll();

    } catch (PDOException $e) {
        return [];
    }
}

// Validate Booking relationships
function validateBooking(PDO $con, $data) {

    $stmt = $con->prepare(
        "SELECT COUNT(*)
         FROM [Flights]
         WHERE [flight_id] = :flight_id
           AND [aircraft_id] = :aircraft_id"
    );

    $stmt->execute([
        ':flight_id' => $data['flight_id'],
        ':aircraft_id' => $data['aircraft_id']
    ]);

    if ((int)$stmt->fetchColumn() === 0) {
        throw new Exception(
            "The selected aircraft does not belong to the selected flight."
        );
    }

    $stmt = $con->prepare(
        "SELECT COUNT(*)
         FROM [Seats]
         WHERE [aircraft_id] = :aircraft_id
           AND [seat_number] = :seat_number"
    );

    $stmt->execute([
        ':aircraft_id' => $data['aircraft_id'],
        ':seat_number' => $data['seat_number']
    ]);

    if ((int)$stmt->fetchColumn() === 0) {
        throw new Exception(
            "The selected seat does not exist for this aircraft."
        );
    }
}

$flash = null;

// DELETE
if ($_SERVER['REQUEST_METHOD'] === 'POST' &&
    ($_POST['action'] ?? '') === 'delete') {

    $keysJson = json_decode($_POST['pk_values'] ?? '{}', true);

    try {
        if (!is_array($keysJson) || empty($keysJson)) {
            throw new Exception("Invalid primary key values.");
        }

        $whereParts = [];
        $params = [];

        foreach ($cfg['pk'] as $pkCol) {
            if (!array_key_exists($pkCol, $keysJson)) {
                throw new Exception("Missing primary key: $pkCol");
            }

            $whereParts[] = qi($pkCol) . " = :pk_$pkCol";
            $params[":pk_$pkCol"] = $keysJson[$pkCol];
        }

        $sql = "DELETE FROM " . qi($activeTable) .
               " WHERE " . implode(' AND ', $whereParts);

        $stmt = $con->prepare($sql);
        $stmt->execute($params);

        $flash = [
            'type' => 'success',
            'msg' => "Record deleted from $activeTable."
        ];

    } catch (Throwable $e) {
        $flash = [
            'type' => 'danger',
            'msg' => "Delete failed: " . $e->getMessage()
        ];
    }
}

// INSERT / UPDATE
if ($_SERVER['REQUEST_METHOD'] === 'POST' &&
    in_array(($_POST['action'] ?? ''), ['insert', 'update'], true)) {

    $action = $_POST['action'];

    try {
        $data = [];

        foreach ($cfg['fields'] as $col => $meta) {
            $raw = $_POST[$col] ?? null;
            $val = normalizeInput($meta['type'], $raw);

            if ($meta['required'] && ($val === null || $val === '')) {
                throw new Exception(
                    "Field '{$meta['label']}' is required."
                );
            }

            $data[$col] = $val;
        }

        // Validate departure and arrival airports
        if ($activeTable === 'Flights') {
            if ($data['departure_airport_id'] === $data['arrival_airport_id']) {
                throw new Exception(
                    "Departure airport and arrival airport must be different."
                );
            }

            if (
                $data['departure_time'] !== null &&
                $data['arrival_time'] !== null &&
                strtotime($data['arrival_time']) <= strtotime($data['departure_time'])
            ) {
                throw new Exception(
                    "Arrival time must be after departure time."
                );
            }
        }

        // Validate Booking composite foreign keys
        if ($activeTable === 'Bookings') {
            validateBooking($con, $data);
        }

        // INSERT
        if ($action === 'insert') {

            $colsSql = implode(', ', array_map('qi', array_keys($data)));

            $phSql = implode(', ', array_map(
                fn($c) => ":$c",
                array_keys($data)
            ));

            $sql = "INSERT INTO " . qi($activeTable) .
                   " ($colsSql) VALUES ($phSql)";

            $stmt = $con->prepare($sql);
            $stmt->execute($data);

            $flash = [
                'type' => 'success',
                'msg' => "New record added to $activeTable."
            ];

        } else {

            // UPDATE
            $origKeys = json_decode($_POST['orig_pk'] ?? '{}', true);

            if (!is_array($origKeys)) {
                throw new Exception("Invalid original key.");
            }

            $setParts = [];
            $params = [];

            foreach ($data as $col => $val) {
                $setParts[] = qi($col) . " = :set_$col";
                $params[":set_$col"] = $val;
            }

            $whereParts = [];

            foreach ($cfg['pk'] as $pkCol) {
                if (!array_key_exists($pkCol, $origKeys)) {
                    throw new Exception("Missing original primary key: $pkCol");
                }

                $whereParts[] = qi($pkCol) . " = :where_$pkCol";
                $params[":where_$pkCol"] = $origKeys[$pkCol];
            }

            $sql = "UPDATE " . qi($activeTable) .
                   " SET " . implode(', ', $setParts) .
                   " WHERE " . implode(' AND ', $whereParts);

            $stmt = $con->prepare($sql);
            $stmt->execute($params);

            $flash = [
                'type' => 'success',
                'msg' => "Record updated in $activeTable."
            ];
        }

    } catch (Throwable $e) {
        $flash = [
            'type' => 'danger',
            'msg' => "Operation failed: " . $e->getMessage()
        ];
    }
}

// FETCH DATA
$rows = [];
$fetchError = null;

try {
    $allCols = array_keys($cfg['fields']);
    $selectCols = array_unique(array_merge($cfg['pk'], $allCols));

    $sql = "SELECT TOP (200) " .
           implode(', ', array_map('qi', $selectCols)) .
           " FROM " . qi($activeTable);

    $stmt = $con->query($sql);
    $rows = $stmt->fetchAll();

} catch (PDOException $e) {
    $fetchError = $e->getMessage();
}

// Foreign key cache
$fkCache = [];

foreach ($cfg['fields'] as $col => $meta) {
    if ($meta['type'] === 'fk') {
        $fkCache[$col] = getFkOptions(
            $con,
            $meta['table'],
            $meta['val'],
            $meta['text']
        );
    }
}
?>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Airline DB Manager - <?= e($activeTable) ?></title>

    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/css/bootstrap.min.css" rel="stylesheet">

    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">
</head>

<style>
button {
    background-color: #89b4fa;
    color: #11111b;
    border: none;
    padding: 10px 20px;
    border-radius: 6px;
    font-weight: bold;
    cursor: pointer;
    font-size: 14px;
    transition: 0.2s;
}

button:hover {
    background-color: #b4befe;
}

h2 > button > a {
    text-decoration: none;
    color: black;
}
</style>

<body class="bg-light">

<nav class="navbar navbar-dark bg-dark mb-4">
    <div class="container-fluid">
        <span class="navbar-brand mb-0 h1">
            <i class="fa-solid fa-plane-departure me-2"></i>
            Airline Management CRUD
        </span>
    </div>
</nav>

<div class="container pb-5">

    <!-- Table Selection -->
    <div class="card shadow-sm mb-4">
        <div class="card-body">

            <h2>
                <button>
                    <a href="index.php">Return Home</a>
                </button>
            </h2>

            <label class="form-label fw-bold">Select Table:</label>

            <div class="d-flex flex-wrap gap-2">

                <?php foreach ($schema as $tName => $tCfg): ?>

                    <a href="?table=<?= urlencode($tName) ?>"
                       class="btn btn-sm <?= $tName === $activeTable ? 'btn-primary' : 'btn-outline-primary' ?>">

                        <?= e($tName) ?>

                    </a>

                <?php endforeach; ?>

            </div>
        </div>
    </div>

    <?php if ($flash): ?>

        <div class="alert alert-<?= e($flash['type']) ?> alert-dismissible fade show" role="alert">

            <?= e($flash['msg']) ?>

            <button type="button" class="btn-close" data-bs-dismiss="alert"></button>

        </div>

    <?php endif; ?>

    <!-- INSERT FORM -->
    <div class="card shadow-sm mb-4">

        <div class="card-header bg-primary text-white">

            <h5 class="mb-0">
                Add New Record — <?= e($activeTable) ?>
            </h5>

        </div>

        <div class="card-body">

            <form method="POST"
                  action="?table=<?= urlencode($activeTable) ?>"
                  class="row g-3">

                <input type="hidden" name="action" value="insert">

                <?php foreach ($cfg['fields'] as $col => $meta): ?>

                    <div class="col-md-4">

                        <label class="form-label">

                            <?= e($meta['label']) ?>

                            <?= $meta['required'] ? '<span class="text-danger">*</span>' : '' ?>

                        </label>

                        <?php if ($meta['type'] === 'select'): ?>

                            <select name="<?= e($col) ?>"
                                    class="form-select"
                                    <?= $meta['required'] ? 'required' : '' ?>>

                                <option value="" selected disabled>-- Select --</option>

                                <?php foreach ($meta['options'] as $opt): ?>

                                    <option value="<?= e($opt) ?>">
                                        <?= e($opt) ?>
                                    </option>

                                <?php endforeach; ?>

                            </select>

                        <?php elseif ($meta['type'] === 'fk'): ?>

                            <select name="<?= e($col) ?>"
                                    class="form-select"
                                    <?= $meta['required'] ? 'required' : '' ?>>

                                <option value="" selected disabled>
                                    -- Select <?= e($meta['table']) ?> --
                                </option>

                                <?php foreach ($fkCache[$col] as $fkRow):

                                    $v = $fkRow[$meta['val']];

                                    $displayCol = $meta['text'];

                                    $t = ($meta['table'] === 'Employees')
                                        ? $fkRow['display_name']
                                        : (($meta['val'] === $meta['text'])
                                            ? $v
                                            : ($v . ' - ' . $fkRow[$displayCol]));

                                ?>

                                    <option value="<?= e($v) ?>">
                                        <?= e($v . ' - ' . $t) ?>
                                    </option>

                                <?php endforeach; ?>

                            </select>

                        <?php else: ?>

                            <input
                                type="<?= e($meta['type']) ?>"
                                name="<?= e($col) ?>"
                                class="form-control"
                                <?= isset($meta['step']) ? 'step="' . e($meta['step']) . '"' : '' ?>
                                <?= isset($meta['min']) ? 'min="' . e($meta['min']) . '"' : '' ?>
                                <?= isset($meta['max']) ? 'max="' . e($meta['max']) . '"' : '' ?>
                                <?= isset($meta['maxlength']) ? 'maxlength="' . e($meta['maxlength']) . '"' : '' ?>
                                <?= $meta['required'] ? 'required' : '' ?>
                            >

                        <?php endif; ?>

                    </div>

                <?php endforeach; ?>

                <div class="col-12">

                    <button type="submit" class="btn btn-success">
                        <i class="fa-solid fa-plus me-1"></i>
                        Save to <?= e($activeTable) ?>
                    </button>

                </div>

            </form>

        </div>
    </div>

    <!-- DISPLAY DATA -->
    <div class="card shadow-sm">

        <div class="card-header d-flex justify-content-between align-items-center flex-wrap gap-2">

            <h5 class="mb-0">
                <?= e($activeTable) ?> Data
            </h5>

        </div>

        <div class="card-body table-responsive">

            <?php if ($fetchError): ?>

                <div class="alert alert-danger">
                    <?= e($fetchError) ?>
                </div>

            <?php elseif (empty($rows)): ?>

                <p class="text-center text-muted my-3">
                    No records found.
                </p>

            <?php else: ?>

                <table class="table table-striped table-hover align-middle">

                    <thead class="table-dark">

                        <tr>

                            <?php foreach (array_keys($rows[0]) as $colName): ?>

                                <th><?= e($colName) ?></th>

                            <?php endforeach; ?>

                            <th>Actions</th>

                        </tr>

                    </thead>

                    <tbody>

                        <?php foreach ($rows as $r):

                            $pkMap = [];

                            foreach ($cfg['pk'] as $pkCol) {
                                $pkMap[$pkCol] = $r[$pkCol] ?? null;
                            }

                            $pkJson = json_encode(
                                $pkMap,
                                JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_TAG | JSON_HEX_AMP
                            );

                            $rowJson = json_encode(
                                $r,
                                JSON_HEX_APOS | JSON_HEX_QUOT | JSON_HEX_TAG | JSON_HEX_AMP
                            );

                        ?>

                            <tr>

                                <?php foreach ($r as $val): ?>

                                    <td>
                                        <?= e($val ?? 'NULL') ?>
                                    </td>

                                <?php endforeach; ?>

                                <td class="text-nowrap">

                                    <button
                                        type="button"
                                        class="btn btn-sm btn-warning text-white"
                                        onclick='openEditModal(<?= $rowJson ?>, <?= $pkJson ?>)'>

                                        <i class="fa-solid fa-pen-to-square"></i>

                                    </button>

                                    <form
                                        method="POST"
                                        action="?table=<?= urlencode($activeTable) ?>"
                                        class="d-inline"
                                        onsubmit="return confirm('Delete this record?');">

                                        <input type="hidden" name="action" value="delete">

                                        <input type="hidden"
                                               name="pk_values"
                                               value="<?= e($pkJson) ?>">

                                        <button type="submit" class="btn btn-sm btn-danger">

                                            <i class="fa-solid fa-trash"></i>

                                        </button>

                                    </form>

                                </td>

                            </tr>

                        <?php endforeach; ?>

                    </tbody>

                </table>

            <?php endif; ?>

        </div>
    </div>

</div>

<!-- EDIT MODAL -->
<div class="modal fade" id="editModal" tabindex="-1" aria-hidden="true">

    <div class="modal-dialog modal-lg">

        <form method="POST"
              action="?table=<?= urlencode($activeTable) ?>"
              class="modal-content">

            <div class="modal-header bg-warning text-dark">

                <h5 class="modal-title">
                    Edit Record — <?= e($activeTable) ?>
                </h5>

                <button type="button"
                        class="btn-close"
                        data-bs-dismiss="modal"></button>

            </div>

            <div class="modal-body row g-3" id="editFieldsContainer">

                <input type="hidden" name="action" value="update">

                <input type="hidden" name="orig_pk" id="origPkInput">

                <?php foreach ($cfg['fields'] as $col => $meta): ?>

                    <div class="col-md-6">

                        <label class="form-label">
                            <?= e($meta['label']) ?>
                        </label>

                        <?php if ($meta['type'] === 'select'): ?>

                            <select name="<?= e($col) ?>"
                                    id="edit_<?= e($col) ?>"
                                    class="form-select"
                                    <?= $meta['required'] ? 'required' : '' ?>>

                                <?php foreach ($meta['options'] as $opt): ?>

                                    <option value="<?= e($opt) ?>">
                                        <?= e($opt) ?>
                                    </option>

                                <?php endforeach; ?>

                            </select>

                        <?php elseif ($meta['type'] === 'fk'): ?>

                            <select name="<?= e($col) ?>"
                                    id="edit_<?= e($col) ?>"
                                    class="form-select"
                                    <?= $meta['required'] ? 'required' : '' ?>>

                                <?php foreach ($fkCache[$col] as $fkRow):

                                    $v = $fkRow[$meta['val']];

                                    $displayCol = $meta['text'];

                                    $t = ($meta['table'] === 'Employees')
                                        ? $fkRow['display_name']
                                        : (($meta['val'] === $meta['text'])
                                            ? $v
                                            : ($v . ' - ' . $fkRow[$displayCol]));

                                ?>

                                    <option value="<?= e($v) ?>">
                                        <?= e($v . ' - ' . $t) ?>
                                    </option>

                                <?php endforeach; ?>

                            </select>

                        <?php else: ?>

                            <input
                                type="<?= e($meta['type']) ?>"
                                name="<?= e($col) ?>"
                                id="edit_<?= e($col) ?>"
                                class="form-control"
                                <?= isset($meta['step']) ? 'step="' . e($meta['step']) . '"' : '' ?>
                                <?= isset($meta['min']) ? 'min="' . e($meta['min']) . '"' : '' ?>
                                <?= isset($meta['max']) ? 'max="' . e($meta['max']) . '"' : '' ?>
                                <?= isset($meta['maxlength']) ? 'maxlength="' . e($meta['maxlength']) . '"' : '' ?>
                                <?= $meta['required'] ? 'required' : '' ?>
                            >

                        <?php endif; ?>

                    </div>

                <?php endforeach; ?>

            </div>

            <div class="modal-footer">

                <button type="button"
                        class="btn btn-secondary"
                        data-bs-dismiss="modal">

                    Cancel

                </button>

                <button type="submit" class="btn btn-primary">

                    Save Changes

                </button>

            </div>

        </form>

    </div>

</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

<script>

const fieldTypes = <?= json_encode(
    array_map(fn($f) => $f['type'], $cfg['fields'])
) ?>;

const editModalInstance = new bootstrap.Modal(
    document.getElementById('editModal')
);

function openEditModal(rowData, pkData) {

    document.getElementById('origPkInput').value =
        JSON.stringify(pkData);

    for (const [col, type] of Object.entries(fieldTypes)) {

        const el = document.getElementById('edit_' + col);

        if (!el) continue;

        let val = rowData[col] ?? '';

        if (type === 'datetime-local' && val) {
            val = String(val).replace(' ', 'T').slice(0, 16);
        }

        el.value = val;
    }

    editModalInstance.show();
}

</script>

</body>
</html>
