<?php
header("Content-Type: application/json; charset=utf-8");
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Methods: GET, POST, OPTIONS");
header("Access-Control-Allow-Headers: Content-Type");

if ($_SERVER["REQUEST_METHOD"] === "OPTIONS") {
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

    // Get sample type prefix
    $stmt = $pdo->prepare("SELECT code_prefix FROM sample_types WHERE id = ?");
    $stmt->execute([$sample_type_id]);
    $sample_type = $stmt->fetch(PDO::FETCH_ASSOC);
    
    if (!$sample_type) {
        echo json_encode([
            'success' => false,
            'message' => 'نوع العينة غير موجود'
        ]);
        exit;
    }

    $prefix = $sample_type['code_prefix'] ?? 'SP';

    // Get the last sample number for this type
    $stmt = $pdo->prepare("SELECT sample_code FROM samples WHERE sample_code LIKE ? ORDER BY id DESC LIMIT 1");
    $stmt->execute([$prefix . '-%']);
    $last_sample = $stmt->fetch(PDO::FETCH_ASSOC);

    $next_number = 1;
    if ($last_sample) {
        // Extract number from last sample code (e.g., "BR-0001" -> 1)
        $last_code = $last_sample['sample_code'];
        $parts = explode('-', $last_code);
        if (count($parts) >= 2) {
            $last_number = intval($parts[1]);
            $next_number = $last_number + 1;
        }
    }

    // Generate new code with zero-padding
    $new_code = $prefix . '-' . str_pad($next_number, 4, '0', STR_PAD_LEFT);

    echo json_encode([
        'success' => true,
        'code' => $new_code
    ]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'خطأ في الخادم: ' . $e->getMessage()
    ]);
}

