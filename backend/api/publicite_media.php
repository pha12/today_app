<?php
/**
 * Relation directe : publication média (ads_page) → table publicite_media.
 * Lorsqu'un utilisateur publie un média, les données sont enregistrées directement en base.
 */
require_once __DIR__ . '/config.php';

$input = json_decode(file_get_contents('php://input'), true) ?? [];
$action = $input['action'] ?? $_GET['action'] ?? '';

// ——— POST : publier un nouveau média (insertion directe en base) ———
if ($_SERVER['REQUEST_METHOD'] === 'POST' && ($action === 'create' || $action === '')) {
    $clientId = isset($input['client_id']) ? (int)$input['client_id'] : null;
    $mediaType = trim($input['media_type'] ?? 'image');
    $mediaUrl = trim($input['media_url'] ?? '');
    $thumbnailUrl = trim($input['thumbnail_url'] ?? '');
    $description = trim($input['description'] ?? '');

    if ($mediaUrl === '' || $clientId === null || $clientId <= 0) {
        echo json_encode(['success' => false, 'error' => 'client_id and media_url required']);
        exit;
    }

    try {
        $stmt = $pdo->prepare("
            INSERT INTO publicite_media (client_id, media_type, media_url, thumbnail_url, description, likes_count, comments_count, shares_count, is_active, created_at, updated_at)
            VALUES (?, ?, ?, ?, ?, 0, 0, 0, 1, NOW(), NOW())
        ");
        $stmt->execute([$clientId, $mediaType, $mediaUrl, $thumbnailUrl, $description]);
        $id = (int)$pdo->lastInsertId();
        echo json_encode(['success' => true, 'id' => $id]);
    } catch (Exception $e) {
        echo json_encode(['success' => false, 'error' => $e->getMessage()]);
    }
    exit;
}

// ——— GET : liste des médias publiés (avec nom client) ———
try {
    $stmt = $pdo->query("
        SELECT pm.id, pm.client_id, pm.media_type, pm.media_url, pm.thumbnail_url, pm.description,
               pm.likes_count, pm.comments_count, pm.shares_count, pm.is_active, pm.created_at, pm.updated_at,
               COALESCE(c.full_name, CONCAT('Client ', pm.client_id)) AS client_nom,
               COALESCE(c.email, '') AS client_mail
        FROM publicite_media pm
        LEFT JOIN clients c ON c.id = pm.client_id
        WHERE COALESCE(pm.is_active, 1) = 1
        ORDER BY pm.created_at DESC
    ");
    $rows = $stmt->fetchAll(PDO::FETCH_ASSOC);
} catch (Exception $e) {
    $rows = [];
}
echo json_encode(['success' => true, 'data' => $rows]);
