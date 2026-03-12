<?php
/**
 * Relation directe : payment_page / cart_page → tables orders, order_items.
 */
require_once __DIR__ . '/config.php';

$input = json_decode(file_get_contents('php://input'), true) ?? [];

$clientId = isset($input['client_id']) ? (int)$input['client_id'] : null;
$clientTelephone = trim($input['client_telephone'] ?? '');
$total = (int)($input['total'] ?? 0);
$paymentMethod = trim($input['payment_method'] ?? 'mobile');
$items = $input['items'] ?? [];

if ($total < 0 || !is_array($items) || count($items) === 0) {
    echo json_encode(['success' => false, 'error' => 'Invalid order data']);
    exit;
}

if ($clientId <= 0 && $clientTelephone !== '') {
    $stmt = $pdo->prepare("SELECT id FROM clients WHERE phone = ? LIMIT 1");
    $stmt->execute([$clientTelephone]);
    $row = $stmt->fetch(PDO::FETCH_ASSOC);
    if ($row) $clientId = (int)$row['id'];
}

try {
    $pdo->beginTransaction();

    $stmt = $pdo->prepare("INSERT INTO orders (client_id, total, status, payment_method, created_at) VALUES (?, ?, 'pending', ?, NOW())");
    $stmt->execute([$clientId ?: 0, $total, $paymentMethod]);
    $orderId = (int)$pdo->lastInsertId();

    $stmt = $pdo->prepare("INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES (?, ?, ?, ?)");
    foreach ($items as $item) {
        $productId = (int)($item['product_id'] ?? 0);
        $quantity = (int)($item['quantity'] ?? 0);
        $unitPrice = (int)($item['unit_price'] ?? 0);
        if ($productId > 0 && $quantity > 0) {
            $stmt->execute([$orderId, $productId, $quantity, $unitPrice]);
        }
    }

    $pdo->commit();
    echo json_encode(['success' => true, 'order_id' => $orderId]);
} catch (Exception $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
