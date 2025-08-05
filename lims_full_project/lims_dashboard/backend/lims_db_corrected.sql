-- قاعدة بيانات نظام LIMS لمختبر تحاليل المياه
-- تم تصحيح الصياغة لتتوافق مع MySQL

CREATE TABLE `users` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `username` varchar(50) NOT NULL UNIQUE,
  `password` varchar(255) NOT NULL,
  `name` varchar(100) NOT NULL,
  `email` varchar(100),
  `role_id` int,
  `status` enum("active", "inactive") DEFAULT "active",
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `roles` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `name` varchar(50) NOT NULL UNIQUE,
  `description` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `permissions` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `name` varchar(50) NOT NULL UNIQUE,
  `description` text,
  `module` varchar(50),
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `role_permissions` (
  `role_id` int,
  `permission_id` int,
  PRIMARY KEY (`role_id`, `permission_id`)
);

CREATE TABLE `sample_types` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `name` varchar(50) NOT NULL,
  `description` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `water_types` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `name` varchar(50) NOT NULL,
  `description` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `samples` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `code` varchar(20) NOT NULL UNIQUE,
  `sample_type_id` int,
  `water_type_id` int,
  `source` varchar(255),
  `location` text,
  `status` enum("pending", "in_progress", "completed", "rejected") DEFAULT "pending",
  `date_collected` datetime,
  `date_received` datetime,
  `collected_by` int,
  `priority` enum("low", "normal", "high", "urgent") DEFAULT "normal",
  `notes` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `analysis_types` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `name` varchar(50) NOT NULL,
  `category` enum("physical", "chemical", "bacteriological") NOT NULL,
  `description` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `analysis_parameters` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `name` varchar(100) NOT NULL,
  `analysis_type_id` int,
  `unit` varchar(20),
  `method` varchar(100),
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `analyses` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `sample_id` int,
  `analysis_type_id` int,
  `performed_by` int,
  `date_requested` datetime,
  `date_started` datetime,
  `date_completed` datetime,
  `status` enum("pending", "in_progress", "completed", "cancelled") DEFAULT "pending",
  `notes` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `analysis_results` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `analysis_id` int,
  `parameter_id` int,
  `value` decimal(10,4),
  `unit` varchar(20),
  `method_used` varchar(100),
  `date_analyzed` datetime,
  `analyzed_by` int,
  `attachments` text,
  `notes` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `reviews` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `analysis_id` int,
  `reviewed_by` int,
  `review_date` datetime,
  `status` enum("approved", "rejected", "needs_reanalysis") NOT NULL,
  `comments` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `standards` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `water_type_id` int,
  `parameter_id` int,
  `min_value` decimal(10,4),
  `max_value` decimal(10,4),
  `unit` varchar(20),
  `standard_source` varchar(100),
  `version` varchar(20),
  `effective_date` date,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `chemicals` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `name` varchar(100) NOT NULL,
  `chemical_formula` varchar(50),
  `cas_number` varchar(20),
  `category` varchar(50),
  `supplier` varchar(100),
  `quantity` decimal(10,3),
  `unit` varchar(20),
  `minimum_stock` decimal(10,3),
  `date_received` date,
  `expiry_date` date,
  `storage_location` varchar(100),
  `safety_notes` text,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `chemical_consumption` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `analysis_id` int,
  `chemical_id` int,
  `quantity_used` decimal(10,3),
  `unit` varchar(20),
  `date_used` datetime,
  `used_by` int,
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE `reports` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `sample_id` int,
  `report_type` varchar(50),
  `generated_by` int,
  `date_generated` datetime,
  `report_file_path` varchar(255),
  `status` enum("draft", "final", "sent") DEFAULT "draft",
  `created_at` timestamp DEFAULT CURRENT_TIMESTAMP,
  `updated_at` timestamp DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

CREATE TABLE `audit_logs` (
  `id` int AUTO_INCREMENT PRIMARY KEY,
  `user_id` int,
  `action` varchar(100) NOT NULL,
  `table_name` varchar(50),
  `record_id` int,
  `old_values` LONGTEXT,
  `new_values` LONGTEXT,
  `ip_address` varchar(45),
  `user_agent` text,
  `timestamp` timestamp DEFAULT CURRENT_TIMESTAMP
);

-- إدراج البيانات الأساسية

-- إدراج الأدوار
INSERT INTO `roles` (`name`, `description`) VALUES
("مدير النظام", "يملك صلاحيات كاملة على النظام"),
("رئيس المخبر", "مسؤول عن الإشراف العام على المختبر"),
("رئيس مصلحة التحاليل البكتريولوجية", "مسؤول عن قسم التحاليل البكتريولوجية"),
("رئيس مصلحة التحاليل الفيزيوكيميائية", "مسؤول عن قسم التحاليل الفيزيوكيميائية"),
("كيميائي", "يقوم بإجراء التحاليل الكيميائية"),
("بيولوجي", "يقوم بإجراء التحاليل البكتريولوجية"),
("جامع عينات", "مسؤول عن جمع العينات");

-- إدراج أنواع المياه
INSERT INTO `water_types` (`name`, `description`) VALUES
("مياه شرب", "مياه الشرب المعالجة"),
("مياه صرف", "مياه الصرف الصحي"),
("مياه جوفية", "المياه الجوفية من الآبار"),
("مياه سطحية", "المياه السطحية من الأنهار والبحيرات"),
("مياه بحر", "مياه البحر"),
("مياه صناعية", "المياه المستخدمة في الصناعة");

-- إدراج أنواع العينات
INSERT INTO `sample_types` (`name`, `description`) VALUES
("عينة مياه شرب", "عينة من مياه الشرب للفحص الروتيني"),
("عينة مياه صرف", "عينة من مياه الصرف للمعالجة"),
("عينة مياه جوفية", "عينة من المياه الجوفية");

-- إدراج أنواع التحاليل
INSERT INTO `analysis_types` (`name`, `category`, `description`) VALUES
("التحاليل الفيزيائية", "physical", "فحص الخصائص الفيزيائية للمياه"),
("التحاليل الكيميائية", "chemical", "فحص التركيب الكيميائي للمياه"),
("التحاليل البكتريولوجية", "bacteriological", "فحص البكتيريا والميكروبات في المياه");

-- إدراج معايير التحليل
INSERT INTO `analysis_parameters` (`name`, `analysis_type_id`, `unit`) VALUES
-- معايير فيزيائية
("الأس الهيدروجيني (pH)", 1, "-"),
("العكارة", 1, "NTU"),
("اللون", 1, "TCU"),
("الطعم والرائحة", 1, "-"),
("درجة الحرارة", 1, "°C"),
("التوصيل الكهربائي", 1, "µS/cm"),
("المواد الصلبة الذائبة الكلية", 1, "mg/L"),

-- معايير كيميائية
("الكلور المتبقي", 2, "mg/L"),
("الأمونيا", 2, "mg/L"),
("النترات", 2, "mg/L"),
("النتريت", 2, "mg/L"),
("الفوسفات", 2, "mg/L"),
("الكبريتات", 2, "mg/L"),
("الكلوريد", 2, "mg/L"),
("الفلوريد", 2, "mg/L"),
("الحديد", 2, "mg/L"),
("المنغنيز", 2, "mg/L"),
("النحاس", 2, "mg/L"),
("الزنك", 2, "mg/L"),
("الرصاص", 2, "mg/L"),
("الكادميوم", 2, "mg/L"),
("الزئبق", 2, "mg/L"),
("الكروم", 2, "mg/L"),
("الألومنيوم", 2, "mg/L"),
("الكالسيوم", 2, "mg/L"),
("المغنيسيوم", 2, "mg/L"),
("الصوديوم", 2, "mg/L"),
("البوتاسيوم", 2, "mg/L"),
("القلوية الكلية", 2, "mg/L"),
("العسرة الكلية", 2, "mg/L"),

-- معايير بكتريولوجية
("البكتيريا القولونية الكلية", 3, "CFU/100ml"),
("البكتيريا القولونية البرازية", 3, "CFU/100ml"),
("الإشريكية القولونية", 3, "CFU/100ml"),
("العقديات البرازية", 3, "CFU/100ml"),
("العدد الكلي للبكتيريا", 3, "CFU/ml"),
("الكلوستريديا", 3, "CFU/100ml");

-- إدراج مستخدم افتراضي (مدير النظام)
INSERT INTO `users` (`username`, `password`, `name`, `email`, `role_id`) VALUES
("admin", "$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi", "مدير النظام", "admin@lims.local", 1);
-- كلمة المرور: password

-- إضافة المفاتيح الخارجية (Foreign Keys)
ALTER TABLE `users` ADD FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`);
ALTER TABLE `role_permissions` ADD FOREIGN KEY (`role_id`) REFERENCES `roles` (`id`);
ALTER TABLE `role_permissions` ADD FOREIGN KEY (`permission_id`) REFERENCES `permissions` (`id`);
ALTER TABLE `samples` ADD FOREIGN KEY (`sample_type_id`) REFERENCES `sample_types` (`id`);
ALTER TABLE `samples` ADD FOREIGN KEY (`water_type_id`) REFERENCES `water_types` (`id`);
ALTER TABLE `samples` ADD FOREIGN KEY (`collected_by`) REFERENCES `users` (`id`);
ALTER TABLE `analysis_parameters` ADD FOREIGN KEY (`analysis_type_id`) REFERENCES `analysis_types` (`id`);
ALTER TABLE `analyses` ADD FOREIGN KEY (`sample_id`) REFERENCES `samples` (`id`);
ALTER TABLE `analyses` ADD FOREIGN KEY (`analysis_type_id`) REFERENCES `analysis_types` (`id`);
ALTER TABLE `analyses` ADD FOREIGN KEY (`performed_by`) REFERENCES `users` (`id`);
ALTER TABLE `analysis_results` ADD FOREIGN KEY (`analysis_id`) REFERENCES `analyses` (`id`);
ALTER TABLE `analysis_results` ADD FOREIGN KEY (`parameter_id`) REFERENCES `analysis_parameters` (`id`);
ALTER TABLE `analysis_results` ADD FOREIGN KEY (`analyzed_by`) REFERENCES `users` (`id`);
ALTER TABLE `reviews` ADD FOREIGN KEY (`analysis_id`) REFERENCES `analyses` (`id`);
ALTER TABLE `reviews` ADD FOREIGN KEY (`reviewed_by`) REFERENCES `users` (`id`);
ALTER TABLE `standards` ADD FOREIGN KEY (`water_type_id`) REFERENCES `water_types` (`id`);
ALTER TABLE `standards` ADD FOREIGN KEY (`parameter_id`) REFERENCES `analysis_parameters` (`id`);
ALTER TABLE `chemical_consumption` ADD FOREIGN KEY (`analysis_id`) REFERENCES `analyses` (`id`);
ALTER TABLE `chemical_consumption` ADD FOREIGN KEY (`chemical_id`) REFERENCES `chemicals` (`id`);
ALTER TABLE `chemical_consumption` ADD FOREIGN KEY (`used_by`) REFERENCES `users` (`id`);
ALTER TABLE `reports` ADD FOREIGN KEY (`sample_id`) REFERENCES `samples` (`id`);
ALTER TABLE `reports` ADD FOREIGN KEY (`generated_by`) REFERENCES `users` (`id`);
ALTER TABLE `audit_logs` ADD FOREIGN KEY (`user_id`) REFERENCES `users` (`id`);

