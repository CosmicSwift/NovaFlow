<?php

declare(strict_types=1);

// Reads JSON lines from a log file or standard input (e.g., php compile_dataflow.php < stream.jsonl)
$handle = fopen($argv[1] ?? 'php://stdin', 'r');

$summary = [
    'batches'         => 0,
    'avg_rate'        => 0.0,
    'overall_avg'     => 0.0,
    'global_min'      => INF,
    'global_max'      => -INF,
    'total_processed' => 0,
];

$rateSum = 0.0;
$avgSum  = 0.0;

while (($line = fgets($handle)) !== false) {
    $data = json_decode(trim($line), true);
    if (!is_array($data)) {
        continue;
    }

    $summary['batches']++;
    $rateSum += (float) ($data['rate'] ?? 0);
    $avgSum  += (float) ($data['avg'] ?? 0);

    $summary['global_min']      = min($summary['global_min'], (float) ($data['min'] ?? INF));
    $summary['global_max']      = max($summary['global_max'], (float) ($data['max'] ?? -INF));
    $summary['total_processed'] = max($summary['total_processed'], (int) ($data['total'] ?? 0));
}

fclose($handle);

if ($summary['batches'] > 0) {
    $summary['avg_rate']    = round($rateSum / $summary['batches'], 2);
    $summary['overall_avg'] = round($avgSum / $summary['batches'], 2);
}

// Output compiled report as formatted JSON
echo json_encode($summary, JSON_PRETTY_PRINT) . PHP_EOL;
