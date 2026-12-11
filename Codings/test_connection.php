<?php
require_once 'dbconnection.php';

$conn = get_db_connection();

$result = $conn->query("SELECT DB_NAME() AS database_name");

$row = $result->fetch();

echo "Connected Successfully!";
echo "<br>";
echo "Database: " . $row['database_name'];
?>