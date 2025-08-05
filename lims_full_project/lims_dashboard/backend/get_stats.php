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
    // Get statistics from the samples table
    $stats = [];
    
    // Total samples
    $stmt = $conn->prepare("SELECT COUNT(*) as total FROM samples");
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $stats['total'] = (int)$row['total'];
    $stmt->close();
    
    // In progress samples
    $stmt = $conn->prepare("SELECT COUNT(*) as in_progress FROM samples WHERE status = 'in_progress'");
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $stats['in_progress'] = (int)$row['in_progress'];
    $stmt->close();
    
    // Completed samples
    $stmt = $conn->prepare("SELECT COUNT(*) as completed FROM samples WHERE status = 'completed'");
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $stats['completed'] = (int)$row['completed'];
    $stmt->close();
    
    // Rejected samples
    $stmt = $conn->prepare("SELECT COUNT(*) as rejected FROM samples WHERE status = 'rejected'");
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $stats['rejected'] = (int)$row['rejected'];
    $stmt->close();
    
    // Pending samples
    $stmt = $conn->prepare("SELECT COUNT(*) as pending FROM samples WHERE status = 'pending'");
    $stmt->execute();
    $result = $stmt->get_result();
    $row = $result->fetch_assoc();
    $stats['pending'] = (int)$row['pending'];
    $stmt->close();
    
    echo json_encode([
        "success" => true,
        "data" => $stats
    ]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        "success" => false,
        "message" => "Server error: " . $e->getMessage()
    ]);
}

$conn->close();
?>

