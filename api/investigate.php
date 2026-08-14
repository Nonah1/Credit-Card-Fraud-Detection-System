<?php
// api/investigate.php
// Handles claiming an open alert and resolving it.
require_once 'session_setup.php';
require_once 'dbconn.php';

if (!isset($_SESSION['user_id'])) {
    header("Location: ../views/login.php");
    exit();
}

$user_id = (int)$_SESSION['user_id'];
$action  = $_POST['action'] ?? '';

// CSRF protection for all state changes
if (!hash_equals($_SESSION['csrf_token'] ?? '', $_POST['csrf_token'] ?? '')) {
    header("Location: ../views/investigations.php?error=" . urlencode("Invalid session token."));
    exit();
}

if ($action === 'claim') {
    if (isset($_SESSION['role']) && $_SESSION['role'] === 'admin') {
        header("Location: ../views/investigations.php?error=" . urlencode("Admins cannot claim investigations."));
        exit();
    }

    $alert_id = (int)($_POST['alert_id'] ?? 0);

    if ($alert_id > 0) {
        // any unclaimed tier is claimable, not just Open
        $stmt = $conn->prepare("SELECT alert_status FROM fraud_alert WHERE id = ?");
        $stmt->bind_param("i", $alert_id);
        $stmt->execute();
        $row = $stmt->get_result()->fetch_assoc();

        $claimable = ['Open', 'Pending Verification', 'Auto-Blocked'];

        if ($row && in_array($row['alert_status'], $claimable, true)) {
            $ins = $conn->prepare("INSERT INTO investigation (alert_id, user_id, status) VALUES (?, ?, 'In Progress')");
            $ins->bind_param("ii", $alert_id, $user_id);
            $ins->execute();

            // Move the alert off the Open queue and into the claimant's active list.
            $upd = $conn->prepare("UPDATE fraud_alert SET alert_status = 'In Progress' WHERE id = ?");
            $upd->bind_param("i", $alert_id);
            $upd->execute();

            header("Location: ../views/investigations.php?success=" . urlencode("Alert claimed and added to your active investigations."));
            exit();
        }

        header("Location: ../views/investigations.php?error=" . urlencode("That alert has already been claimed."));
        exit();
    }

    header("Location: ../views/investigations.php?error=" . urlencode("Invalid alert."));
    exit();
}

if ($action === 'resolve') {
    $investigation_id = (int)($_POST['investigation_id'] ?? 0);
    $alert_id         = (int)($_POST['alert_id'] ?? 0);
    $notes            = trim($_POST['notes'] ?? '');

    $decision = $_POST['decision'] ?? 'Pending';
    $allowed  = ['Confirmed Fraud', 'False Alarm'];
    if (!in_array($decision, $allowed, true)) {
        $decision = 'Pending';
    }

    if ($investigation_id > 0) {
        // Only the owner can resolve their own investigation.
        $stmt = $conn->prepare("UPDATE investigation SET status = 'Resolved', notes = ?, decision = ?, resolved_at = NOW() WHERE id = ? AND user_id = ?");
        $stmt->bind_param("ssii", $notes, $decision, $investigation_id, $user_id);
        $stmt->execute();

        if ($alert_id > 0) {
            $upd = $conn->prepare("UPDATE fraud_alert SET alert_status = 'Resolved' WHERE id = ?");
            $upd->bind_param("i", $alert_id);
            $upd->execute();

            // get the card behind this alert
            $cstmt = $conn->prepare("SELECT t.card_id FROM fraud_alert fa JOIN transactions t ON fa.transaction_id = t.id WHERE fa.id = ?");
            $cstmt->bind_param("i", $alert_id);
            $cstmt->execute();
            $cardRow = $cstmt->get_result()->fetch_assoc();

            if ($cardRow) {
                $card_id = (int)$cardRow['card_id'];

                if ($decision === 'False Alarm') {
                    $cupd = $conn->prepare("UPDATE card SET status = 'Active' WHERE id = ?");
                    $cupd->bind_param("i", $card_id);
                    $cupd->execute();
                } elseif ($decision === 'Confirmed Fraud') {
                    $cupd = $conn->prepare("UPDATE card SET status = 'Blocked' WHERE id = ?");
                    $cupd->bind_param("i", $card_id);
                    $cupd->execute();
                }
            }
        }

        header("Location: ../views/investigations.php?success=" . urlencode("Investigation resolved."));
        exit();
    }

    header("Location: ../views/investigations.php?error=" . urlencode("Invalid investigation."));
    exit();
}

header("Location: ../views/investigations.php");
exit();