<?php
/**
 * Relation : partage d'une publication → table publicite_partages.
 */
require_once __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'error' => 'Method not allowed']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true) ?? [];
$publiciteId = (int)($input['publicite_id'] ?? 0);
$clientId = (int)($input['client_id'] ?? 0);

if ($publiciteId <= 0 || $clientId <= 0) {
    echo json_encode(['success' => false, 'error' => 'publicite_id and client_id required']);
    exit;
}

try {
    $stmt = $pdo->prepare("INSERT INTO publicite_partages (publicite_id, client_id, created_at) VALUES (?, ?, NOW())");
    $stmt->execute([$publiciteId, $clientId]);
    $id = (int)$pdo->lastInsertId();
    $pdo->exec("UPDATE publicite_media SET shares_count = shares_count + 1, updated_at = NOW() WHERE id = $publiciteId");
    echo json_encode(['success' => true, 'id' => $id]);
} catch (Exception $e) {
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
