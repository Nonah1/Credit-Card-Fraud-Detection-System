<?php
// api/fraud_engine.php - scoring logic used by gateway.php and simulator.php

$ccfd_cfg = __DIR__ . '/config.php';
if (!is_file($ccfd_cfg)) {
    http_response_code(500);
    exit("Configuration error: api/config.php is missing. Detection thresholds must be defined there.");
}
require_once $ccfd_cfg;

function ccfd_record_transaction(mysqli $conn, int $card_id, int $merchant_id, float $amount_val, string $merchant_location, int $rule_flag, int $rf_pred, float $rf_probability, int $cluster_label, int $if_pred, float $if_anomaly_score, float $fraud_probability, int $is_fraud, string $explain_reason): array
{
    $stmt = $conn->prepare("
        INSERT INTO transactions (card_id, merchant_id, amount, location, transaction_time)
        VALUES (?, ?, ?, ?, NOW())
    ");
    $stmt->bind_param("iids", $card_id, $merchant_id, $amount_val, $merchant_location);
    $stmt->execute();
    $transaction_id = $conn->insert_id;

    $stmt = $conn->prepare("
        INSERT INTO fraud_results
        (transaction_id, rule_flag, rf_prediction, rf_probability,
         cluster_label, if_prediction, if_anomaly_score,
         fraud_probability, fraud_flag, hybrid_log)
        VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)
    ");
    $stmt->bind_param(
        "iiidiiddis",
        $transaction_id,
        $rule_flag,
        $rf_pred,
        $rf_probability,
        $cluster_label,
        $if_pred,
        $if_anomaly_score,
        $fraud_probability,
        $is_fraud,
        $explain_reason
    );
    $stmt->execute();
    $fraud_result_id = $conn->insert_id;

    return ["transaction_id" => $transaction_id, "fraud_result_id" => $fraud_result_id];
}

function ccfd_create_alert(mysqli $conn, int $transaction_id, float $fraud_probability, string $level, string $status, string $reason): void
{
    $stmt = $conn->prepare("
        INSERT INTO fraud_alert (transaction_id, fraud_probability, alert_level, alert_status, reason)
        VALUES (?, ?, ?, ?, ?)
    ");
    $stmt->bind_param("idsss", $transaction_id, $fraud_probability, $level, $status, $reason);
    $stmt->execute();
}

function run_fraud_evaluation(mysqli $conn, int $card_id, int $merchant_id, float $amount_val): array
{
    if ($card_id <= 0) {
        return ["status" => "error", "message" => "A valid card must be selected."];
    }
    if ($merchant_id <= 0) {
        return ["status" => "error", "message" => "A valid merchant must be selected."];
    }
    if ($amount_val <= 0) {
        return ["status" => "error", "message" => "Amount must be greater than zero."];
    }

    $stmt = $conn->prepare("SELECT merchant_category, merchant_country, merchant_location FROM merchant WHERE id = ?");
    $stmt->bind_param("i", $merchant_id);
    $stmt->execute();
    $merchant = $stmt->get_result()->fetch_assoc();
    if (!$merchant) {
        return ["status" => "error", "message" => "Unknown merchant id: {$merchant_id}"];
    }

    $merchant_category = $merchant['merchant_category'];
    $merchant_country  = $merchant['merchant_country'];
    $merchant_location = $merchant['merchant_location'];

    $stmt = $conn->prepare("
        SELECT c.date_of_birth, c.trust_score, c.country, card.status AS card_status
        FROM customer c
        JOIN card ON c.id = card.customer_id
        WHERE card.id = ?
    ");
    $stmt->bind_param("i", $card_id);
    $stmt->execute();
    $customer = $stmt->get_result()->fetch_assoc();
    if (!$customer) {
        return ["status" => "error", "message" => "Unknown card id: {$card_id}"];
    }

    // card already blocked - decline without scoring
    if (($customer['card_status'] ?? '') === 'Blocked') {
        $reason = "Card is blocked pending investigation.";

        $rec = ccfd_record_transaction($conn, $card_id, $merchant_id, $amount_val, $merchant_location, 1, 0, 0.0, 0, 0, 0.0, 100.0, 1, $reason);
        ccfd_create_alert($conn, $rec["transaction_id"], 100, 'Critical', 'Auto-Blocked', $reason);

        return [
            "status"            => "success",
            "result"            => "FRAUD",
            "decision"          => "Declined",
            "transaction_id"    => $rec["transaction_id"],
            "score"             => 100,
            "fraud_probability" => 100,
            "alert_level"       => "Critical",
            "alert_status"      => "Auto-Blocked",
            "rule_flag"         => 1,
            "hybrid_log"        => $reason
        ];
    }

    $dob             = new DateTime($customer['date_of_birth'] ?? '1990-01-01');
    $age_val         = (int)(new DateTime())->diff($dob)->y;
    $deviceScore_val = (float)($customer['trust_score'] ?? 100);
    $cust_country    = $customer['country'] ?? 'Kenya';

    $hour_val = (int)date('H');

    $stmt = $conn->prepare("SELECT COUNT(*) AS v FROM transactions WHERE card_id = ? AND transaction_time >= NOW() - INTERVAL 1 DAY");
    $stmt->bind_param("i", $card_id);
    $stmt->execute();
    $velocity_val = (int)$stmt->get_result()->fetch_assoc()['v'];

    $foreign_val = (strtolower($cust_country) !== strtolower($merchant_country)) ? 1 : 0;

    $stmt = $conn->prepare("SELECT location FROM transactions WHERE card_id = ? ORDER BY transaction_time DESC LIMIT 1");
    $stmt->bind_param("i", $card_id);
    $stmt->execute();
    $last = $stmt->get_result()->fetch_assoc();
    $mismatch_val = ($last && strtolower($last['location']) !== strtolower($merchant_location)) ? 1 : 0;

    $result            = "LEGITIMATE";
    $fraud_probability = 5.0;
    $rule_flag         = 0;
    $rf_probability    = 0.0;
    $cluster_label     = 0;
    $if_anomaly_score  = 0.0;
    $explain_reason    = "Normal transaction pattern";
    $block_triggered   = false;
    $matched_rule_ids  = [];

    $payload = json_encode([
        "amount"       => $amount_val,
        "velocity"     => $velocity_val,
        "foreign"      => $foreign_val,
        "device_score" => $deviceScore_val,
        "mismatch"     => $mismatch_val,
        "age"          => $age_val,
        "hour"         => $hour_val,
        "category"     => $merchant_category
    ]);

    $ch = curl_init(CCFD_PREDICTOR_URL);
    curl_setopt_array($ch, [
        CURLOPT_RETURNTRANSFER => true,
        CURLOPT_POST           => true,
        CURLOPT_POSTFIELDS     => $payload,
        CURLOPT_HTTPHEADER     => ['Content-Type: application/json'],
        CURLOPT_CONNECTTIMEOUT => 2,
        CURLOPT_TIMEOUT        => 10
    ]);
    $response = curl_exec($ch);
    curl_close($ch);

    if ($response) {
        $res = json_decode($response, true);
        if (($res['status'] ?? '') === 'success') {
            $rf_probability    = (float)$res['fraud_probability'];   // 0..1
            $cluster_label     = (int)$res['anomaly_flag'];
            $rule_flag         = (int)$res['rule_flag'];
            $if_anomaly_score  = (float)($res['anomaly_score'] ?? 0);
            $fraud_probability = $rf_probability * 100;              // 0..100
            $explain_reason    = $res['hybrid_log'] ?? $explain_reason;

            if (!empty($res['is_fraud'])) {
                $result = "FRAUD";
            }
        }
    }

    if ($velocity_val > CCFD_VELOCITY_THRESHOLD) {
        $result            = "FRAUD";
        $fraud_probability = max($fraud_probability, 89);
        $rule_flag         = 1;
        $explain_reason    = "High transaction velocity ({$velocity_val} in 24h)";
    }
    if ($foreign_val && $amount_val > CCFD_HIGH_VALUE_THRESHOLD) {
        $result            = "FRAUD";
        $fraud_probability = max($fraud_probability, 88);
        $rule_flag         = 1;
        $explain_reason    = "Large foreign transaction";
    }
    if ($mismatch_val && $amount_val > CCFD_HIGH_VALUE_THRESHOLD) {
        $result            = "FRAUD";
        $fraud_probability = max($fraud_probability, 90);
        $rule_flag         = 1;
        $explain_reason    = "Location change on a large amount";
    }
    if ($deviceScore_val < CCFD_LOW_TRUST_THRESHOLD && $amount_val > CCFD_HIGH_VALUE_THRESHOLD) {
        $result            = "FRAUD";
        $fraud_probability = max($fraud_probability, 82);
        $rule_flag         = 1;
        $explain_reason    = "Low trust score on a large amount";
    }

    // Admin-defined dynamic rules. A BLOCK rule auto-blocks; a FLAG rule opens a review.
    $rules = $conn->query("SELECT * FROM rule WHERE is_active = 1");
    if ($rules) {
        while ($r = $rules->fetch_assoc()) {
            $val = match ($r['parameter']) {
                'amount'      => $amount_val,
                'velocity'    => $velocity_val,
                'trust_score' => $deviceScore_val,
                'age'         => $age_val,
                default       => null
            };
            if ($val === null) {
                continue;
            }

            $op        = trim($r['operator']);
            $threshold = (float)$r['threshold_value'];
            $trigger   = match ($op) {
                '>'  => $val >  $threshold,
                '<'  => $val <  $threshold,
                '>=' => $val >= $threshold,
                '<=' => $val <= $threshold,
                '==' => $val == $threshold,
                default => false
            };

            if ($trigger) {
                $result             = "FRAUD";
                $rule_flag          = 1;
                $matched_rule_ids[] = (int)$r['id'];
                $explain_reason     = "Rule: " . $r['rule_name'];
                if (strtoupper($r['action'] ?? 'FLAG') === 'BLOCK') {
                    $fraud_probability = max($fraud_probability, 95);
                    $block_triggered   = true;
                } else {
                    $fraud_probability = max($fraud_probability, 80);
                }
            }
        }
    }

    $is_fraud = ($result === "FRAUD") ? 1 : 0;
    $rf_pred  = $rf_probability >= 0.5 ? 1 : 0;
    $if_pred  = $cluster_label === 1 ? 1 : 0;

    $rec = ccfd_record_transaction($conn, $card_id, $merchant_id, $amount_val, $merchant_location, $rule_flag, $rf_pred, $rf_probability, $cluster_label, $if_pred, $if_anomaly_score, $fraud_probability, $is_fraud, $explain_reason);
    $transaction_id   = $rec["transaction_id"];
    $fraud_result_id  = $rec["fraud_result_id"];

    // Audit trail: record which admin rule(s) matched this result.
    if (!empty($matched_rule_ids)) {
        $rm = $conn->prepare("INSERT INTO fraud_rule_match (fraud_result_id, rule_id) VALUES (?, ?)");
        foreach ($matched_rule_ids as $rid) {
            $rm->bind_param("ii", $fraud_result_id, $rid);
            $rm->execute();
        }
    }

    // tier: declined (>=90 + rule) / pending verification (>=70) / approved-flagged
    $alert_level  = 'None';
    $alert_status = 'Approved';
    $decision     = 'Approved';

    if ($is_fraud) {
        $level    = 'Medium';
        $status   = 'Open';
        $decision = 'Approved - Flagged for Review';

        if ($block_triggered || ($fraud_probability >= 90 && $rule_flag)) {
            $level    = 'Critical';
            $status   = 'Auto-Blocked';
            $decision = 'Declined';

            $blockStmt = $conn->prepare("UPDATE card SET status = 'Blocked' WHERE id = ?");
            $blockStmt->bind_param("i", $card_id);
            $blockStmt->execute();

        } elseif ($fraud_probability >= 70) {
            $level    = 'High';
            $status   = 'Pending Verification';
            $decision = 'Pending Verification';
        }

        $alert_level  = $level;
        $alert_status = $status;

        ccfd_create_alert($conn, $transaction_id, $fraud_probability, $level, $status, $explain_reason);
    }

    return [
        "status"            => "success",
        "result"            => $result,
        "decision"          => $decision,
        "transaction_id"    => $transaction_id,
        "score"             => $fraud_probability,
        "fraud_probability" => $fraud_probability,
        "alert_level"       => $alert_level,
        "alert_status"      => $alert_status,
        "rule_flag"         => $rule_flag,
        "hybrid_log"        => $explain_reason
    ];
}