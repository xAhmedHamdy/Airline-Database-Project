# Airline Reservation System (Flyra) — Airline Database Project

A complete airline reservation system built on **Microsoft SQL Server** and **PHP** using the **PDO_SQLSRV** extension. The project provides a web interface for searching flights, booking seats, making payments and managing bookings, a database table management panel, and a SQL query runner. It also includes full design documentation (ERD, Relational Schema, UML diagrams and a Metadata document).

---

## Table of Contents

**Part One: Running the Project**

1. [Project Structure](#1-project-structure)
2. [Requirements](#2-requirements)
3. [Setup Instructions](#3-setup-instructions)
4. [Troubleshooting](#4-troubleshooting)

**Part Two: Database Design and Code Architecture**

5. [Tables](#5-tables)
6. [Table Relationships](#6-table-relationships)
7. [Constraints and Business Rules](#7-constraints-and-business-rules)
8. [Allowed Values](#8-allowed-values)
9. [Main Components](#9-main-components)
10. [How the Files Work Together](#10-how-the-files-work-together)
11. [Security Notes and Known Limitations](#11-security-notes-and-known-limitations)

---

# Part One: Running the Project

## 1. Project Structure

```
airline/
├── Codings/                          Web application source code
│   ├── index.php                     Main website interface
│   ├── js/
│   │   ├── app.js                    UI logic and page navigation
│   │   └── api.js                    Communication layer with PHP files (fetch requests)
│   ├── dbconnection.php              Database connection function
│   ├── test_connection.php           Connection test
│   ├── search_flights.php            API: flight search
│   ├── get_seats.php                 API: unavailable seats
│   ├── create_booking.php            API: booking creation
│   ├── payments.php                  API: payment recording
│   ├── get_ticket.php                API: ticket retrieval and booking management
│   ├── database_mangement.php        Table management panel (insert/update/delete)
│   ├── runner.php                    SQL query and .sql file runner
│   ├── include/                      header.php and footer.php
│   ├── images/                       Website images
│   ├── style.css                     Website styling
│   └── running.css                   Query runner page styling
│
├── Drawings/                         Design documentation (draw.io files and JPG images)
│   ├── ERDs/
│   │   ├── CHEN Notation/            ERD using Chen notation
│   │   └── Crow's Foot Notation/     ERD using Crow's Foot notation
│   ├── Schema/                       Relational Schema
│   └── UML/                          UML Class Diagram
│
├── SQL SER_back/
│   └── AirlineDB.bak                 Database backup
├── st_for_phpDriver/
│   └── SQLSRV512.ZIP                 PHP drivers for SQL Server (version 5.12)
├── airline_database_metadata.pdf     Metadata document and relational schema reference
└── README.md
```

Note: `.bkp` files inside the `Drawings` folder are automatic backups created by draw.io and can be ignored.

## 2. Requirements

| Component | Purpose |
|---|---|
| XAMPP | Runs the Apache server and the PHP environment |
| Microsoft SQL Server (Express edition is sufficient) | Hosts the database |
| SQL Server Management Studio (SSMS) | Restores the backup and inspects tables |
| Microsoft ODBC Driver 17 or 18 for SQL Server | Connection layer between PHP and SQL Server |
| Microsoft Drivers for PHP for SQL Server | Provided in `st_for_phpDriver/SQLSRV512.ZIP` |

**Important:** The project relies on SQL Server, not MySQL. XAMPP is used only to run Apache and PHP; its MySQL service and phpMyAdmin are not used.

## 3. Setup Instructions

### 3.1 Copy the Project to XAMPP

Copy the entire project folder to:

```
C:\xampp\htdocs\airline
```

The web application root is the `Codings` folder, so the website is opened at:

```
http://localhost/airline/Codings/
```

Alternatively, copy only the contents of `Codings` into a folder inside `htdocs`. No additional configuration is needed, because `js/api.js` computes the API path automatically from the current page address.

### 3.2 Restore the Database

The backup is located at `SQL SER_back/AirlineDB.bak`.

1. Open SSMS and connect to the server (for example `localhost` or `.\SQLEXPRESS`).
2. Right-click **Databases** and select **Restore Database**.
3. Select **Device**, then **Add**, and choose the file `AirlineDB.bak`.
4. Make sure the target database name is `AirlineDB`, as this is the name used in `dbconnection.php`.
5. Click **OK** to complete the restore.

If the file cannot be read from its location because of permissions, copy it to the server's backup folder, for example:

```
C:\Program Files\Microsoft SQL Server\MSSQL16.SQLEXPRESS\MSSQL\Backup\
```

Alternatively, run the following command after adjusting the path:

```sql
RESTORE DATABASE AirlineDB
FROM DISK = 'C:\path\to\AirlineDB.bak'
WITH REPLACE;
```

### 3.3 Install the PHP Drivers for SQL Server

**Step 1: Identify your PHP specifications.** Start Apache from the XAMPP control panel, then open `http://localhost/dashboard/phpinfo.php` and note the following values:

- **PHP Version**: the major version (81, 82 or 83).
- **Thread Safety**: `enabled` means TS and `disabled` means NTS.
- **Architecture**: usually x64.

The bundled package supports PHP 8.1, 8.2 and 8.3 only. XAMPP on Windows usually ships with TS and x64.

**Step 2: Copy the matching files.** Extract `SQLSRV512.ZIP` and copy the two files that match your PHP specifications into `C:\xampp\php\ext\`. Example for PHP 8.2 with TS and x64:

```
php_sqlsrv_82_ts_x64.dll
php_pdo_sqlsrv_82_ts_x64.dll
```

**Step 3: Enable the extensions.** In the XAMPP control panel, choose Apache, then **Config**, then `PHP (php.ini)`, and add the following two lines in the extensions section, making sure the version matches:

```ini
extension=php_sqlsrv_82_ts_x64.dll
extension=php_pdo_sqlsrv_82_ts_x64.dll
```

**Step 4: Install the ODBC Driver.** Download and install Microsoft ODBC Driver 18 for SQL Server (or version 17).

**Step 5: Restart Apache.** Stop and then Start the server, then verify that **pdo_sqlsrv** appears on the `phpinfo.php` page.

### 3.4 Configure the Connection

The settings are in `Codings/dbconnection.php`:

```php
$server   = '.';          // Server name
$database = 'AirlineDB';  // Database name
```

- When using SQL Server Express with a named instance, change the value to `.\SQLEXPRESS`.
- The default connection uses **Windows Authentication** (username and password are `null`).
- To connect using **SQL Server Authentication**, pass the credentials to `new PDO(...)`:

```php
return new PDO($dsn, 'sa', 'YourPassword', [ /* existing options */ ]);
```

This requires enabling Mixed Mode in the server settings.

### 3.5 Test the Connection

Open:

```
http://localhost/airline/Codings/test_connection.php
```

The following message indicates a successful connection:

```
Connected Successfully!
Database: AirlineDB
```

### 3.6 Run the Application

| Page | URL |
|---|---|
| Main website (search and booking) | `http://localhost/airline/Codings/index.php` |
| SQL query runner | `http://localhost/airline/Codings/runner.php` |
| Table management | `http://localhost/airline/Codings/database_mangement.php` |

**End-to-end test scenario:**

1. Enter the departure and arrival airports (for example `Cairo (CAI)` and `Dubai (DXB)`) and a date for which a flight exists in the data.
2. Select the flight, then the seats, and enter the passenger details.
3. Complete the payment step (the form is a demo and does not connect to a real payment gateway).
4. The ticket appears with a booking number in the format `FLY-<number>`.
5. From the **Manage booking** page, enter the booking number to retrieve the ticket details.

## 4. Troubleshooting

| Error | Cause and Solution |
|---|---|
| `could not find driver` | The extension is not enabled, or the DLL does not match the PHP version, TS/NTS mode or architecture. Review section 3.3 and restart Apache. |
| `certificate verify failed` | `dbconnection.php` includes the `TrustServerCertificate=1` option to handle this case. Make sure it has not been removed. |
| `Data source name not found` or `IM002` | The ODBC Driver is not installed. Install version 17 or 18. |
| `Login failed for user ...` with Windows Authentication | Apache is running under a different account than the current user. Run XAMPP as the current user, or create a SQL Login and update the connection as described in section 3.4. |
| `A network-related or instance-specific error` | The server or instance name is incorrect (for example `.\SQLEXPRESS`), the service is stopped, or the TCP/IP protocol is not enabled in SQL Server Configuration Manager. |
| `Cannot open database "AirlineDB"` | The restore was not completed, or the database name differs from `AirlineDB`. |
| Empty search results | No flight exists in the `Flights` table with the same airport codes and date. Try searching without a date, or inspect the data through `runner.php`. |
| Seat booking fails | The seat must exist in `Seats` for the flight's aircraft and must not be held by a non-cancelled booking. |

---

# Part Two: Database Design and Code Architecture

## 5. Tables

The database consists of **12 tables** covering passengers, bookings, flights, aircraft, airports, employees, flight crew, baggage, payments, flight status history, seats and aircraft maintenance. The `airline_database_metadata.pdf` document is the detailed reference for data types and constraints.

| Table | Description | Primary Key |
|---|---|---|
| `Airports` | Airports: name, city, country and IATA code | `airport_id` |
| `Aircrafts` | Aircraft: registration number, manufacturer, model and capacity | `aircraft_id` |
| `Employees` | Employees: pilots, co-pilots and cabin crew | `employee_id` |
| `Passengers` | Passengers: name, passport number, nationality and contact details | `passenger_id` |
| `Flights` | Flights: route, aircraft, schedule and current status | `flight_id` |
| `Seats` | Seats of each aircraft and their class (weak entity) | `(aircraft_id, seat_number)` |
| `Bookings` | Bookings: passenger, flight, seat, price and status | `booking_id` |
| `Flight_Crew` | Assignment of employees to flights (M:N relationship) | `(flight_id, employee_id)` |
| `Flight_Status_History` | Log of flight status changes (weak entity) | `(flight_id, status_time)` |
| `Baggage` | Baggage linked to each booking (weak entity) | `(booking_id, baggage_no)` |
| `Payments` | Payments linked to bookings | `payment_id` |
| `Aircraft_Maintenance` | Aircraft maintenance log (weak entity) | `(aircraft_id, maintenance_no)` |

`Seats`, `Flight_Status_History`, `Baggage` and `Aircraft_Maintenance` are weak entities; their primary keys consist of the owner's key plus a partial key. `Aircraft_Maintenance` is defined in the database and supported by the management panel, but it is not used by the website pages.

### Design Documentation

| Diagram | Path |
|---|---|
| ERD (Chen notation) | `Drawings/ERDs/CHEN Notation/ERD-CHEN.jpg` |
| ERD (Crow's Foot notation) | `Drawings/ERDs/Crow's Foot Notation/ERD-CROW'S FOOT.jpg` |
| Relational Schema | `Drawings/Schema/Schema.jpg` |
| UML Class Diagram | `Drawings/UML/UML.jpg` |

The editable `.drawio` sources are located in the same folders and can be opened with [diagrams.net](https://app.diagrams.net/).

**Database UML diagram:**

![UML Class Diagram](Drawings/UML/UML.jpg)

**ERD (Crow's Foot notation):**

![ERD Crow's Foot](Drawings/ERDs/Crow%27s%20Foot%20Notation/ERD-CROW%27S%20FOOT.jpg)

## 6. Table Relationships

| Relationship | Entities | Type | Implementation |
|---|---|---|---|
| Departs_From | `Airports` to `Flights` | 1:N | `Flights.departure_airport_id` |
| Arrives_At | `Airports` to `Flights` | 1:N | `Flights.arrival_airport_id` |
| Operates | `Aircrafts` to `Flights` | 1:N | `Flights.aircraft_id` |
| Has_Seat (identifying) | `Aircrafts` to `Seats` | 1:N | `Seats.aircraft_id` is part of the primary key |
| Undergoes (identifying) | `Aircrafts` to `Aircraft_Maintenance` | 1:N | `Aircraft_Maintenance.aircraft_id` |
| Makes | `Passengers` to `Bookings` | 1:N | `Bookings.passenger_id` |
| Booked_For | `Flights` to `Bookings` | 1:N | Composite foreign key `(flight_id, aircraft_id)` to `Flights` |
| Assigned_Seat | `Seats` to `Bookings` | 1:N | Composite foreign key `(aircraft_id, seat_number)` to `Seats` |
| Flight_Crew | `Flights` and `Employees` | M:N | Junction table with the attribute `assigned_role` |
| Logs (identifying) | `Flights` to `Flight_Status_History` | 1:N | `Flight_Status_History.flight_id` |
| Includes (identifying) | `Bookings` to `Baggage` | 1:N | `Baggage.booking_id` |
| Paid_By | `Bookings` to `Payments` | 1:N | `Payments.booking_id` |

**Notes on the relationships:**

- **Flights and airports:** `Flights` references `Airports` twice, once for the departure airport and once for the arrival airport.
- **Bookings and seats:** The two composite foreign keys in `Bookings` guarantee that the booked seat belongs to the aircraft assigned to the same flight, so a seat from a different aircraft cannot be booked.
- **Flight crew:** The relationship between flights and employees is M:N and is resolved through the junction table `Flight_Crew`.
- **Weak entities:** Each exists only in the presence of its owner entity (aircraft, flight or booking).

## 7. Constraints and Business Rules

| Rule | Implementation |
|---|---|
| Prevent double booking of the same seat on a flight | Filtered unique index on `Bookings (flight_id, seat_number)` where `booking_status <> 'Cancelled'` |
| Allow resale of a cancelled seat | The rule above excludes cancelled bookings |
| Seat must match the flight's aircraft | Two composite foreign keys in `Bookings` plus `UNIQUE (flight_id, aircraft_id)` in `Flights` |
| Departure and arrival airports must differ | `CHECK (departure_airport_id <> arrival_airport_id)` |
| Arrival must be after departure | `CHECK (arrival_time > departure_time)` |
| Uniqueness of airport codes, aircraft registration and passport numbers | `UNIQUE` constraints on `iata_code`, `registration_number` and `passport_number` |
| Numeric value integrity | `CHECK` constraints on capacity, price, amount, weight, salary and cost |
| Flight status consistency | Updating `current_status` and inserting a `Flight_Status_History` record within a single transaction |
| Maximum number of seats | The number of `Seats` rows per aircraft must not exceed `capacity` (requires a Trigger or application-level validation) |
| Prevent overlapping aircraft and crew schedules | Trigger or stored procedure |

Some of these rules (status and history consistency, capacity, and overlap prevention) are multi-row rules that require additional enforcement through Triggers or application logic, as described in the Metadata document.

## 8. Allowed Values

| Field | Values |
|---|---|
| `Flights.current_status` and `Flight_Status_History.status` | `Scheduled`, `Delayed`, `Boarding`, `Departed`, `Arrived`, `Cancelled` |
| `Bookings.booking_status` | `Pending`, `Confirmed`, `Cancelled` |
| `Payments.payment_method` | `Cash`, `Credit Card`, `Bank Transfer` |
| `Payments.payment_status` | `Pending`, `Completed`, `Failed`, `Refunded` |
| `Seats.seat_class` | `Economy`, `Business`, `First` |
| `Employees.job_role` and `Flight_Crew.assigned_role` | `Captain`, `Co-Pilot`, `Flight Attendant` |
| `Baggage.baggage_type` | `Checked`, `Carry-on` |

## 9. Main Components

| Component | Function |
|---|---|
| Website interface (`index.php`) | Flight search, seat selection, passenger details, payment, ticket display and booking management |
| APIs (PHP files) | Process interface requests, interact with the database and return results as JSON |
| `database_mangement.php` | Insert, update and delete records in any table, with input validation (different airports, flight time ordering, seat existence on the selected aircraft, and aircraft-to-flight consistency) |
| `runner.php` | Run a SQL query or upload a `.sql` file (with support for the `GO` batch separator), and a button to list table names |
| `test_connection.php` | Verify the database connection |
| Design documentation | ERD, Schema and UML diagrams and the Metadata document |

**Images:** Website images are placed in `Codings/images/` with the names `hero.jpg`, `dubai.jpg`, `tokyo.jpg`, `london.jpg` and `paris.jpg`. If an image is missing, the website displays a fallback color.

## 10. How the Files Work Together

### 10.1 General Architecture

```
Browser (index.php + js/app.js)
        |
        |  function calls
        v
   js/api.js  --- JSON fetch requests --->  PHP files (APIs)
                                                |
                                                |  require_once
                                                v
                                         dbconnection.php  --- PDO_SQLSRV --->  SQL Server (AirlineDB)
```

- `index.php` loads `js/api.js` and then `js/app.js`.
- `app.js` manages the interface and events, and calls `api.js` functions whenever data is needed.
- `api.js` sends JSON requests to the PHP files, and the base address `BASE_URL` is computed automatically from the page address.
- Each PHP file calls `get_db_connection()` from `dbconnection.php` and returns its result as JSON.

### 10.2 Booking Flow

| Step | Function in `api.js` | PHP File | Tables Involved |
|---|---|---|---|
| Search flights | `searchFlights` | `search_flights.php` | `Flights`, `Airports` |
| Display seats | `getSeats` | `get_seats.php` | `Bookings` (seats with non-cancelled bookings) |
| Create booking | `createBooking` | `create_booking.php` | `Flights`, `Passengers`, `Bookings` |
| Payment | `payBooking` | `payments.php` | `Payments` |
| Display ticket | `getTicket` | `get_ticket.php` | `Bookings`, `Passengers`, `Flights`, `Airports`, `Seats` |
| Manage booking | `getBooking` | `get_ticket.php` | Same tables |

### 10.3 Implementation Details

- `create_booking.php` performs its operations within a single transaction: it retrieves `aircraft_id` from the flight, inserts the passenger, then inserts a separate booking for each seat. If any error occurs, the whole transaction is rolled back.
- The booking number is displayed to the user in the format `FLY-<booking_id>`, based on the first booking in the group. `get_ticket.php` uses this number to gather all of the passenger's seats on the same flight.
- A temporary passport number in the format `TMP-<id>` is recorded for each passenger, because the booking form does not currently collect this data; this format preserves the uniqueness constraint.
- The ticket price is computed in `search_flights.php` using the formula: `80 + (flight duration in minutes × 0.9)`. The airline name is hardcoded (`Sky Wings`).
- In `payments.php`, the payment method `PayPal` is mapped to `Bank Transfer`, and all other methods are recorded as `Credit Card`, to match the allowed values in the table. The status is recorded as `Completed`.
- Dates are stored using the `DATETIMEOFFSET` type, and the `+02:00` time zone offset is added when data is entered from the management panel.

### 10.4 Mock Data Switches in `js/api.js`

```js
USE_MOCK: {
  searchFlights: false,  // Uses the database
  getSeats:      false,  // Uses the database
  createBooking: false,  // Uses the database
  payBooking:    false,  // Uses the database
  getTicket:     false,  // Uses the database
  getBooking:    false,  // Uses the database
  login:         true,   // Mock data (no API yet)
  getDeals:      true,   // Mock data
  subscribe:     true,   // Mock data
  dashboard:     true    // Logs to the console only
}
```

A value of `true` means mock data is used inside the browser; `false` means real interaction with PHP and the database.

## 11. Security Notes and Known Limitations

- `runner.php` and `database_mangement.php` allow SQL execution and data modification without authentication. They are intended for local development and educational purposes only, and the project must not be deployed to a public server in its current state.
- The APIs accept requests from any origin (`Access-Control-Allow-Origin: *`), which must be restricted before any use outside the local environment.
- The login system, deals and email subscription operate on mock data and are not yet connected to the database.
- The payment step only records the transaction in the `Payments` table and does not connect to a real payment gateway.

---

## Reference

Project repository: [xAhmedHamdy/Airline-Database-Project](https://github.com/xAhmedHamdy/Airline-Database-Project)
