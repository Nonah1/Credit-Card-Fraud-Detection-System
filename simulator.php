<?php
// simulator.php
// Generates a realistic stream of transactions and lets the engine classify them.
// No transaction is pre-labelled as fraud: large/foreign/rapid transactions get
// flagged on their own merits, exactly as they would in production.
// Run from the terminal:  php simulator.php 30
// Or open in a browser:   simulator.php?count=30

require_once 'api/dbconn.php';
require_once 'api/fraud_engine.php';

$is_cli = (php_sapi_name() === 'cli');

// Browser access requires an authenticated admin. CLI access is left open -
// anyone running this from a terminal on the server already has more
// control than the web app grants, so gating it here adds nothing real.
if (!$is_cli) {
    require_once 'api/session_setup.php';
    if (!isset($_SESSION['user_id']) || $_SESSION['role'] !== 'admin') {
        http_response_code(403);
        exit("Unauthorized. Please log in as an admin and run this from the dashboard.");
    }
}

if ($conn->connect_error) {
    exit("Database connection failed: " . $conn->connect_error . "\n");
}

// How many transactions to generate (default 20, clamped 1..200).
$count = (int)($is_cli ? ($argv[1] ?? 20) : ($_GET['count'] ?? 20));
$count = max(1, min(200, $count));

// Load real cards and merchants from the database.
$card_ids = [];
$res = $conn->query("SELECT id FROM card");
while ($row = $res->fetch_assoc()) {
    $card_ids[] = (int)$row['id'];
}

$domestic = [];
$foreign  = [];
$res = $conn->query("SELECT id, merchant_country FROM merchant");
while ($row = $res->fetch_assoc()) {
    if (strtolower($row['merchant_country']) === 'kenya') {
        $domestic[] = (int)$row['id'];
    } else {
        $foreign[] = (int)$row['id'];
    }
}
$all_merchants = array_merge($domestic, $foreign);

if (empty($card_ids) || empty($all_merchants)) {
    exit("No cards or merchants found. Run seeding.php first.\n");
}

// Draw a realistic amount: mostly everyday spend, occasionally large.
function realistic_amount(): float {
    $r = mt_rand(1, 100);
    if ($r <= 80) {
        return mt_rand(200, 25000);      // everyday
    } elseif ($r <= 95) {
        return mt_rand(25000, 90000);    // large
    }
    return mt_rand(90000, 200000);       // very large
}

$rows = [];
$summary = ['LEGITIMATE' => 0, 'FRAUD' => 0, 'Critical' => 0, 'High' => 0, 'Medium' => 0];

for ($i = 0; $i < $count; $i++) {
    $card_id = $card_ids[array_rand($card_ids)];

    // ~20% of transactions go to a foreign merchant (the rest are domestic).
    if (!empty($foreign) && mt_rand(1, 100) <= 20) {
        $merchant_id = $foreign[array_rand($foreign)];
    } else {
        $pool = !empty($domestic) ? $domestic : $all_merchants;
        $merchant_id = $pool[array_rand($pool)];
    }

    $amount = realistic_amount();

    $r = run_fraud_evaluation($conn, $card_id, $merchant_id, $amount);
    if (($r['status'] ?? '') !== 'success') {
        continue;
    }

    $summary[$r['result']]++;
    if ($r['result'] === 'FRAUD' && isset($summary[$r['alert_level']])) {
        $summary[$r['alert_level']]++;
    }

    $rows[] = [
        'card'   => $card_id,
        'amount' => $amount,
        'result' => $r['result'],
        'level'  => $r['alert_level'],
        'score'  => $r['score'],
        'reason' => $r['hybrid_log']
    ];
}

// ---- Output ----
if ($is_cli) {
    echo "\nGenerated {$count} transactions (no transaction was pre-labelled).\n";
    echo str_repeat('-', 78) . "\n";
    printf("%-5s %-10s %-12s %-10s %-7s %s\n", 'Card', 'Amount', 'Result', 'Level', 'Score', 'Reason');
    echo str_repeat('-', 78) . "\n";
    foreach ($rows as $row) {
        printf("%-5d %-10.0f %-12s %-10s %-6.1f%% %s\n",
            $row['card'], $row['amount'], $row['result'], $row['level'], $row['score'], $row['reason']);
    }
    echo str_repeat('-', 78) . "\n";
    echo "Legitimate: {$summary['LEGITIMATE']}  |  Flagged: {$summary['FRAUD']}";
    echo "  (Critical {$summary['Critical']}, High {$summary['High']}, Medium {$summary['Medium']})\n\n";
} else {
    header('Content-Type: text/html; charset=utf-8');
    echo "<!DOCTYPE html><html><head><title>Transaction Simulator</title>";
    echo "<style>body{font-family:Segoe UI,Arial,sans-serif;background:#f4f6f8;color:#2c3e50;padding:24px}";
    echo "table{border-collapse:collapse;width:100%;background:#fff;box-shadow:0 1px 4px rgba(0,0,0,.1)}";
    echo "th,td{padding:8px 12px;border-bottom:1px solid #eee;text-align:left;font-size:14px}";
    echo "th{background:#2c3e50;color:#fff}.fraud{color:#e74c3c;font-weight:bold}.ok{color:#27ae60}";
    echo ".summary{margin:16px 0;font-size:15px}</style></head><body>";
    echo "<h2>Transaction Simulator</h2>";
    echo "<p>Generated <strong>{$count}</strong> transactions. No transaction was pre-labelled &mdash; the engine classified each one.</p>";
    echo "<div class='summary'>Legitimate: <strong>{$summary['LEGITIMATE']}</strong> &nbsp;|&nbsp; Flagged: <strong>{$summary['FRAUD']}</strong> ";
    echo "(Critical {$summary['Critical']}, High {$summary['High']}, Medium {$summary['Medium']})</div>";
    echo "<table><tr><th>Card</th><th>Amount (Ksh)</th><th>Result</th><th>Level</th><th>Score</th><th>Reason</th></tr>";
    foreach ($rows as $row) {
        $cls = $row['result'] === 'FRAUD' ? 'fraud' : 'ok';
        printf("<tr><td>%d</td><td>%s</td><td class='%s'>%s</td><td>%s</td><td>%.1f%%</td><td>%s</td></tr>",
            $row['card'], number_format($row['amount']), $cls, $row['result'],
            htmlspecialchars($row['level']), $row['score'], htmlspecialchars($row['reason']));
    }
    echo "</table>";
    echo "<p style='margin-top:16px'><a href='views/investigations.php'>View alerts in the dashboard &rarr;</a></p>";
    echo "</body></html>";
}

$conn->close();
?>