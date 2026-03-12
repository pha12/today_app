<?php
/**
 * Relation : commentaire sur une publication → table publicite_commentaires.
 */
require_once __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'error' => 'Method not allowed']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true) ?? [];
$publiciteId = (int)($input['publicite_id'] ?? 0);
$clientId = (int)($input['client_id'] ?? 0);
$commentaire = trim($input['commentaire'] ?? '');

if ($publiciteId <= 0 || $clientId <= 0 || $commentaire === '') {
    echo json_encode(['success' => false, 'error' => 'publicite_id, client_id and commentaire required']);
    exit;
}

try {
    $stmt = $pdo->prepare("INSERT INTO publicite_commentaires (publicite_id, client_id, commentaire, created_at) VALUES (?, ?, ?, NOW())");
    $stmt->execute([$publiciteId, $clientId, $commentaire]);
    $id = (int)$pdo->lastInsertId();
    $pdo->exec("UPDATE publicite_media SET comments_count = comments_count + 1, updated_at = NOW() WHERE id = $publiciteId");
    echo json_encode(['success' => true, 'id' => $id]);
} catch (Exception $e) {
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
