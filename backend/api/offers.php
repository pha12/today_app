<?php
/**
 * Relation : Promos / offres → table offers.
 */
require_once __DIR__ . '/config.php';

try {
    $stmt = $pdo->query("
        SELECT id, name, discount, start_date, end_date, is_active, created_at
        FROM offers
        WHERE COALESCE(is_active, 1) = 1
        ORDER BY id DESC
    ");
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
    $rows = [];
}
echo json_encode(['success' => true, 'data' => $rows]);
