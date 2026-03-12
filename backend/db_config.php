<?php
/**
 * Configuration base de données - Today Online
 * À placer sur votre serveur (même hébergement que phpMyAdmin).
 * Ne pas exposer ce fichier au public si possible (hors du DocumentRoot ou .htaccess).
 */
$DB_HOST = "https://auth-db1733.hstgr.io/index.php";
$DB_NAME = "u836180616_today";
$DB_USER = "u836180616_today";
$DB_PASS = "Ali756638@@//**today";

try {
    $pdo = new PDO(
        "mysql:host=" . $DB_HOST . ";dbname=" . $DB_NAME . ";charset=utf8mb4",
        $DB_USER,
        $DB_PASS,
        [
            PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
            PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC,
        ]
    );
} catch (PDOException $e) {
    header('Content-Type: application/json; charset=utf-8');
    http_response_code(500);
    echo json_encode(['success' => false, 'error' => 'Database connection failed']);
    exit;
}
