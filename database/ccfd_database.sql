-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Aug 14, 2026 at 11:17 AM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `creditcardfraud`
--

-- --------------------------------------------------------

--
-- Table structure for table `card`
--

CREATE TABLE `card` (
  `id` int(11) NOT NULL,
  `customer_id` int(11) DEFAULT NULL,
  `card_number` varchar(19) NOT NULL,
  `issue_date` date NOT NULL,
  `expiry_date` date NOT NULL,
  `status` varchar(50) DEFAULT 'Active'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `card`
--

INSERT INTO `card` (`id`, `customer_id`, `card_number`, `issue_date`, `expiry_date`, `status`) VALUES
(1, 1, '4000111122223333', '2023-01-01', '2028-12-31', 'Blocked'),
(2, 2, '5000111122223333', '2022-10-01', '2027-10-31', 'Active'),
(3, 3, '4000111122224444', '2024-01-01', '2029-01-31', 'Active'),
(4, 4, '5000111122225555', '2021-05-01', '2026-05-31', 'Active'),
(5, 5, '3000111122226666', '2025-08-01', '2030-08-31', 'Active'),
(6, 6, '4000111122220006', '2023-12-01', '2028-12-31', 'Active'),
(7, 7, '5000111122220007', '2022-10-01', '2027-10-31', 'Active'),
(8, 8, '4000111122220008', '2024-01-01', '2029-01-31', 'Active'),
(9, 9, '5000111122220009', '2021-05-01', '2026-05-31', 'Blocked'),
(10, 10, '3000111122220010', '2025-08-01', '2030-08-31', 'Active'),
(11, 11, '4000111122220011', '2023-12-01', '2028-12-31', 'Active'),
(12, 12, '5000111122220012', '2022-10-01', '2027-10-31', 'Active'),
(13, 13, '4000111122220013', '2024-01-01', '2029-01-31', 'Active'),
(14, 14, '5000111122220014', '2021-05-01', '2026-05-31', 'Active'),
(15, 15, '3000111122220015', '2025-08-01', '2030-08-31', 'Blocked');

-- --------------------------------------------------------

--
-- Table structure for table `customer`
--

CREATE TABLE `customer` (
  `id` int(11) NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `phone_number` varchar(20) NOT NULL,
  `country` varchar(100) DEFAULT 'Kenya',
  `date_of_birth` date DEFAULT NULL,
  `trust_score` float DEFAULT 100,
  `account_created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `customer`
--

INSERT INTO `customer` (`id`, `first_name`, `last_name`, `email`, `phone_number`, `country`, `date_of_birth`, `trust_score`, `account_created_at`) VALUES
(1, 'John', 'Doe', 'john@example.com', '', 'Kenya', '1980-05-15', 90, '2026-06-15 15:04:38'),
(2, 'Jane', 'Smith', 'jane@example.com', '', 'Kenya', '1992-08-20', 85, '2026-06-15 15:04:38'),
(3, 'Bob', 'Johnson', 'bob@example.com', '', 'Kenya', '1975-01-10', 95, '2026-06-15 15:04:38'),
(4, 'Alice', 'Williams', 'alice@example.com', '', 'Kenya', '2000-11-05', 70, '2026-06-15 15:04:38'),
(5, 'Charlie', 'Brown', 'charlie@example.com', '', 'Kenya', '1960-03-30', 99, '2026-06-15 15:04:38'),
(6, 'David', 'Miller', 'david@example.com', '', 'Kenya', '1985-02-14', 88, '2026-06-15 15:04:38'),
(7, 'Sarah', 'Wilson', 'sarah@example.com', '', 'Kenya', '1995-07-22', 92, '2026-06-15 15:04:38'),
(8, 'James', 'Taylor', 'james@example.com', '', 'Kenya', '1970-11-03', 96, '2026-06-15 15:04:38'),
(9, 'Linda', 'Anderson', 'linda@example.com', '', 'Kenya', '1965-09-18', 90, '2026-06-15 15:04:38'),
(10, 'Robert', 'Thomas', 'robert@example.com', '', 'Kenya', '1982-12-05', 85, '2026-06-15 15:04:38'),
(11, 'Emily', 'Jackson', 'emily@example.com', '', 'Kenya', '1998-04-30', 94, '2026-06-15 15:04:38'),
(12, 'Michael', 'White', 'michael@example.com', '', 'Kenya', '1978-08-12', 87, '2026-06-15 15:04:38'),
(13, 'Jessica', 'Harris', 'jessica@example.com', '', 'Kenya', '1991-01-25', 91, '2026-06-15 15:04:38'),
(14, 'William', 'Martin', 'william@example.com', '', 'Kenya', '1968-06-08', 93, '2026-06-15 15:04:38'),
(15, 'Elizabeth', 'Garcia', 'elizabeth@example.com', '', 'Kenya', '1989-10-17', 89, '2026-06-15 15:04:38');

-- --------------------------------------------------------

--
-- Table structure for table `fraud_alert`
--

CREATE TABLE `fraud_alert` (
  `id` int(11) NOT NULL,
  `transaction_id` int(11) NOT NULL,
  `fraud_probability` float NOT NULL,
  `alert_level` varchar(20) NOT NULL,
  `alert_status` varchar(20) DEFAULT 'Open',
  `reason` varchar(255) DEFAULT 'Anomalous Behavior Detected',
  `alert_createdat` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fraud_alert`
--

INSERT INTO `fraud_alert` (`id`, `transaction_id`, `fraud_probability`, `alert_level`, `alert_status`, `reason`, `alert_createdat`) VALUES
(1, 1, 92.5, 'Critical', 'OpenIn Progress', 'High amount at unusual location', '2026-06-15 15:04:39'),
(2, 3, 85, 'High', 'OpenIn Progress', 'High velocity and foreign country', '2026-06-15 15:04:41'),
(3, 5, 90, 'Critical', 'Resolved', 'Normal transaction pattern', '2026-06-15 15:23:20'),
(4, 6, 90, 'Critical', 'Resolved', 'Normal transaction pattern', '2026-06-15 16:15:13'),
(5, 7, 90, 'Critical', 'Resolved', 'Normal transaction pattern', '2026-06-15 16:26:38'),
(6, 8, 90, 'Critical', 'Resolved', 'High velocity attack', '2026-06-15 16:26:41'),
(7, 9, 90, 'Critical', 'Resolved', 'High velocity attack', '2026-06-15 17:03:11'),
(8, 10, 90, 'Critical', 'Resolved', 'High velocity attack', '2026-06-15 17:07:06'),
(9, 11, 90, 'Critical', 'Resolved', 'High velocity attack', '2026-06-15 17:09:50'),
(10, 12, 89, 'High', 'OpenIn Progress', 'High transaction velocity (8 in 24h)', '2026-06-16 11:37:24'),
(11, 14, 89, 'High', 'In Progress', 'High transaction velocity (9 in 24h)', '2026-06-16 11:53:05'),
(12, 24, 89, 'High', 'Resolved', 'High transaction velocity (10 in 24h)', '2026-06-16 12:15:51'),
(13, 29, 89, 'High', 'In Progress', 'High transaction velocity (11 in 24h)', '2026-06-16 12:15:52'),
(14, 37, 89, 'High', 'Resolved', 'High transaction velocity (12 in 24h)', '2026-06-16 12:15:55'),
(15, 41, 90, 'High', 'Resolved', 'Location change on a large amount', '2026-06-16 12:15:57'),
(16, 43, 89, 'High', 'In Progress', 'High transaction velocity (13 in 24h)', '2026-06-16 12:15:58'),
(17, 46, 89, 'High', 'In Progress', 'High transaction velocity (12 in 24h)', '2026-06-16 15:34:26'),
(18, 48, 90, 'High', 'Resolved', 'Location change on a large amount', '2026-07-21 00:21:49'),
(19, 49, 88, 'High', 'In Progress', 'Large foreign transaction', '2026-07-21 00:22:19'),
(20, 50, 90, 'High', 'Resolved', 'Location change on a large amount', '2026-07-21 01:16:20'),
(21, 54, 88, 'High', 'Resolved', 'Rule: 100k-rule', '2026-07-21 04:41:45'),
(22, 61, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 04:41:46'),
(23, 63, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 04:41:46'),
(24, 67, 90, 'Critical', 'Resolved', 'Location change on a large amount', '2026-07-21 04:41:47'),
(25, 68, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 04:41:47'),
(26, 71, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 04:41:48'),
(27, 73, 90, 'Critical', 'Resolved', 'Location change on a large amount', '2026-07-21 04:41:48'),
(28, 74, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 04:41:48'),
(29, 77, 100, 'Critical', 'In Progress', 'Card is blocked pending investigation.', '2026-07-21 04:41:49'),
(30, 83, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 07:58:44'),
(31, 84, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 08:11:23'),
(32, 85, 100, 'Critical', 'Resolved', 'Card is blocked pending investigation.', '2026-07-21 08:20:15'),
(33, 86, 89, 'High', 'Pending Verification', 'High transaction velocity (7 in 24h)', '2026-07-21 10:17:08'),
(34, 88, 0, 'Medium', 'Open', 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0810) | Alert: Hybrid RF/Isolation Forest threshold exceeded. | Alert: Safety Rule triggered (Amount > 10000).', '2026-07-21 10:57:15'),
(35, 89, 89, 'High', 'Resolved', 'High transaction velocity (8 in 24h)', '2026-07-21 10:57:49'),
(36, 90, 100, 'Critical', 'In Progress', 'Card is blocked pending investigation.', '2026-07-21 11:00:18');

-- --------------------------------------------------------

--
-- Table structure for table `fraud_results`
--

CREATE TABLE `fraud_results` (
  `id` int(11) NOT NULL,
  `transaction_id` int(11) NOT NULL,
  `rule_flag` tinyint(1) DEFAULT 0,
  `rf_prediction` tinyint(1) DEFAULT NULL,
  `rf_probability` float DEFAULT NULL,
  `if_prediction` tinyint(1) DEFAULT NULL,
  `if_anomaly_score` float DEFAULT NULL,
  `cluster_label` int(11) DEFAULT 0,
  `hybrid_log` text DEFAULT NULL,
  `fraud_probability` float DEFAULT NULL,
  `fraud_flag` tinyint(1) DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fraud_results`
--

INSERT INTO `fraud_results` (`id`, `transaction_id`, `rule_flag`, `rf_prediction`, `rf_probability`, `if_prediction`, `if_anomaly_score`, `cluster_label`, `hybrid_log`, `fraud_probability`, `fraud_flag`) VALUES
(1, 1, 1, 1, 90.1, 1, -0.45, 1, 'Seeded: RF=90.10% | IF_score=-0.45 | Reason: High amount at unusual location', 92.5, 1),
(2, 2, 0, 0, 10.5, 0, 0.12, 0, 'Seeded: RF=10.50% | IF_score=0.12 | Reason: Low risk purchase', 12, 0),
(3, 3, 1, 1, 82.3, 1, -0.32, 1, 'Seeded: RF=82.30% | IF_score=-0.32 | Reason: High velocity and foreign country', 85, 1),
(4, 4, 0, 0, 4.2, 0, 0.05, 0, 'Seeded: RF=4.20% | IF_score=0.05 | Reason: Routine grocery purchase', 5, 0),
(5, 5, 1, 0, 0, 0, 0, 0, 'Normal transaction pattern', 90, 1),
(6, 6, 1, 0, 0, 0, 0, 0, 'Normal transaction pattern', 90, 1),
(7, 7, 1, 0, 0, 0, 0, 0, 'Normal transaction pattern', 90, 1),
(8, 8, 1, 0, 0, 0, 0, 0, 'High velocity attack', 90, 1),
(9, 9, 1, 0, 0, 0, 0, 0, 'High velocity attack', 90, 1),
(10, 10, 1, 0, 0, 0, 0, 0, 'High velocity attack', 90, 1),
(11, 11, 1, 0, 0.163333, 1, -0.0605368, 1, 'High velocity attack', 90, 1),
(12, 12, 1, 0, 0, 0, 0, 0, 'High transaction velocity (8 in 24h)', 89, 1),
(13, 13, 0, 0, 0, 0, 0, 0, 'Normal transaction pattern', 5, 0),
(14, 14, 1, 0, 23, 0, 0.00124926, 0, 'High transaction velocity (9 in 24h)', 89, 1),
(15, 15, 0, 0, 0, 0, 0.16592, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1659) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(16, 16, 0, 0, 0, 0, 0.155167, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1552) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(17, 17, 0, 0, 0, 0, 0.20559, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.2056) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(18, 18, 0, 0, 0, 0, 0.138298, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1383) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(19, 19, 0, 0, 0, 0, 0.194306, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1943) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(20, 20, 0, 0, 0, 0, 0.166271, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1663) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(21, 21, 0, 0, 0, 0, 0.0818893, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0819) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(22, 22, 0, 0, 0.333333, 0, 0.100571, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.33% | Isolation Forest Component: Normal (Score: 0.1006) | Hybrid Check Clear: All models indicated normal behavior.', 0.333333, 0),
(23, 23, 0, 0, 6.33333, 1, -0.00265238, 1, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 6.33% | Isolation Forest Component: Anomaly (Score: -0.0027) | Hybrid Check Clear: All models indicated normal behavior.', 6.33333, 0),
(24, 24, 1, 0, 0, 0, 0.0786208, 0, 'High transaction velocity (10 in 24h)', 89, 1),
(25, 25, 0, 0, 0, 0, 0.193076, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1931) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(26, 26, 0, 0, 0, 0, 0.200509, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.2005) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(27, 27, 0, 0, 4.33333, 1, -0.00303335, 1, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 4.33% | Isolation Forest Component: Anomaly (Score: -0.0030) | Hybrid Check Clear: All models indicated normal behavior.', 4.33333, 0),
(28, 28, 0, 0, 0, 0, 0.134141, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1341) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(29, 29, 1, 0, 21.3333, 0, 0.00651034, 0, 'High transaction velocity (11 in 24h)', 89, 1),
(30, 30, 0, 0, 0, 0, 0.0435484, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0435) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(31, 31, 0, 0, 0, 0, 0.0692685, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0693) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(32, 32, 0, 0, 0, 0, 0.137872, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1379) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(33, 33, 0, 0, 0, 0, 0.145797, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1458) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(34, 34, 0, 0, 0, 0, 0.072112, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0721) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(35, 35, 0, 0, 0, 0, 0.197314, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1973) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(36, 36, 0, 0, 0, 0, 0.0819215, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0819) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(37, 37, 1, 0, 0.333333, 0, 0.0959878, 0, 'High transaction velocity (12 in 24h)', 89, 1),
(38, 38, 0, 0, 0, 0, 0.202834, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.2028) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(39, 39, 0, 0, 6, 1, -0.011967, 1, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 6.00% | Isolation Forest Component: Anomaly (Score: -0.0120) | Hybrid Check Clear: All models indicated normal behavior.', 6, 0),
(40, 40, 0, 0, 5.33333, 1, -0.0208896, 1, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 5.33% | Isolation Forest Component: Anomaly (Score: -0.0209) | Hybrid Check Clear: All models indicated normal behavior.', 5.33333, 0),
(41, 41, 1, 0, 0, 1, -0.0043706, 1, 'Location change on a large amount', 90, 1),
(42, 42, 0, 0, 0, 0, 0.196187, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1962) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(43, 43, 1, 0, 0.333333, 0, 0.097539, 0, 'High transaction velocity (13 in 24h)', 89, 1),
(44, 44, 0, 0, 5, 1, -0.00248564, 1, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 5.00% | Isolation Forest Component: Anomaly (Score: -0.0025) | Hybrid Check Clear: All models indicated normal behavior.', 5, 0),
(45, 45, 0, 0, 1, 1, -0.00990765, 1, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 1.00% | Isolation Forest Component: Anomaly (Score: -0.0099) | Hybrid Check Clear: All models indicated normal behavior.', 1, 0),
(46, 46, 1, 0, 0, 0, 0.0673715, 0, 'High transaction velocity (12 in 24h)', 89, 1),
(47, 47, 0, 0, 0, 0, 0, 0, 'Normal transaction pattern', 5, 0),
(48, 48, 1, 0, 0, 0, 0, 0, 'Location change on a large amount', 90, 1),
(49, 49, 1, 0, 0, 0, 0, 0, 'Large foreign transaction', 88, 1),
(50, 50, 1, 0, 37, 1, -0.0684914, 1, 'Location change on a large amount', 90, 1),
(51, 51, 0, 0, 0, 0, 0.132818, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1328) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(52, 52, 0, 0, 0, 0, 0.157692, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1577) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(53, 53, 0, 0, 0, 0, 0.194281, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1943) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(54, 54, 1, 0, 0.0433333, 1, -0.0181257, 1, 'Rule: 100k-rule', 88, 1),
(55, 55, 0, 0, 0, 0, 0.035476, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0355) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(56, 56, 0, 0, 0, 0, 0.0372542, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0373) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(57, 57, 0, 0, 0, 0, 0.0612457, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0612) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(58, 58, 0, 0, 0, 0, 0.0649564, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0650) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(59, 59, 0, 0, 0.00333333, 0, 0.0301009, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.33% | Isolation Forest Component: Normal (Score: 0.0301) | Hybrid Check Clear: All models indicated normal behavior.', 0.333333, 0),
(60, 60, 0, 0, 0.00333333, 0, 0.0314761, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.33% | Isolation Forest Component: Normal (Score: 0.0315) | Hybrid Check Clear: All models indicated normal behavior.', 0.333333, 0),
(61, 61, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(62, 62, 0, 0, 0.00333333, 0, 0.0540666, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.33% | Isolation Forest Component: Normal (Score: 0.0541) | Hybrid Check Clear: All models indicated normal behavior.', 0.333333, 0),
(63, 63, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(64, 64, 0, 0, 0, 0, 0.127406, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1274) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(65, 65, 0, 0, 0, 0, 0.145334, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1453) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(66, 66, 0, 0, 0, 0, 0.05998, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0600) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(67, 67, 1, 0, 0.00333333, 0, 0.0191656, 0, 'Location change on a large amount', 90, 1),
(68, 68, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(69, 69, 0, 0, 0, 0, 0.18454, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1845) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(70, 70, 0, 0, 0, 0, 0.0458705, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0459) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(71, 71, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(72, 72, 0, 0, 0, 0, 0.0726172, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0726) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(73, 73, 1, 0, 0.0133333, 0, 0.00144959, 0, 'Location change on a large amount', 90, 1),
(74, 74, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(75, 75, 0, 0, 0, 0, 0.158921, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1589) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(76, 76, 0, 0, 0.00333333, 0, 0.0684036, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.33% | Isolation Forest Component: Normal (Score: 0.0684) | Hybrid Check Clear: All models indicated normal behavior.', 0.333333, 0),
(77, 77, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(78, 78, 0, 0, 0, 0, 0.15259, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1526) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(79, 79, 0, 0, 0, 0, 0.146983, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1470) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(80, 80, 0, 0, 0.0566667, 1, -0.00313009, 1, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 5.67% | Isolation Forest Component: Anomaly (Score: -0.0031) | Hybrid Check Clear: All models indicated normal behavior.', 5.66667, 0),
(81, 81, 0, 0, 0, 0, 0.0716796, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0717) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(82, 82, 0, 0, 0, 0, 0.184963, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.1850) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(83, 83, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(84, 84, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(85, 85, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1),
(86, 86, 1, 0, 0, 0, 0.094002, 0, 'High transaction velocity (7 in 24h)', 89, 1),
(87, 87, 0, 0, 0, 0, 0.0794097, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0794) | Hybrid Check Clear: All models indicated normal behavior.', 0, 0),
(88, 88, 1, 0, 0, 0, 0.0809994, 0, 'Targeting Custom RF and Isolation Forest Models... | Random Forest Probability: 0.00% | Isolation Forest Component: Normal (Score: 0.0810) | Alert: Hybrid RF/Isolation Forest threshold exceeded. | Alert: Safety Rule triggered (Amount > 10000).', 0, 1),
(89, 89, 1, 0, 0, 0, 0.08416, 0, 'High transaction velocity (8 in 24h)', 89, 1),
(90, 90, 1, 0, 0, 0, 0, 0, 'Card is blocked pending investigation.', 100, 1);

-- --------------------------------------------------------

--
-- Table structure for table `fraud_rule_match`
--

CREATE TABLE `fraud_rule_match` (
  `id` int(11) NOT NULL,
  `fraud_result_id` int(11) NOT NULL,
  `rule_id` int(11) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `fraud_rule_match`
--

INSERT INTO `fraud_rule_match` (`id`, `fraud_result_id`, `rule_id`, `created_at`) VALUES
(1, 54, 3, '2026-07-21 04:41:45');

-- --------------------------------------------------------

--
-- Table structure for table `investigation`
--

CREATE TABLE `investigation` (
  `id` int(11) NOT NULL,
  `alert_id` int(11) NOT NULL,
  `user_id` int(11) DEFAULT NULL,
  `status` varchar(50) DEFAULT 'Pending',
  `notes` text DEFAULT NULL,
  `decision` varchar(50) DEFAULT 'Pending',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `resolved_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `investigation`
--

INSERT INTO `investigation` (`id`, `alert_id`, `user_id`, `status`, `notes`, `decision`, `created_at`, `resolved_at`) VALUES
(1, 2, NULL, 'In Progress', NULL, 'Pending', '2026-06-15 15:05:26', NULL),
(2, 1, 1, 'In Progress', NULL, 'Pending', '2026-06-15 16:16:56', NULL),
(3, 10, 1, 'In Progress', NULL, 'Pending', '2026-06-16 11:40:33', NULL),
(4, 11, 1, 'In Progress', NULL, 'Pending', '2026-06-16 11:53:20', NULL),
(5, 12, NULL, 'Resolved', 'hvgfctfc', 'Confirmed Fraud', '2026-06-16 12:16:41', '2026-06-16 18:39:30'),
(6, 13, NULL, 'In Progress', NULL, 'Pending', '2026-06-16 12:16:59', NULL),
(7, 17, 1, 'In Progress', NULL, 'Pending', '2026-06-16 15:36:26', NULL),
(8, 16, NULL, 'In Progress', NULL, 'Pending', '2026-06-16 15:39:07', NULL),
(9, 19, 1, 'In Progress', NULL, 'Pending', '2026-07-21 00:23:53', NULL),
(10, 18, 4, 'Resolved', 'fra', 'Confirmed Fraud', '2026-07-21 00:24:39', '2026-07-21 04:03:47'),
(11, 15, 4, 'Resolved', 'flagged not fraud', 'False Alarm', '2026-07-21 01:03:53', '2026-07-21 04:06:29'),
(12, 20, 4, 'Resolved', 'Model wrongly flagged fraud due to location changes while customer confirmed he did travel.', 'False Alarm', '2026-07-21 01:17:30', '2026-07-21 04:19:06'),
(13, 14, 4, 'Resolved', 'card was flagged due to high transaction velocity which checks out.', 'Confirmed Fraud', '2026-07-21 01:19:25', '2026-07-21 04:20:42'),
(14, 9, 4, 'Resolved', 'falsely triggered a high velocity attack.', 'False Alarm', '2026-07-21 02:06:10', '2026-07-21 05:20:51'),
(15, 8, 4, 'Resolved', 'need to review velocity threshhold!', 'False Alarm', '2026-07-21 02:21:00', '2026-07-21 05:21:20'),
(16, 7, 4, 'Resolved', 'flagged before velociy threshold was reviewed.', 'False Alarm', '2026-07-21 02:21:33', '2026-07-21 05:22:19'),
(17, 6, 4, 'Resolved', 'flagged before velocity threshold was reviewed.', 'False Alarm', '2026-07-21 02:22:22', '2026-07-21 05:22:47'),
(18, 5, 4, 'Resolved', 'flagged before velociy threshold was reviewed.', 'False Alarm', '2026-07-21 02:22:53', '2026-07-21 05:23:01'),
(19, 4, 4, 'Resolved', 'flagged before velociy threshold was reviewed.', 'False Alarm', '2026-07-21 02:23:04', '2026-07-21 05:23:13'),
(20, 3, 4, 'Resolved', 'too high an amount fro grocery', 'Confirmed Fraud', '2026-07-21 02:23:16', '2026-07-21 05:23:57'),
(21, 29, 1, 'In Progress', NULL, 'Pending', '2026-07-21 04:45:49', NULL),
(22, 26, 5, 'Resolved', 'wasnt removed from the unblock', 'False Alarm', '2026-07-21 07:19:14', '2026-07-21 11:12:07'),
(23, 31, 5, 'Resolved', 'pending card unblocking', 'False Alarm', '2026-07-21 08:12:14', '2026-07-21 11:14:00'),
(24, 30, 5, 'Resolved', 'card needs to be unblocked', 'False Alarm', '2026-07-21 08:12:17', '2026-07-21 11:14:16'),
(25, 27, 5, 'Resolved', 'large amount of money for such a merchant', 'Confirmed Fraud', '2026-07-21 08:12:24', '2026-07-21 11:15:49'),
(26, 28, 5, 'Resolved', 'ruled legit', 'False Alarm', '2026-07-21 08:15:53', '2026-07-21 11:16:34'),
(27, 24, 5, 'Resolved', 'large cash on merchant', 'Confirmed Fraud', '2026-07-21 08:15:57', '2026-07-21 11:16:58'),
(28, 25, 5, 'Resolved', 'proved legit', 'False Alarm', '2026-07-21 08:16:01', '2026-07-21 11:17:48'),
(29, 22, 5, 'Resolved', 'card was blocked: flagged fraud', 'False Alarm', '2026-07-21 08:16:04', '2026-07-21 11:18:29'),
(30, 23, 5, 'Resolved', 'card was blocked: flagged fraud', 'Confirmed Fraud', '2026-07-21 08:16:07', '2026-07-21 11:18:55'),
(31, 21, 5, 'Resolved', 'legitimate transaction confirmed', 'False Alarm', '2026-07-21 08:16:11', '2026-07-21 11:19:45'),
(32, 32, 5, 'Resolved', 'unblocking card to restore it', 'False Alarm', '2026-07-21 08:20:25', '2026-07-21 11:20:43'),
(33, 35, 7, 'Resolved', 'fraud', 'Confirmed Fraud', '2026-07-21 10:58:27', '2026-07-21 13:59:45'),
(34, 36, 7, 'In Progress', NULL, 'Pending', '2026-07-21 11:00:26', NULL);

-- --------------------------------------------------------

--
-- Table structure for table `merchant`
--

CREATE TABLE `merchant` (
  `id` int(11) NOT NULL,
  `merchant_name` varchar(255) NOT NULL,
  `merchant_category` varchar(100) NOT NULL,
  `merchant_location` varchar(255) NOT NULL,
  `merchant_country` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `merchant`
--

INSERT INTO `merchant` (`id`, `merchant_name`, `merchant_category`, `merchant_location`, `merchant_country`) VALUES
(1, 'Carrefour Hypermarket', 'Grocery', 'Nairobi', 'Kenya'),
(2, 'Naivas Supermarket', 'Grocery', 'Mombasa', 'Kenya'),
(3, 'Jumia Online Shopping', 'Electronics', 'Lagos', 'Nigeria'),
(4, 'Quickmart Store', 'Grocery', 'Nakuru', 'Kenya'),
(5, 'Shell Petrol Station', 'Travel', 'Kampala', 'Uganda'),
(6, 'Amazon Global', 'Electronics', 'Seattle', 'USA'),
(7, 'Apple Store', 'Electronics', 'California', 'USA'),
(8, 'Java House Coffee', 'Food', 'Nairobi', 'Kenya');

-- --------------------------------------------------------

--
-- Table structure for table `rule`
--

CREATE TABLE `rule` (
  `id` int(11) NOT NULL,
  `rule_name` varchar(255) NOT NULL,
  `parameter` varchar(100) NOT NULL,
  `operator` varchar(10) NOT NULL,
  `threshold_value` float NOT NULL,
  `action` varchar(20) DEFAULT 'FLAG',
  `is_active` tinyint(1) DEFAULT 1,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `rule`
--

INSERT INTO `rule` (`id`, `rule_name`, `parameter`, `operator`, `threshold_value`, `action`, `is_active`, `created_at`) VALUES
(1, 'amount', 'amount', '', 10000, 'FLAG', 0, '2026-04-28 10:43:58'),
(2, 'amount', 'amount', '', 5000, 'FLAG', 0, '2026-04-28 12:41:40'),
(3, '100k-rule', 'amount', '>', 100000, 'FLAG', 0, '2026-07-21 04:02:21'),
(4, 'vel>10', 'velocity', '>', 10, 'FLAG', 0, '2026-07-21 08:47:11');

-- --------------------------------------------------------

--
-- Table structure for table `transactions`
--

CREATE TABLE `transactions` (
  `id` int(11) NOT NULL,
  `card_id` int(11) NOT NULL,
  `merchant_id` int(11) NOT NULL,
  `amount` decimal(12,2) NOT NULL,
  `location` varchar(255) NOT NULL,
  `transaction_time` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `transactions`
--

INSERT INTO `transactions` (`id`, `card_id`, `merchant_id`, `amount`, `location`, `transaction_time`) VALUES
(1, 1, 7, 2500.00, 'California', '2026-06-15 16:04:39'),
(2, 4, 3, 150.00, 'Lagos', '2026-06-15 15:04:39'),
(3, 2, 6, 1800.00, 'Seattle', '2026-06-15 16:34:39'),
(4, 5, 1, 45.00, 'Nairobi', '2026-06-15 16:54:41'),
(5, 1, 1, 400000.00, 'Gateway', '2026-06-15 18:23:20'),
(6, 1, 1, 3000.00, 'Gateway', '2026-06-15 19:15:12'),
(7, 1, 1, 1000.00, 'Gateway', '2026-06-15 19:26:38'),
(8, 1, 1, 1000.00, 'Gateway', '2026-06-15 19:26:40'),
(9, 1, 1, 40000.00, 'Gateway', '2026-06-15 20:03:11'),
(10, 1, 1, 10000.00, 'Gateway', '2026-06-15 20:07:06'),
(11, 1, 1, 10000.00, 'Gateway', '2026-06-15 20:09:49'),
(12, 1, 1, 3000.00, 'Nairobi', '2026-06-16 14:37:24'),
(13, 2, 1, 30000.00, 'Nairobi', '2026-06-16 14:37:55'),
(14, 1, 1, 5678900.00, 'Nairobi', '2026-06-16 14:53:04'),
(15, 6, 8, 2781.00, 'Nairobi', '2026-06-16 15:15:46'),
(16, 9, 1, 9886.00, 'Nairobi', '2026-06-16 15:15:46'),
(17, 2, 8, 18976.00, 'Nairobi', '2026-06-16 15:15:47'),
(18, 8, 1, 22587.00, 'Nairobi', '2026-06-16 15:15:48'),
(19, 9, 8, 10856.00, 'Nairobi', '2026-06-16 15:15:48'),
(20, 15, 8, 1369.00, 'Nairobi', '2026-06-16 15:15:49'),
(21, 14, 1, 89709.00, 'Nairobi', '2026-06-16 15:15:49'),
(22, 12, 8, 80478.00, 'Nairobi', '2026-06-16 15:15:49'),
(23, 14, 7, 13883.00, 'California', '2026-06-16 15:15:50'),
(24, 1, 1, 1285.00, 'Nairobi', '2026-06-16 15:15:51'),
(25, 12, 1, 9845.00, 'Nairobi', '2026-06-16 15:15:51'),
(26, 15, 8, 19910.00, 'Nairobi', '2026-06-16 15:15:51'),
(27, 9, 6, 2221.00, 'Seattle', '2026-06-16 15:15:52'),
(28, 7, 4, 344.00, 'Nakuru', '2026-06-16 15:15:52'),
(29, 1, 8, 197751.00, 'Nairobi', '2026-06-16 15:15:52'),
(30, 3, 5, 12908.00, 'Kampala', '2026-06-16 15:15:53'),
(31, 9, 4, 5892.00, 'Nakuru', '2026-06-16 15:15:53'),
(32, 11, 2, 8854.00, 'Mombasa', '2026-06-16 15:15:54'),
(33, 5, 8, 16407.00, 'Nairobi', '2026-06-16 15:15:54'),
(34, 11, 1, 19996.00, 'Nairobi', '2026-06-16 15:15:54'),
(35, 6, 8, 7694.00, 'Nairobi', '2026-06-16 15:15:55'),
(36, 3, 8, 4385.00, 'Nairobi', '2026-06-16 15:15:55'),
(37, 1, 8, 17297.00, 'Nairobi', '2026-06-16 15:15:55'),
(38, 15, 8, 10298.00, 'Nairobi', '2026-06-16 15:15:56'),
(39, 8, 6, 2972.00, 'Seattle', '2026-06-16 15:15:56'),
(40, 5, 6, 3914.00, 'Seattle', '2026-06-16 15:15:57'),
(41, 4, 4, 68266.00, 'Nakuru', '2026-06-16 15:15:57'),
(42, 6, 1, 24017.00, 'Nairobi', '2026-06-16 15:15:57'),
(43, 1, 8, 16423.00, 'Nairobi', '2026-06-16 15:15:58'),
(44, 15, 7, 10204.00, 'California', '2026-06-16 15:15:58'),
(45, 7, 3, 12000.00, 'Lagos', '2026-06-16 18:33:56'),
(46, 1, 1, 1000.00, 'Nairobi', '2026-06-16 18:34:26'),
(47, 1, 1, 150000.00, 'Nairobi', '2026-07-21 03:21:18'),
(48, 4, 1, 300000.00, 'Nairobi', '2026-07-21 03:21:49'),
(49, 5, 6, 300000.00, 'Seattle', '2026-07-21 03:22:19'),
(50, 12, 6, 400000.00, 'Seattle', '2026-07-21 04:16:20'),
(51, 6, 1, 30000.00, 'Nairobi', '2026-07-21 04:16:48'),
(52, 6, 1, 30000.00, 'Nairobi', '2026-07-21 04:17:18'),
(53, 6, 8, 11758.00, 'Nairobi', '2026-07-21 07:41:44'),
(54, 14, 7, 134871.00, 'California', '2026-07-21 07:41:45'),
(55, 3, 4, 12905.00, 'Nakuru', '2026-07-21 07:41:45'),
(56, 7, 4, 1563.00, 'Nakuru', '2026-07-21 07:41:45'),
(57, 7, 2, 24739.00, 'Mombasa', '2026-07-21 07:41:45'),
(58, 14, 8, 27735.00, 'Nairobi', '2026-07-21 07:41:46'),
(59, 11, 4, 7598.00, 'Nakuru', '2026-07-21 07:41:46'),
(60, 5, 4, 16421.00, 'Nakuru', '2026-07-21 07:41:46'),
(61, 1, 4, 21180.00, 'Nakuru', '2026-07-21 07:41:46'),
(62, 11, 1, 28977.00, 'Nairobi', '2026-07-21 07:41:46'),
(63, 1, 2, 16830.00, 'Mombasa', '2026-07-21 07:41:46'),
(64, 5, 4, 39123.00, 'Nakuru', '2026-07-21 07:41:46'),
(65, 3, 4, 47504.00, 'Nakuru', '2026-07-21 07:41:47'),
(66, 11, 1, 664.00, 'Nairobi', '2026-07-21 07:41:47'),
(67, 9, 8, 52027.00, 'Nairobi', '2026-07-21 07:41:47'),
(68, 1, 2, 52395.00, 'Mombasa', '2026-07-21 07:41:47'),
(69, 14, 8, 9084.00, 'Nairobi', '2026-07-21 07:41:47'),
(70, 5, 8, 8668.00, 'Nairobi', '2026-07-21 07:41:48'),
(71, 9, 2, 16717.00, 'Mombasa', '2026-07-21 07:41:48'),
(72, 3, 8, 20063.00, 'Nairobi', '2026-07-21 07:41:48'),
(73, 15, 8, 82095.00, 'Nairobi', '2026-07-21 07:41:48'),
(74, 9, 1, 10706.00, 'Nairobi', '2026-07-21 07:41:48'),
(75, 2, 8, 27058.00, 'Nairobi', '2026-07-21 07:41:48'),
(76, 6, 4, 26789.00, 'Nakuru', '2026-07-21 07:41:48'),
(77, 9, 7, 10169.00, 'California', '2026-07-21 07:41:49'),
(78, 6, 4, 2277.00, 'Nakuru', '2026-07-21 07:41:49'),
(79, 13, 1, 21097.00, 'Nairobi', '2026-07-21 07:41:50'),
(80, 4, 6, 365.00, 'Seattle', '2026-07-21 07:41:50'),
(81, 3, 2, 13678.00, 'Mombasa', '2026-07-21 07:41:50'),
(82, 2, 8, 4944.00, 'Nairobi', '2026-07-21 07:41:50'),
(83, 1, 1, 1000.00, 'Nairobi', '2026-07-21 10:58:44'),
(84, 1, 1, 1000.00, 'Nairobi', '2026-07-21 11:11:23'),
(85, 1, 8, 2500.00, 'Nairobi', '2026-07-21 11:20:15'),
(86, 1, 1, 18000.00, 'Nairobi', '2026-07-21 13:17:07'),
(87, 12, 2, 1800.00, 'Mombasa', '2026-07-21 13:17:24'),
(88, 4, 1, 13000.00, 'Nairobi', '2026-07-21 13:57:15'),
(89, 1, 1, 1000.00, 'Nairobi', '2026-07-21 13:57:49'),
(90, 1, 1, 2679.00, 'Nairobi', '2026-07-21 14:00:18');

-- --------------------------------------------------------

--
-- Table structure for table `users`
--

CREATE TABLE `users` (
  `id` int(11) NOT NULL,
  `first_name` varchar(100) NOT NULL,
  `last_name` varchar(100) NOT NULL,
  `email` varchar(255) NOT NULL,
  `password` varchar(255) NOT NULL,
  `role` varchar(20) DEFAULT 'analyst',
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`id`, `first_name`, `last_name`, `email`, `password`, `role`, `created_at`) VALUES
(1, 'System', 'Admin', 'admin@ccfd.com', '$2y$10$AsG6yOSkcxUmEt8rpRPlleJRHA3wkyqtq1motQbDepXWP3kl3mqFa', 'admin', '2026-06-15 15:04:37'),
(4, 'natasha', 'nonah', 'nonah@ccfd.com', '$2y$10$8VFDYscJQwoRK6n6nRdf6.yLwHq9daNT5dkWtVrRgLu122iMKWP3q', 'analyst', '2026-07-21 00:23:40'),
(5, 'nala', 'lisa', 'lisan@ccfd.com', '$2y$10$yDj1p0rtuNABR.ZvofILxexrvGjDOAoCWTNJluXzI9.kAD7Wyi1sW', 'analyst', '2026-07-21 07:18:53'),
(6, 'mona', 'lisa', 'monalisa@ccfd.com', '$2y$10$7pU6PUd2QB8eG6MmJAzonuZz/msVc02yVFPPT.rIdoXA/dgcgApri', 'analyst', '2026-07-21 08:47:41'),
(7, 'wanjiku', 'maina', 'wanmaina@ccfd.com', '$2y$10$S9xJEPrMaMh8DHYXrQks5.3BxHBy314nJmz5BqYMUMPKlCsDN07Pe', 'analyst', '2026-07-21 10:54:56');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `card`
--
ALTER TABLE `card`
  ADD PRIMARY KEY (`id`),
  ADD KEY `customer_id` (`customer_id`);

--
-- Indexes for table `customer`
--
ALTER TABLE `customer`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `fraud_alert`
--
ALTER TABLE `fraud_alert`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `transaction_id` (`transaction_id`);

--
-- Indexes for table `fraud_results`
--
ALTER TABLE `fraud_results`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `transaction_id` (`transaction_id`);

--
-- Indexes for table `fraud_rule_match`
--
ALTER TABLE `fraud_rule_match`
  ADD PRIMARY KEY (`id`),
  ADD KEY `fraud_result_id` (`fraud_result_id`),
  ADD KEY `rule_id` (`rule_id`);

--
-- Indexes for table `investigation`
--
ALTER TABLE `investigation`
  ADD PRIMARY KEY (`id`),
  ADD KEY `alert_id` (`alert_id`),
  ADD KEY `user_id` (`user_id`);

--
-- Indexes for table `merchant`
--
ALTER TABLE `merchant`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `rule`
--
ALTER TABLE `rule`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `transactions`
--
ALTER TABLE `transactions`
  ADD PRIMARY KEY (`id`),
  ADD KEY `card_id` (`card_id`),
  ADD KEY `merchant_id` (`merchant_id`);

--
-- Indexes for table `users`
--
ALTER TABLE `users`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `card`
--
ALTER TABLE `card`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `customer`
--
ALTER TABLE `customer`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=16;

--
-- AUTO_INCREMENT for table `fraud_alert`
--
ALTER TABLE `fraud_alert`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=37;

--
-- AUTO_INCREMENT for table `fraud_results`
--
ALTER TABLE `fraud_results`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=91;

--
-- AUTO_INCREMENT for table `fraud_rule_match`
--
ALTER TABLE `fraud_rule_match`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=2;

--
-- AUTO_INCREMENT for table `investigation`
--
ALTER TABLE `investigation`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=35;

--
-- AUTO_INCREMENT for table `merchant`
--
ALTER TABLE `merchant`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=9;

--
-- AUTO_INCREMENT for table `rule`
--
ALTER TABLE `rule`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT for table `transactions`
--
ALTER TABLE `transactions`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=91;

--
-- AUTO_INCREMENT for table `users`
--
ALTER TABLE `users`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `card`
--
ALTER TABLE `card`
  ADD CONSTRAINT `card_ibfk_1` FOREIGN KEY (`customer_id`) REFERENCES `customer` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `fraud_alert`
--
ALTER TABLE `fraud_alert`
  ADD CONSTRAINT `fraud_alert_ibfk_1` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `fraud_results`
--
ALTER TABLE `fraud_results`
  ADD CONSTRAINT `fraud_results_ibfk_1` FOREIGN KEY (`transaction_id`) REFERENCES `transactions` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `fraud_rule_match`
--
ALTER TABLE `fraud_rule_match`
  ADD CONSTRAINT `fraud_rule_match_ibfk_1` FOREIGN KEY (`fraud_result_id`) REFERENCES `fraud_results` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `fraud_rule_match_ibfk_2` FOREIGN KEY (`rule_id`) REFERENCES `rule` (`id`) ON DELETE CASCADE;

--
-- Constraints for table `investigation`
--
ALTER TABLE `investigation`
  ADD CONSTRAINT `investigation_ibfk_1` FOREIGN KEY (`alert_id`) REFERENCES `fraud_alert` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `investigation_ibfk_2` FOREIGN KEY (`user_id`) REFERENCES `users` (`id`) ON DELETE SET NULL;

--
-- Constraints for table `transactions`
--
ALTER TABLE `transactions`
  ADD CONSTRAINT `transactions_ibfk_1` FOREIGN KEY (`card_id`) REFERENCES `card` (`id`) ON DELETE CASCADE,
  ADD CONSTRAINT `transactions_ibfk_2` FOREIGN KEY (`merchant_id`) REFERENCES `merchant` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
