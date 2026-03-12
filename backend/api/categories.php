<?php
require_once __DIR__ . '/config.php';

$stmt = $pdo->query("
    SELECT id, name,
           COALESCE(slug, LOWER(REPLACE(REPLACE(name, ' ', '-'), '''', ''))) AS slug
    FROM categories
    ORDER BY name
");
$rows = $stmt->fetchAll(PDO::FETCH_ASSOC);

echo json_encode(['success' => true, 'data' => $rows]);
