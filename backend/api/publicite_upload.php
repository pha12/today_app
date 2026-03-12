<?php
/**
 * Upload fichier (image/vidéo) pour publicite_media.
 * Enregistre dans uploads/publicite/ et retourne l'URL.
 */
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

require_once __DIR__ . '/../db_config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !isset($_FILES['file'])) {
    echo json_encode(['success' => false, 'error' => 'No file']);
    exit;
}

$file = $_FILES['file'];
$clientId = (int)($_POST['client_id'] ?? 0);

if ($file['error'] !== UPLOAD_ERR_OK || $clientId <= 0) {
    echo json_encode(['success' => false, 'error' => 'Upload error or client_id required']);
    exit;
}

$uploadDir = ($_SERVER['DOCUMENT_ROOT'] ?? dirname(__DIR__, 2)) . '/uploads/publicite/';
if (!is_dir($uploadDir)) {
    mkdir($uploadDir, 0755, true);
}

$ext = pathinfo($file['name'], PATHINFO_EXTENSION) ?: 'jpg';
$ext = preg_replace('/[^a-zA-Z0-9]/', '', strtolower($ext));
$name = 'pm_' . time() . '_' . $clientId . '.' . $ext;
$path = $uploadDir . $name;

if (!move_uploaded_file($file['tmp_name'], $path)) {
    echo json_encode(['success' => false, 'error' => 'Move failed']);
    exit;
}

$scheme = (isset($_SERVER['HTTPS']) && $_SERVER['HTTPS'] === 'on') ? 'https' : 'http';
$host = $_SERVER['HTTP_HOST'] ?? '';
$scriptDir = dirname($_SERVER['SCRIPT_NAME'] ?? '/'); // ex: /today_api/api
$apiBase = dirname($scriptDir); // ex: /today_api
$baseUrl = $scheme . '://' . $host . rtrim($apiBase, '/') . '/';
$mediaUrl = $baseUrl . 'uploads/publicite/' . $name;
echo json_encode(['success' => true, 'media_url' => $mediaUrl, 'file' => 'uploads/publicite/' . $name]);
