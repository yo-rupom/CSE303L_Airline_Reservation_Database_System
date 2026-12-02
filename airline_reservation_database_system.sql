-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 02, 2026 at 11:11 PM
-- Server version: 10.11.19-MariaDB
-- PHP Version: 8.5.13

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `airline reservation database system`
--

-- --------------------------------------------------------

--
-- Table structure for table `aircraft`
--

CREATE TABLE `aircraft` (
  `aircraft_id` int(11) NOT NULL,
  `model` varchar(50) NOT NULL,
  `manufacturer` varchar(50) NOT NULL,
  `seating_capacity` int(11) NOT NULL,
  `maintenance_status` enum('Operational','Under Maintenance','Retired') NOT NULL
) ;

--
-- Dumping data for table `aircraft`
--

INSERT INTO `aircraft` (`aircraft_id`, `model`, `manufacturer`, `seating_capacity`, `maintenance_status`) VALUES
(1, 'Boeing 737-800', 'Boeing', 189, 'Operational'),
(2, 'Boeing 787-8', 'Boeing', 250, 'Operational'),
(3, 'Airbus A320', 'Airbus', 180, 'Operational'),
(4, 'Airbus A321', 'Airbus', 220, 'Under Maintenance'),
(5, 'ATR 72-600', 'ATR', 72, 'Operational');

-- --------------------------------------------------------

--
-- Table structure for table `airport`
--

CREATE TABLE `airport` (
  `airport_id` int(11) NOT NULL,
  `airport_name` varchar(100) NOT NULL,
  `city` varchar(50) NOT NULL,
  `country` varchar(50) NOT NULL,
  `airport_code` char(3) NOT NULL
) ;

--
-- Dumping data for table `airport`
--

INSERT INTO `airport` (`airport_id`, `airport_name`, `city`, `country`, `airport_code`) VALUES
(1, 'Hazrat Shahjalal International Airport', 'Dhaka', 'Bangladesh', 'DAC'),
(2, 'Shah Amanat International Airport', 'Chattogram', 'Bangladesh', 'CGP'),
(3, 'Osmani International Airport', 'Sylhet', 'Bangladesh', 'ZYL'),
(4, 'Cox\'s Bazar Airport', 'Cox\'s Bazar', 'Bangladesh', 'CXB'),
(5, 'Shah Makhdum Airport', 'Rajshahi', 'Bangladesh', 'RJH');

-- --------------------------------------------------------

--
-- Table structure for table `booking`
--

CREATE TABLE `booking` (
  `booking_id` int(11) NOT NULL,
  `passenger_id` int(11) NOT NULL,
  `flight_id` int(11) NOT NULL,
  `booking_date` date NOT NULL,
  `seat_number` varchar(5) NOT NULL,
  `travel_class` enum('Economy','Business','First') NOT NULL,
  `booking_status` enum('Confirmed','Pending','Cancelled') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `booking`
--

INSERT INTO `booking` (`booking_id`, `passenger_id`, `flight_id`, `booking_date`, `seat_number`, `travel_class`, `booking_status`) VALUES
(1, 1, 1, '2026-07-10', '12A', 'Economy', 'Confirmed'),
(2, 2, 1, '2026-07-11', '12B', 'Economy', 'Confirmed'),
(3, 3, 2, '2026-07-12', '04A', 'Business', 'Confirmed'),
(4, 4, 3, '2026-07-13', '08C', 'Economy', 'Pending'),
(5, 5, 4, '2026-07-14', '01A', 'First', 'Cancelled');

--
-- Triggers `booking`
--
DELIMITER $$
CREATE TRIGGER `check_seat` BEFORE INSERT ON `booking` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1
        FROM `booking`
        WHERE `flight_id` = NEW.`flight_id`
          AND `seat_number` = NEW.`seat_number`
          AND `booking_status` <> 'Cancelled'
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Seat already booked for this flight!';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `log_deleted_booking` AFTER DELETE ON `booking` FOR EACH ROW BEGIN
    INSERT INTO `bookinglog`
    (`booking_id`, `passenger_id`, `flight_id`, `booking_date`, `seat_number`, `travel_class`, `booking_status`, `deleted_at`)
    VALUES
    (OLD.`booking_id`, OLD.`passenger_id`, OLD.`flight_id`, OLD.`booking_date`, OLD.`seat_number`, OLD.`travel_class`, OLD.`booking_status`, NOW());
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `bookinglog`
--

CREATE TABLE `bookinglog` (
  `log_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `passenger_id` int(11) NOT NULL,
  `flight_id` int(11) NOT NULL,
  `booking_date` date NOT NULL,
  `seat_number` varchar(5) NOT NULL,
  `travel_class` enum('Economy','Business','First') NOT NULL,
  `booking_status` enum('Confirmed','Pending','Cancelled') NOT NULL,
  `deleted_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `bookinglog`
--

INSERT INTO `bookinglog` (`log_id`, `booking_id`, `passenger_id`, `flight_id`, `booking_date`, `seat_number`, `travel_class`, `booking_status`, `deleted_at`) VALUES
(1, 901, 1, 1, '2026-06-01', '14D', 'Economy', 'Cancelled', '2026-06-02 11:00:00'),
(2, 902, 2, 2, '2026-06-05', '07B', 'Business', 'Cancelled', '2026-06-06 15:30:00'),
(3, 903, 3, 3, '2026-06-10', '19F', 'Economy', 'Pending', '2026-06-11 09:20:00'),
(4, 904, 4, 4, '2026-06-15', '03C', 'Business', 'Cancelled', '2026-06-16 17:45:00'),
(5, 905, 5, 5, '2026-06-20', '02A', 'First', 'Cancelled', '2026-06-21 12:10:00');

-- --------------------------------------------------------

--
-- Table structure for table `crew`
--

CREATE TABLE `crew` (
  `crew_id` int(11) NOT NULL,
  `name` varchar(100) NOT NULL,
  `position` varchar(50) NOT NULL,
  `license_number` varchar(30) NOT NULL,
  `employment_status` enum('Active','On Leave','Retired') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `crew`
--

INSERT INTO `crew` (`crew_id`, `name`, `position`, `license_number`, `employment_status`) VALUES
(1, 'Capt. Tariqul Islam', 'Captain', 'LIC-CAP-101', 'Active'),
(2, 'F/O Sadia Chowdhury', 'First Officer', 'LIC-FO-102', 'Active'),
(3, 'Mahmudul Haque', 'Purser', 'LIC-CC-103', 'Active'),
(4, 'Farhana Akter', 'Flight Attendant', 'LIC-CC-104', 'Active'),
(5, 'Kamrul Hasan', 'Flight Engineer', 'LIC-ENG-105', 'On Leave');

-- --------------------------------------------------------

--
-- Table structure for table `crewassignment`
--

CREATE TABLE `crewassignment` (
  `crew_id` int(11) NOT NULL,
  `flight_id` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `crewassignment`
--

INSERT INTO `crewassignment` (`crew_id`, `flight_id`) VALUES
(1, 1),
(1, 4),
(2, 1),
(3, 2),
(4, 3);

-- --------------------------------------------------------

--
-- Table structure for table `flight`
--

CREATE TABLE `flight` (
  `flight_id` int(11) NOT NULL,
  `flight_number` varchar(10) NOT NULL,
  `departure_airport_id` int(11) NOT NULL,
  `arrival_airport_id` int(11) NOT NULL,
  `aircraft_id` int(11) NOT NULL,
  `departure_time` datetime NOT NULL,
  `arrival_time` datetime NOT NULL,
  `flight_status` enum('Scheduled','Delayed','Departed','Arrived','Cancelled') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `flight`
--

INSERT INTO `flight` (`flight_id`, `flight_number`, `departure_airport_id`, `arrival_airport_id`, `aircraft_id`, `departure_time`, `arrival_time`, `flight_status`) VALUES
(1, 'BG101', 1, 2, 1, '2026-08-01 08:00:00', '2026-08-01 09:00:00', 'Scheduled'),
(2, 'BG102', 2, 1, 2, '2026-08-01 10:00:00', '2026-08-01 11:00:00', 'Delayed'),
(3, 'BG103', 1, 3, 3, '2026-08-01 12:30:00', '2026-08-01 13:20:00', 'Scheduled'),
(4, 'BG104', 3, 4, 4, '2026-08-02 09:15:00', '2026-08-02 10:30:00', 'Scheduled'),
(5, 'BG105', 4, 5, 5, '2026-08-02 14:00:00', '2026-08-02 15:15:00', 'Departed'),
(6, 'BG106', 3, 5, 4, '2026-12-03 02:50:00', '2026-12-04 02:50:00', 'Scheduled');

-- --------------------------------------------------------

--
-- Table structure for table `passenger`
--

CREATE TABLE `passenger` (
  `passenger_id` int(11) NOT NULL,
  `full_name` varchar(100) NOT NULL,
  `passport_number` varchar(20) NOT NULL,
  `nationality` varchar(50) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `email` varchar(100) NOT NULL
) ;

--
-- Dumping data for table `passenger`
--

INSERT INTO `passenger` (`passenger_id`, `full_name`, `passport_number`, `nationality`, `phone_number`, `email`) VALUES
(1, 'Rahim Rahman', 'BD100001', 'Bangladeshi', '01711111111', 'rahim@mail.com'),
(2, 'Karim Hasan', 'BD100002', 'Bangladeshi', '01822222222', 'karim@mail.com'),
(3, 'Nila Sultana', 'BD100003', 'Bangladeshi', '01933333333', 'nila@mail.com'),
(4, 'Arif Rahman', 'BD100004', 'Bangladeshi', '01644444444', 'arif@mail.com'),
(5, 'Nusrat Jahan', 'BD100005', 'Bangladeshi', '01555555555', 'nusrat@mail.com');

-- --------------------------------------------------------

--
-- Table structure for table `payment`
--

CREATE TABLE `payment` (
  `payment_id` int(11) NOT NULL,
  `booking_id` int(11) NOT NULL,
  `amount` decimal(10,2) NOT NULL,
  `tax` decimal(10,2) NOT NULL,
  `discount` decimal(10,2) NOT NULL,
  `final_amount` decimal(10,2) NOT NULL,
  `payment_method` varchar(30) NOT NULL,
  `payment_date` datetime NOT NULL,
  `payment_status` enum('Pending','Completed','Refunded') NOT NULL
) ;

--
-- Dumping data for table `payment`
--

INSERT INTO `payment` (`payment_id`, `booking_id`, `amount`, `tax`, `discount`, `final_amount`, `payment_method`, `payment_date`, `payment_status`) VALUES
(1, 1, 15000.00, 1500.00, 500.00, 16000.00, 'Card', '2026-07-10 10:15:00', 'Completed'),
(1, 2, 12000.00, 1200.00, 0.00, 13200.00, 'Cash', '2026-07-11 11:30:00', 'Completed'),
(1, 3, 25000.00, 2500.00, 1500.00, 26000.00, 'Mobile Banking', '2026-07-12 14:20:00', 'Completed'),
(1, 4, 10000.00, 1000.00, 200.00, 10800.00, 'Bank Transfer', '2026-07-13 16:05:00', 'Pending'),
(1, 5, 30000.00, 3000.00, 1000.00, 32000.00, 'Card', '2026-07-14 09:45:00', 'Refunded');

--
-- Triggers `payment`
--
DELIMITER $$
CREATE TRIGGER `calc_final_insert` BEFORE INSERT ON `payment` FOR EACH ROW BEGIN
    SET NEW.`final_amount` = COALESCE(NEW.`amount`, 0) + COALESCE(NEW.`tax`, 0) - COALESCE(NEW.`discount`, 0);
    IF NEW.`final_amount` < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Final amount cannot be negative!';
    END IF;
END
$$
DELIMITER ;
DELIMITER $$
CREATE TRIGGER `calc_final_update` BEFORE UPDATE ON `payment` FOR EACH ROW BEGIN
    SET NEW.`final_amount` = COALESCE(NEW.`amount`, 0) + COALESCE(NEW.`tax`, 0) - COALESCE(NEW.`discount`, 0);
    IF NEW.`final_amount` < 0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Final amount cannot be negative!';
    END IF;
END
$$
DELIMITER ;

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `user_id` int(11) NOT NULL,
  `username` varchar(50) NOT NULL,
  `email` varchar(100) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `username`, `email`, `password_hash`, `created_at`) VALUES
(1, 'hello world', 'rupomkhan2121@gmail.com', '$2y$12$7U0ubpjopXD38SDCethOMueJCnAdaSBmxGcu9MbVgXCQw82a29mq.', '2026-12-02 20:42:02');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `aircraft`
--
ALTER TABLE `aircraft`
  ADD PRIMARY KEY (`aircraft_id`);

--
-- Indexes for table `airport`
--
ALTER TABLE `airport`
  ADD PRIMARY KEY (`airport_id`),
  ADD UNIQUE KEY `airport_code` (`airport_code`);

--
-- Indexes for table `booking`
--
ALTER TABLE `booking`
  ADD PRIMARY KEY (`booking_id`),
  ADD KEY `passenger_id` (`passenger_id`),
  ADD KEY `flight_id` (`flight_id`);

--
-- Indexes for table `bookinglog`
--
ALTER TABLE `bookinglog`
  ADD PRIMARY KEY (`log_id`);

--
-- Indexes for table `crew`
--
ALTER TABLE `crew`
  ADD PRIMARY KEY (`crew_id`),
  ADD UNIQUE KEY `license_number` (`license_number`);

--
-- Indexes for table `crewassignment`
--
ALTER TABLE `crewassignment`
  ADD PRIMARY KEY (`crew_id`,`flight_id`),
  ADD KEY `flight_id` (`flight_id`);

--
-- Indexes for table `flight`
--
ALTER TABLE `flight`
  ADD PRIMARY KEY (`flight_id`),
  ADD KEY `departure_airport_id` (`departure_airport_id`),
  ADD KEY `arrival_airport_id` (`arrival_airport_id`),
  ADD KEY `aircraft_id` (`aircraft_id`);

--
-- Indexes for table `passenger`
--
ALTER TABLE `passenger`
  ADD PRIMARY KEY (`passenger_id`),
  ADD UNIQUE KEY `passport_number` (`passport_number`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `payment`
--
ALTER TABLE `payment`
  ADD PRIMARY KEY (`booking_id`,`payment_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`user_id`),
  ADD UNIQUE KEY `username` (`username`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `aircraft`
--
ALTER TABLE `aircraft`
  MODIFY `aircraft_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `airport`
--
ALTER TABLE `airport`
  MODIFY `airport_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `booking`
--
ALTER TABLE `booking`
  MODIFY `booking_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `bookinglog`
--
ALTER TABLE `bookinglog`
  MODIFY `log_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `crew`
--
ALTER TABLE `crew`
  MODIFY `crew_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT for table `flight`
--
ALTER TABLE `flight`
  MODIFY `flight_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- AUTO_INCREMENT for table `passenger`
--
ALTER TABLE `passenger`
  MODIFY `passenger_id` int(11) NOT NULL AUTO_INCREMENT;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `user_id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `booking`
--
ALTER TABLE `booking`
  ADD CONSTRAINT `booking_ibfk_1` FOREIGN KEY (`passenger_id`) REFERENCES `passenger` (`passenger_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `booking_ibfk_2` FOREIGN KEY (`flight_id`) REFERENCES `flight` (`flight_id`) ON UPDATE CASCADE;

--
-- Constraints for table `crewassignment`
--
ALTER TABLE `crewassignment`
  ADD CONSTRAINT `crewassignment_ibfk_1` FOREIGN KEY (`crew_id`) REFERENCES `crew` (`crew_id`) ON DELETE CASCADE ON UPDATE CASCADE,
  ADD CONSTRAINT `crewassignment_ibfk_2` FOREIGN KEY (`flight_id`) REFERENCES `flight` (`flight_id`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `flight`
--
ALTER TABLE `flight`
  ADD CONSTRAINT `flight_ibfk_1` FOREIGN KEY (`departure_airport_id`) REFERENCES `airport` (`airport_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `flight_ibfk_2` FOREIGN KEY (`arrival_airport_id`) REFERENCES `airport` (`airport_id`) ON UPDATE CASCADE,
  ADD CONSTRAINT `flight_ibfk_3` FOREIGN KEY (`aircraft_id`) REFERENCES `aircraft` (`aircraft_id`) ON UPDATE CASCADE;

--
-- Constraints for table `payment`
--
ALTER TABLE `payment`
  ADD CONSTRAINT `payment_ibfk_1` FOREIGN KEY (`booking_id`) REFERENCES `booking` (`booking_id`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
