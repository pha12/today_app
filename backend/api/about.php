<?php
/**
 * Relation : page À propos → table about.
 */
require_once __DIR__ . '/config.php';

try {
    $stmt = $pdo->query("SELECT * FROM about ORDER BY id ASC LIMIT 1");
    $row = $stmt->fetch(PDO::FETCH_ASSOC);
    echo json_encode(['success' => true, 'data' => $row ?: (object)[]]);
} catch (Exception $e) {
    echo json_encode(['success' => true, 'data' => (object)[]]);
}
