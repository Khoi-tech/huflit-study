-- ============================================================================
-- BUỔI HỌC 09: ORACLE 23ai AI VECTOR SEARCH & SEMANTIC SEARCH
-- Môn: Hệ Quản Trị Cơ Sở Dữ Liệu - HUFLIT
-- ============================================================================

-- BƯỚC 1: Thêm cột mô tả văn bản và cột vector embedding (384 chiều) vào bảng COURSES
-- (Nếu bảng chưa có các cột này thì chạy 2 lệnh ALTER bên dưới)
ALTER TABLE courses ADD course_description VARCHAR2(1000);
ALTER TABLE courses ADD description_vector VECTOR(384);

-- BƯỚC 2: Cập nhật mã môn học (course_code) và mô tả chi tiết cho từng môn
UPDATE courses 
SET course_code = 'CN01', 
    course_name = N'Cơ Sở Dữ Liệu',
    course_description = N'Học về thiết kế cơ sở dữ liệu quan hệ, ngôn ngữ SQL, tối ưu hóa truy vấn và quản trị dữ liệu.' 
WHERE course_id = 1;

UPDATE courses 
SET course_code = 'CN02', 
    course_name = N'Lập Trình Hướng Đối Tượng',
    course_description = N'Nền tảng lập trình hướng đối tượng với Java/C++, tính kế thừa, đa hình và thiết kế phần mềm.' 
WHERE course_id = 2;

UPDATE courses 
SET course_code = 'CN03', 
    course_name = N'Mạng Máy Tính',
    course_description = N'Kiến trúc mạng máy tính, mô hình OSI, giao thức TCP/IP và cấu hình mạng căn bản.' 
WHERE course_id = 3;

UPDATE courses 
SET course_code = 'KT01', 
    course_name = N'Kế Toán Tài Chính',
    course_description = N'Nguyên lý kế toán, hệ thống tài khoản, lập và phân tích báo cáo tài chính doanh nghiệp.' 
WHERE course_id = 4;

UPDATE courses 
SET course_code = 'KT02', 
    course_name = N'Kiểm Toán Nội Bộ',
    course_description = N'Quy trình kiểm toán nội bộ, quản trị rủi ro và kiểm soát tuân thủ trong doanh nghiệp.' 
WHERE course_id = 5;

UPDATE courses 
SET course_code = 'KT03', 
    course_name = N'Marketing Căn Bản',
    course_description = N'Tổng quan về marketing, hành vi người tiêu dùng, nghiên cứu thị trường và chiến lược 4P.' 
WHERE course_id = 6;

UPDATE courses 
SET course_code = 'KT04', 
    course_name = N'Quản Trị Chiến Lược',
    course_description = N'Hoạch định chiến lược kinh doanh, phân tích cạnh tranh và quản trị điều hành doanh nghiệp.' 
WHERE course_id = 7;

UPDATE courses 
SET course_code = 'CN04', 
    course_name = N'Điện Tử Căn Bản',
    course_description = N'Các linh kiện điện tử cơ bản, mạch điện, khuếch đại thuật toán và vi điều khiển.' 
WHERE course_id = 8;

COMMIT;

-- ============================================================================
-- BƯỚC 3: TRUY VẤN TÌM KIẾM BẰNG VECTOR TRONG SQL THUẦN
-- (Chạy sau khi đã chạy file Python để cập nhật vector vào database)
-- ============================================================================

-- Ví dụ 1: Tìm 3 môn học có nội dung tương đồng nhất với môn học số 1 (Cơ Sở Dữ Liệu)
-- Dùng khoảng cách EUCLIDEAN
SELECT course_id, 
       course_code,
       course_name,
       VECTOR_DISTANCE(
           description_vector, 
           (SELECT description_vector FROM courses WHERE course_id = 1), 
           EUCLIDEAN
       ) AS distance_score
FROM courses
WHERE description_vector IS NOT NULL
  AND course_id <> 1 -- Loại trừ chính môn số 1
ORDER BY distance_score ASC
FETCH FIRST 3 ROWS ONLY;

-- Ví dụ 2: Dùng khoảng cách COSINE
SELECT course_id, 
       course_code,
       course_name,
       VECTOR_DISTANCE(
           description_vector, 
           (SELECT description_vector FROM courses WHERE course_id = 2), 
           COSINE
       ) AS distance_score
FROM courses
WHERE description_vector IS NOT NULL
  AND course_id <> 2
ORDER BY distance_score ASC
FETCH FIRST 3 ROWS ONLY;
