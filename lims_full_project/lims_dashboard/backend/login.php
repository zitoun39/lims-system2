<?php
header('Content-Type: application/json; charset=utf-8');
header('Access-Control-Allow-Origin: *');
header('Access-Control-Allow-Methods: POST');
header('Access-Control-Allow-Headers: Content-Type');

// Only allow POST requests
if ($_SERVER['REQUEST_METHOD'] !== 'POST') {
    http_response_code(405);
    echo json_encode(['success' => false, 'message' => 'Method not allowed']);
    exit;
}

// Include database configuration
require_once 'config.php';

// Get JSON input
$input = json_decode(file_get_contents('php://input'), true);

// Validate input
if (!isset($input['username']) || !isset($input['password'])) {
    http_response_code(400);
    echo json_encode([
        'success' => false, 
        'message' => 'اسم المستخدم وكلمة المرور مطلوبان'
    ]);
    exit;
}

$username = trim($input['username']);
$password = trim($input['password']);

// Validate that fields are not empty
if (empty($username) || empty($password)) {
    http_response_code(400);
    echo json_encode([
        'success' => false, 
        'message' => 'اسم المستخدم وكلمة المرور لا يمكن أن يكونا فارغين'
    ]);
    exit;
}

try {
    // Prepare SQL statement to get user with role information
    $stmt = $conn->prepare("
        SELECT u.id, u.username, u.password, u.name, u.email, u.status, 
               r.name as role_name, r.description as role_description
        FROM users u 
        LEFT JOIN roles r ON u.role_id = r.id 
        WHERE u.username = ? AND u.status = 'active'
    ");
    
    if (!$stmt) {
        throw new Exception('Database prepare failed: ' . $conn->error);
    }
    
    $stmt->bind_param("s", $username);
    $stmt->execute();
    $result = $stmt->get_result();
    
    if ($result->num_rows === 1) {
        $user = $result->fetch_assoc();
        
        // Verify password
        if (password_verify($password, $user['password'])) {
            // Log successful login
            $log_stmt = $conn->prepare("
                INSERT INTO audit_logs (user_id, action, table_name, record_id, ip_address, user_agent) 
                VALUES (?, 'login', 'users', ?, ?, ?)
            ");
            $ip_address = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
            $user_agent = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';
            $log_stmt->bind_param("iiss", $user['id'], $user['id'], $ip_address, $user_agent);
            $log_stmt->execute();
            $log_stmt->close();
            
            // Return success response with user data (excluding password)
            echo json_encode([
                'success' => true,
                'message' => 'تم تسجيل الدخول بنجاح',
                'user' => [
                    'id' => $user['id'],
                    'username' => $user['username'],
                    'name' => $user['name'],
                    'email' => $user['email'],
                    'role' => $user['role_name'],
                    'role_description' => $user['role_description']
                ]
            ]);
        } else {
            // Log failed login attempt
            $log_stmt = $conn->prepare("
                INSERT INTO audit_logs (user_id, action, table_name, ip_address, user_agent) 
                VALUES (NULL, 'failed_login_attempt', 'users', ?, ?)
            ");
            $ip_address = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
            $user_agent = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';
            $log_stmt->bind_param("ss", $ip_address, $user_agent);
            $log_stmt->execute();
            $log_stmt->close();
            
            http_response_code(401);
            echo json_encode([
                'success' => false,
                'message' => 'اسم المستخدم أو كلمة المرور غير صحيحة'
            ]);
        }
    } else {
        // Log failed login attempt
        $log_stmt = $conn->prepare("
            INSERT INTO audit_logs (user_id, action, table_name, ip_address, user_agent) 
            VALUES (NULL, 'failed_login_attempt', 'users', ?, ?)
        ");
        $ip_address = $_SERVER['REMOTE_ADDR'] ?? 'unknown';
        $user_agent = $_SERVER['HTTP_USER_AGENT'] ?? 'unknown';
        $log_stmt->bind_param("ss", $ip_address, $user_agent);
        $log_stmt->execute();
        $log_stmt->close();
        
        http_response_code(401);
        echo json_encode([
            'success' => false,
            'message' => 'اسم المستخدم أو كلمة المرور غير صحيحة'
        ]);
    }
    
    $stmt->close();
    
} catch (Exception $e) {
    http_response_code(500);
    echo json_encode([
        'success' => false,
        'message' => 'خطأ في الخادم: ' . $e->getMessage()
    ]);
}

// Close database connection
$conn->close();
?>

