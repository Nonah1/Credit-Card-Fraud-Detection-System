// static/investigation.js - evidence modal for the View button
(function () {
    function esc(v) {
        if (v === null || v === undefined || v === '') return '&mdash;';
        return String(v).replace(/[&<>"']/g, function (c) {
            return { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;' }[c];
        });
    }

    function fmtMoney(v) {
        if (v === null || v === undefined || isNaN(v)) return '&mdash;';
        return Number(v).toLocaleString(undefined, { minimumFractionDigits: 2, maximumFractionDigits: 2 });
    }

    function fmtPct(v) {
        if (v === null || v === undefined || isNaN(v)) return '&mdash;';
        return Number(v).toFixed(1) + '%';
    }

    function claimHtml(d) {
        return (
            '<p><strong>Alert ID:</strong> ' + esc(d.alert_id) + '</p>' +
            '<p><strong>Time:</strong> ' + esc(d.transaction_time) + '</p>' +
            '<p><strong>Amount:</strong> Ksh ' + fmtMoney(d.amount) + '</p>' +
            '<p><strong>Merchant:</strong> ' + esc(d.merchant) + ' (' + esc(d.category) + ')</p>' +
            '<p><strong>Card:</strong> \u2022\u2022\u2022\u2022' + esc(d.card) + '</p>' +

            '<hr class="evidence-divider">' +
            '<span class="evidence-badge-warning">MODEL CLAIM &mdash; TO VERIFY</span>' +
            '<p class="evidence-note">This is the model\'s assessment. Weigh it against the customer\'s history below.</p>' +
            '<p><strong>Fraud probability:</strong> ' + fmtPct(d.fraud_probability) + '</p>' +
            '<p><strong>RF probability:</strong> ' + fmtPct(d.rf_probability !== null && d.rf_probability !== undefined ? d.rf_probability * 100 : null) + '</p>' +
            '<p><strong>Anomaly score:</strong> ' + esc(d.if_anomaly_score) + '</p>' +
            '<p><strong>AI reasoning:</strong> ' + esc(d.reason || d.hybrid_log) + '</p>'
        );
    }

    function independentHtml(matched_rules, ev) {
        var rules = (matched_rules && matched_rules.length) ? matched_rules.join(', ') : 'None triggered';
        return (
            '<hr class="evidence-divider">' +
            '<span class="evidence-badge-success">INDEPENDENT EVIDENCE</span>' +
            '<p class="evidence-note">Computed from this cardholder\'s history, excluding the transaction under review.</p>' +
            '<p><strong>Matched rules:</strong> ' + esc(rules) + '</p>' +
            '<p><strong>Prior transactions:</strong> ' + esc(ev.prior_transaction_count) + '</p>' +
            '<p><strong>Avg. historical amount:</strong> Ksh ' + fmtMoney(ev.avg_historical_amount) + '</p>' +
            '<p><strong>Transactions in prior 24h:</strong> ' + esc(ev.velocity_24h_before) + '</p>' +
            '<p><strong>Foreign transaction rate:</strong> ' + fmtPct(ev.foreign_rate_pct) + '</p>' +
            '<p><strong>Usual categories:</strong> ' + esc(ev.top_categories) + '</p>' +
            '<p><strong>Usual locations:</strong> ' + esc(ev.top_locations) + '</p>' +
            '<p><strong>Prior fraud alerts (this card):</strong> ' + esc(ev.prior_alert_count) + '</p>' +
            '<p><strong>Prior confirmed fraud (this card):</strong> ' + esc(ev.prior_confirmed_fraud_count) + '</p>' +
            '<p><strong>Card tenure:</strong> ' + esc(ev.card_tenure) + '</p>' +
            '<p><strong>Account trust score:</strong> ' + esc(ev.trust_score) + '</p>'
        );
    }

    document.addEventListener('DOMContentLoaded', function () {
        var detailModal = document.getElementById('detailModal');
        var detailBody = document.getElementById('detailBody');
        if (!detailModal || !detailBody) return;

        document.querySelectorAll('.view-details').forEach(function (btn) {
            btn.addEventListener('click', function () {
                var d = {};
                try { d = JSON.parse(this.getAttribute('data-details')); } catch (e) { d = {}; }

                detailBody.innerHTML = claimHtml(d) +
                    '<hr class="evidence-divider">' +
                    '<span class="evidence-badge-success">INDEPENDENT EVIDENCE</span>' +
                    '<p class="evidence-note">Loading cardholder history\u2026</p>';

                detailModal.classList.add('open');

                fetch('../api/alert_context.php?alert_id=' + encodeURIComponent(d.alert_id))
                    .then(function (res) { return res.json(); })
                    .then(function (data) {
                        if (data.status === 'success') {
                            detailBody.innerHTML = claimHtml(d) + independentHtml(data.matched_rules, data.evidence);
                        } else {
                            detailBody.innerHTML = claimHtml(d) +
                                '<hr class="evidence-divider">' +
                                '<span class="evidence-badge-success">INDEPENDENT EVIDENCE</span>' +
                                '<p class="evidence-note">Unable to load independent history for this card.</p>';
                        }
                    })
                    .catch(function () {
                        detailBody.innerHTML = claimHtml(d) +
                            '<hr class="evidence-divider">' +
                            '<span class="evidence-badge-success">INDEPENDENT EVIDENCE</span>' +
                            '<p class="evidence-note">Unable to load independent history for this card.</p>';
                    });
            });
        });

        var closeBtn = document.getElementById('detailClose');
        if (closeBtn) {
            closeBtn.addEventListener('click', function () { detailModal.classList.remove('open'); });
        }
        detailModal.addEventListener('click', function (e) {
            if (e.target === detailModal) detailModal.classList.remove('open');
        });
    });
})(); 
