<?php
header("Content-Type: application/json; charset=utf-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET");
header("Access-Control-Allow-Headers: Content-Type, Authorization");

require_once 'config.php';

// Only allow GET requests
if ($_SERVER["REQUEST_METHOD"] !== "GET") {
    http_response_code(405);
    echo json_encode(["success" => false, "message" => "Method not allowed"]);
    exit;
}

try {
    $stmt = $pdo->prepare("SELECT id, name, description, code_prefix FROM sample_types ORDER BY name");
    $stmt->execute();
    $sample_types = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    // Ensure code_prefix exists for each type
    foreach ($sample_types as &$type) {
        if (empty($type['code_prefix'])) {
            $type['code_prefix'] = 'SP'; // Default prefix
        }
    }

    echo json_encode([
        "success" => true,
        "data" => $sample_types
    ]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Server error: " . $e->getMessage()]);
}
?>

