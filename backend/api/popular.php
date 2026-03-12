<?php
/**
 * Relation : produits populaires → table popular (ou produits les plus vendus).
 */
require_once __DIR__ . '/config.php';

try {
    $stmt = $pdo->query("SHOW COLUMNS FROM popular");
    $cols = $stmt->fetchAll(PDO::FETCH_COLUMN);
    if (in_array('product_id', $cols)) {
        $stmt = $pdo->query("
            SELECT p.id, p.name, COALESCE(p.price, 0) AS price_fr, COALESCE(p.image_url, p.image, '') AS image_url,
                   COALESCE(p.description, '') AS description, p.category_id
            FROM popular pop
            JOIN products p ON p.id = pop.product_id
            ORDER BY pop.position ASC, pop.id ASC
            LIMIT 20
        ");
    } else {
        $stmt = $pdo->query("SELECT id, name, COALESCE(price, 0) AS price_fr, COALESCE(image, '') AS image_url, COALESCE(description, '') AS description, category_id FROM products ORDER BY id DESC LIMIT 12");
    }
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    foreach ($rows as &$r) {
        $r['price_fr'] = (int)($r['price_fr'] ?? 0);
        $r['category_id'] = isset($r['category_id']) ? (int)$r['category_id'] : null;
    }
    echo json_encode(['success' => true, 'data' => $rows]);
} catch (Exception $e) {
    echo json_encode(['success' => true, 'data' => []]);
}
