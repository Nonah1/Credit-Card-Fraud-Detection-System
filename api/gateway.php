<?php
// api/gateway.php - HTTP entry point, hands off to fraud_engine.php
require_once 'dbconn.php';
require_once 'fraud_engine.php';

ini_set('display_errors', 1);
error_reporting(E_ALL);

header('Content-Type: application/json');

if ($conn->connect_error) {
    echo json_encode([
        "status" => "error",
        "message" => "Database Connection Failed: " . $conn->connect_error
    ]);
    exit;
}

if ($_SERVER["REQUEST_METHOD"] !== "POST") {
    echo json_encode(["status" => "error", "message" => "Invalid request method"]);
    exit;
}

$data = json_decode(file_get_contents("php://input"), true);

if (!$data) {
    echo json_encode(["status" => "error", "message" => "Invalid JSON"]);
    exit;
}

$card_id = (int)($data['card_id'] ?? 0);
$merchant_id = (int)($data['merchant_id'] ?? 0);
$amount_val = (float)($data['amount'] ?? 0);

$result = run_fraud_evaluation($conn, $card_id, $merchant_id, $amount_val);

echo json_encode($result);
?>