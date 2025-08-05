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

// Get query parameters for filtering and pagination
$search = $_GET["search"] ?? "";
$status = $_GET["status"] ?? "";
$sample_type_id = $_GET["sample_type_id"] ?? "";
$water_type_id = $_GET["water_type_id"] ?? "";
$page = isset($_GET["page"]) ? (int)$_GET["page"] : 1;
$limit = isset($_GET["limit"]) ? (int)$_GET["limit"] : 10;
$offset = ($page - 1) * $limit;

try {
    // Build the WHERE clause dynamically
    $where_conditions = [];
    $params = [];
    $param_types = "";

    if (!empty($search)) {
        $where_conditions[] = "(s.code LIKE ? OR s.source LIKE ? OR s.location LIKE ?)";
        $search_param = "%" . $search . "%";
        $params[] = $search_param;
        $params[] = $search_param;
        $params[] = $search_param;
        $param_types .= "sss";
    }

    if (!empty($status)) {
        $where_conditions[] = "s.status = ?";
        $params[] = $status;
        $param_types .= "s";
    }

    if (!empty($sample_type_id) && is_numeric($sample_type_id)) {
        $where_conditions[] = "s.sample_type_id = ?";
        $params[] = (int)$sample_type_id;
        $param_types .= "i";
    }

    if (!empty($water_type_id) && is_numeric($water_type_id)) {
        $where_conditions[] = "s.water_type_id = ?";
        $params[] = (int)$water_type_id;
        $param_types .= "i";
    }

    $where_clause = !empty($where_conditions) ? "WHERE " . implode(" AND ", $where_conditions) : "";

    // Get total count for pagination
    $count_sql = "
        SELECT COUNT(*) as total
        FROM samples s
        LEFT JOIN sample_types st ON s.sample_type_id = st.id
        LEFT JOIN water_types wt ON s.water_type_id = wt.id
        LEFT JOIN users u ON s.collected_by = u.id
        $where_clause
    ";

    $count_stmt = $conn->prepare($count_sql);
    if (!empty($params)) {
        $count_stmt->bind_param($param_types, ...$params);
    }
    $count_stmt->execute();
    $count_result = $count_stmt->get_result();
    $total_records = $count_result->fetch_assoc()["total"];
    $count_stmt->close();

    // Get samples with related data
    $sql = "
        SELECT 
            s.id, s.code, s.source, s.location, s.status, s.priority,
            s.date_collected, s.date_received, s.notes, s.created_at,
            st.name as sample_type_name,
            wt.name as water_type_name,
            u.name as collected_by_name
        FROM samples s
        LEFT JOIN sample_types st ON s.sample_type_id = st.id
        LEFT JOIN water_types wt ON s.water_type_id = wt.id
        LEFT JOIN users u ON s.collected_by = u.id
        $where_clause
        ORDER BY s.created_at DESC
        LIMIT ? OFFSET ?
    ";

    $stmt = $conn->prepare($sql);
    
    // Add limit and offset parameters
    $params[] = $limit;
    $params[] = $offset;
    $param_types .= "ii";
    
    if (!empty($params)) {
        $stmt->bind_param($param_types, ...$params);
    }
    
    $stmt->execute();
    $result = $stmt->get_result();
    
    $samples = [];
    while ($row = $result->fetch_assoc()) {
        $samples[] = [
            "id" => $row["id"],
            "code" => $row["code"],
            "source" => $row["source"],
            "location" => $row["location"],
            "status" => $row["status"],
            "priority" => $row["priority"],
            "date_collected" => $row["date_collected"],
            "date_received" => $row["date_received"],
            "notes" => $row["notes"],
            "created_at" => $row["created_at"],
            "sample_type_name" => $row["sample_type_name"],
            "water_type_name" => $row["water_type_name"],
            "collected_by_name" => $row["collected_by_name"]
        ];
    }

    $stmt->close();

    // Calculate pagination info
    $total_pages = ceil($total_records / $limit);

    echo json_encode([
        "success" => true,
        "data" => $samples,
        "pagination" => [
            "current_page" => $page,
            "total_pages" => $total_pages,
            "total_records" => $total_records,
            "limit" => $limit
        ]
    ]);

} catch (Exception $e) {
    http_response_code(500);
    echo json_encode(["success" => false, "message" => "Server error: " . $e->getMessage()]);
}

$conn->close();
?>

