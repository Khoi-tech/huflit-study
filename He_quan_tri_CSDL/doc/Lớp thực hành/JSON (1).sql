-- Xóa vĩnh viễn bảng course_metadata
DROP TABLE course_metadata PURGE;
-- Tạo bảng lưu dữ liệu truyền thống và dữ liệu JSON
CREATE TABLE course_metadata (
  meta_id     NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
  course_id   NUMBER REFERENCES courses(course_id),
  meta_data   JSON NOT NULL, -- Thông tin lưu trữ bằng JSON
  updated_at  DATE DEFAULT SYSDATE
);
-- Giải thích
-- Một khóa học gốm nhiều thông tin như 
-- Lịch trình học : 
-- * Tuần 1 : ...
-- * Tuần 2 : ...
-- Tài liệu học tập: 
-- * Giáo trình chính: ...
-- * slide: ...
-- Và các thông tin khác : môn học bắt buộc học trước, phương pháp đánh giá, ...
-- Nếu lưu bằng bảng truyển thống thì cần tổ chức dữ liệu rất phức tạp.
-- Lưu trữ bằng JSON sẽ dễ dàng thực hiện và quản lý hơn.
--==============================================================================
-- Chèn dữ liệu mới vào bảng : 
-- * Mã khóa học là 1
-- * Thông tin khóa học: chưa có dữ liệu.
INSERT INTO course_metadata (course_id, meta_data) 
VALUES (1,'{}'); 
-- Xem dữ liệu bảng
SELECT * FROM course_metadata;
-- Cập nhật thêm thông tin khóa học bằng cách truyền thống
-- * Ngôn ngữ giảng dạy (language) là tiếng Anh (English)
UPDATE course_metadata
SET meta_data = '{"language": "English"}'
WHERE course_id=1;
-- Nhận xét: 
-- * Cách cập nhật này yêu cầu phải viết đầy đủ cấu trúc của JSON
-- * Viết đầy đủ thông tin JSON mà không để sai sót là việc rất khó
-- Xem dữ liệu bảng
SELECT * FROM course_metadata;
-- Cập nhật dữ liệu sử dụng JSON_TRANSFORM
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.language'='Vietnamese')
WHERE course_id=1;
-- Xem dữ liệu bảng
SELECT * FROM course_metadata;
-- Nhận xét
-- * JSON_TRANSFORM cho phép sửa chính xác từng thuộc tính trong mã JSON
-- * Bằng cách này, người lập trình không cần viết lại toàn bộ mã JSON
-- * mà chỉ cần tập trung vào thuộc tính cần sửa.
-- Thực hiện cập nhật các thông tin khác
UPDATE course_metadata 
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.max_students'=45)
WHERE course_id=1;
--
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.rating'=4.5)
WHERE course_id=1;
--
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.online'=FALSE)
WHERE course_id=1;
-- Hoặc viết gộp
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, 
                    SET '$.max_students' = 45,
                    SET '$.rating' = 4.5,
                    SET '$.online' = false)
WHERE course_id = 1;
-- =============================================
-- Xem thông tin từng thành phần bằng JSON_VALUE
SELECT JSON_VALUE(meta_data, '$.language') AS language_val
FROM course_metadata
WHERE course_id = 1;
-- ==================================================================
SELECT  course_id,
    JSON_VALUE(meta_data, '$.language') AS language_val,
    JSON_VALUE(meta_data, '$.max_students') AS max_students_val,
    JSON_VALUE(meta_data, '$.rating') AS rating_val,
    JSON_VALUE(meta_data, '$.online') AS online_val
FROM course_metadata
WHERE course_id = 1;
-- Cập nhật dữ liệu là mảng
-- * Danh sách các môn bắt buộc phải học trước (prerequisites) là mảng gồm
-- * * * "Intro to Programming" 
-- * * * "Discrete Math"
-- Thêm thuộc tính prerequisites là một mảng trống
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.prerequisites' = '["Intro to Programming"]' FORMAT JSON)
WHERE course_id = 1;
-- Sử dụng APPEND để thêm phần tử vào mảng
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, APPEND '$.prerequisites' = '"Discrete Math"' FORMAT JSON)
WHERE course_id = 1;
-- Xem dữ liệu bảng
SELECT * FROM course_metadata;
-- Thêm thuộc tính tags là một mảng đầy đủ
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.tags' = '["database", "sql", "oracle", "beginner"]' FORMAT JSON)
WHERE course_id = 1;
-- =====================
-- Thêm lịch trình học tuần 1 -> dùng SET
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.syllabus' = '["Week 1: Entity-Relationship Modeling"]' FORMAT JSON)
WHERE course_id = 1;
-- Thêm lịch trình cho các tuần còn lại -> Dùng APPEND
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, 
    APPEND '$.syllabus' = '"Week 2: SQL DDL - Creating Tables"' FORMAT JSON,
    APPEND '$.syllabus' = '"Week 3: SQL DML - Querying"' FORMAT JSON,
    APPEND '$.syllabus' = '"Week 4: Indexing and Optimization"' FORMAT JSON,
    APPEND '$.syllabus' = '"Week 5: Transactions and Concurrency"' FORMAT JSON
)
WHERE course_id = 1;
-- ==================================================================
SELECT JSON_SERIALIZE(meta_data PRETTY) AS pretty_json
FROM course_metadata
WHERE course_id = 1;
-- ==================================================================
-- Khi dữ liệu bên trong 1 khóa học là một đối tượng JSON khác
-- Đối tượng phương pháp đánh giá (assessment) là một đối tượng JSON
-- Bao gồm :
-- * lab : 30
-- * midterm : 30
-- * final :40
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   
    SET '$.assessment' = '{}' FORMAT JSON CREATE ON MISSING
)
WHERE course_id = 1;
-- Gọi lệnh update cho từng thuộc tính
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.assessment.lab' = 30 CREATE ON MISSING)
WHERE course_id = 1;
--
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.assessment.midterm' = 30)
WHERE course_id = 1;
--
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data, SET '$.assessment.final' = 40)
WHERE course_id = 1;
-- Hoặc gộp lại
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   SET '$.assessment.lab' = 30 CREATE ON MISSING,
                                            SET '$.assessment.midterm' = 30,
                                            SET '$.assessment.final' = 40
)
WHERE course_id = 1;
-- ==========
SELECT JSON_SERIALIZE(meta_data PRETTY) AS pretty_json
FROM course_metadata
WHERE course_id = 1;
-- Thêm thuộc tính tài liệu học tập(materials) là một đối tượng JSON
-- Bao gồm :
-- * textbook: "Oracle 23ai: The Definitive Guide",
-- * slides: 15,
-- * lab_sessions: 10,
-- * online_resources: ["docs.oracle.com", "livesql.oracle.com"]
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   
    SET '$.materials' = '{}' FORMAT JSON CREATE ON MISSING
)
WHERE course_id = 1;
-- ============
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   SET '$.materials.textbook' = 'Oracle 23ai: The Definitive Guide' CREATE ON MISSING,
                                            SET '$.materials.slides' = 15,
                                            SET '$.materials.lab_sessions' = 10
)
WHERE course_id = 1;
-- Cập nhật materials.online_resources
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   
        SET '$.materials.online_resources' = '["docs.oracle.com"]' FORMAT JSON                                      
)
WHERE course_id = 1;
--
UPDATE course_metadata
SET meta_data = JSON_TRANSFORM(meta_data,   
        APPEND '$.materials.online_resources' = '"livesql.oracle.com"' FORMAT JSON                                      
)
WHERE course_id = 1;
--============================================================
commit;
-- ==================================================================
-- Truy vấn
SELECT * FROM course_metadata cm WHERE course_id = 1;
-- Cấp 1
SELECT  cm.course_id,
        cm.meta_data.rating                 AS rating,
        -- cm.meta_data.language               AS language,
        JSON_VALUE(meta_data, '$.language')   AS language,
        --cm.meta_data.online               AS is_online_status, -- Lỗi từ khóa hệ thống
        JSON_VALUE(meta_data, '$.online')   AS online_val,
        cm.meta_data.max_students           AS max_students
FROM course_metadata cm
WHERE course_id = 1;
-- Cấp 2
SELECT JSON_SERIALIZE(meta_data PRETTY) AS pretty_json
FROM course_metadata
WHERE course_id = 1;
--
SELECT  cm.course_id,        
        cm.meta_data.materials.textbook     AS textbook,
        cm.meta_data.materials.slides       AS slide_count,        
        cm.meta_data.materials.lab_sessions AS lab_session_count,
        JSON_VALUE(meta_data, '$.assessment.lab')   AS lab_score,
        JSON_VALUE(meta_data, '$.assessment.midterm')   AS midterm_score,
        JSON_VALUE(meta_data, '$.assessment.final' RETURNING NUMBER  NULL ON ERROR )   AS final_score
        -- trả về null nếu không tìm thấy
FROM course_metadata cm
WHERE course_id = 1;
-- ===============================================================
-- Thực hiện tính toán trên các cột
-- Thêm thuộc tính RETURNING NUMBER để trả kết quả về là 1 số
SELECT  cm.course_id,        
        JSON_VALUE(meta_data, '$.assessment.lab' RETURNING NUMBER)   +
        JSON_VALUE(meta_data, '$.assessment.midterm' RETURNING NUMBER)   +
        JSON_VALUE(meta_data, '$.assessment.final' RETURNING NUMBER  NULL ON ERROR -- trả về null nếu không tìm thấy
)   AS final_score
FROM course_metadata cm
WHERE course_id = 1;
-- ===================================================================
-- Xuất dữ liệu dạng mảng dùng JSON_QUERY
SELECT  cm.course_id,
    JSON_QUERY(cm.meta_data, '$.syllabus') AS syllabus_json
FROM course_metadata cm
WHERE course_id = 1;
-- Xuất dữ liệu dạng mảng dùng JSON_EXISTS
SELECT  cm.course_id,
        JSON_VALUE(meta_data, '$.syllabus[0]') AS first_syllabus_item
FROM course_metadata cm
WHERE course_id = 1
AND JSON_EXISTS(cm.meta_data, '$.syllabus[0]')  ; -- Kiểm tra syllabus phải tồn tại dữ liệu ở vị trí 0
-- Xuất dữ liệu dạng mảng dùng JSON_TABLE và COLUNM
SELECT  cm.course_id,
        jt.week_no,
        jt.course_details
FROM course_metadata cm,
    JSON_TABLE(
        cm.meta_data,  -- Cột chứa dữ liệu JSON
        '$.syllabus[*]' -- Đường dẫn đến mảng
        COLUMNS (
          week_no FOR ORDINALITY,             -- cột số thứ tự (1,2,3...)
          course_details VARCHAR2(300) PATH '$'       -- Từng phần tử trong mảng
        )
      ) jt
WHERE course_id = 1;
-- =======================================
-- Xuất dữ liệu $.materials.online_resources
SELECT  cm.course_id,
        jt.res_no,
        jt.res_details
FROM course_metadata cm,
    JSON_TABLE(
        cm.meta_data,  -- Cột chứa dữ liệu JSON
        '$.materials.online_resources[*]' -- Đường dẫn đến mảng
        COLUMNS (
          res_no FOR ORDINALITY,             -- cột số thứ tự (1,2,3...)
          res_details VARCHAR2(300) PATH '$'       -- Từng phần tử trong mảng
        )
      ) jt
WHERE course_id = 1;