<?php
/**
 * Relation : like sur une publication → table publicite_likes.
 */
require_once __DIR__ . '/config.php';

$input = json_decode(file_get_contents('php://input'), true) ?? [];
$action = $input['action'] ?? $_GET['action'] ?? 'add';
$publiciteId = (int)($input['publicite_id'] ?? 0);
$clientId = (int)($input['client_id'] ?? 0);

if ($publiciteId <= 0 || $clientId <= 0) {
    echo json_encode(['success' => false, 'error' => 'publicite_id and client_id required']);
    exit;
}

try {
    if ($action === 'remove') {
        $stmt = $pdo->prepare("DELETE FROM publicite_likes WHERE publicite_id = ? AND client_id = ?");
        $stmt->execute([$publiciteId, $clientId]);
        $pdo->exec("UPDATE publicite_media SET likes_count = GREATEST(0, likes_count - 1), updated_at = NOW() WHERE id = $publiciteId");
        echo json_encode(['success' => true, 'liked' => false]);
    } else {
        $stmt = $pdo->prepare("INSERT IGNORE INTO publicite_likes (publicite_id, client_id, created_at) VALUES (?, ?, NOW())");
        $stmt->execute([$publiciteId, $clientId]);
        if ($stmt->rowCount() > 0) {
            $pdo->exec("UPDATE publicite_media SET likes_count = likes_count + 1, updated_at = NOW() WHERE id = $publiciteId");
        }
        echo json_encode(['success' => true, 'liked' => true]);
    }
} catch (Exception $e) {
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
