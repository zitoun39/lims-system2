-- إنشاء قاعدة البيانات
CREATE DATABASE IF NOT EXISTS lims_db;
USE lims_db;

-- جدول أنواع العينات
CREATE TABLE IF NOT EXISTS sample_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    code_prefix VARCHAR(10) DEFAULT 'SP'
);

-- إدخال بيانات أنواع العينات
INSERT IGNORE INTO sample_types (id, name, description, code_prefix) VALUES
(1, 'مياه شرب', 'عينات مياه الشرب', 'DR'),
(2, 'مياه صناعية', 'عينات المياه الصناعية', 'IN'),
(3, 'مياه الصرف', 'عينات مياه الصرف الصحي', 'WW');

-- جدول أنواع المياه
CREATE TABLE IF NOT EXISTS water_types (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    sample_type_id INT,
    FOREIGN KEY (sample_type_id) REFERENCES sample_types(id) ON DELETE SET NULL
);

-- إدخال بيانات أنواع المياه
INSERT IGNORE INTO water_types (id, name, description) VALUES
(1, 'مياه الحنفية', 'مياه الشرب من الحنفية'),
(2, 'مياه معبأة', 'مياه الشرب المعبأة'),
(3, 'مياه الآبار', 'مياه الآبار الجوفية');

-- جدول المستخدمين
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100),
    password VARCHAR(255),
    role VARCHAR(50),
    active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- إدخال بيانات المستخدمين
INSERT IGNORE INTO users (id, name, email, role) VALUES
(1, 'أحمد محمد', 'ahmed@lab.com', 'محلل'),
(2, 'فاطمة علي', 'fatima@lab.com', 'محلل'),
(3, 'محمد حسن', 'mohamed@lab.com', 'فني');

-- جدول الأدوار والصلاحيات
CREATE TABLE IF NOT EXISTS roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    description TEXT
);

-- إدخال بيانات الأدوار
INSERT IGNORE INTO roles (id, name, description) VALUES
(1, 'مدير', 'مدير النظام مع كامل الصلاحيات'),
(2, 'محلل', 'محلل مختبر'),
(3, 'فني', 'فني مختبر');

-- جدول الصلاحيات
CREATE TABLE IF NOT EXISTS permissions (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT
);

-- إدخال بيانات الصلاحيات
INSERT IGNORE INTO permissions (id, name, description) VALUES
(1, 'إدارة المستخدمين', 'إضافة وتعديل وحذف المستخدمين'),
(2, 'إدارة العينات', 'إضافة وتعديل وحذف العينات'),
(3, 'إدارة النتائج', 'إضافة وتعديل وحذف نتائج التحاليل');

-- جدول العلاقة بين الأدوار والصلاحيات
CREATE TABLE IF NOT EXISTS role_permissions (
    role_id INT,
    permission_id INT,
    PRIMARY KEY (role_id, permission_id),
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE CASCADE,
    FOREIGN KEY (permission_id) REFERENCES permissions(id) ON DELETE CASCADE
);

-- إدخال بيانات العلاقة بين الأدوار والصلاحيات
INSERT IGNORE INTO role_permissions (role_id, permission_id) VALUES
(1, 1), (1, 2), (1, 3), -- المدير لديه جميع الصلاحيات
(2, 2), (2, 3), -- المحلل لديه صلاحيات إدارة العينات والنتائج
(3, 2); -- الفني لديه صلاحية إدارة العينات فقط

-- جدول العينات
CREATE TABLE IF NOT EXISTS samples (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sample_code VARCHAR(50) UNIQUE NOT NULL,
    sample_type_id INT,
    water_type_id INT,
    location TEXT,
    collection_date DATE,
    collection_time TIME,
    received_date DATE,
    collected_by INT,
    analyst_id INT,
    analysis_request_date DATE,
    priority VARCHAR(20) DEFAULT 'عادية',
    notes TEXT,
    status VARCHAR(50) DEFAULT 'جديدة',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (sample_type_id) REFERENCES sample_types(id) ON DELETE SET NULL,
    FOREIGN KEY (water_type_id) REFERENCES water_types(id) ON DELETE SET NULL,
    FOREIGN KEY (collected_by) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (analyst_id) REFERENCES users(id) ON DELETE SET NULL
);

-- جدول التحاليل
CREATE TABLE IF NOT EXISTS tests (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    category VARCHAR(50),
    unit VARCHAR(50),
    min_value FLOAT,
    max_value FLOAT,
    active BOOLEAN DEFAULT TRUE
);

-- إدخال بيانات التحاليل
INSERT IGNORE INTO tests (id, name, description, category, unit) VALUES
-- التحاليل الفيزيائية
(1, 'درجة الحرارة', 'قياس درجة حرارة العينة', 'فيزيائية', '°C'),
(2, 'العكارة', 'قياس عكارة الماء', 'فيزيائية', 'NTU'),
(3, 'اللون', 'قياس لون الماء', 'فيزيائية', 'TCU'),
(4, 'الرائحة', 'تقييم رائحة الماء', 'فيزيائية', ''),
(5, 'الطعم', 'تقييم طعم الماء', 'فيزيائية', ''),
-- التحاليل الكيميائية
(6, 'الأس الهيدروجيني (pH)', 'قياس درجة الحموضة', 'كيميائية', 'pH'),
(7, 'التوصيل الكهربائي', 'قياس التوصيل الكهربائي للماء', 'كيميائية', 'µS/cm'),
(8, 'المواد الصلبة الذائبة', 'قياس المواد الصلبة الذائبة', 'كيميائية', 'mg/L'),
(9, 'العسر الكلي', 'قياس العسر الكلي للماء', 'كيميائية', 'mg/L as CaCO3'),
(10, 'القلوية', 'قياس القلوية الكلية', 'كيميائية', 'mg/L as CaCO3'),
(11, 'الكلوريد', 'قياس تركيز الكلوريد', 'كيميائية', 'mg/L'),
(12, 'الكبريتات', 'قياس تركيز الكبريتات', 'كيميائية', 'mg/L'),
(13, 'النترات', 'قياس تركيز النترات', 'كيميائية', 'mg/L'),
(14, 'النتريت', 'قياس تركيز النتريت', 'كيميائية', 'mg/L'),
(15, 'الأمونيا', 'قياس تركيز الأمونيا', 'كيميائية', 'mg/L'),
(16, 'الحديد', 'قياس تركيز الحديد', 'كيميائية', 'mg/L'),
(17, 'المنجنيز', 'قياس تركيز المنجنيز', 'كيميائية', 'mg/L'),
(18, 'الفلوريد', 'قياس تركيز الفلوريد', 'كيميائية', 'mg/L'),
(19, 'الكلور المتبقي', 'قياس تركيز الكلور المتبقي', 'كيميائية', 'mg/L'),
-- التحاليل البكتريولوجية
(20, 'البكتيريا القولونية الكلية', 'قياس البكتيريا القولونية الكلية', 'بكتريولوجية', 'CFU/100mL'),
(21, 'البكتيريا القولونية البرازية', 'قياس البكتيريا القولونية البرازية', 'بكتريولوجية', 'CFU/100mL'),
(22, 'الإشريكية القولونية', 'قياس بكتيريا الإشريكية القولونية', 'بكتريولوجية', 'CFU/100mL'),
(23, 'العدد الكلي للبكتيريا', 'قياس العدد الكلي للبكتيريا', 'بكتريولوجية', 'CFU/mL');

-- جدول نتائج التحاليل
CREATE TABLE IF NOT EXISTS results (
    id INT AUTO_INCREMENT PRIMARY KEY,
    sample_id INT NOT NULL,
    test_id INT NOT NULL,
    value VARCHAR(100),
    unit VARCHAR(50),
    is_within_range BOOLEAN,
    notes TEXT,
    analyst_id INT,
    test_date DATETIME,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (sample_id) REFERENCES samples(id) ON DELETE CASCADE,
    FOREIGN KEY (test_id) REFERENCES tests(id) ON DELETE CASCADE,
    FOREIGN KEY (analyst_id) REFERENCES users(id) ON DELETE SET NULL
);

-- جدول المواد الكيميائية
CREATE TABLE IF NOT EXISTS chemicals (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    chemical_formula VARCHAR(100),
    cas_number VARCHAR(50),
    concentration VARCHAR(50),
    unit VARCHAR(50),
    quantity FLOAT,
    quantity_unit VARCHAR(50),
    supplier VARCHAR(100),
    date_received DATE,
    expiry_date DATE,
    storage_location VARCHAR(100),
    hazard_information TEXT,
    msds_file VARCHAR(255),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- جدول استهلاك المواد الكيميائية
CREATE TABLE IF NOT EXISTS chemical_consumption (
    id INT AUTO_INCREMENT PRIMARY KEY,
    chemical_id INT NOT NULL,
    quantity_used FLOAT NOT NULL,
    unit VARCHAR(50),
    used_by INT,
    used_date DATE,
    purpose TEXT,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (chemical_id) REFERENCES chemicals(id) ON DELETE CASCADE,
    FOREIGN KEY (used_by) REFERENCES users(id) ON DELETE SET NULL
);

-- جدول المعايير
CREATE TABLE IF NOT EXISTS standards (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    issuing_body VARCHAR(100),
    issue_date DATE,
    version VARCHAR(50),
    document_file VARCHAR(255),
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- جدول سجل التدقيق
CREATE TABLE IF NOT EXISTS audit_log (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    action VARCHAR(100) NOT NULL,
    entity_type VARCHAR(50),
    entity_id INT,
    details TEXT,
    ip_address VARCHAR(50),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL
);

-- جدول الإعدادات
CREATE TABLE IF NOT EXISTS settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    setting_key VARCHAR(100) NOT NULL UNIQUE,
    setting_value TEXT,
    description TEXT,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- إدخال بيانات الإعدادات
INSERT IGNORE INTO settings (setting_key, setting_value, description) VALUES
('lab_name', 'مختبر تحاليل المياه', 'اسم المختبر'),
('lab_address', 'العنوان، المدينة، البلد', 'عنوان المختبر'),
('lab_phone', '+123456789', 'رقم هاتف المختبر'),
('lab_email', 'info@waterlab.com', 'البريد الإلكتروني للمختبر'),
('report_footer', 'جميع الحقوق محفوظة © مختبر تحاليل المياه', 'تذييل التقارير'),
('default_language', 'ar', 'اللغة الافتراضية للنظام');

