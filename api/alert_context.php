<?php
require_once 'session_setup.php';
require_once 'dbconn.php';

header('Content-Type: application/json');

if (!isset($_SESSION['user_id'])) {
    http_response_code(401);
    echo json_encode(["status" => "error", "message" => "Unauthorized"]);
    exit();
}

$alert_id = isset($_GET['alert_id']) ? (int)$_GET['alert_id'] : 0;

if ($alert_id <= 0) {
    echo json_encode(["status" => "error", "message" => "Invalid alert id"]);
    exit();
}

// Locate the transaction, card, and fraud_results row behind this alert
$stmt = $conn->prepare("
    SELECT t.id AS transaction_id, t.card_id, t.transaction_time, fr.id AS fraud_result_id
    FROM fraud_alert fa
    JOIN transactions t ON fa.transaction_id = t.id
    LEFT JOIN fraud_results fr ON fr.transaction_id = t.id
    WHERE fa.id = ?
");
$stmt->bind_param("i", $alert_id);
$stmt->execute();
$ctx = $stmt->get_result()->fetch_assoc();

if (!$ctx) {
    echo json_encode(["status" => "error", "message" => "Alert not found"]);
    exit();
}

$card_id = (int)$ctx['card_id'];
$transaction_id = (int)$ctx['transaction_id'];
$txn_time = $ctx['transaction_time'];
$fraud_result_id = (int)($ctx['fraud_result_id'] ?? 0);

// matched dynamic rules
$matched_rules = [];
if ($fraud_result_id > 0) {
    $mrq = $conn->prepare("SELECT ru.rule_name FROM fraud_rule_match frm JOIN rule ru ON ru.id = frm.rule_id WHERE frm.fraud_result_id = ?");
    $mrq->bind_param("i", $fraud_result_id);
    $mrq->execute();
    $res = $mrq->get_result();
    while ($row = $res->fetch_assoc()) {
        $matched_rules[] = $row['rule_name'];
    }
}

// cardholder history, excluding this transaction
$evidence = [
    'prior_transaction_count' => 0,
    'avg_historical_amount' => null,
    'velocity_24h_before' => 0,
    'foreign_rate_pct' => null,
    'top_categories' => 'No prior history',
    'top_locations' => 'No prior history',
    'prior_alert_count' => 0,
    'prior_confirmed_fraud_count' => 0,
    'card_tenure' => 'Unknown',
    'trust_score' => null
];

if ($card_id > 0 && $transaction_id > 0) {
    $pstmt = $conn->prepare("SELECT card.issue_date, cust.trust_score, cust.country FROM card JOIN customer cust ON cust.id = card.customer_id WHERE card.id = ?");
    $pstmt->bind_param("i", $card_id);
    $pstmt->execute();
    $profile = $pstmt->get_result()->fetch_assoc();
    $cust_country = $profile['country'] ?? '';
    $evidence['trust_score'] = isset($profile['trust_score']) ? (float)$profile['trust_score'] : null;

    if (!empty($profile['issue_date']) && $txn_time) {
        $issue = new DateTime($profile['issue_date']);
        $ref = new DateTime($txn_time);
        $diff = $issue->diff($ref);
        $evidence['card_tenure'] = ($diff->y > 0 ? $diff->y . 'y ' : '') . $diff->m . 'm';
    }

    $hstmt = $conn->prepare("SELECT t2.amount, t2.location, m2.merchant_category, m2.merchant_country FROM transactions t2 JOIN merchant m2 ON t2.merchant_id = m2.id WHERE t2.card_id = ? AND t2.id != ? ORDER BY t2.transaction_time DESC LIMIT 100");
    $hstmt->bind_param("ii", $card_id, $transaction_id);
    $hstmt->execute();
    $history = $hstmt->get_result()->fetch_all(MYSQLI_ASSOC);

    $evidence['prior_transaction_count'] = count($history);
    if (!empty($history)) {
        $sum = 0;
        $foreign_count = 0;
        $cats = [];
        $locs = [];
        foreach ($history as $h) {
            $sum += (float)$h['amount'];
            $cats[$h['merchant_category']] = ($cats[$h['merchant_category']] ?? 0) + 1;
            $locs[$h['location']] = ($locs[$h['location']] ?? 0) + 1;
            if (strtolower($h['merchant_country']) !== strtolower($cust_country)) {
                $foreign_count++;
            }
        }
        $evidence['avg_historical_amount'] = $sum / count($history);
        $evidence['foreign_rate_pct'] = ($foreign_count / count($history)) * 100;
        arsort($cats);
        arsort($locs);
        $evidence['top_categories'] = implode(', ', array_slice(array_keys($cats), 0, 3));
        $evidence['top_locations'] = implode(', ', array_slice(array_keys($locs), 0, 3));
    }

    if ($txn_time) {
        $vstmt = $conn->prepare("SELECT COUNT(*) as v FROM transactions WHERE card_id = ? AND id != ? AND transaction_time >= (? - INTERVAL 1 DAY) AND transaction_time < ?");
        $vstmt->bind_param("iiss", $card_id, $transaction_id, $txn_time, $txn_time);
        $vstmt->execute();
        $evidence['velocity_24h_before'] = (int)$vstmt->get_result()->fetch_assoc()['v'];
    }

    $astmt = $conn->prepare("SELECT i.decision FROM fraud_alert fa2 JOIN transactions t3 ON fa2.transaction_id = t3.id LEFT JOIN investigation i ON i.alert_id = fa2.id WHERE t3.card_id = ? AND fa2.id != ?");
    $astmt->bind_param("ii", $card_id, $alert_id);
    $astmt->execute();
    $priorAlerts = $astmt->get_result()->fetch_all(MYSQLI_ASSOC);

    $evidence['prior_alert_count'] = count($priorAlerts);
    foreach ($priorAlerts as $pa) {
        if (($pa['decision'] ?? '') === 'Confirmed Fraud') {
            $evidence['prior_confirmed_fraud_count']++;
        }
    }
}

echo json_encode([
    "status" => "success",
    "matched_rules" => $matched_rules,
    "evidence" => $evidence
]);
?>