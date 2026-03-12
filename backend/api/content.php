<?php
/**
 * Relation directe : page Promo du jour (home) → table content.
 * Retourne les contenus actifs (is_active = 1) pour le slider Promo du jour.
 */
require_once __DIR__ . '/config.php';

$stmt = $pdo->query("
    SELECT id, title, image, is_active, created_at
    FROM content
    WHERE is_active = 1
    ORDER BY created_at DESC
");
$rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode(['success' => true, 'data' => $rows]);
