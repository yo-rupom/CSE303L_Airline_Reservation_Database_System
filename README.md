# CSE303L Airline Reservation Database System

A PHP and MySQL web application built with **XAMPP** (Apache, MySQL, PHP) for the **CSE303L** database systems project. It provides user registration/login along with flight management and CRUD operations backed by the `airline reservation database system` database.

## Project Structure

- `airline_reservation_database_system.sql` — Exported MySQL database schema and data
- `db.php` — Database connection configuration
- `register.php` — User registration page
- `login.php` — User authentication / login page
- `flights.php` — View and manage flights (Create / Read / Delete)
- `edit_flight.php` — Update existing flight details

## Setup Instructions (XAMPP on Windows)

1. **Clone or place the project in `htdocs`**
   Ensure the project files are inside `D:\Xampp\htdocs\airline_app`.

2. **Start Apache and MySQL**
   Open the **XAMPP Control Panel** and start both **Apache** and **MySQL**.

3. **Import the database**
   - Open `http://localhost/phpmyadmin` in your browser.
   - Create or select the `airline reservation database system` database.
   - Go to the **Import** tab, select `airline_reservation_database_system.sql`, and click **Go**.

4. **Verify database credentials**
   Check `db.php` to confirm the host, database name, username, and password match your local MySQL setup.

5. **Run the application**
   Open `http://localhost/airline_app/register.php` or `http://localhost/airline_app/login.php` in your browser to test registration, login, and flight operations.