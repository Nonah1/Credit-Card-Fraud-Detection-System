<?php
// api/config.php — tunable detection thresholds
// Edit these values to retune the system without touching the engine logic.

define('CCFD_HIGH_VALUE_THRESHOLD', 50000); // Ksh: "large" amount that, with a risk signal, escalates
define('CCFD_VELOCITY_THRESHOLD', 5);       // transactions per card per 24h before velocity flag
define('CCFD_LOW_TRUST_THRESHOLD', 40);     // customer trust score below which a large amount escalates
define('CCFD_PREDICTOR_URL', 'http://127.0.0.1:5000/predict'); // ML microservice endpoint
