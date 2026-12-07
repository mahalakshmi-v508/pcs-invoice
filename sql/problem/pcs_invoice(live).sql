-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: localhost:3306
-- Generation Time: Dec 06, 2026 at 10:24 PM
-- Server version: 10.11.19-MariaDB-cll-lve
-- PHP Version: 8.4.28

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `pcs_invoice`
--

-- --------------------------------------------------------

--
-- Table structure for table `auth_throttle`
--

CREATE TABLE `auth_throttle` (
  `throttle_key` char(64) NOT NULL,
  `attempts` int(10) UNSIGNED NOT NULL DEFAULT 0,
  `window_started_at` datetime NOT NULL,
  `blocked_until` datetime DEFAULT NULL,
  `updated_at` datetime NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auth_throttle`
--

INSERT INTO `auth_throttle` (`throttle_key`, `attempts`, `window_started_at`, `blocked_until`, `updated_at`) VALUES
('00ff993dc54a0df0d0b5ad66709ec9e83390227ec6dbf90745a596c220294811', 8, '2026-11-02 09:26:55', NULL, '2026-11-02 09:56:04'),
('370e902c1d9122ba32e0bd20e41b42d4ab0e0d64d85387ab0089105d718c75c8', 3, '2026-11-02 09:36:59', '2026-11-02 10:05:18', '2026-11-02 09:50:18'),
('3e7c689c777ccc9ea7567cda149e09629df7edecf451b50695e401310a6694b1', 1, '2026-11-13 10:27:34', NULL, '2026-11-13 10:27:34'),
('48ad421a642a26ec2d0eea12493d82c2a68d18e1ad580ac46876000b45bb1726', 2, '2026-11-02 10:00:53', NULL, '2026-11-02 10:05:21'),
('4fcb9f7283e4c9b09d58a71188daba0d81ffae42731be771b651e094d640d8dc', 3, '2026-11-02 09:54:55', '2026-11-02 10:15:53', '2026-11-02 10:00:53'),
('6d5ca76fd7f096b2825f4f4379ead9144462438c48062788486c8c091a0ac6a5', 4, '2026-11-13 10:24:24', NULL, '2026-11-13 10:27:34'),
('748fbc7482fcd75fb12b4f3cf61b6d26025438bb33709d669c851e086bdc4d08', 1, '2026-11-01 15:02:20', NULL, '2026-11-01 15:02:20'),
('7bb797548bce5e76b2afda5ae256ac5d6aef71a6be0544ce99d96f05b22b5027', 2, '2026-11-13 10:29:03', NULL, '2026-11-13 10:31:04'),
('864e338283317b4e3a51604a710872273ab6858665c61a34e04e08ac04003f83', 1, '2026-11-02 10:05:21', NULL, '2026-11-02 10:05:21'),
('9fafc48abcabaaee73e69b031ecefc3be84cdb15cbc32cdc71c709541d187b08', 3, '2026-11-13 10:29:03', NULL, '2026-11-13 10:31:04'),
('aeac3678ca40712d7bbabe9ee8a19a8d3a298ec3fb0fa8f30091bd581c2d7721', 1, '2026-10-31 07:04:20', NULL, '2026-10-31 07:04:20'),
('b2523d4f54cf76e7c8540398b5851c46913a3cd153f0e2f0b50d01ea982f3521', 2, '2026-11-02 05:13:38', NULL, '2026-11-02 05:14:13'),
('f3fd10c7d208545ca627d3b86f8f829990bc1613b50588173d63e1af727cf7cc', 1, '2026-11-13 10:30:28', NULL, '2026-11-13 10:30:28'),
('ffa5bc49857795e7702165ab5fe8a42b997a0e77bf526316bf891b561a0eba09', 6, '2026-11-01 15:01:10', NULL, '2026-11-01 15:04:34');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_number_reuse`
--

CREATE TABLE `invoice_number_reuse` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `invoice_no` varchar(20) NOT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `invoice_number_reuse`
--

INSERT INTO `invoice_number_reuse` (`id`, `invoice_no`, `created_at`) VALUES
(10, 'PCS0069', '2026-12-04 12:03:41');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_order`
--

CREATE TABLE `invoice_order` (
  `id` int(11) NOT NULL,
  `invoice_no` varchar(20) DEFAULT NULL,
  `user_id` int(11) NOT NULL,
  `receiver_id` varchar(20) DEFAULT NULL,
  `receiver_name` varchar(150) DEFAULT NULL,
  `receiver_address` text DEFAULT NULL,
  `gst_no` varchar(50) DEFAULT NULL,
  `pan_no` varchar(50) DEFAULT NULL,
  `supply` varchar(100) DEFAULT NULL,
  `currency` varchar(10) DEFAULT 'INR',
  `gst_type` varchar(20) DEFAULT 'with_gst',
  `rate` decimal(10,2) DEFAULT NULL,
  `cgst_tax` decimal(5,2) DEFAULT NULL,
  `cgst_amount` decimal(10,2) DEFAULT NULL,
  `sgst_tax` decimal(5,2) DEFAULT NULL,
  `sgst_amount` decimal(10,2) DEFAULT NULL,
  `vat_tax` decimal(10,2) DEFAULT NULL,
  `total` decimal(12,2) DEFAULT NULL,
  `invoice_date` date DEFAULT NULL,
  `note` text DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `invoice_order`
--

INSERT INTO `invoice_order` (`id`, `invoice_no`, `user_id`, `receiver_id`, `receiver_name`, `receiver_address`, `gst_no`, `pan_no`, `supply`, `currency`, `gst_type`, `rate`, `cgst_tax`, `cgst_amount`, `sgst_tax`, `sgst_amount`, `vat_tax`, `total`, `invoice_date`, `note`, `created_at`) VALUES
(46, 'PCS0046', 1, 'PISPL046', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 25000.00, 9.00, 2250.00, 9.00, 2250.00, NULL, 29500.00, '2026-05-09', '', '2026-05-09 05:18:31'),
(47, 'PCS0047', 1, 'E047', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 195000.00, 9.00, 17550.00, 9.00, 17550.00, NULL, 230100.00, '2026-06-01', '', '2026-05-09 05:20:51'),
(49, 'PCS0048', 1, 'GL049', 'Genyus LLC', '1500 W Hebron Pkwy Ste # 108, Carrollton, Texas, 75010', '', '', '', 'USD', 'without_gst', 686.00, 0.00, 0.00, 0.00, 0.00, NULL, 686.00, '2026-06-01', '', '2026-06-02 05:23:18'),
(50, 'PCS0049', 1, 'PISPL050', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 25000.00, 9.00, 2250.00, 9.00, 2250.00, NULL, 29500.00, '2026-06-11', '', '2026-06-11 07:04:19'),
(51, 'PCS0050', 1, 'E051', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 195000.00, 9.00, 17550.00, 9.00, 17550.00, NULL, 230100.00, '2026-07-01', '', '2026-07-01 16:03:25'),
(52, 'PCS0051', 1, 'GL052', 'Genyus LLC', '1500 W Hebron Pkwy Ste # 108, Carrollton, Texas, 75010', '', '', '', 'USD', 'without_gst', 684.00, 0.00, 0.00, 0.00, 0.00, NULL, 684.00, '2026-07-01', '', '2026-07-01 16:10:54'),
(53, 'PCS0052', 1, 'PISPL053', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 25000.00, 9.00, 2250.00, 9.00, 2250.00, NULL, 29500.00, '2026-07-09', '', '2026-07-09 10:44:18'),
(54, 'PCS0053', 1, 'E054', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 195000.00, 9.00, 17550.00, 9.00, 17550.00, NULL, 230100.00, '2026-08-01', '', '2026-08-01 14:33:46'),
(55, 'PCS0054', 1, 'GL055', 'Genyus LLC', '1500 W Hebron Pkwy Ste # 108, Carrollton, Texas, 75010', '', '', '', 'USD', 'without_gst', 682.00, 0.00, 0.00, 0.00, 0.00, NULL, 682.00, '2026-08-01', '', '2026-08-01 15:29:41'),
(56, 'PCS0055', 1, 'PISPL056', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 25000.00, 9.00, 2250.00, 9.00, 2250.00, NULL, 29500.00, '2026-08-10', '', '2026-08-10 06:06:21'),
(57, 'PCS0056', 1, 'E057', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 195000.00, 9.00, 17550.00, 9.00, 17550.00, NULL, 230100.00, '2026-09-01', '', '2026-09-01 10:43:25'),
(58, 'PCS0057', 1, 'GL058', 'Genyus LLC', '1500 W Hebron Pkwy Ste # 108, Carrollton, Texas, 75010', '', '', '', 'USD', 'without_gst', 685.00, 0.00, 0.00, 0.00, 0.00, NULL, 685.00, '2026-09-01', '', '2026-09-01 10:46:59'),
(59, 'PCS0058', 1, 'PISPL059', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 25000.00, 9.00, 2250.00, 9.00, 2250.00, NULL, 29500.00, '2026-09-27', '', '2026-09-27 02:34:05'),
(60, 'PCS0059', 1, 'E060', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 135000.00, 9.00, 12150.00, 9.00, 12150.00, NULL, 159300.00, '2026-10-04', '', '2026-10-04 01:51:42'),
(61, 'PCS0060', 1, 'GL061', 'Genyus LLC', '1500 W Hebron Pkwy Ste # 108, Carrollton, Texas, 75010', '', '', '', 'USD', 'without_gst', 675.00, 0.00, 0.00, 0.00, 0.00, NULL, 675.00, '2026-10-05', '', '2026-10-05 10:45:34'),
(62, 'PCS0061', 1, 'PISPL062', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 25000.00, 9.00, 2250.00, 9.00, 2250.00, NULL, 29500.00, '2026-10-14', '', '2026-10-14 05:39:16'),
(63, 'PCS0062', 1, 'PISPL063', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 30000.00, 9.00, 2700.00, 9.00, 2700.00, NULL, 35400.00, '2026-10-23', '', '2026-10-23 06:48:09'),
(66, 'PCS0063', 1, 'GL066', 'Genyus LLC', '1500 W Hebron Pkwy Ste # 108, Carrollton, Texas, 75010', '', '', '', 'USD', 'without_gst', 685.50, 0.00, 0.00, 0.00, 0.00, NULL, 685.50, '2026-11-02', '', '2026-11-02 10:43:01'),
(65, 'PCS0065', 1, 'E065', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 165000.00, 9.00, 14850.00, 9.00, 14850.00, NULL, 194700.00, '2026-11-02', '', '2026-11-02 10:15:00'),
(67, '0001', 1, 'TAIL067', 'Thedal App India Limited', 'No.118 MIG, Phase 6\nAvalapalli Hudco, Bagalur Road\nHosur, Krishnagiri\nTamil Nadu – 635109\nLet’s Discuss Your Requirements', '', '', '', 'INR', 'without_gst', 23240.00, 0.00, 0.00, 0.00, 0.00, NULL, 23240.00, '2026-11-06', '', '2026-11-06 10:36:56'),
(78, 'PCS0067', 1, 'GL067', 'Genyus LLC', '1500 W Hebron Pkwy Ste # 108, Carrollton, Texas, 75010', '', '', '', 'USD', 'without_gst', 700.00, 0.00, 0.00, 0.00, 0.00, NULL, 700.00, '2026-12-02', '', '2026-12-02 07:00:00'),
(76, 'PCS0064', 1, 'PISPL064', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore, Chennai, Tamil Nadu 600008, India', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 25000.00, 9.00, 2250.00, 9.00, 2250.00, NULL, 29500.00, '2026-11-13', '', '2026-11-13 07:00:00'),
(77, 'PCS0066', 1, 'E066', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar, Ullagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 150000.00, 9.00, 13500.00, 9.00, 13500.00, NULL, 177000.00, '2026-12-01', '', '2026-12-01 07:00:00'),
(88, '0002', 1, 'TAIL088', 'Thedal App India Limited', 'No.118 MIG, Phase 6\r\nAvalapalli Hudco, Bagalur Road\r\nHosur, Krishnagiri\r\nTamil Nadu – 635109\r\nLet’s Discuss Your Requirements', '', '', '', 'INR', 'with_gst', 18667.00, 9.00, 1680.03, 9.00, 1680.03, NULL, 22027.06, '2026-12-04', 'Billing Calculation – November 2026\r\n\r\n- Monthly Resource Cost: ₹40,000\r\n- Billing Period: 02-Nov-2026 to 15-Nov-2026\r\n- Total Billing Days: 14 Days\r\n- Daily Rate: ₹40,000 / 30 = ₹1,333.33\r\n\r\nTotal Amount: ₹18,667\r\nNote: Charges are calculated on a 30-day monthly basis.', '2026-12-04 12:02:29');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_order_item`
--

CREATE TABLE `invoice_order_item` (
  `id` int(11) NOT NULL,
  `order_id` int(11) NOT NULL,
  `hsn_sac` varchar(50) DEFAULT NULL,
  `name` varchar(150) DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `taxable_value` decimal(10,2) DEFAULT NULL,
  `item_month` varchar(20) NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `invoice_order_item`
--

INSERT INTO `invoice_order_item` (`id`, `order_id`, `hsn_sac`, `name`, `price`, `taxable_value`, `item_month`, `created_at`) VALUES
(16, 47, '998314', 'Full-Stack Web Development Support work(Umakani)', 60000.00, 60000.00, 'May', '2026-06-01 06:52:43'),
(4, 46, '998314', 'PHP Support Work (Abisheak)', 25000.00, 25000.00, 'April', '2026-05-09 06:59:50'),
(15, 47, '998314', 'Full stack & React Native Development (Marivel)', 135000.00, 135000.00, 'May', '2026-06-01 06:52:43'),
(14, 49, '998314', 'Resource deployment (Kohila)', 686.00, 686.00, 'May', '2026-06-01 05:23:18'),
(18, 50, '998314', 'PHP Support work (Abishek)', 25000.00, 25000.00, 'May', '2026-06-11 07:05:02'),
(19, 51, '998314', 'Full-Stack web development support work (Umakani)', 60000.00, 60000.00, 'June', '2026-07-01 16:03:25'),
(20, 51, '998314', 'Full-Stack & React Native Support work (Marivel)', 135000.00, 135000.00, 'June', '2026-07-01 16:03:25'),
(21, 52, '998314', 'Resource Deployment (Kohila)', 684.00, 684.00, 'June', '2026-07-01 16:10:54'),
(22, 53, '998314', 'PHP Support Work', 25000.00, 25000.00, 'June', '2026-07-09 10:44:18'),
(23, 54, '998314', 'Full-Stack web development support work (Umakani)', 60000.00, 60000.00, 'July', '2026-08-01 14:33:46'),
(24, 54, '998314', 'Full-Stack & React Native Support work (Marivel)', 135000.00, 135000.00, 'July', '2026-08-01 14:33:46'),
(25, 55, '998314', 'Resource Deployment (Kohila)', 682.00, 682.00, 'July', '2026-08-01 15:29:41'),
(26, 56, '998314', 'PHP Support work (Abisheak)', 25000.00, 25000.00, 'July', '2026-08-10 06:06:21'),
(27, 57, '998314', 'Full-Stack web development support work (Umakani)', 60000.00, 60000.00, 'August', '2026-09-01 10:43:25'),
(28, 57, '998314', 'Full-Stack & React Native Support work (Marivel)', 135000.00, 135000.00, 'August', '2026-09-01 10:43:25'),
(29, 58, '998314', 'Resource Deployment (Kohila)', 685.00, 685.00, 'August', '2026-09-01 10:46:59'),
(30, 59, '998314', 'PHP Support Work (Abisheak)', 25000.00, 25000.00, 'August', '2026-09-27 02:34:05'),
(31, 60, '998314', 'Full-Stack & React Native Support work (Marivel)', 135000.00, 135000.00, 'September', '2026-10-04 01:51:42'),
(32, 61, '998314', 'Resource Deployment (Kohila)', 675.00, 675.00, 'September', '2026-10-05 10:45:34'),
(33, 62, '998314', 'PHP Support Work (Abisheak)', 25000.00, 25000.00, 'September', '2026-10-14 05:39:16'),
(34, 63, '998314', 'Mobile App Development (Vinoth)', 30000.00, 30000.00, '', '2026-10-23 06:48:09'),
(35, 64, '998314', 'Web Development', 20000.00, 20000.00, '', '2026-11-02 04:43:09'),
(39, 65, '998314', 'Festive incentive, Diwali 2026', 15000.00, 15000.00, '', '2026-11-02 10:22:55'),
(38, 65, '998314', 'Full-Stack & React Native Support work (Marivel)', 150000.00, 150000.00, 'October', '2026-11-02 10:22:55'),
(40, 66, '998314', 'Resource Deployment (Kohila)', 685.50, 685.50, 'October', '2026-11-02 10:43:01'),
(47, 67, '998314', 'Resource Deployment For Mobile App(Ruso)', 4167.00, 4167.00, 'November', '2026-11-06 13:57:03'),
(48, 67, '998314', 'Resource Deployment For UI/UX (Lingarajan)', 3750.00, 3750.00, 'October', '2026-11-06 13:57:03'),
(46, 67, '998314', 'Resource Deployment For Mobile App (Ruso)', 15323.00, 15323.00, 'October', '2026-11-06 13:57:03'),
(49, 68, '998314', 'PHP Support Work (Abisheak)', 25000.00, 25000.00, 'October', '2026-11-13 10:36:04'),
(50, 69, '998314', 'Full-Stack & React Native Support work (Marivel)', 150000.00, 150000.00, 'November', '2026-12-01 05:17:16'),
(51, 70, '998314', 'Resource Deployment (Kohila)', 700.00, 700.00, 'November', '2026-12-02 05:31:38'),
(54, 73, '998314', 'resource deployment', 18000.00, 18000.00, 'November', '2026-12-04 06:25:24'),
(55, 74, '998314', 'Resource Deployment (Umakani)', 18667.00, 18667.00, 'November', '2026-12-04 10:24:58'),
(56, 75, '998314', 'kfjdofs', 10000.00, 10000.00, 'November', '2026-12-04 10:28:39'),
(66, 88, '998314', 'Resource Deployment (Umakani)', 18667.00, 18667.00, 'November', '2026-12-04 12:02:29');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_sequence`
--

CREATE TABLE `invoice_sequence` (
  `id` int(11) NOT NULL,
  `last_number` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_swedish_ci;

--
-- Dumping data for table `invoice_sequence`
--

INSERT INTO `invoice_sequence` (`id`, `last_number`) VALUES
(1, 76);

-- --------------------------------------------------------

--
-- Table structure for table `invoice_user`
--

CREATE TABLE `invoice_user` (
  `id` int(11) NOT NULL,
  `first_name` varchar(100) DEFAULT NULL,
  `last_name` varchar(100) DEFAULT NULL,
  `email` varchar(150) NOT NULL,
  `address` text DEFAULT NULL,
  `mobile` varchar(20) DEFAULT NULL,
  `password` varchar(255) DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT current_timestamp()
) ENGINE=MyISAM DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `invoice_user`
--

INSERT INTO `invoice_user` (`id`, `first_name`, `last_name`, `email`, `address`, `mobile`, `password`, `created_at`) VALUES
(1, 'Pavitha Consultancy Services', 'OPC Pvt Ltd', 'contact@pcstech.in', 'P.M.Complex, 14-1-123/7, Sankarankovil Road,\nSurandai - 627859, Tenkasi(Dt).', '9876543210', '$2y$10$7QzeFI3ocPLCchnfj5sjh.dX42nIKLUJv4ZTgS/nQxaP9geesun.G', '2025-07-01 06:31:02'),
(9, 'Mahalakshmi', 'Ganesan', 'pcstech2021@gmail.com', 'Sankaran kovil Road, Surandai', '8754768231', '$2y$10$lRs7/.kBr4ievCYVynx.C.pTuj8votdmIPVo7M.ue6VPHzZqapNHe', '2026-11-02 05:18:07');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_otp`
--

CREATE TABLE `password_reset_otp` (
  `id` bigint(20) UNSIGNED NOT NULL,
  `user_id` int(11) NOT NULL,
  `email` varchar(150) NOT NULL,
  `otp_hash` varchar(255) NOT NULL,
  `attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 0,
  `max_attempts` tinyint(3) UNSIGNED NOT NULL DEFAULT 5,
  `request_ip` varchar(45) DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL,
  `verified_at` datetime DEFAULT NULL,
  `consumed_at` datetime DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `password_reset_otp`
--

INSERT INTO `password_reset_otp` (`id`, `user_id`, `email`, `otp_hash`, `attempts`, `max_attempts`, `request_ip`, `created_at`, `expires_at`, `verified_at`, `consumed_at`) VALUES
(1, 1, 'contact@pcstech.in', '$2y$10$qgJ8vz09OqVnMACY9YPMN.VuODbRrU9hWXbiNaM.wweA0of.kux6a', 0, 5, '117.200.158.72', '2026-11-13 10:29:03', '2026-11-13 10:39:03', NULL, '2026-11-13 10:31:04'),
(2, 9, 'pcstech2021@gmail.com', '$2y$10$3NOPNcpO1M9ZVmNurdsmw.Eg/Izc4nZtA5WCfg7VU//olG3jfnibW', 0, 5, '117.200.158.72', '2026-11-13 10:30:28', '2026-11-13 10:40:28', NULL, NULL),
(3, 1, 'contact@pcstech.in', '', 1, 5, '117.200.158.72', '2026-11-13 10:31:04', '2026-11-13 10:41:04', '2026-11-13 10:32:40', '2026-11-13 10:33:00');

-- --------------------------------------------------------

--
-- Table structure for table `quotation`
--

CREATE TABLE `quotation` (
  `id` int(11) NOT NULL,
  `quotation_no` varchar(50) DEFAULT NULL,
  `user_id` int(11) NOT NULL,
  `customer_name` varchar(150) NOT NULL,
  `customer_phone` varchar(20) DEFAULT NULL,
  `customer_email` varchar(150) DEFAULT NULL,
  `customer_address` text DEFAULT NULL,
  `quotation_date` date DEFAULT NULL,
  `valid_until` date DEFAULT NULL,
  `currency` varchar(10) DEFAULT 'INR',
  `gst_type` varchar(20) DEFAULT 'with_gst',
  `subtotal` decimal(12,2) DEFAULT 0.00,
  `total_discount` decimal(12,2) DEFAULT 0.00,
  `tax_amount` decimal(12,2) DEFAULT 0.00,
  `grand_total` decimal(12,2) DEFAULT 0.00,
  `notes` text DEFAULT NULL,
  `terms_conditions` text DEFAULT NULL,
  `status` varchar(20) DEFAULT 'Draft',
  `public_token` varchar(64) DEFAULT NULL,
  `accepted_at` datetime DEFAULT NULL,
  `rejected_at` datetime DEFAULT NULL,
  `rejection_reason` text DEFAULT NULL,
  `converted_invoice_id` int(11) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp(),
  `updated_at` timestamp NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `quotation`
--

INSERT INTO `quotation` (`id`, `quotation_no`, `user_id`, `customer_name`, `customer_phone`, `customer_email`, `customer_address`, `quotation_date`, `valid_until`, `currency`, `gst_type`, `subtotal`, `total_discount`, `tax_amount`, `grand_total`, `notes`, `terms_conditions`, `status`, `public_token`, `accepted_at`, `rejected_at`, `rejection_reason`, `converted_invoice_id`, `created_at`, `updated_at`) VALUES
(3, 'PCS-QTN-0001', 1, 'Janaki Raman', '', '', 'New No. 53, 29th Street, Shanthi Nagar, Palayamkottai, Tirunelveli, Tamil Nadu 627002.', '2026-11-20', '2026-12-05', 'INR', 'without_gst', 20000.00, 5000.00, 0.00, 15000.00, '', 'Thanks for doing business with us!', 'Draft', NULL, NULL, NULL, NULL, NULL, '2026-11-20 11:55:28', '2026-11-20 11:55:28');

-- --------------------------------------------------------

--
-- Table structure for table `quotation_item`
--

CREATE TABLE `quotation_item` (
  `id` int(11) NOT NULL,
  `quotation_id` int(11) NOT NULL,
  `product_name` varchar(255) NOT NULL,
  `product_description` text DEFAULT NULL,
  `quantity` decimal(10,2) DEFAULT 1.00,
  `unit_price` decimal(10,2) DEFAULT 0.00,
  `discount` decimal(12,2) DEFAULT 0.00,
  `tax_percent` decimal(5,2) DEFAULT 0.00,
  `line_total` decimal(12,2) DEFAULT 0.00,
  `created_at` timestamp NOT NULL DEFAULT current_timestamp()
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `quotation_item`
--

INSERT INTO `quotation_item` (`id`, `quotation_id`, `product_name`, `product_description`, `quantity`, `unit_price`, `discount`, `tax_percent`, `line_total`, `created_at`) VALUES
(4, 3, 'CSV Converter Desktop Application Project', '', 0.00, 20000.00, 5000.00, 0.00, 15000.00, '2026-11-20 11:55:28');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `auth_throttle`
--
ALTER TABLE `auth_throttle`
  ADD PRIMARY KEY (`throttle_key`);

--
-- Indexes for table `invoice_number_reuse`
--
ALTER TABLE `invoice_number_reuse`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uq_invoice_number_reuse_no` (`invoice_no`);

--
-- Indexes for table `invoice_order`
--
ALTER TABLE `invoice_order`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `invoice_order_item`
--
ALTER TABLE `invoice_order_item`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `invoice_sequence`
--
ALTER TABLE `invoice_sequence`
  ADD PRIMARY KEY (`id`);

--
-- Indexes for table `invoice_user`
--
ALTER TABLE `invoice_user`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `email` (`email`);

--
-- Indexes for table `password_reset_otp`
--
ALTER TABLE `password_reset_otp`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_password_reset_email` (`email`,`created_at`),
  ADD KEY `idx_password_reset_user` (`user_id`,`consumed_at`);

--
-- Indexes for table `quotation`
--
ALTER TABLE `quotation`
  ADD PRIMARY KEY (`id`),
  ADD UNIQUE KEY `uniq_quotation_user_number` (`user_id`,`quotation_no`),
  ADD UNIQUE KEY `uniq_quotation_public_token` (`public_token`),
  ADD KEY `idx_quotation_user_status` (`user_id`,`status`),
  ADD KEY `idx_quotation_dates` (`quotation_date`,`valid_until`),
  ADD KEY `idx_quotation_invoice` (`converted_invoice_id`);

--
-- Indexes for table `quotation_item`
--
ALTER TABLE `quotation_item`
  ADD PRIMARY KEY (`id`),
  ADD KEY `idx_quotation_item_quotation` (`quotation_id`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `invoice_number_reuse`
--
ALTER TABLE `invoice_number_reuse`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=11;

--
-- AUTO_INCREMENT for table `invoice_order`
--
ALTER TABLE `invoice_order`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=90;

--
-- AUTO_INCREMENT for table `invoice_order_item`
--
ALTER TABLE `invoice_order_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=68;

--
-- AUTO_INCREMENT for table `invoice_user`
--
ALTER TABLE `invoice_user`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=10;

--
-- AUTO_INCREMENT for table `password_reset_otp`
--
ALTER TABLE `password_reset_otp`
  MODIFY `id` bigint(20) UNSIGNED NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `quotation`
--
ALTER TABLE `quotation`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT for table `quotation_item`
--
ALTER TABLE `quotation_item`
  MODIFY `id` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `quotation_item`
--
ALTER TABLE `quotation_item`
  ADD CONSTRAINT `fk_quotation_item_quotation` FOREIGN KEY (`quotation_id`) REFERENCES `quotation` (`id`) ON DELETE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
