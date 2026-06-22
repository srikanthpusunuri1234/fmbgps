CREATE DATABASE IF NOT EXISTS `traccar` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE `traccar`;

CREATE TABLE IF NOT EXISTS `devices` (
    `id` INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    `imei` VARCHAR(15) NOT NULL UNIQUE,
    `vehicle_name` VARCHAR(50) NOT NULL,
    `license_plate` VARCHAR(20) DEFAULT NULL,
    `status` ENUM('active', 'inactive') DEFAULT 'active',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_imei` (`imei`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE IF NOT EXISTS `gps_logs` (
    `id` BIGINT UNSIGNED AUTO_INCREMENT,
    `device_id` INT UNSIGNED NOT NULL,
    `device_time` DATETIME NOT NULL,
    `server_time` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `latitude` DECIMAL(10, 8) NOT NULL,
    `longitude` DECIMAL(11, 8) NOT NULL,
    `location` POINT NOT NULL SRID 4326,
    `speed` SMALLINT UNSIGNED NOT NULL COMMENT 'Speed in km/h',
    `angle` SMALLINT UNSIGNED NOT NULL COMMENT 'Heading 0-360',
    `altitude` SMALLINT NOT NULL,
    `satellites` TINYINT UNSIGNED NOT NULL,
    `io_elements` JSON DEFAULT NULL,
    PRIMARY KEY (`id`, `device_time`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci
PARTITION BY RANGE COLUMNS(`device_time`) (
    PARTITION p2026_m06 VALUES LESS THAN ('2026-07-01'),
    PARTITION p2026_m07 VALUES LESS THAN ('2026-08-01'),
    PARTITION p2026_m08 VALUES LESS THAN ('2026-09-01'),
    PARTITION p_future VALUES LESS THAN (MAXVALUE)
);

CREATE INDEX `idx_device_time` ON `gps_logs` (`device_id`, `device_time` DESC);
CREATE SPATIAL INDEX `idx_spatial_location` ON `gps_logs` (`location`);
