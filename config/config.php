<?php
/**
 * PustakaPro - Global Configuration
 * Kolej Breyer Gombak Library System
 */

// Error reporting (development)
error_reporting(E_ALL);
ini_set('display_errors', 1);

// Timezone
date_default_timezone_set('Asia/Kuala_Lumpur');

// Site URL detection
$protocol = (!empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off') ? 'https' : 'http';
$host = $_SERVER['HTTP_HOST'] ?? 'localhost';
$basePath = '/php_pustakapro/php_pustakapro';

define('BASE_URL', $protocol . '://' . $host . $basePath);
define('ASSETS_URL', BASE_URL . '/assets');
define('UPLOADS_URL', BASE_URL . '/uploads');
define('UPLOADS_PATH', __DIR__ . '/../uploads');

// Site Info
define('SITE_NAME', 'PustakaPro');
define('SITE_TAGLINE', 'Library Management System');
define('COLLEGE_NAME', 'Kolej Breyer Gombak');
define('SITE_EMAIL', 'admin@pustakapro.edu.my');
define('SITE_PHONE', '+603-1234 5678');
define('SITE_ADDRESS', 'Jalan Gombak, 53100 Gombak, Selangor');

// Library Rules
define('BORROW_DURATION_DAYS', 14);
define('MAX_BOOKS_PER_USER', 5);
define('FINE_PER_DAY', 1.00);
define('CURRENCY', 'RM');
define('RESERVATION_VALIDITY_DAYS', 3);

// Security
define('CSRF_TOKEN_NAME', 'pustakapro_csrf');
define('SESSION_NAME', 'PUSTAKAPRO_SESSION');

// Start session
if (session_status() === PHP_SESSION_NONE) {
    session_name(SESSION_NAME);
    session_start();
}

// Load core
require_once __DIR__ . '/database.php';
require_once __DIR__ . '/../includes/helpers.php';
require_once __DIR__ . '/../includes/auth.php';
