
<?php
require_once 'dbconnection.php';

$con = get_db_connection();

if (!($con instanceof PDO)) {
    die("Database connection failed.");
}

$query = $_POST['query'] ?? '';
$results_sets = [];
$error_msg = '';
$success_msg = '';

// عرض أسماء الجداول في SQL Server
if (isset($_POST['show_tables'])) {
    $query = "
        SELECT TABLE_NAME
        FROM INFORMATION_SCHEMA.TABLES
        WHERE TABLE_TYPE = 'BASE TABLE'
        ORDER BY TABLE_NAME
    ";
}

// رفع ملف SQL
if (
    isset($_FILES['sql_file']) &&
    $_FILES['sql_file']['error'] === UPLOAD_ERR_OK
) {
    $file_ext = strtolower(
        pathinfo($_FILES['sql_file']['name'], PATHINFO_EXTENSION)
    );

    if ($file_ext === 'sql') {
        $query = file_get_contents($_FILES['sql_file']['tmp_name']);
    } else {
        $error_msg = "يرجى رفع ملف بصيغة .sql فقط.";
    }
}

// تقسيم الملف عند وجود GO
function splitSqlBatches($sql)
{
    return preg_split(
        '/^\s*GO\s*(?:--.*)?$/im',
        $sql
    );
}

// تنفيذ الاستعلامات
if (
    $_SERVER['REQUEST_METHOD'] === 'POST' &&
    trim($query) !== '' &&
    empty($error_msg)
) {
    try {
        $batches = splitSqlBatches($query);

        foreach ($batches as $batch) {
            $batch = trim($batch);

            if ($batch === '') {
                continue;
            }

            $stmt = $con->prepare($batch);
            $stmt->execute();

            do {
                if ($stmt->columnCount() > 0) {

                    $columns = [];

                    for ($i = 0; $i < $stmt->columnCount(); $i++) {
                        $meta = $stmt->getColumnMeta($i);
                        $columns[] = $meta['name'] ?? "Column " . ($i + 1);
                    }

                    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

                    $results_sets[] = [
                        'columns' => $columns,
                        'rows' => $rows
                    ];
                }

            } while ($stmt->nextRowset());

            $stmt->closeCursor();
        }

        $success_msg = "تم تنفيذ الاستعلام بنجاح!";

    } catch (PDOException $e) {
        $error_msg = "SQL Error: " . $e->getMessage();
    }
}
?>

<!DOCTYPE html>
<html lang="ar" dir="rtl">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Database Management</title>

    <link rel="stylesheet" href="running.css">
</head>

<body>

<div class="container">

    <nav>
        <h2>Database Controlling</h2>

        <h2>
            <button>
                <a href="index.php">Return Home</a>
            </button>
        </h2>
    </nav>

    <div class="card">

        <form method="POST" enctype="multipart/form-data" id="sqlForm">

            <textarea
                name="query"
                id="queryInput"
                placeholder="اكتب كود SQL هنا...
مثال:
SELECT * FROM Passengers;
SELECT * FROM Flights;"
            ><?= htmlspecialchars($query) ?></textarea>

            <div class="actions">

                <button type="submit">
                    ▶ Run
                </button>

                <label class="file-upload">
                    📂 رفع وتنفيذ ملف SQL

                    <input
                        type="file"
                        name="sql_file"
                        accept=".sql"
                        onchange="document.getElementById('sqlForm').submit();"
                    >
                </label>

                <button
                    type="submit"
                    name="show_tables"
                    value="1"
                >
                    📋 عرض أسماء كل الجداول
                </button>

            </div>

        </form>

    </div>

    <div class="card">

        <h3>النتائج:</h3>

        <?php if ($error_msg): ?>

            <div class="alert alert-error">
                <?= htmlspecialchars($error_msg) ?>
            </div>

        <?php endif; ?>

        <?php if ($success_msg): ?>

            <div class="alert alert-success">
                <?= htmlspecialchars($success_msg) ?>
            </div>

        <?php endif; ?>

        <?php if (!empty($results_sets)): ?>

            <?php foreach ($results_sets as $set): ?>

                <div class="table-wrapper">

                    <?php if (!empty($set['columns'])): ?>

                        <table>

                            <thead>
                                <tr>
                                    <?php foreach ($set['columns'] as $col): ?>
                                        <th>
                                            <?= htmlspecialchars($col) ?>
                                        </th>
                                    <?php endforeach; ?>
                                </tr>
                            </thead>

                            <tbody>

                                <?php if (!empty($set['rows'])): ?>

                                    <?php foreach ($set['rows'] as $row): ?>

                                        <tr>
                                            <?php foreach ($set['columns'] as $col): ?>

                                                <td>
                                                    <?= htmlspecialchars(
                                                        (string)($row[$col] ?? 'NULL')
                                                    ) ?>
                                                </td>

                                            <?php endforeach; ?>
                                        </tr>

                                    <?php endforeach; ?>

                                <?php else: ?>

                                    <tr>
                                        <td colspan="<?= count($set['columns']) ?>">
                                            لا توجد بيانات (0 rows).
                                        </td>
                                    </tr>

                                <?php endif; ?>

                            </tbody>

                        </table>

                    <?php endif; ?>

                </div>

            <?php endforeach; ?>

        <?php endif; ?>

    </div>

</div>

</body>
</html>
