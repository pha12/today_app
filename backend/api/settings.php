<?php
/**
 * Relation : config app → table settings (clé-valeur).
 */
require_once __DIR__ . '/config.php';

try {
    $stmt = $pdo->query("SELECT * FROM settings");
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
    $out = [];
    foreach ($rows as $r) {
        $key = $r['key'] ?? $r['name'] ?? $r['setting_key'] ?? '';
        $val = $r['value'] ?? $r['val'] ?? $r['setting_value'] ?? '';
        if ($key !== '') $out[$key] = $val;
    }
    echo json_encode(['success' => true, 'data' => $out]);
} catch (Exception $e) {
    echo json_encode(['success' => true, 'data' => (object)[]]);
}
