<?php
/**
 * Relation : filtres / catalogue → table brands.
 */
require_once __DIR__ . '/config.php';

try {
    $stmt = $pdo->query("
        SELECT id, name, COALESCE(slug, '') AS slug, COALESCE(image, '') AS image
        FROM brands
        ORDER BY name
    ");
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
    $rows = [];
}
echo json_encode(['success' => true, 'data' => $rows]);
