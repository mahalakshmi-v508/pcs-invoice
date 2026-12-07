-- phpMyAdmin SQL Dump
-- version 5.2.3
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1:3306
-- Generation Time: Dec 07, 2026 at 05:22 AM
-- Server version: 8.4.7
-- PHP Version: 8.3.28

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

DROP TABLE IF EXISTS `auth_throttle`;
CREATE TABLE IF NOT EXISTS `auth_throttle` (
  `throttle_key` char(64) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `attempts` int UNSIGNED NOT NULL DEFAULT '0',
  `window_started_at` datetime NOT NULL,
  `blocked_until` datetime DEFAULT NULL,
  `updated_at` datetime NOT NULL,
  PRIMARY KEY (`throttle_key`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `auth_throttle`
--

INSERT INTO `auth_throttle` (`throttle_key`, `attempts`, `window_started_at`, `blocked_until`, `updated_at`) VALUES
('5b2210f2e4ba827f509c3751f45129f4d18aadf89791ed85e53b4fe2e5c49728', 1, '2026-11-02 09:53:06', NULL, '2026-11-02 09:53:06'),
('85931b8d948cccec05c61765b953a39a07aa538510717b7633afa6e2a9f01ea7', 1, '2026-11-06 10:34:45', NULL, '2026-11-06 10:34:45'),
('864e338283317b4e3a51604a710872273ab6858665c61a34e04e08ac04003f83', 1, '2026-11-02 09:53:06', NULL, '2026-11-02 09:53:06'),
('d3f788066b07a18a9e8adfc34397d5e76e95455d3704da47dd8d0667a0ba5772', 2, '2026-11-02 07:02:19', NULL, '2026-11-02 07:06:31'),
('dfdb1d110f6e73de5b9824aea270bf17d2202b6529954ad42e015435e59cf465', 1, '2026-11-02 07:06:00', NULL, '2026-11-02 07:06:00');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_number_reuse`
--

DROP TABLE IF EXISTS `invoice_number_reuse`;
CREATE TABLE IF NOT EXISTS `invoice_number_reuse` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `invoice_no` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uq_invoice_number_reuse_no` (`invoice_no`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `invoice_order`
--

DROP TABLE IF EXISTS `invoice_order`;
CREATE TABLE IF NOT EXISTS `invoice_order` (
  `id` int NOT NULL AUTO_INCREMENT,
  `invoice_no` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `user_id` int NOT NULL,
  `receiver_id` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `receiver_name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `receiver_address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci,
  `gst_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `pan_no` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `supply` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `currency` varchar(10) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT 'INR',
  `gst_type` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT 'with_gst',
  `rate` decimal(10,2) DEFAULT NULL,
  `cgst_tax` decimal(5,2) DEFAULT NULL,
  `cgst_amount` decimal(10,2) DEFAULT NULL,
  `sgst_tax` decimal(5,2) DEFAULT NULL,
  `sgst_amount` decimal(10,2) DEFAULT NULL,
  `vat_tax` decimal(10,2) DEFAULT NULL,
  `total` decimal(12,2) DEFAULT NULL,
  `invoice_date` date DEFAULT NULL,
  `note` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=MyISAM AUTO_INCREMENT=121 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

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
(63, 'PCS0062', 1, 'PISPL063', 'Pistos IoT Solutions Pvt. Ltd', 'No.9, Srinivasa Pillai Street, Egmore,\r\nChennai, Tamil Nadu 600008,', '33AAKCP2770R1ZS', 'AAKCP2770R', '', 'INR', 'with_gst', 30000.00, 9.00, 2700.00, 9.00, 2700.00, NULL, 35400.00, '2026-10-23', '', '2026-10-23 06:48:09'),
(64, 'PCS0064', 1, 'M064', 'maha', '5-3-17(1),mainroad,keelasurandai', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 2.00, 9.00, 0.18, 9.00, 0.18, NULL, 2.36, '2026-10-29', 'good', '2026-10-29 05:44:50'),
(65, 'PCS0065', 1, 'ML065', 'maha lakshmi', 'mainroad', '', '', '', 'INR', 'with_gst', 20000.00, 9.00, 100.00, 9.00, 100.00, NULL, 20200.00, '2026-10-29', 'Converted from quotation QTN-20261029-3AA4', '2026-10-29 06:43:25'),
(66, 'PCS0066', 1, 'R066', 'ruso', 'mainroad', '', '', '', 'INR', 'with_gst', 1998.00, 9.00, 39.96, 9.00, 39.96, NULL, 2077.92, '2026-10-29', 'fhh\nConverted from quotation QTN-20261029-B3D1', '2026-10-29 06:48:58'),
(102, 'PCS0089', 1, 'E102', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 800.00, 9.00, 72.00, 9.00, 72.00, NULL, 944.00, '2026-12-04', '', '2026-12-04 06:23:30'),
(69, 'PCS0069', 1, 'ML069', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', 'chennai', 'INR', 'with_gst', 1998.00, 9.00, 179.82, 9.00, 179.82, NULL, 2357.64, '2026-10-29', 'good', '2026-10-29 07:28:22'),
(71, 'PCS0071', 1, 'ML071', 'maha lakshmi', 'mainroad', '', '', '', 'INR', 'with_gst', 20000.00, 9.00, 1800.00, 9.00, 1800.00, NULL, 23600.00, '2026-10-29', '', '2026-10-29 09:01:19'),
(72, 'PCS0072', 1, 'ML072', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '2345678987', '', 'INR', 'with_gst', 20000.00, 9.00, 1800.00, 9.00, 1800.00, NULL, 23600.00, '2026-10-29', '', '2026-10-29 09:38:19'),
(73, 'PCS0073', 1, 'M073', 'mathu', 'xxxxx', '', '', '', 'INR', 'with_gst', 2.00, 9.00, 0.18, 9.00, 0.18, NULL, 2.36, '2026-10-29', '', '2026-10-29 09:47:13'),
(75, 'PCS0075', 5, 'M075', 'maha', '', '', '', '', 'INR', 'with_gst', 3.00, 9.00, 0.27, 9.00, 0.27, NULL, 3.54, '2026-10-29', '', '2026-10-29 09:54:03'),
(76, 'PCS0076', 1, 'ML076', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 2000.00, 9.00, 180.00, 9.00, 180.00, NULL, 2360.00, '2026-10-29', '', '2026-10-29 10:30:18'),
(77, 'PCS0077', 1, 'X077', 'xxx', 'mainroad', '', '', '', 'INR', 'with_gst', 30000.00, 9.00, 2700.00, 9.00, 2700.00, NULL, 35400.00, '2026-10-29', 'yyy', '2026-10-29 11:00:31'),
(100, 'PCS0088', 1, 'ML100', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 300.00, 9.00, 27.00, 9.00, 27.00, NULL, 354.00, '2026-12-04', '', '2026-12-04 06:20:43'),
(96, 'PCS0087', 1, 'ML096', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 32000.00, 9.00, 2880.00, 9.00, 2880.00, NULL, 37760.00, '2026-11-03', '', '2026-11-03 10:08:17'),
(93, 'PCS0086', 1, 'ML093', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 50000.00, 9.00, 4500.00, 9.00, 4500.00, NULL, 59000.00, '2026-11-03', '', '2026-11-03 06:07:35'),
(87, 'PCS0083', 1, 'ML087', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 2000.00, 9.00, 180.00, 9.00, 180.00, NULL, 2360.00, '2026-11-02', '', '2026-11-02 07:46:38'),
(88, 'PCS0084', 1, 'E088', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'with_gst', 33608.00, 9.00, 3024.72, 9.00, 3024.72, NULL, 39657.44, '2026-11-02', '', '2026-11-02 09:01:33'),
(89, 'PCS0085', 1, 'ML089', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 200.00, 9.00, 18.00, 9.00, 18.00, NULL, 236.00, '2026-11-02', '', '2026-11-02 10:11:55'),
(92, '0001', 1, 'ML092', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'without_gst', 20000.00, 0.00, 0.00, 0.00, 0.00, NULL, 20000.00, '2026-11-03', '', '2026-11-03 05:50:39'),
(103, 'PCS0090', 1, 'ML103', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 3000.00, 9.00, 270.00, 9.00, 270.00, NULL, 3540.00, '2026-12-04', '', '2026-12-04 06:31:24'),
(105, 'PCS0091', 1, 'ML105', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 500.00, 9.00, 45.00, 9.00, 45.00, NULL, 590.00, '2026-12-04', '', '2026-12-04 06:34:29'),
(106, 'PCS0092', 1, 'ML106', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 3000.00, 9.00, 270.00, 9.00, 270.00, NULL, 3540.00, '2026-12-04', '', '2026-12-04 06:35:27'),
(109, 'PCS0093', 1, 'ML109', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'USD', 'without_gst', 200.00, 0.00, 0.00, 0.00, 0.00, NULL, 200.00, '2026-12-04', '', '2026-12-04 07:02:27'),
(111, 'PCS0094', 1, 'ML111', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'INR', 'with_gst', 2000.00, 9.00, 180.00, 9.00, 180.00, NULL, 2360.00, '2026-12-04', '', '2026-12-04 07:05:12'),
(112, 'PCS0095', 1, 'M112', 'marivel', 'mainroad', '', '', '', 'USD', 'without_gst', 3000.00, 0.00, 0.00, 0.00, 0.00, NULL, 3000.00, '2026-12-04', '', '2026-12-04 07:05:38'),
(113, 'PCS0096', 1, 'ML113', 'maha lakshmi', 'mainroad', '22AAAAA0000A1Z5', '7845466508', '', 'USD', 'without_gst', 200.00, 0.00, 0.00, 0.00, 0.00, NULL, 200.00, '2026-12-04', 'hii', '2026-12-04 07:37:06'),
(114, 'PCS0097', 1, 'ML114', 'maha lakshmii', 'mainroad', '', '', '', 'INR', 'with_gst', 400.00, 9.00, 36.00, 9.00, 36.00, NULL, 472.00, '2026-12-04', '', '2026-12-04 07:42:05'),
(115, 'PCS0098', 1, 'ML115', 'maha lakshmii', 'mainroad', '', '', '', 'INR', 'with_gst', 1000.00, 9.00, 90.00, 9.00, 90.00, NULL, 1180.00, '2026-12-04', 'tyfv', '2026-12-04 07:47:19'),
(117, '0002', 1, 'TAIL117', 'Thedal App India Limited', 'No. 118, Phase 6, MIG, Avalpalli Hudco, Bagalur Road, Hosur, Krishnagiri, Tamil Nadu – 635109.', '', '', '', 'INR', 'without_gst', 18667.00, 0.00, 0.00, 0.00, 0.00, NULL, 18667.00, '2026-12-04', 'Billing Calculation – November 2026\r\n\r\n- Monthly Resource Cost: ₹40,000\r\n- Billing Period: 02-Nov-2026 to 15-Nov-2026\r\n- Total Billing Days: 14 Days\r\n- Daily Rate: ₹40,000 / 30 = ₹1,333.33\r\n\r\nTotal Amount: ₹18,667\r\nNote: Charges are calculated on a 30-day monthly basis.', '2026-12-04 10:44:45'),
(118, '0003', 1, 'ML118', 'maha lakshmii', 'mainroad', '', '', '', 'INR', 'without_gst', 400.00, 0.00, 0.00, 0.00, 0.00, NULL, 400.00, '2026-12-07', '', '2026-12-07 05:15:02'),
(119, 'PCS0099', 1, 'ML119', 'maha lakshmii', 'mainroad', '', '', '', 'INR', 'with_gst', 1000.00, 9.00, 90.00, 9.00, 90.00, NULL, 1180.00, '2026-12-07', '', '2026-12-07 05:15:42'),
(120, '0004', 1, 'E120', 'EmberTech', 'No.34/35, Mallika Illam, Govindaraj Street, E.P.R Nagar,\r\nUllagaram, Chennai, Tamil Nadu 600091, India', '33FCEPS5749P1ZQ', 'FCEPS5749P', '', 'INR', 'without_gst', 500.00, 0.00, 0.00, 0.00, 0.00, NULL, 500.00, '2026-12-07', '', '2026-12-07 05:16:12');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_order_item`
--

DROP TABLE IF EXISTS `invoice_order_item`;
CREATE TABLE IF NOT EXISTS `invoice_order_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `order_id` int NOT NULL,
  `hsn_sac` varchar(50) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `name` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `price` decimal(10,2) DEFAULT NULL,
  `taxable_value` decimal(10,2) DEFAULT NULL,
  `item_month` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL DEFAULT '',
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`)
) ENGINE=MyISAM AUTO_INCREMENT=106 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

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
(47, 63, '998314', 'Mobile App Development (Vinoth)', 30000.00, 30000.00, '', '2026-10-29 09:43:42'),
(35, 64, '998314', 'webdeveloper(maha)', 30000.00, 2.00, '', '2026-10-29 05:44:50'),
(36, 65, '', 'Website Development', 20000.00, 20000.00, '', '2026-10-29 06:43:25'),
(37, 66, '', 'Website Development', 2000.00, 1998.00, '', '2026-10-29 06:48:58'),
(80, 99, '998314', 'Website Development', 20000.00, 20000.00, '', '2026-11-06 10:40:11'),
(77, 96, '998314', 'mobile app', 30000.00, 30000.00, 'October', '2026-11-03 10:09:25'),
(41, 69, '998314', 'Website Development', 2000.00, 1998.00, '', '2026-10-29 07:28:22'),
(43, 71, '998314', 'Website Development', 20000.00, 20000.00, '', '2026-10-29 09:01:19'),
(48, 72, '998314', 'Website Development', 30000.00, 20000.00, '', '2026-10-29 09:44:50'),
(49, 73, '998314', 'xxxxxx', 20000.00, 2.00, '', '2026-10-29 09:47:13'),
(76, 96, '998314', 'website', 2000.00, 2000.00, 'October', '2026-11-03 10:09:25'),
(51, 75, '998314', '', 30000.00, 3.00, '', '2026-10-29 09:54:03'),
(52, 76, '998314', 'Website Development', 2000.00, 2000.00, '', '2026-10-29 10:30:18'),
(53, 77, '998314', 'Website Development - xxxx', 30000.00, 30000.00, '', '2026-10-29 11:00:31'),
(74, 95, '998313', 'web development', 2000.00, 2000.00, 'October', '2026-11-03 07:36:04'),
(73, 94, '998314', 'Website Development', 20000.00, 20000.00, 'October', '2026-11-03 06:15:00'),
(72, 93, '998314', 'mobile app development', 30000.00, 30000.00, 'October', '2026-11-03 06:07:35'),
(64, 87, '998314', 'web', 2000.00, 2000.00, 'July', '2026-11-02 07:46:38'),
(65, 88, '998314', 'web dev', 33608.00, 33608.00, 'July', '2026-11-02 09:01:33'),
(66, 89, '998314', 'web', 200.00, 200.00, '', '2026-11-02 10:11:55'),
(70, 92, '998314', 'web development', 20000.00, 20000.00, 'October', '2026-11-03 05:50:39'),
(71, 93, '998314', 'web devlopment', 20000.00, 20000.00, 'October', '2026-11-03 06:07:35'),
(81, 100, '998314', 'Website Development', 300.00, 300.00, '', '2026-12-04 06:20:43'),
(82, 101, '998314', 'web', 1000.00, 1000.00, 'October', '2026-12-04 06:22:31'),
(83, 102, '998314', 'web', 800.00, 800.00, 'December', '2026-12-04 06:23:30'),
(84, 103, '998314', 'Winsteps certificate design', 3000.00, 3000.00, '', '2026-12-04 06:31:24'),
(85, 104, '998314', 'Winsteps certificate design', 3000.00, 3000.00, '', '2026-12-04 06:32:30'),
(86, 105, '998314', 'Website Development', 500.00, 500.00, '', '2026-12-04 06:34:29'),
(87, 106, '998314', 'Winsteps certificate design', 3000.00, 3000.00, '', '2026-12-04 06:35:27'),
(88, 107, '998314', 'Website Development', 500.00, 500.00, '', '2026-12-04 06:36:51'),
(89, 108, '998314', 'Website Development', 200.00, 200.00, 'December', '2026-12-04 07:01:21'),
(90, 109, '998314', 'Website Development', 200.00, 200.00, 'December', '2026-12-04 07:02:27'),
(91, 110, '998314', 'web', 1000.00, 1000.00, '', '2026-12-04 07:04:45'),
(92, 111, '998314', 'web with', 2000.00, 2000.00, '', '2026-12-04 07:05:12'),
(93, 112, '998314', 'web dollar', 3000.00, 3000.00, '', '2026-12-04 07:05:38'),
(94, 113, '998314', 'Website Development', 200.00, 200.00, '', '2026-12-04 07:37:06'),
(95, 114, '998314', 'Website Development', 400.00, 400.00, '', '2026-12-04 07:42:05'),
(96, 115, '998314', 'Website Development', 500.00, 500.00, 'December', '2026-12-04 07:47:19'),
(97, 115, '998314', 'Winsteps certificate design', 500.00, 500.00, 'December', '2026-12-04 07:47:19'),
(98, 116, '998314', 'website', 200.00, 200.00, 'December', '2026-12-04 07:48:45'),
(99, 116, '998314', 'website2', 500.00, 500.00, 'December', '2026-12-04 07:48:45'),
(101, 117, '998314', 'Resource Deployment (Umakani)', 18667.00, 18667.00, 'November', '2026-12-04 10:45:13'),
(102, 118, '998314', 'Website Development', 400.00, 400.00, 'November', '2026-12-07 05:15:02'),
(103, 119, '998314', 'Website Development', 500.00, 500.00, 'November', '2026-12-07 05:15:42'),
(104, 119, '998314', 'Winsteps certificate design', 500.00, 500.00, 'November', '2026-12-07 05:15:42'),
(105, 120, '998314', 'web', 500.00, 500.00, 'December', '2026-12-07 05:16:12');

-- --------------------------------------------------------

--
-- Table structure for table `invoice_user`
--

DROP TABLE IF EXISTS `invoice_user`;
CREATE TABLE IF NOT EXISTS `invoice_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `first_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `last_name` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `address` text CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci,
  `mobile` varchar(20) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `password` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` timestamp NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `email` (`email`)
) ENGINE=MyISAM AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `invoice_user`
--

INSERT INTO `invoice_user` (`id`, `first_name`, `last_name`, `email`, `address`, `mobile`, `password`, `created_at`) VALUES
(1, 'Pavitha Consultancy Services', 'OPC Pvt Ltd', 'mahalakshmivelu508@gmail.com', 'P.M.Complex, 14-1-123/7, Sankarankovil Road,\nSurandai - 627859, Tenkasi(Dt).', '9876543210', '$2y$10$0QfyWG0.dCXbVfeKX4vpKuj77nMc/j9m2qsUXvJP5EAPUDyDcmF56', '2025-07-01 06:31:02'),
(7, 'mathavi', 'k', 'mathavikanagaraj1@gmail.com', 'mainroad', '0123456789', '895f6065d8400f71dc41f15cf88f0b6a', '2026-11-02 05:58:33');

-- --------------------------------------------------------

--
-- Table structure for table `password_reset_otp`
--

DROP TABLE IF EXISTS `password_reset_otp`;
CREATE TABLE IF NOT EXISTS `password_reset_otp` (
  `id` bigint UNSIGNED NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `email` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `otp_hash` varchar(255) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci NOT NULL,
  `attempts` tinyint UNSIGNED NOT NULL DEFAULT '0',
  `max_attempts` tinyint UNSIGNED NOT NULL DEFAULT '5',
  `request_ip` varchar(45) CHARACTER SET utf8mb4 COLLATE utf8mb4_general_ci DEFAULT NULL,
  `created_at` datetime NOT NULL,
  `expires_at` datetime NOT NULL,
  `verified_at` datetime DEFAULT NULL,
  `consumed_at` datetime DEFAULT NULL,
  PRIMARY KEY (`id`),
  KEY `idx_password_reset_email` (`email`,`created_at`),
  KEY `idx_password_reset_user` (`user_id`,`consumed_at`)
) ENGINE=InnoDB AUTO_INCREMENT=12 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `password_reset_otp`
--

INSERT INTO `password_reset_otp` (`id`, `user_id`, `email`, `otp_hash`, `attempts`, `max_attempts`, `request_ip`, `created_at`, `expires_at`, `verified_at`, `consumed_at`) VALUES
(1, 1, 'mahalakshmivelu508@gmail.com', '', 0, 5, '::1', '2026-10-28 05:40:31', '2026-10-28 05:50:31', '2026-10-28 05:40:52', '2026-10-28 05:42:15'),
(2, 1, 'mahalakshmivelu508@gmail.com', '', 0, 5, '::1', '2026-10-28 05:42:15', '2026-10-28 05:52:15', '2026-10-28 05:42:37', '2026-10-28 05:43:10'),
(3, 1, 'mahalakshmivelu508@gmail.com', '$2y$10$B2RpFnRrG0XnjrGkZtPbteJ1mAlx3e6Ki2WjEnxnZ1JXQpy3W4T/q', 0, 5, '::1', '2026-10-28 05:47:50', '2026-10-28 05:57:50', NULL, '2026-10-28 06:45:22'),
(4, 1, 'mahalakshmivelu508@gmail.com', '', 1, 5, '::1', '2026-10-28 06:45:22', '2026-10-28 06:55:22', '2026-10-28 06:46:07', '2026-10-28 06:49:33'),
(5, 1, 'mahalakshmivelu508@gmail.com', '', 0, 5, '::1', '2026-10-28 06:49:33', '2026-10-28 06:59:33', '2026-10-28 06:50:01', '2026-10-28 06:50:27'),
(6, 1, 'mahalakshmivelu508@gmail.com', '', 0, 5, '::1', '2026-10-29 04:54:09', '2026-10-29 05:04:09', '2026-10-29 04:54:43', '2026-10-29 04:55:04'),
(7, 1, 'mahalakshmivelu508@gmail.com', '$2y$10$EoSbteReHdaSkae3WdnTROgQtEZhcy2NAMc8Uz0M/osg.jDe9EJFO', 0, 5, '::1', '2026-11-02 05:13:20', '2026-11-02 05:23:20', NULL, '2026-11-02 07:07:42'),
(10, 1, 'mahalakshmivelu508@gmail.com', '', 0, 5, '::1', '2026-11-02 07:07:42', '2026-11-02 07:17:42', '2026-11-02 07:08:06', '2026-11-02 07:08:21'),
(11, 1, 'mahalakshmivelu508@gmail.com', '$2y$10$IVQ7TOY2vi9qU7BhB9/ooe418a1mK6.G.ncxFa7RMGf.w3X2z3h36', 0, 5, '::1', '2026-11-02 09:53:06', '2026-11-02 10:03:06', NULL, NULL);

-- --------------------------------------------------------

--
-- Table structure for table `quotation`
--

DROP TABLE IF EXISTS `quotation`;
CREATE TABLE IF NOT EXISTS `quotation` (
  `id` int NOT NULL AUTO_INCREMENT,
  `quotation_no` varchar(50) DEFAULT NULL,
  `user_id` int NOT NULL,
  `customer_name` varchar(150) NOT NULL,
  `customer_phone` varchar(20) DEFAULT NULL,
  `customer_email` varchar(150) DEFAULT NULL,
  `customer_address` text,
  `quotation_date` date DEFAULT NULL,
  `valid_until` date DEFAULT NULL,
  `currency` varchar(10) DEFAULT 'INR',
  `gst_type` varchar(20) DEFAULT 'with_gst',
  `subtotal` decimal(12,2) DEFAULT '0.00',
  `total_discount` decimal(12,2) DEFAULT '0.00',
  `tax_amount` decimal(12,2) DEFAULT '0.00',
  `grand_total` decimal(12,2) DEFAULT '0.00',
  `notes` text,
  `terms_conditions` text,
  `status` varchar(20) DEFAULT 'Draft',
  `public_token` varchar(64) DEFAULT NULL,
  `accepted_at` datetime DEFAULT NULL,
  `rejected_at` datetime DEFAULT NULL,
  `rejection_reason` text,
  `converted_invoice_id` int DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  UNIQUE KEY `uniq_quotation_public_token` (`public_token`)
) ENGINE=InnoDB AUTO_INCREMENT=24 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `quotation`
--

INSERT INTO `quotation` (`id`, `quotation_no`, `user_id`, `customer_name`, `customer_phone`, `customer_email`, `customer_address`, `quotation_date`, `valid_until`, `currency`, `gst_type`, `subtotal`, `total_discount`, `tax_amount`, `grand_total`, `notes`, `terms_conditions`, `status`, `public_token`, `accepted_at`, `rejected_at`, `rejection_reason`, `converted_invoice_id`, `created_at`, `updated_at`) VALUES
(1, 'PCS-QTN-0001', 1, 'maha lakshmi', '', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-11-02', '2026-11-17', 'INR', 'without_gst', 2000.00, 0.00, 0.00, 2000.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 90, '2026-11-02 11:08:10', '2026-11-02 11:10:36'),
(2, 'PCS-QTN-0002', 1, 'maha lakshmi', '', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-11-03', '2026-11-18', 'INR', 'without_gst', 200.00, 0.00, 0.00, 200.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, NULL, '2026-11-03 06:00:00', '2026-11-03 06:00:08'),
(4, 'PCS-QTN-0003', 1, 'maha lakshmi', '', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-11-03', '2026-11-18', 'INR', 'with_gst', 400.00, 0.00, 72.00, 472.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, NULL, '2026-11-03 07:50:38', '2026-11-03 07:50:48'),
(6, 'PCS-QTN-0004', 1, 'marivel', '', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-11-06', '2026-11-21', 'INR', 'without_gst', 20000.00, 0.00, 0.00, 20000.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 99, '2026-11-06 10:35:40', '2026-11-06 10:40:11'),
(7, 'PCS-QTN-0005', 1, 'maha lakshmi', '', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'without_gst', 500.00, 200.00, 0.00, 300.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, NULL, '2026-12-04 06:17:15', '2026-12-04 06:17:21'),
(8, 'PCS-QTN-0006', 1, 'maha lakshmi', '', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'without_gst', 500.00, 200.00, 0.00, 300.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 100, '2026-12-04 06:17:21', '2026-12-04 06:20:43'),
(9, 'PCS-QTN-0007', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'with_gst', 3000.00, 0.00, 540.00, 3540.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 106, '2026-12-04 06:30:28', '2026-12-04 06:35:27'),
(10, 'PCS-QTN-0008', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'with_gst', 3000.00, 0.00, 540.00, 3540.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 103, '2026-12-04 06:30:37', '2026-12-04 06:31:24'),
(11, 'PCS-QTN-0009', 1, 'marivel', '', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'without_gst', 3000.00, 0.00, 0.00, 3000.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 104, '2026-12-04 06:32:11', '2026-12-04 06:32:30'),
(12, 'PCS-QTN-0010', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'with_gst', 500.00, 0.00, 90.00, 590.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 105, '2026-12-04 06:33:19', '2026-12-04 06:34:29'),
(13, 'PCS-QTN-0011', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'without_gst', 500.00, 0.00, 0.00, 500.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 107, '2026-12-04 06:36:28', '2026-12-04 06:36:51'),
(14, 'PCS-QTN-0012', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'with_gst', 1000.00, 0.00, 180.00, 1180.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, NULL, '2026-12-04 06:54:32', '2026-12-04 06:54:40'),
(15, 'PCS-QTN-0013', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-02', '2026-12-19', 'INR', 'without_gst', 500.00, 0.00, 0.00, 500.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, NULL, '2026-12-04 06:58:40', '2026-12-04 06:58:43'),
(16, 'PCS-QTN-0014', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'without_gst', 200.00, 0.00, 0.00, 200.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 108, '2026-12-04 07:00:40', '2026-12-04 07:01:21'),
(17, 'PCS-QTN-0015', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'USD', 'without_gst', 200.00, 0.00, 0.00, 200.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 113, '2026-12-04 07:01:53', '2026-12-04 07:37:06'),
(18, 'PCS-QTN-0016', 1, 'maha lakshmi', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'USD', 'without_gst', 200.00, 0.00, 0.00, 200.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 109, '2026-12-04 07:01:59', '2026-12-04 07:02:27'),
(19, 'PCS-QTN-0017', 1, 'maha lakshmii', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'with_gst', 400.00, 0.00, 72.00, 472.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 114, '2026-12-04 07:40:44', '2026-12-04 07:42:05'),
(20, 'PCS-QTN-0018', 1, 'maha lakshmii', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-01', '2026-12-19', 'INR', 'without_gst', 1000.00, 0.00, 0.00, 1000.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, NULL, '2026-12-04 07:43:35', '2026-12-04 07:44:11'),
(21, 'PCS-QTN-0019', 1, 'maha lakshmii', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-02', '2026-12-19', 'INR', 'with_gst', 1000.00, 0.00, 180.00, 1180.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 115, '2026-12-04 07:45:35', '2026-12-04 07:47:19'),
(22, 'PCS-QTN-0020', 1, 'maha lakshmii', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-04', '2026-12-19', 'INR', 'with_gst', 1000.00, 0.00, 180.00, 1180.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 119, '2026-12-04 07:45:42', '2026-12-07 05:15:42'),
(23, 'PCS-QTN-0021', 1, 'maha lakshmii', '+911234567890', 'mahalakshmivelu508@gmail.com', 'mainroad', '2026-12-07', '2026-12-22', 'INR', 'without_gst', 400.00, 0.00, 0.00, 400.00, '', 'Thanks for doing business with us!', 'Sent', NULL, NULL, NULL, NULL, 118, '2026-12-07 05:14:34', '2026-12-07 05:15:02');

-- --------------------------------------------------------

--
-- Table structure for table `quotation_item`
--

DROP TABLE IF EXISTS `quotation_item`;
CREATE TABLE IF NOT EXISTS `quotation_item` (
  `id` int NOT NULL AUTO_INCREMENT,
  `quotation_id` int NOT NULL,
  `product_name` varchar(255) NOT NULL,
  `product_description` text,
  `quantity` decimal(10,2) DEFAULT '1.00',
  `unit_price` decimal(10,2) DEFAULT '0.00',
  `discount` decimal(10,2) DEFAULT '0.00',
  `tax_percent` decimal(5,2) DEFAULT '0.00',
  `line_total` decimal(12,2) DEFAULT '0.00',
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`id`),
  KEY `quotation_id` (`quotation_id`)
) ENGINE=InnoDB AUTO_INCREMENT=34 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

--
-- Dumping data for table `quotation_item`
--

INSERT INTO `quotation_item` (`id`, `quotation_id`, `product_name`, `product_description`, `quantity`, `unit_price`, `discount`, `tax_percent`, `line_total`, `created_at`) VALUES
(1, 1, 'Website Development', '', 1.00, 200.00, 0.00, 0.00, 200.00, '2026-11-02 10:50:08'),
(2, 2, 'Website Development', '', 0.00, 200.00, 0.00, 0.00, 200.00, '2026-11-02 11:06:35'),
(3, 1, 'Website Development', '', 0.00, 2000.00, 0.00, 0.00, 2000.00, '2026-11-02 11:08:10'),
(4, 2, 'Website Development', '', 0.00, 200.00, 0.00, 0.00, 200.00, '2026-11-03 06:00:00'),
(6, 4, 'Website Development', '', 2.00, 200.00, 0.00, 18.00, 400.00, '2026-11-03 07:50:38'),
(8, 6, 'Website Development', '', 0.00, 20000.00, 0.00, 0.00, 20000.00, '2026-11-06 10:35:40'),
(9, 7, 'Website Development', '', 1.00, 500.00, 200.00, 0.00, 300.00, '2026-12-04 06:17:15'),
(10, 8, 'Website Development', '', 1.00, 500.00, 200.00, 0.00, 300.00, '2026-12-04 06:17:21'),
(11, 9, 'Winsteps certificate design', '', 2.00, 1500.00, 0.00, 18.00, 3000.00, '2026-12-04 06:30:28'),
(12, 10, 'Winsteps certificate design', '', 2.00, 1500.00, 0.00, 18.00, 3000.00, '2026-12-04 06:30:37'),
(13, 11, 'Winsteps certificate design', '', 2.00, 1500.00, 0.00, 0.00, 3000.00, '2026-12-04 06:32:11'),
(14, 12, 'Website Development', '', 1.00, 500.00, 0.00, 18.00, 500.00, '2026-12-04 06:33:19'),
(15, 13, 'Website Development', '', 1.00, 500.00, 0.00, 0.00, 500.00, '2026-12-04 06:36:28'),
(16, 14, 'Website Development', '', 2.00, 500.00, 0.00, 18.00, 1000.00, '2026-12-04 06:54:32'),
(17, 15, 'Winsteps certificate design', '', 1.00, 500.00, 0.00, 0.00, 500.00, '2026-12-04 06:58:40'),
(18, 16, 'Website Development', '', 1.00, 200.00, 0.00, 0.00, 200.00, '2026-12-04 07:00:40'),
(19, 17, 'Website Development', '', 1.00, 200.00, 0.00, 0.00, 200.00, '2026-12-04 07:01:53'),
(20, 18, 'Website Development', '', 1.00, 200.00, 0.00, 0.00, 200.00, '2026-12-04 07:01:59'),
(22, 19, 'Website Development', '', 2.00, 200.00, 0.00, 18.00, 400.00, '2026-12-04 07:41:15'),
(25, 20, 'Website Development', '', 1.00, 500.00, 0.00, 0.00, 500.00, '2026-12-04 07:44:11'),
(26, 20, 'Website Development', '', 1.00, 500.00, 0.00, 0.00, 500.00, '2026-12-04 07:44:11'),
(29, 22, 'Website Development', '', 1.00, 500.00, 0.00, 18.00, 500.00, '2026-12-04 07:45:42'),
(30, 22, 'Winsteps certificate design', '', 1.00, 500.00, 0.00, 18.00, 500.00, '2026-12-04 07:45:42'),
(31, 21, 'Website Development', '', 1.00, 500.00, 0.00, 18.00, 500.00, '2026-12-04 07:46:06'),
(32, 21, 'Winsteps certificate design', '', 1.00, 500.00, 0.00, 18.00, 500.00, '2026-12-04 07:46:06'),
(33, 23, 'Website Development', '', 2.00, 200.00, 0.00, 0.00, 400.00, '2026-12-07 05:14:34');
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
