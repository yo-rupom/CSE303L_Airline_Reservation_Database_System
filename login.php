<?php
require "db.php";
$error = "";

if ($_SERVER["REQUEST_METHOD"] === "POST") {
    $email = trim($_POST["email"]);
    $password = $_POST["password"];

    $stmt = $conn->prepare("SELECT `user_id`, `username`, `password_hash` FROM `users` WHERE `email` = ?");
    $stmt->bind_param("s", $email);
    $stmt->execute();
    $result = $stmt->get_result();

    if ($row = $result->fetch_assoc()) {
        if (password_verify($password, $row["password_hash"])) {
            $_SESSION["user_id"] = $row["user_id"];
            $_SESSION["username"] = $row["username"];
            header("Location: flights.php");
            exit;
        }
    }
    $error = "Invalid email or password.";
    $stmt->close();
}
?>
<!DOCTYPE html>
<html>
<head><title>Login - Airline System</title></head>
<body>
<h2>User Login</h2>
<p style="color:red;"><?= htmlspecialchars($error) ?></p>
<form method="POST">
    <label>Email:</label><br>
    <input type="email" name="email" required><br><br>
    <label>Password:</label><br>
    <input type="password" name="password" required><br><br>
    <button type="submit">Login</button>
</form>
<p>New user? <a href="register.php">Register here</a></p>
</body>
</html>