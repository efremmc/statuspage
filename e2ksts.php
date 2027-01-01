<?php
$scriptPath = '/kunden/homepages/37/d1003987012/htdocs/public_html/e2ktest3/scripts/health-check.sh';
$output = [];
$exitCode = 0;

// Redirect STDERR to STDOUT using 2>&1 to capture any error messages
exec("$scriptPath 2>&1", $output, $exitCode);

if ($exitCode === 0) {
    echo "Success:\n" . implode("\n", $output);
} else {
    echo "Error (Code $exitCode):\n" . implode("\n", $output);
}
