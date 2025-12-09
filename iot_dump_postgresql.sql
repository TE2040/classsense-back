-- iot_dump_postgresql_corrected.sql
-- Compatible PostgreSQL schema and data for ClassSense
-- Uses INSERT statements to avoid COPY formatting issues

-- NOTE: This assumes the 'iotdb' database and 'iotuser' user already exist.
-- Run this AFTER ensuring the database and user are created by docker-compose.

-- Connect to the 'iotdb' database before running this script.
-- In psql: \c iotdb

-- WARNING: Foreign Key constraints referencing 'node'/'nodes' might need adjustment
-- based on which 'node' table you decide to use. This script uses 'nodes' primarily.

-- Drop tables if they exist (optional, for clean re-import)
-- Use with caution, this deletes existing data!
-- DROP TABLE IF EXISTS sensors;
-- DROP TABLE IF EXISTS nodes; -- Use 'nodes' table
-- DROP TABLE IF EXISTS node;  -- Keep 'node' table structure if needed separately
-- DROP TABLE IF EXISTS alerts;
-- DROP TABLE IF EXISTS gateway;
-- DROP TABLE IF EXISTS users;
-- DROP TABLE IF EXISTS "user"; -- Quoted due to reserved word potential

-- Create Tables

CREATE TABLE gateway (
    id BIGSERIAL PRIMARY KEY,
    address_or_location VARCHAR(255),
    ip_address VARCHAR(255) NOT NULL,
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    mac_address VARCHAR(255) NOT NULL,
    mark_or_model VARCHAR(255),
    name VARCHAR(255) NOT NULL
);

CREATE TABLE nodes (
    id BIGSERIAL PRIMARY KEY,
    address_or_location VARCHAR(255),
    ip_address VARCHAR(255),
    latitude DOUBLE PRECISION NOT NULL,
    longitude DOUBLE PRECISION NOT NULL,
    mac_address VARCHAR(255),
    mark_or_model VARCHAR(255),
    name VARCHAR(255),
    gateway_id BIGINT NOT NULL -- REFERENCES gateway(id) -- Add FK later if needed
);

-- Create the 'node' table as well, although data seems to go into 'nodes'
CREATE TABLE node (
    id BIGSERIAL PRIMARY KEY,
    address_or_location VARCHAR(255),
    ip_address VARCHAR(255),
    latitude DOUBLE PRECISION,
    longitude DOUBLE PRECISION,
    mac_address VARCHAR(255) NOT NULL,
    mark_or_model VARCHAR(255),
    name VARCHAR(255) NOT NULL,
    gateway_id BIGINT NOT NULL -- REFERENCES gateway(id) -- Add FK later if needed
);

CREATE TABLE alerts (
    id BIGSERIAL PRIMARY KEY,
    type VARCHAR(255),
    value REAL NOT NULL,
    description VARCHAR(255),
    threshold REAL NOT NULL,
    "timestamp" TIMESTAMP(6) WITHOUT TIME ZONE,
    device VARCHAR(255)
);

-- Create a unified 'users' table, incorporating roles.
-- The original dump had 'user' (no role) and 'users' (with role).
-- We'll prioritize 'users' table structure.
CREATE TABLE users (
    id BIGSERIAL PRIMARY KEY, -- Add a proper serial ID for Postgres
    username VARCHAR(255) NOT NULL UNIQUE, -- Use 'username' for clarity
    password VARCHAR(255) NOT NULL,
    role VARCHAR(255) DEFAULT 'USER',
    version BIGINT
);

CREATE TABLE sensors (
    id BIGSERIAL PRIMARY KEY,
    node_id BIGINT NOT NULL, -- REFERENCES nodes(id), -- Reference 'nodes'
    name VARCHAR(255) NOT NULL,
    type VARCHAR(255) NOT NULL,
    measurement_type VARCHAR(255) NOT NULL,
    measurement_unit VARCHAR(255),
    measurement_value DOUBLE PRECISION,
    precision_col DOUBLE PRECISION, -- Renamed from 'precision' to avoid keyword
    threshold DOUBLE PRECISION,
    sensor_precision DOUBLE PRECISION,
    _precision DOUBLE PRECISION -- Kept as is, consider renaming
);

-- Insert Data
-- Gateway Data
INSERT INTO gateway (id, address_or_location, ip_address, latitude, longitude, mac_address, mark_or_model, name) VALUES
(2, 'Location 2', '192.168.2.1', 40.7128, -74.006, '00:14:22:01:23:46', 'Model B', 'New Gateway'),
(3, 'Location 4', '192.168.2.3', 42.7128, -76.006, '00:14:22:01:23:48', 'Model D', 'Gateway2'),
(4, 'Tunis', '192.168.0.1', 36.8065, 10.1815, '00:11:22:33:44:55', 'ModelX', 'Gateway 1'),
(5, 'ghddgh', '12.32.65.36', 4, 7, '55:45:45', 'mlkj', 'touziiii');

-- Nodes Data (using 'nodes' table)
INSERT INTO nodes (id, address_or_location, ip_address, latitude, longitude, mac_address, mark_or_model, name, gateway_id) VALUES
(2, 'Tunis city', '192.168.2.10', 36.8065, 10.1815, '00:14:22:01:23:50', 'Model X', 'Node 1', 2),
(3, 'Nabeul', '192.168.0.1', 36.451, 10.735, '00:14:22:01:23:45', 'Model K', 'Node2', 3),
(4, 'bizerte', '198.168.14.2', 37.2744, 9.8739, '25:54:25:23', 'Model V', 'Node 3', 2);

-- Node Data (original 'node' table - seems minimal)
INSERT INTO node (id, address_or_location, ip_address, latitude, longitude, mac_address, mark_or_model, name, gateway_id) VALUES
(2, 'Location 1', '192.168.2.10', 40.7128, -74.006, '00:14:22:01:23:50', 'Model X', 'Node 1', 2);

-- Alerts Data
INSERT INTO alerts (id, type, value, description, threshold, "timestamp", device) VALUES
(30, 'temperature', 29.8925, 'High temperature alert', 28, '2025-04-30 11:08:48.000000', 'Capteur Température1'),
(31, 'temperature', 29.5338, 'High temperature alert', 28, '2025-04-30 11:09:18.000000', 'CapteurTempérature1'),
(32, 'temperature', 28.3308, 'High temperature alert', 28, '2025-04-30 11:10:18.000000', 'CapteurTempérature1'),
(33, 'temperature', 28.6305, 'High temperature alert', 28, '2025-04-30 11:11:48.000000', 'CapteurTempérature1'),
(34, 'temperature', 28.5848, 'High temperature alert', 28, '2025-04-30 11:13:18.000000', 'CapteurTempérature1'),
(38, 'temperature', 29.042, 'High temperature alert', 28, '2025-04-30 11:32:53.000000', 'ESP32'),
(39, 'temperature', 28.875, 'High temperature alert', 28, '2025-04-30 11:34:28.000000', 'ESP32'),
(40, 'temperature', 29.7871, 'High temperature alert', 28, '2025-04-30 11:40:33.000000', 'CapteurTempérature1'),
(41, 'temperature', 29.2715, 'High temperature alert', 28, '2025-04-30 11:44:33.000000', 'CapteurTempérature1'),
(42, 'temperature', 28.576, 'High temperature alert', 28, '2025-04-30 11:49:23.000000', 'CapteurTempérature1'),
(43, 'temperature', 29.109, 'High temperature alert', 28, '2025-04-30 11:49:53.000000', 'CapteurTempérature1'),
(44, 'temperature', 28.9999, 'High temperature alert', 28, '2025-04-30 11:52:53.000000', 'CapteurTempérature1'),
(45, 'temperature', 29.116, 'High temperature alert', 28, '2025-04-30 12:10:53.000000', 'CapteurTempérature1'),
(46, 'temperature', 28.2358, 'High temperature alert', 28, '2025-04-30 12:12:53.000000', 'CapteurTempérature1'),
(47, 'temperature', 29.1713, 'High temperature alert', 28, '2025-04-30 12:15:23.000000', 'CapteurTempérature1'),
(48, 'temperature', 29.3821, 'High temperature alert', 28, '2025-04-30 12:17:23.000000', 'CapteurTempérature1'),
(49, 'temperature', 29.2123, 'High temperature alert', 28, '2025-04-30 12:17:53.000000', 'CapteurTempérature1'),
(50, 'temperature', 29.2097, 'High temperature alert', 28, '2025-04-30 12:22:53.000000', 'CapteurTempérature1'),
(51, 'temperature', 29.833, 'High temperature alert', 28, '2025-04-30 12:23:53.000000', 'CapteurTempérature1'),
(52, 'temperature', 29.3118, 'High temperature alert', 28, '2025-04-30 12:24:23.000000', 'CapteurTempérature1'),
(53, 'temperature', 28.1365, 'High temperature alert', 28, '2025-05-01 22:07:04.000000', 'CapteurTempérature1'),
(54, 'temperature', 29.245, 'High temperature alert', 28, '2025-05-01 22:08:34.000000', 'CapteurTempérature1'),
(55, 'temperature', 28.7285, 'High temperature alert', 28, '2025-05-01 22:10:34.000000', 'CapteurTempérature1'),
(56, 'temperature', 29.3658, 'High temperature alert', 28, '2025-05-01 22:11:04.000000', 'CapteurTempérature1'),
(57, 'temperature', 28.5688, 'High temperature alert', 28, '2025-05-01 22:12:04.000000', 'Capteur Température1'),
(58, 'temperature', 29.2724, 'High temperature alert', 28, '2025-05-01 22:13:29.000000', 'CapteurTempérature1'),
(59, 'temperature', 29.4752, 'High temperature alert', 28, '2025-05-01 22:16:29.000000', 'CapteurTempérature1'),
(60, 'temperature', 28.0807, 'High temperature alert', 28, '2025-05-01 22:20:29.000000', 'CapteurTempérature1'),
(61, 'temperature', 28.319, 'High temperature alert', 28, '2025-05-01 22:25:59.000000', 'CapteurTempérature1'),
(62, 'temperature', 29.5536, 'High temperature alert', 28, '2025-05-01 22:26:58.000000', 'CapteurTempérature1'),
(63, 'temperature', 29.4036, 'High temperature alert', 28, '2025-05-01 22:27:29.000000', 'CapteurTempérature1'),
(64, 'temperature', 29.5143, 'High temperature alert', 28, '2025-05-01 22:31:29.000000', 'CapteurTempérature1'),
(65, 'temperature', 28.4981, 'High temperature alert', 28, '2025-05-04 12:23:26.000000', 'CapteurTempérature1'),
(66, 'temperature', 28.0087, 'High temperature alert', 28, '2025-05-04 12:25:26.000000', 'CapteurTempérature1'),
(67, 'temperature', 29.7201, 'High temperature alert', 28, '2025-05-04 12:27:26.000000', 'CapteurTempérature1'),
(68, 'temperature', 28.0811, 'High temperature alert', 28, '2025-05-04 12:28:56.000000', 'CapteurTempérature1'),
(69, 'temperature', 29.4539, 'High temperature alert', 28, '2025-05-04 12:31:56.000000', 'CapteurTempérature1'),
(70, 'temperature', 28.8705, 'High temperature alert', 28, '2025-05-04 12:33:26.000000', 'CapteurTempérature1'),
(71, 'temperature', 28.2081, 'High temperature alert', 28, '2025-05-04 12:33:56.000000', 'CapteurTempérature1'),
(72, 'temperature', 29.3834, 'High temperature alert', 28, '2025-05-04 12:34:56.000000', 'CapteurTempérature1'),
(73, 'temperature', 29.9884, 'High temperature alert', 28, '2025-05-04 12:35:56.000000', 'CapteurTempérature1'),
(74, 'temperature', 29.8198, 'High temperature alert', 28, '2025-05-04 12:38:26.000000', 'CapteurTempérature1'),
(75, 'temperature', 29.3658, 'High temperature alert', 28, '2025-05-04 12:38:56.000000', 'CapteurTempérature1'),
(76, 'temperature', 28.1458, 'High temperature alert', 28, '2025-05-04 12:39:56.000000', 'CapteurTempérature1'),
(77, 'temperature', 29.8229, 'High temperature alert', 28, '2025-05-04 12:41:56.000000', 'CapteurTempérature1'),
(78, 'temperature', 29.993, 'High temperature alert', 28, '2025-05-04 12:42:26.000000', 'CapteurTempérature1'),
(79, 'temperature', 29.3702, 'High temperature alert', 28, '2025-05-04 13:16:16.000000', 'CapteurTempérature1'),
(80, 'temperature', 28.669, 'High temperature alert', 28, '2025-05-07 10:10:56.000000', 'CapteurTempérature1'),
(81, 'temperature', 29.0582, 'High temperature alert', 28, '2025-05-07 14:07:31.000000', 'Capteur Température1');

-- Sensors Data
INSERT INTO sensors (id, node_id, name, type, measurement_type, measurement_unit, measurement_value, precision_col, threshold, sensor_precision, _precision) VALUES
(6, 2, 'Capteur Température1', 'Température', 'Température ambiante', 'Celsius', 22.5, NULL, 30, NULL, NULL),
(17, 2, 'Khmili Mohamed', 'monta', 'jj', 'jj', 5, NULL, 7, 1, NULL),
(18, 2, 'Capteur Gaz1', 'mq135', 'presion', 'ppm', 50, 1, 700, 1, 1);

-- Users Data (Combined from 'user' and 'users' tables)
-- Prioritizing 'users' table for roles. Handling potential duplicates.
INSERT INTO users (username, password, role, version) VALUES
('aaa', '$2a$10$VsEC3kBP0mW2NP1aYkvYhuGidojNE3k6jrXvUYhMpFGhzQJIhcxf6', 'USER', NULL),
('admin1', '$2a$10$CynaVuVPxzfjvyIuvytMieyBuvfToy37JbgKZVXfOQuonZpVoRK6.', 'ADMIN', NULL),
('admin2', '$2a$10$u8ezviLgs1iozNQJaehfGOklNFQnB0LWGrKmlwWj2fDWnGOCMyVUO', 'ADMIN', NULL),
('admin3', '$2a$10$6.yAVR9ERjMdZQIwFaWmaePbmEFwngkXdmSB0XjcgWhKBYxYTd0Y6', 'USER', NULL),
('adminnnn', '1234', 'ADMIN', NULL),
('alice', '$2a$10$5pS6b2z0g8Yr2/eYnI0dx.vO2AIgZBOtAd5LZ4mhoDQccM1YT3rOW', 'USER', NULL),
('JBAL', '$2a$10$gOuPWIgjJR5a.eSCh05NyOr5uUClgfz1J.QlwzikkQSYuBJ2J8s/y', 'USER', NULL),
('sal', 'say1234', 'ADMIN', NULL),
('3', '$2a$10$9dLQA0QJo0fC40gYSur8LeopJHgpY4iK5jdVO9AjN/5Zy6yLioUXO', 'USER', NULL),
-- Add users from the 'user' table that are NOT in 'users' table or handle conflicts
-- (This is simplified, real merge would be more complex)
('admin', '$2a$10$q1W3Ei22OAGTT5SLzgXyGu0OryLTjnZRPdBNrqyj./iWvaSOFp.Zi', 'ADMIN', NULL), -- Assuming admin gets ADMIN role
('bbb', '$2a$10$ybXjJUWFSUQfdqCg3SB44uiOxV0qBbBtsY2T3rHsZxkQORw3yE2jG', 'USER', NULL),
('med', '$2a$10$84Uiwqbbz2RnV0PcjHfTj.9cSreUY9lq9f1qR.pjrkJxsfu7udsf6', 'USER', NULL);

-- Set sequence values (optional, but good practice)
-- PostgreSQL usually handles this automatically with SERIAL/BIGSERIAL
-- SELECT setval('alerts_id_seq', 81); -- Or MAX(id) + 1
-- SELECT setval('gateway_id_seq', 6);
-- SELECT setval('nodes_id_seq', 4);
-- SELECT setval('node_id_seq', 4);
-- SELECT setval('sensors_id_seq', 19);
-- SELECT setval('users_id_seq', (SELECT MAX(id) FROM users)); -- Adjust if needed

-- PostgreSQL database dump completecd backend
