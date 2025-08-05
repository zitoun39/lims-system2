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
    $sample_type_id = isset($_GET['sample_type_id']) ? intval($_GET['sample_type_id']) : null;
    
    if ($sample_type_id) {
        // Get water types for specific sample type
        $stmt = $pdo->prepare("SELECT id, name, description FROM water_types WHERE sample_type_id = ? OR sample_type_id IS NULL ORDER BY name");
        $stmt->execute([$sample_type_id]);
    } else {
        // Get all water types
        $stmt = $pdo->prepare("SELECT id, name, description FROM water_types ORDER BY name");
        $stmt->execute();
    }
    
    $water_types = $stmt->fetchAll(PDO::FETCH_ASSOC);
    
    echo json_encode([
        "success" => true,
        "data" => $water_types
    ]);
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Server error: " . $e->getMessage()]);
}
?>

