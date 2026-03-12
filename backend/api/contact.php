<?php
/**
 * Relation : formulaire contact / page contact → table contact_messages.
 */
require_once __DIR__ . '/config.php';

if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    echo json_encode(['success' => false, 'error' => 'Method not allowed']);
    exit;
}

$input = json_decode(file_get_contents('php://input'), true) ?? [];
$name = trim($input['name'] ?? '');
$email = trim($input['email'] ?? '');
$phone = trim($input['phone'] ?? '');
$message = trim($input['message'] ?? '');

if ($message === '') {
    echo json_encode(['success' => false, 'error' => 'Message required']);
    exit;
}

try {
    $stmt = $pdo->prepare("INSERT INTO contact_messages (name, email, phone, message, created_at) VALUES (?, ?, ?, ?, NOW())");
    $stmt->execute([$name, $email, $phone, $message]);
    echo json_encode(['success' => true, 'id' => (int)$pdo->lastInsertId()]);
} catch (Exception $e) {
    $cols = $pdo->query("SHOW COLUMNS FROM contact_messages")->fetchAll(PDO::FETCH_COLUMN);
    $cName = in_array('name', $cols) ? 'name' : 'nom';
    $cEmail = in_array('email', $cols) ? 'email' : 'mail';
    $cPhone = in_array('phone', $cols) ? 'phone' : 'telephone';
    $cMsg = in_array('message', $cols) ? 'message' : 'content';
    $stmt = $pdo->prepare("INSERT INTO contact_messages ($cName, $cEmail, $cPhone, $cMsg, created_at) VALUES (?, ?, ?, ?, NOW())");
    $stmt->execute([$name, $email, $phone, $message]);
    echo json_encode(['success' => true, 'id' => (int)$pdo->lastInsertId()]);
}
