<?php
header("Content-Type: application/json; charset=utf-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
    exit(0);
}

require_once 'config.php';

$data = json_decode(file_get_contents("php://input"), true);

$required_fields = [
    'sample_code', 'sample_type_id', 'water_type_id', 'location', 
    'collection_date', 'collection_time', 'received_date', 'collected_by', 
    'analyst_id', 'analysis_request_date', 'priority', 'notes'
];

foreach ($required_fields as $field) {
    if (!isset($data[$field]) || empty($data[$field])) {
        http_response_code(400);
        echo json_encode(["success" => false, "message" => "Missing field: " . $field]);
        exit;
    }
}

try {
    $stmt = $pdo->prepare(
        "INSERT INTO samples (
            sample_code, sample_type_id, water_type_id, location, 
            collection_date, collection_time, received_date, collected_by, 
            analyst_id, analysis_request_date, priority, notes
        ) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)"
    );

    $stmt->execute([
        $data['sample_code'],
        $data['sample_type_id'],
        $data['water_type_id'],
        $data['location'],
        $data['collection_date'],
        $data['collection_time'],
        $data['received_date'],
        $data['collected_by'],
        $data['analyst_id'],
        $data['analysis_request_date'],
        $data['priority'],
        $data['notes']
    ]);

    echo json_encode(["success" => true, "message" => "Sample added successfully!"]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Server error: " . $e->getMessage()]);
}

