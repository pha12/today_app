<?php
/**
 * Relation : payment_page → tables payments, payment_items (enregistrement du paiement).
 */
require_once __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'error' => 'Method not allowed']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true) ?? [];
$orderId = (int)($input['order_id'] ?? 0);
$clientId = isset($input['client_id']) ? (int)$input['client_id'] : null;
$amount = (int)($input['amount'] ?? 0);
$method = trim($input['method'] ?? 'mobile');
$status = trim($input['status'] ?? 'completed');
$items = $input['items'] ?? [];

try {
    $pdo->beginTransaction();
    $stmt = $pdo->prepare("INSERT INTO payments (order_id, client_id, amount, method, status, created_at) VALUES (?, ?, ?, ?, ?, NOW())");
    $stmt->execute([$orderId ?: null, $clientId, $amount, $method, $status]);
    $paymentId = (int)$pdo->lastInsertId();

    $cols = $pdo->query("SHOW COLUMNS FROM payment_items")->fetchAll(PDO::FETCH_COLUMN);
    if (in_array('payment_id', $cols) && count($items) > 0) {
        $colPid = 'payment_id';
        $colProduct = in_array('product_id', $cols) ? 'product_id' : 'product_id';
        $colQty = in_array('quantity', $cols) ? 'quantity' : 'quantity';
        $colAmount = in_array('amount', $cols) ? 'amount' : (in_array('price', $cols) ? 'price' : 'amount');
        $stmt = $pdo->prepare("INSERT INTO payment_items ($colPid, $colProduct, $colQty, $colAmount) VALUES (?, ?, ?, ?)");
        foreach ($items as $it) {
            $stmt->execute([
                $paymentId,
                (int)($it['product_id'] ?? 0),
                (int)($it['quantity'] ?? 0),
                (int)($it['amount'] ?? 0),
            ]);
        }
    }
    $pdo->commit();
    echo json_encode(['success' => true, 'payment_id' => $paymentId]);
} catch (Exception $e) {
    if ($pdo->inTransaction()) $pdo->rollBack();
    echo json_encode(['success' => false, 'error' => $e->getMessage()]);
}
