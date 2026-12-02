<?php
require "db.php";

if (!isset($_SESSION["user_id"])) {
    header("Location: login.php");
    exit;
}

if (isset($_GET["logout"])) {
    session_destroy();
    header("Location: login.php");
    exit;
}

$notice = "";

// CREATE flight
if ($_SERVER["REQUEST_METHOD"] === "POST" && isset($_POST["add_flight"])) {
    $flight_number = trim($_POST["flight_number"]);
    $dep_id = (int) $_POST["departure_airport_id"];
    $arr_id = (int) $_POST["arrival_airport_id"];
    $aircraft_id = (int) $_POST["aircraft_id"];
    $dep_time = str_replace("T", " ", $_POST["departure_time"]) . ":00";
    $arr_time = str_replace("T", " ", $_POST["arrival_time"]) . ":00";
    $status = $_POST["flight_status"];

    if ($dep_id === $arr_id) {
        $notice = "Departure and arrival airports must be different.";
    } else {
        $stmt = $conn->prepare("
            INSERT INTO `flight`
            (`flight_number`, `departure_airport_id`, `arrival_airport_id`, `aircraft_id`, `departure_time`, `arrival_time`, `flight_status`)
            VALUES (?, ?, ?, ?, ?, ?, ?)
        ");
        $stmt->bind_param("siiisss", $flight_number, $dep_id, $arr_id, $aircraft_id, $dep_time, $arr_time, $status);
        if ($stmt->execute()) {
            $notice = "Flight added successfully.";
        } else {
            $notice = "Error adding flight: " . $stmt->error;
        }
        $stmt->close();
    }
}

// DELETE flight
if (isset($_GET["delete"])) {
    $del_id = (int) $_GET["delete"];
    $stmt = $conn->prepare("DELETE FROM `flight` WHERE `flight_id` = ?");
    $stmt->bind_param("i", $del_id);
    if ($stmt->execute()) {
        $notice = "Flight deleted.";
    } else {
        $notice = "Could not delete flight (it may be referenced by bookings or crew assignments).";
    }
    $stmt->close();
}

$airports = $conn->query("SELECT `airport_id`, `airport_name`, `airport_code` FROM `airport` ORDER BY `airport_id`");
$aircrafts = $conn->query("SELECT `aircraft_id`, `model` FROM `aircraft` ORDER BY `aircraft_id`");

$flights = $conn->query("
    SELECT f.*,
           dep.airport_code AS dep_code,
           arr.airport_code AS arr_code,
           ac.model AS aircraft_model
    FROM `flight` f
    LEFT JOIN `airport` dep ON f.`departure_airport_id` = dep.`airport_id`
    LEFT JOIN `airport` arr ON f.`arrival_airport_id` = arr.`airport_id`
    LEFT JOIN `aircraft` ac ON f.`aircraft_id` = ac.`aircraft_id`
    ORDER BY f.`flight_id` DESC
");
?>
<!DOCTYPE html>
<html>
<head><title>Flight Management</title></head>
<body>
<h2>Flight Management</h2>
<p>Logged in as <strong><?= htmlspecialchars($_SESSION["username"]) ?></strong> | <a href="flights.php?logout=1">Logout</a></p>
<p><strong><?= htmlspecialchars($notice) ?></strong></p>

<h3>Add New Flight (Create)</h3>
<form method="POST">
    <input type="text" name="flight_number" placeholder="Flight No (e.g. BG106)" required>
    <select name="departure_airport_id" required>
        <option value="">-- Departure Airport --</option>
        <?php while ($a = $airports->fetch_assoc()): ?>
            <option value="<?= $a['airport_id'] ?>"><?= htmlspecialchars($a['airport_code'] . " - " . $a['airport_name']) ?></option>
        <?php endwhile; ?>
    </select>
    <select name="arrival_airport_id" required>
        <option value="">-- Arrival Airport --</option>
        <?php $airports->data_seek(0); while ($a = $airports->fetch_assoc()): ?>
            <option value="<?= $a['airport_id'] ?>"><?= htmlspecialchars($a['airport_code'] . " - " . $a['airport_name']) ?></option>
        <?php endwhile; ?>
    </select>
    <select name="aircraft_id" required>
        <option value="">-- Aircraft --</option>
        <?php while ($ac = $aircrafts->fetch_assoc()): ?>
            <option value="<?= $ac['aircraft_id'] ?>"><?= htmlspecialchars($ac['model']) ?></option>
        <?php endwhile; ?>
    </select>
    <input type="datetime-local" name="departure_time" required>
    <input type="datetime-local" name="arrival_time" required>
    <select name="flight_status" required>
        <option value="Scheduled">Scheduled</option>
        <option value="Delayed">Delayed</option>
        <option value="Departed">Departed</option>
        <option value="Arrived">Arrived</option>
        <option value="Cancelled">Cancelled</option>
    </select>
    <button type="submit" name="add_flight">Add Flight</button>
</form>

<h3>All Flights (Read / Update / Delete)</h3>
<table border="1" cellpadding="6" cellspacing="0">
    <tr>
        <th>ID</th>
        <th>Flight No</th>
        <th>Route</th>
        <th>Aircraft</th>
        <th>Departure</th>
        <th>Arrival</th>
        <th>Status</th>
        <th>Actions</th>
    </tr>
    <?php while ($f = $flights->fetch_assoc()): ?>
    <tr>
        <td><?= $f["flight_id"] ?></td>
        <td><?= htmlspecialchars($f["flight_number"]) ?></td>
        <td><?= htmlspecialchars($f["dep_code"] . " → " . $f["arr_code"]) ?></td>
        <td><?= htmlspecialchars($f["aircraft_model"]) ?></td>
        <td><?= htmlspecialchars($f["departure_time"]) ?></td>
        <td><?= htmlspecialchars($f["arrival_time"]) ?></td>
        <td><?= htmlspecialchars($f["flight_status"]) ?></td>
        <td>
            <a href="edit_flight.php?id=<?= $f['flight_id'] ?>">Edit</a> |
            <a href="flights.php?delete=<?= $f['flight_id'] ?>" onclick="return confirm('Delete this flight?');">Delete</a>
        </td>
    </tr>
    <?php endwhile; ?>
</table>
</body>
</html>