<?php
/**
 * API Produits — relation home_page / liste produits.
 * Proxy vers l'API distante : https://testetodayonligne.todayonlineshop.com/admin/api_products.php
 * Réponse : { "success": true, "data": [ { id, name, price, image, description, category_id, ... } ] }
 */
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    http_response_code(200);
    exit;
}

$remoteUrl = 'https://testetodayonligne.todayonlineshop.com/admin/api_products.php';
if (!empty($_GET)) {
    $remoteUrl .= '?' . http_build_query($_GET);
}

$ctx = stream_context_create([
    'http' => [
        'method' => 'GET',
        'timeout' => 15,
        'header' => "Accept: application/json\r\n",
    ],
]);

$json = @file_get_contents($remoteUrl, false, $ctx);
if ($json === false) {
    http_response_code(502);
    echo json_encode(['success' => false, 'error' => 'Proxy unable to fetch products', 'data' => []]);
    exit;
}

echo $json;
