<?php
require "db.php";

if (!isset($_SESSION["user_id"])) {
    header("Location: login.php");
    exit;
}

$id = isset($_GET["id"]) ? (int) $_GET["id"] : 0;
$stmt = $conn->prepare("SELECT * FROM `flight` WHERE `flight_id` = ?");
$stmt->bind_param("i", $id);
$stmt->execute();
$flight = $stmt->get_result()->fetch_assoc();
$stmt->close();

if (!$flight) {
    die("Flight not found. <a href='flights.php'>Back</a>");
}

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $flight_number = trim($_POST["flight_number"]);
    $dep_id = (int) $_POST["departure_airport_id"];
    $arr_id = (int) $_POST["arrival_airport_id"];
    $aircraft_id = (int) $_POST["aircraft_id"];
    $dep_time = str_replace("T", " ", $_POST["departure_time"]);
    if (strlen($dep_time) === 16) $dep_time .= ":00";
    $arr_time = str_replace("T", " ", $_POST["arrival_time"]);
    if (strlen($arr_time) === 16) $arr_time .= ":00";
    $status = $_POST["flight_status"];

    $stmt = $conn->prepare("
        UPDATE `flight`
        SET `flight_number` = ?, `departure_airport_id` = ?, `arrival_airport_id` = ?,
            `aircraft_id` = ?, `departure_time` = ?, `arrival_time` = ?, `flight_status` = ?
        WHERE `flight_id` = ?
    ");
    $stmt->bind_param("siiisssi", $flight_number, $dep_id, $arr_id, $aircraft_id, $dep_time, $arr_time, $status, $id);
    $stmt->execute();
    $stmt->close();

    header("Location: flights.php");
    exit;
}

$airports = $conn->query("SELECT `airport_id`, `airport_name`, `airport_code` FROM `airport` ORDER BY `airport_id`");
$aircrafts = $conn->query("SELECT `aircraft_id`, `model` FROM `aircraft` ORDER BY `aircraft_id`");
?>
<!DOCTYPE html>
<html>
<head><title>Edit Flight</title></head>
<body>
<h2>Edit Flight #<?= $flight["flight_id"] ?></h2>
<form method="POST">
    <label>Flight Number:</label><br>
    <input type="text" name="flight_number" value="<?= htmlspecialchars($flight['flight_number']) ?>" required><br><br>

    <label>Departure Airport:</label><br>
    <select name="departure_airport_id" required>
        <?php while ($a = $airports->fetch_assoc()): ?>
            <option value="<?= $a['airport_id'] ?>" <?= $a['airport_id'] == $flight['departure_airport_id'] ? 'selected' : '' ?>>
                <?= htmlspecialchars($a['airport_code'] . " - " . $a['airport_name']) ?>
            </option>
        <?php endwhile; ?>
    </select><br><br>

    <label>Arrival Airport:</label><br>
    <select name="arrival_airport_id" required>
        <?php $airports->data_seek(0); while ($a = $airports->fetch_assoc()): ?>
            <option value="<?= $a['airport_id'] ?>" <?= $a['airport_id'] == $flight['arrival_airport_id'] ? 'selected' : '' ?>>
                <?= htmlspecialchars($a['airport_code'] . " - " . $a['airport_name']) ?>
            </option>
        <?php endwhile; ?>
    </select><br><br>

    <label>Aircraft:</label><br>
    <select name="aircraft_id" required>
        <?php while ($ac = $aircrafts->fetch_assoc()): ?>
            <option value="<?= $ac['aircraft_id'] ?>" <?= $ac['aircraft_id'] == $flight['aircraft_id'] ? 'selected' : '' ?>>
                <?= htmlspecialchars($ac['model']) ?>
            </option>
        <?php endwhile; ?>
    </select><br><br>

    <label>Departure Time:</label><br>
    <input type="datetime-local" name="departure_time" value="<?= date('Y-m-d\TH:i', strtotime($flight['departure_time'])) ?>" required><br><br>

    <label>Arrival Time:</label><br>
    <input type="datetime-local" name="arrival_time" value="<?= date('Y-m-d\TH:i', strtotime($flight['arrival_time'])) ?>" required><br><br>

    <label>Status:</label><br>
    <select name="flight_status" required>
        <?php foreach (['Scheduled', 'Delayed', 'Departed', 'Arrived', 'Cancelled'] as $st): ?>
            <option value="<?= $st ?>" <?= $flight['flight_status'] === $st ? 'selected' : '' ?>><?= $st ?></option>
        <?php endforeach; ?>
    </select><br><br>

    <button type="submit">Update Flight</button>
    <a href="flights.php">Cancel</a>
</form>
</body>
</html>