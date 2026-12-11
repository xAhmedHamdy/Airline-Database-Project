<?php

function get_db_connection()
{
    // Change this if your SQL Server uses a named instance, e.g. ".\SQLEXPRESS"
    $server   = '.';
    $database = 'AirlineDB';

    // TrustServerCertificate avoids the "certificate verify failed" error
    // with ODBC Driver 18 on a local server.
    $dsn = "sqlsrv:Server=$server;Database=$database;TrustServerCertificate=1";

    try {
        return new PDO(
            $dsn,
            null,   // username (null = Windows Authentication)
            null,   // password
            [
                PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
                PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
            ]
        );
    } catch (PDOException $e) {
        // Always answer in JSON so the website can show the real reason
        if (!headers_sent()) {
            header("Content-Type: application/json");
            http_response_code(500);
        }
        die(json_encode(["error" => "Database Connection Failed: " . $e->getMessage()]));
    }
}
