<?php
/**
 * API Auth : login et register → table clients.
 * Structure table clients : id, full_name, age, phone, email, address, location, location_lat, location_lng, location_label,
 * username, password_hash, is_active, created_at, reset_token, reset_expires
 */
require_once __DIR__ . '/config.php';

$input = json_decode(file_get_contents('php://input'), true) ?? [];

$action = $input['action'] ?? $_GET['action'] ?? '';

// ——— LOGIN : téléphone + mot de passe ———
if ($action === 'login') {
    $telephone = trim($input['telephone'] ?? '');
    $password = trim($input['password'] ?? '');
    if ($telephone === '' || $password === '') {
        echo json_encode(['success' => false, 'error' => 'Telephone and password required']);
        exit;
    }
    $stmt = $pdo->prepare("
        SELECT id, full_name, age, phone, email, address, location, location_lat, location_lng, location_label, username, password_hash
        FROM clients
        WHERE (phone = ? OR email = ?) AND COALESCE(is_active, 1) = 1
    ");
    $stmt->execute([$telephone, $telephone]);
    $user = $stmt->fetch(PDO::FETCH_ASSOC);
    if (!$user || !password_verify($password, $user['password_hash'] ?? '')) {
        echo json_encode(['success' => false, 'error' => 'Invalid credentials']);
        exit;
    }
    unset($user['password_hash']);
    // Réponse avec noms attendus par l'app Flutter
    $profile = [
        'id' => (int)$user['id'],
        'nom' => $user['full_name'] ?? '',
        'age' => (int)($user['age'] ?? 0),
        'telephone' => $user['phone'] ?? '',
        'mail' => $user['email'] ?? '',
        'adresseDomicile' => $user['address'] ?? '',
        'localisation' => $user['location_label'] ?? $user['location'] ?? '',
    ];
    echo json_encode(['success' => true, 'profile' => $profile]);
    exit;
}

// ——— REGISTER : création compte → insertion directe dans clients ———
if ($action === 'register') {
    $fullName = trim($input['nom'] ?? $input['full_name'] ?? '');
    $age = (int)($input['age'] ?? 0);
    $phone = trim($input['telephone'] ?? $input['phone'] ?? '');
    $email = trim($input['mail'] ?? $input['email'] ?? '');
    $address = trim($input['adresseDomicile'] ?? $input['address'] ?? '');
    $locationLabel = trim($input['localisation'] ?? $input['location_label'] ?? '');
    $password = trim($input['password'] ?? '');

    if ($fullName === '' || $email === '' || $password === '') {
        echo json_encode(['success' => false, 'error' => 'Missing required fields (nom, email, password)']);
        exit;
    }

    // Vérifier si email ou téléphone déjà utilisés
    $stmt = $pdo->prepare("SELECT id FROM clients WHERE email = ? OR (phone IS NOT NULL AND phone != '' AND phone = ?)");
    $stmt->execute([$email, $phone]);
    if ($stmt->fetch()) {
        echo json_encode(['success' => false, 'error' => 'Email or phone already registered']);
        exit;
    }

    // Générer username unique (ex: user25377756636)
    $username = 'user' . preg_replace('/\D/', '', $phone ?: $email);
    $stmt = $pdo->prepare("SELECT id FROM clients WHERE username = ?");
    $stmt->execute([$username]);
    $idx = 0;
    while ($stmt->fetch()) {
        $username = 'user' . preg_replace('/\D/', '', $phone ?: $email) . ($idx > 0 ? $idx : '') . substr(uniqid(), -4);
        $stmt->execute([$username]);
        $idx++;
    }

    $passwordHash = password_hash($password, PASSWORD_DEFAULT);

    $stmt = $pdo->prepare("
        INSERT INTO clients (full_name, age, phone, email, address, location_label, username, password_hash, is_active, created_at)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, 1, NOW())
    ");
    $stmt->execute([$fullName, $age, $phone ?: null, $email, $address, $locationLabel ?: null, $username, $passwordHash]);
    $id = (int)$pdo->lastInsertId();

    $profile = [
        'id' => $id,
        'nom' => $fullName,
        'age' => $age,
        'telephone' => $phone,
        'mail' => $email,
        'adresseDomicile' => $address,
        'localisation' => $locationLabel,
    ];
    echo json_encode(['success' => true, 'profile' => $profile]);
    exit;
}

echo json_encode(['success' => false, 'error' => 'Invalid action']);
