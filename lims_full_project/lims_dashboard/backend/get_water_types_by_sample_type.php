<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: GET, POST, OPTIONS');
header('Access-Control-Allow-Headers: Content-Type');

if ($_SERVER['REQUEST_METHOD'] === 'OPTIONS') {
    exit(0);
}

require_once 'config.php';

try {
    $sample_type_id = $_GET['sample_type_id'] ?? null;
    
    if (!$sample_type_id) {
        echo json_encode([
            'success' => false,
            'message' => 'معرف نوع العينة مطلوب'
        ]);
        exit;
    }

    // For now, return all water types regardless of sample type
    // In the future, you can implement logic to filter water types based on sample type
    $stmt = $pdo->prepare("SELECT id, name, description FROM water_types WHERE active = 1 ORDER BY name");
    $stmt->execute();
    $water_types = $stmt->fetchAll(PDO::FETCH_ASSOC);

    echo json_encode([
        'success' => true,
        'data' => $water_types
    ]);

} catch (Exception $e) {
    echo json_encode([
        'success' => false,
        'message' => 'خطأ في الخادم: ' . $e->getMessage()
    ]);
}
?>

