<?php
/**
 * Relation : home ou autres pages → table public_banners.
 */
require_once __DIR__ . '/config.php';

try {
    $stmt = $pdo->query("
        SELECT id, COALESCE(title, '') AS title, COALESCE(image, '') AS image, COALESCE(link, '') AS link,
               COALESCE(position, 0) AS position, COALESCE(is_active, 1) AS is_active, created_at
        FROM public_banners
        WHERE COALESCE(is_active, 1) = 1
        ORDER BY position ASC, id ASC
    ");
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
    $rows = [];
}
echo json_encode(['success' => true, 'data' => $rows]);
