<?php
session_start();

$host = "localhost";
$user = "root";
$pass = ""; // Default XAMPP MySQL password is empty
$dbname = "airline reservation database system"; // Change if your DB name differs

$conn = new mysqli($host, $user, $pass, $dbname);
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
$conn->set_charset("utf8mb4");