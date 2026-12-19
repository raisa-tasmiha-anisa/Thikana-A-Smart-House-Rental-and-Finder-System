-- ============================================================================
-- THIKANA - SMART HOUSE RENTAL & FINDER PLATFORM
-- Database: thikana_db
-- Target: MySQL / MariaDB (XAMPP Compatible)
-- Character Set: utf8mb4
-- ============================================================================

CREATE DATABASE IF NOT EXISTS `thikana_db` DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `thikana_db`;

SET FOREIGN_KEY_CHECKS = 0;

-- ----------------------------------------------------------------------------
-- Table: users
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `user_id` INT(11) NOT NULL AUTO_INCREMENT,
  `full_name` VARCHAR(100) NOT NULL,
  `email` VARCHAR(120) NOT NULL,
  `phone` VARCHAR(20) NOT NULL,
  `password_hash` VARCHAR(255) NOT NULL,
  `role` ENUM('TENANT', 'LANDLORD', 'ADMIN') NOT NULL DEFAULT 'TENANT',
  `status` ENUM('ACTIVE', 'INACTIVE', 'SUSPENDED') NOT NULL DEFAULT 'ACTIVE',
  `profile_image` VARCHAR(255) DEFAULT 'default-avatar.png',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `idx_users_email` (`email`),
  KEY `idx_users_role` (`role`),
  KEY `idx_users_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: subscription_plans
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `subscription_plans`;
CREATE TABLE `subscription_plans` (
  `plan_id` INT(11) NOT NULL AUTO_INCREMENT,
  `plan_name` VARCHAR(100) NOT NULL,
  `target_role` ENUM('TENANT', 'LANDLORD') NOT NULL,
  `price` DECIMAL(10,2) NOT NULL DEFAULT 0.00,
  `duration_days` INT(11) NOT NULL,
  `max_listings` INT(11) DEFAULT 0,
  `max_favorites` INT(11) DEFAULT 5,
  `features` TEXT NOT NULL,
  `is_active` TINYINT(1) NOT NULL DEFAULT 1,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: subscriptions
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `subscriptions`;
CREATE TABLE `subscriptions` (
  `subscription_id` INT(11) NOT NULL AUTO_INCREMENT,
  `user_id` INT(11) NOT NULL,
  `plan_id` INT(11) NOT NULL,
  `start_date` DATETIME DEFAULT NULL,
  `end_date` DATETIME DEFAULT NULL,
  `status` ENUM('PENDING', 'ACTIVE', 'EXPIRED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`subscription_id`),
  KEY `idx_sub_user` (`user_id`),
  KEY `idx_sub_plan` (`plan_id`),
  KEY `idx_sub_status` (`status`),
  CONSTRAINT `fk_sub_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_sub_plan` FOREIGN KEY (`plan_id`) REFERENCES `subscription_plans` (`plan_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: payments
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `payments`;
CREATE TABLE `payments` (
  `payment_id` INT(11) NOT NULL AUTO_INCREMENT,
  `subscription_id` INT(11) NOT NULL,
  `user_id` INT(11) NOT NULL,
  `payment_method` ENUM('BKASH', 'NAGAD', 'BANK_TRANSFER') NOT NULL,
  `sender_phone` VARCHAR(30) NOT NULL,
  `transaction_id` VARCHAR(100) NOT NULL,
  `amount` DECIMAL(10,2) NOT NULL,
  `receipt_image` VARCHAR(255) NOT NULL,
  `status` ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
  `rejection_reason` TEXT DEFAULT NULL,
  `verified_by` INT(11) DEFAULT NULL,
  `verified_at` DATETIME DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`payment_id`),
  UNIQUE KEY `idx_payments_trx` (`transaction_id`),
  KEY `idx_payments_sub` (`subscription_id`),
  KEY `idx_payments_user` (`user_id`),
  KEY `idx_payments_status` (`status`),
  CONSTRAINT `fk_pay_sub` FOREIGN KEY (`subscription_id`) REFERENCES `subscriptions` (`subscription_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pay_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_pay_verifier` FOREIGN KEY (`verified_by`) REFERENCES `users` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: properties
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `properties`;
CREATE TABLE `properties` (
  `property_id` INT(11) NOT NULL AUTO_INCREMENT,
  `landlord_id` INT(11) NOT NULL,
  `title` VARCHAR(200) NOT NULL,
  `description` TEXT NOT NULL,
  `address` VARCHAR(255) NOT NULL,
  `city` VARCHAR(80) NOT NULL,
  `area` VARCHAR(100) NOT NULL,
  `monthly_rent` DECIMAL(10,2) NOT NULL,
  `property_type` ENUM('APARTMENT', 'HOUSE', 'SUBLET', 'BACHELOR_MESS', 'COMMERCIAL') NOT NULL,
  `bedrooms` INT(11) NOT NULL,
  `bathrooms` INT(11) NOT NULL,
  `balconies` INT(11) DEFAULT 0,
  `floor_number` INT(11) DEFAULT 0,
  `size_sqft` INT(11) NOT NULL,
  `available_from` DATE NOT NULL,
  `furnishing_status` ENUM('FURNISHED', 'SEMI_FURNISHED', 'UNFURNISHED') NOT NULL,
  `amenities` TEXT DEFAULT NULL,
  `contact_number` VARCHAR(25) NOT NULL,
  `approval_status` ENUM('PENDING', 'APPROVED', 'REJECTED') NOT NULL DEFAULT 'PENDING',
  `rejection_reason` TEXT DEFAULT NULL,
  `listing_status` ENUM('ACTIVE', 'INACTIVE', 'RENTED', 'EXPIRED') NOT NULL DEFAULT 'ACTIVE',
  `is_featured` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`property_id`),
  KEY `idx_prop_landlord` (`landlord_id`),
  KEY `idx_prop_city` (`city`),
  KEY `idx_prop_area` (`area`),
  KEY `idx_prop_type` (`property_type`),
  KEY `idx_prop_approval` (`approval_status`),
  KEY `idx_prop_listing` (`listing_status`),
  CONSTRAINT `fk_prop_landlord` FOREIGN KEY (`landlord_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: property_images
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `property_images`;
CREATE TABLE `property_images` (
  `image_id` INT(11) NOT NULL AUTO_INCREMENT,
  `property_id` INT(11) NOT NULL,
  `image_path` VARCHAR(255) NOT NULL,
  `is_primary` TINYINT(1) DEFAULT 0,
  `uploaded_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`image_id`),
  KEY `idx_img_prop` (`property_id`),
  CONSTRAINT `fk_img_prop` FOREIGN KEY (`property_id`) REFERENCES `properties` (`property_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: favorites
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `favorites`;
CREATE TABLE `favorites` (
  `favorite_id` INT(11) NOT NULL AUTO_INCREMENT,
  `tenant_id` INT(11) NOT NULL,
  `property_id` INT(11) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`favorite_id`),
  UNIQUE KEY `unique_tenant_prop_fav` (`tenant_id`, `property_id`),
  KEY `idx_fav_prop` (`property_id`),
  CONSTRAINT `fk_fav_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_fav_property` FOREIGN KEY (`property_id`) REFERENCES `properties` (`property_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: rental_requests
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `rental_requests`;
CREATE TABLE `rental_requests` (
  `request_id` INT(11) NOT NULL AUTO_INCREMENT,
  `property_id` INT(11) NOT NULL,
  `tenant_id` INT(11) NOT NULL,
  `landlord_id` INT(11) NOT NULL,
  `request_type` ENUM('INQUIRY', 'VIEWING', 'BOOKING') NOT NULL DEFAULT 'VIEWING',
  `preferred_visit_date` DATE DEFAULT NULL,
  `move_in_date` DATE DEFAULT NULL,
  `message` TEXT NOT NULL,
  `status` ENUM('PENDING', 'APPROVED', 'REJECTED', 'CANCELLED') NOT NULL DEFAULT 'PENDING',
  `landlord_reply` TEXT DEFAULT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`request_id`),
  KEY `idx_req_prop` (`property_id`),
  KEY `idx_req_tenant` (`tenant_id`),
  KEY `idx_req_landlord` (`landlord_id`),
  KEY `idx_req_status` (`status`),
  CONSTRAINT `fk_req_prop` FOREIGN KEY (`property_id`) REFERENCES `properties` (`property_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_req_tenant` FOREIGN KEY (`tenant_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_req_landlord` FOREIGN KEY (`landlord_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: notifications
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `notifications`;
CREATE TABLE `notifications` (
  `notification_id` INT(11) NOT NULL AUTO_INCREMENT,
  `user_id` INT(11) NOT NULL,
  `title` VARCHAR(150) NOT NULL,
  `message` TEXT NOT NULL,
  `is_read` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notification_id`),
  KEY `idx_notif_user` (`user_id`),
  CONSTRAINT `fk_notif_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: reports
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `reports`;
CREATE TABLE `reports` (
  `report_id` INT(11) NOT NULL AUTO_INCREMENT,
  `property_id` INT(11) NOT NULL,
  `reported_by` INT(11) NOT NULL,
  `reason` VARCHAR(255) NOT NULL,
  `details` TEXT DEFAULT NULL,
  `status` ENUM('OPEN', 'RESOLVED', 'DISMISSED') DEFAULT 'OPEN',
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`report_id`),
  KEY `idx_rep_prop` (`property_id`),
  KEY `idx_rep_user` (`reported_by`),
  CONSTRAINT `fk_rep_prop` FOREIGN KEY (`property_id`) REFERENCES `properties` (`property_id`) ON DELETE CASCADE,
  CONSTRAINT `fk_rep_user` FOREIGN KEY (`reported_by`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: admin_activity_logs
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `admin_activity_logs`;
CREATE TABLE `admin_activity_logs` (
  `log_id` INT(11) NOT NULL AUTO_INCREMENT,
  `admin_id` INT(11) NOT NULL,
  `action` VARCHAR(100) NOT NULL,
  `target_info` VARCHAR(255) NOT NULL,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`),
  KEY `idx_log_admin` (`admin_id`),
  CONSTRAINT `fk_log_admin` FOREIGN KEY (`admin_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ----------------------------------------------------------------------------
-- Table: password_reset_otps
-- ----------------------------------------------------------------------------
DROP TABLE IF EXISTS `password_reset_otps`;
CREATE TABLE `password_reset_otps` (
  `otp_id` INT(11) NOT NULL AUTO_INCREMENT,
  `user_id` INT(11) NOT NULL,
  `otp_hash` VARCHAR(255) NOT NULL,
  `expires_at` DATETIME NOT NULL,
  `attempts` INT(11) DEFAULT 0,
  `is_used` TINYINT(1) DEFAULT 0,
  `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`otp_id`),
  KEY `idx_otp_user` (`user_id`),
  CONSTRAINT `fk_otp_user` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

SET FOREIGN_KEY_CHECKS = 1;

-- ============================================================================
-- SEED DATA
-- Passwords:
-- admin@thikana.com          -> admin123
-- raisa.owner@thikana.com    -> landlord123
-- meem.owner@thikana.com     -> landlord123
-- tanvir.tenant@thikana.com  -> tenant123
-- anisa.tenant@thikana.com   -> tenant123
-- All passwords are encrypted using BCrypt (12 rounds).
-- ============================================================================

INSERT INTO `users` (`user_id`, `full_name`, `email`, `phone`, `password_hash`, `role`, `status`) VALUES
(1, 'System Administrator', 'admin@thikana.com', '01700000001', '$2a$12$Eeg7.iHfV5EMKdgloVH.9u.RR/U94kbzxzkcD8AYAiB8qtDh5JB3a', 'ADMIN', 'ACTIVE'),
(2, 'Raisa Tasmiha Anisa', 'raisa.owner@thikana.com', '01711223344', '$2a$12$16/d1PuYGSOQEdZEFUOWxuCoL30BqoFhfCcGv9t3o9Le9kG7s3S/.', 'LANDLORD', 'ACTIVE'),
(3, 'Irin Jahan Meem', 'meem.owner@thikana.com', '01722334455', '$2a$12$16/d1PuYGSOQEdZEFUOWxuCoL30BqoFhfCcGv9t3o9Le9kG7s3S/.', 'LANDLORD', 'ACTIVE'),
(4, 'Tanvir Ahmed', 'tanvir.tenant@thikana.com', '01833445566', '$2a$12$zrnYfUdPmwtXW/DIzyCPd.8ic5AtbZD8cde4YdVEY7Qg3fTZF0KMK', 'TENANT', 'ACTIVE'),
(5, 'Anisa Rahman', 'anisa.tenant@thikana.com', '01944556677', '$2a$12$zrnYfUdPmwtXW/DIzyCPd.8ic5AtbZD8cde4YdVEY7Qg3fTZF0KMK', 'TENANT', 'ACTIVE');

-- Subscription Plans
INSERT INTO `subscription_plans` (`plan_id`, `plan_name`, `target_role`, `price`, `duration_days`, `max_listings`, `max_favorites`, `features`, `is_active`) VALUES
(1, 'Tenant Basic (Free)', 'TENANT', 0.00, 3650, 0, 5, 'Public search, save up to 5 properties, standard viewing inquiries', 1),
(2, 'Tenant Premium Pass', 'TENANT', 199.00, 30, 0, 50, 'Priority inquiries, reveal landlord direct phone, save 50 favorites', 1),
(3, 'Landlord Starter', 'LANDLORD', 500.00, 30, 3, 5, 'Publish up to 3 active listings, direct rental inquiry management', 1),
(4, 'Landlord Professional', 'LANDLORD', 1200.00, 30, 8, 10, 'Publish up to 8 active listings, featured homepage tag, priority inquiries', 1),
(5, 'Landlord Business', 'LANDLORD', 2500.00, 30, 25, 20, 'Publish up to 25 active listings, priority listing placement, SMS alerts', 1);

-- Subscriptions
INSERT INTO `subscriptions` (`subscription_id`, `user_id`, `plan_id`, `start_date`, `end_date`, `status`) VALUES
(1, 2, 4, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY), 'ACTIVE'),
(2, 3, 3, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY), 'ACTIVE'),
(3, 4, 2, NOW(), DATE_ADD(NOW(), INTERVAL 30 DAY), 'ACTIVE'),
(4, 5, 1, NOW(), DATE_ADD(NOW(), INTERVAL 3650 DAY), 'ACTIVE');

-- Payments
INSERT INTO `payments` (`payment_id`, `subscription_id`, `user_id`, `payment_method`, `sender_phone`, `transaction_id`, `amount`, `receipt_image`, `status`, `verified_by`, `verified_at`) VALUES
(1, 1, 2, 'BKASH', '01711223344', '9J4K2L8X10', 1200.00, 'uploads/payments/default-receipt.png', 'APPROVED', 1, NOW()),
(2, 2, 3, 'NAGAD', '01722334455', '8M5P3Q1Y22', 500.00, 'uploads/payments/default-receipt.png', 'APPROVED', 1, NOW()),
(3, 3, 4, 'BKASH', '01833445566', '7L2N9R4Z55', 199.00, 'uploads/payments/default-receipt.png', 'APPROVED', 1, NOW());

-- Realistic Bangladeshi Property Listings
INSERT INTO `properties` (`property_id`, `landlord_id`, `title`, `description`, `address`, `city`, `area`, `monthly_rent`, `property_type`, `bedrooms`, `bathrooms`, `balconies`, `floor_number`, `size_sqft`, `available_from`, `furnishing_status`, `amenities`, `contact_number`, `approval_status`, `listing_status`, `is_featured`) VALUES
(1, 2, 'Spacious South-Facing Family Apartment in Dhanmondi', 'Beautifully designed 3-bedroom luxury apartment with ample natural light, marble flooring, and modern kitchen fittings. Close to reputed schools, hospitals, and lakeside parks. 24/7 security with generator backup.', 'House #42, Road #9/A', 'Dhaka', 'Dhanmondi', 38000.00, 'APARTMENT', 3, 3, 2, 4, 1650, CURDATE(), 'SEMI_FURNISHED', 'Lift, Generator, CCTV, 24/7 Security, Intercom, Reserved Parking', '01711223344', 'APPROVED', 'ACTIVE', 1),
(2, 2, 'Modern 2-Bedroom Flat Near University Campus', 'Quiet and secure residential flat perfect for university staff, faculty, or small families. 5 minutes from UFTB main gate. Continuous water supply and pre-paid gas connection.', 'Block #B, College Road', 'Gazipur', 'Kaliakair', 14000.00, 'APARTMENT', 2, 2, 1, 3, 1050, CURDATE(), 'UNFURNISHED', 'Lift, Security Guard, 24/7 Water, Pre-paid Gas, Balcony', '01711223344', 'APPROVED', 'ACTIVE', 1),
(3, 3, 'Furnished Bachelor Room with Attached Bath & Balcony', 'Single executive bachelor room with personal balcony, attached high-commode bathroom, high-speed WiFi, and shared dining facilities. Ideal for IT professionals or university students.', 'Road #11, Sector #4', 'Dhaka', 'Uttara', 8500.00, 'SUBLET', 1, 1, 1, 5, 280, CURDATE(), 'FURNISHED', 'WiFi, Bed & Mattress, Wardrobe, Maid Service, Gas, Electricity Included', '01722334455', 'APPROVED', 'ACTIVE', 0),
(4, 3, 'Luxurious 4-Bedroom Apartment in Gulshan 2', 'Exclusive diplomatic zone residence featuring high ceilings, central air conditioning provisions, servant room with bath, basement car parking, and rooftop garden.', 'Road #68, Gulshan 2', 'Dhaka', 'Gulshan', 75000.00, 'APARTMENT', 4, 4, 3, 6, 2400, CURDATE(), 'FURNISHED', 'Lift, Full Generator Backup, Rooftop Swimming Pool, Gym, 2 Car Parking, Fire Safety', '01722334455', 'APPROVED', 'ACTIVE', 1),
(5, 2, 'Affordable 2-Bed Family Home in Mirpur 10', 'Well-ventilated flat within walking distance from Metro Rail Station (Mirpur 10). Titas line gas, safe residential neighborhood, near super shops and banks.', 'Section #10, Block #C', 'Dhaka', 'Mirpur', 16500.00, 'APARTMENT', 2, 2, 1, 2, 950, CURDATE(), 'UNFURNISHED', 'Titas Line Gas, Metro Rail Access, 24/7 Water, CCTV Surveillance', '01711223344', 'APPROVED', 'ACTIVE', 0),
(6, 3, 'Cozy Independent Villa in Joydebpur', 'Gated standalone house with private courtyard, fruit trees, garage, and rooftop terrace. Peaceful environment for serene family living.', 'Joydebpur Road', 'Gazipur', 'Joydebpur', 22000.00, 'HOUSE', 3, 3, 2, 1, 1800, CURDATE(), 'UNFURNISHED', 'Private Lawn, Garage, Water Tank, Deep Tube-well, Terrace', '01722334455', 'APPROVED', 'ACTIVE', 0),
(7, 2, 'Executive 3-Bed Apartment in Banani', 'Contemporary apartment situated on a peaceful residential street in Banani. Wooden flooring in master bedroom, Italian kitchen design, wide balconies.', 'Road #17, Block #E', 'Dhaka', 'Banani', 52000.00, 'APARTMENT', 3, 3, 2, 5, 1850, CURDATE(), 'SEMI_FURNISHED', 'Lift, Full Backup Generator, Smart Door Lock, 24/7 Security Guards, 1 Parking', '01711223344', 'APPROVED', 'ACTIVE', 1),
(8, 3, 'Commercial Showroom & Office Space', 'Open floor commercial space on prime main road frontage. Suitable for bank branch, IT firm, clinic, or corporate showroom.', 'Dhaka-Tangail Highway', 'Gazipur', 'Kaliakair', 45000.00, 'COMMERCIAL', 2, 2, 0, 1, 2100, CURDATE(), 'UNFURNISHED', 'Main Road Facing, Commercial Meter, 3 Phase Electricity, Elevator', '01722334455', 'PENDING', 'ACTIVE', 0);

-- Property Images
INSERT INTO `property_images` (`image_id`, `property_id`, `image_path`, `is_primary`) VALUES
(1, 1, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1),
(2, 2, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1),
(3, 3, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1),
(4, 4, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1),
(5, 5, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1),
(6, 6, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1),
(7, 7, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1),
(8, 8, 'uploads/properties/312e1391-36a0-4a03-8d0f-caefb94452b4.jpg', 1);

-- Rental Requests
INSERT INTO `rental_requests` (`request_id`, `property_id`, `tenant_id`, `landlord_id`, `request_type`, `preferred_visit_date`, `move_in_date`, `message`, `status`, `landlord_reply`) VALUES
(1, 1, 4, 2, 'VIEWING', DATE_ADD(CURDATE(), INTERVAL 2 DAY), DATE_ADD(CURDATE(), INTERVAL 15 DAY), 'Hello, we are a family of four and interested in this apartment. Can we visit on Friday afternoon?', 'APPROVED', 'Hello Tanvir, sure! Friday at 4:30 PM works great. Please call me when you arrive.'),
(2, 2, 4, 2, 'VIEWING', DATE_ADD(CURDATE(), INTERVAL 3 DAY), NULL, 'Looking for accommodation near UFTB campus. Would like to see the flat.', 'PENDING', NULL),
(3, 3, 5, 3, 'INQUIRY', DATE_ADD(CURDATE(), INTERVAL 1 DAY), DATE_ADD(CURDATE(), INTERVAL 7 DAY), 'Is this sublet available for female bachelors as well?', 'APPROVED', 'Yes, female students and professionals are welcome.');

-- Favorites
INSERT INTO `favorites` (`favorite_id`, `tenant_id`, `property_id`) VALUES
(1, 4, 1),
(2, 4, 2),
(3, 4, 7),
(4, 5, 3);

-- Notifications
INSERT INTO `notifications` (`notification_id`, `user_id`, `title`, `message`, `is_read`) VALUES
(1, 2, 'New Rental Inquiry', 'You have received a new viewing request from Tanvir Ahmed for your Dhanmondi apartment.', 1),
(2, 4, 'Rental Request Approved', 'Your viewing request for "Spacious South-Facing Family Apartment in Dhanmondi" has been approved.', 0),
(3, 2, 'Subscription Activated', 'Your Landlord Professional subscription has been activated for 30 days.', 1),
(4, 3, 'Subscription Activated', 'Your Landlord Starter subscription has been activated for 30 days.', 1);

-- Admin Activity Logs
INSERT INTO `admin_activity_logs` (`log_id`, `admin_id`, `action`, `target_info`, `created_at`) VALUES
(1, 1, 'APPROVE_PAYMENT', 'Approved payment #1 for User ID 2 (Landlord Professional)', NOW()),
(2, 1, 'APPROVE_PROPERTY', 'Approved property ID: 1 (Dhanmondi Apartment)', NOW()),
(3, 1, 'APPROVE_PROPERTY', 'Approved property ID: 2 (Gazipur Campus Flat)', NOW());

COMMIT;
