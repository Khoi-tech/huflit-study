select student_id,full_name,email,birth_date,dept_id,gpa,enrolled_at        from students;
select course_id,course_code,course_name,credits,dept_id,prof_id,max_seats  from courses;
select enrollment_id,student_id,course_id,enroll_date,final_grade,status    from enrollments;
--==================================================
-- Lấy dữ liệu từ 3 bảng
SELECT  s.full_name,
        s.email,
        c.course_name,
        c.course_code,
        e.final_grade,
        e.status,
        e.enroll_date
FROM students s
JOIN enrollments e  ON s.student_id = e.student_id
JOIN courses c      ON e.course_id = c.course_id;
--===================================================
-- Tạo View để lấy dữ liệu từ những bảng trên
CREATE OR REPLACE VIEW v_view01 AS
SELECT  s.full_name AS student_name,
        s.email,
        c.course_name,
        c.course_code,
        e.final_grade,
        e.status,
        e.enroll_date
FROM students s
JOIN enrollments e  ON s.student_id = e.student_id
JOIN courses c      ON e.course_id = c.course_id;
--===================================================
-- Gọi view hiển thị dữ liệu
SELECT * FROM v_view01;
-- View có thể hiển thị dữ liệu nhưng không thể hiện được mốiquan hệ giữa các bảng.
--===================================================
-- Khai báo đồ thị
CREATE OR REPLACE PROPERTY GRAPH g_graph01
-- Tạo các đỉnh là bảng student và bảng courses 
-- Vì student nối tới enrollments bằng khóa student_id-student_id
-- Vì courses nối tới enrollments bằng khóa course_id-course_id
-- Bảng Enrollments là bảng ở giữa 2 bảng này.
VERTEX TABLES(
    students KEY (student_id) LABEL students PROPERTIES (student_id,full_name,email,birth_date,dept_id,gpa,enrolled_at),
    courses KEY (course_id) LABEL courses PROPERTIES (course_id,course_code,course_name,credits,dept_id,prof_id,max_seats)
)
-- Khai báo bảng enrollment là cạnh vì là bảng ở giữa
EDGE TABLES(
    enrollments KEY (enrollment_id)
    SOURCE KEY (student_id) REFERENCES students (student_id)
    DESTINATION KEY (course_id) REFERENCES courses (course_id)
    LABEL enrollments PROPERTIES (enroll_date, final_grade, status)    
);
--===================================================
-- Xem danh sách các đồ thị có trong hệ thống
SELECT * FROM all_property_graphs ;
--===================================================
-- Xem từng thành phần có trong đồ thị
SELECT graph_name, element_name, element_kind, object_name FROM all_pg_elements;
--===================================================
-- Xem danh sách các property có trong đồ thị
SELECT graph_name, label_name, property_name   FROM all_pg_label_properties;
--===================================================
-- Truy vấn lấy ra tên sinh viên, tên môn học, điểm từ đồ thị
SELECT full_name,course_name,grade
FROM GRAPH_TABLE(g_graph01
    -- Cú pháp (đỉnh)-[cạnh]->(đỉnh)
    -- * Đỉnh (Vertex): Luôn được đặt bên trong ngoặc tròn ()
    -- *Cạnh (Edge): Luôn được đặt bên trong ngoặc vuông []
    -- * Từ SOURCE sang EDGE dùng dấu -
    -- * Từ EDGE sang DESTINATION dùng dấu ->
    -- "Đi từ đỉnh sinh viên (s), đi qua cạnh đăng ký (en), để tới đỉnh khóa học (c)"
    MATCH (s IS students)-[e IS enrollments]->(c IS courses)
    COLUMNS(    s.full_name     AS full_name,
                c.course_name   AS course_name,
                e.final_grade AS grade
            )
);
-- Lấy thông tin của sinh viên cụ thể
SELECT full_name,course_name,grade
FROM GRAPH_TABLE(g_graph01
    -- Cú pháp (đỉnh)-[cạnh]->(đỉnh)
    -- * Đỉnh (Vertex): Luôn được đặt bên trong ngoặc tròn ()
    -- *Cạnh (Edge): Luôn được đặt bên trong ngoặc vuông []
    -- * Từ SOURCE sang EDGE dùng dấu -
    -- * Từ EDGE sang DESTINATION dùng dấu ->
    -- "Đi từ đỉnh sinh viên (s), đi qua cạnh đăng ký (en), để tới đỉnh khóa học (c)"
    MATCH (s IS students)-[e IS enrollments]->(c IS courses)
    COLUMNS(    s.full_name     AS full_name,
                c.course_name   AS course_name,
                e.final_grade AS grade
            )
)
WHERE full_name = N'Nguyễn Minh Anh';
-- Hoặc
SELECT full_name,course_name,grade
FROM GRAPH_TABLE(g_graph01
    MATCH (s IS students)-[e IS enrollments]->(c IS courses)
    -- Thêm điều kiện sau MATCH
    WHERE s.full_name = N'Nguyễn Minh Anh'
    COLUMNS(    s.full_name     AS full_name,
                c.course_name   AS course_name,
                e.final_grade AS grade
            )    
);
-- ==================================================================
select dept_id,dept_name,dept_location,budget,created_at from departments;
select professor_id,full_name,email,dept_id,salary,hire_date from professors;
-- ==================================================================
-- Khai báo đồ thị nối 2 bảng
CREATE OR REPLACE PROPERTY GRAPH g_graph01
VERTEX TABLES (
    departments KEY (dept_id)       LABEL departments  PROPERTIES (dept_id, dept_name, budget),
    professors  KEY (professor_id)  LABEL professor    PROPERTIES (professor_id, full_name, email, salary)
)
EDGE TABLES (
    -- Bảng professor vừa là đỉnh, vừa là cạnh nên cần sử dụng tên khác
    -- Khai báo AS với tên mới
    professors AS prof_edge KEY (professor_id)
    SOURCE KEY (professor_id) REFERENCES professors(professor_id)
    DESTINATION KEY (dept_id) REFERENCES departments(dept_id)
    LABEL belongs_to
    PROPERTIES (hire_date)
);
--================================================================
-- Truy vấn
SELECT prof_name, dept_name, hire_date
FROM GRAPH_TABLE(g_graph01
    MATCH (p IS professor) -[r IS belongs_to]-> (d IS departments)
    COLUMNS (
        p.full_name AS prof_name,
        d.dept_name AS dept_name,
        r.hire_date AS hire_date
    )
);
--===============================================================
-- Tạo đồ thị nối 5 bảng
-- Đường đi:
-- * students    - enrollment -> course
-- * professors  - course     -> course
-- Đỉnh : departments, students,courses,professors
-- Cạnh : enrollment, professors
CREATE OR REPLACE PROPERTY GRAPH g_graph01
VERTEX TABLES (
    departments KEY (dept_id)       LABEL departments  PROPERTIES (dept_id, dept_name, budget),
    students KEY (student_id) LABEL students PROPERTIES (student_id,full_name,email,birth_date,dept_id,gpa,enrolled_at),
    courses KEY (course_id) LABEL courses PROPERTIES (course_id,course_code,course_name,credits,dept_id,prof_id,max_seats),
    professors  KEY (professor_id)  LABEL professor    PROPERTIES (professor_id, full_name, email, salary)
)
EDGE TABLES (
    courses AS course_prof KEY (course_id)
    SOURCE KEY (prof_id) REFERENCES professors(professor_id)
    DESTINATION KEY (course_id) REFERENCES courses(course_id)
    LABEL teaches
    PROPERTIES (course_name),
    --==========================================================
    enrollments KEY (enrollment_id)
    SOURCE KEY (student_id) REFERENCES students(student_id)
    DESTINATION KEY (course_id) REFERENCES courses(course_id)
    LABEL enrolled_in
    PROPERTIES (final_grade, status)
);
--================================================================
-- Truy vấn lấy : Tên giáo viên, Tên sinh viên, Tên môn học và Điểm
SELECT 
    professor_name,
    student_name,
    course_name,
    final_grade
FROM GRAPH_TABLE(g_graph01
    MATCH (s IS students) -[e IS enrolled_in]-> (c IS courses)
          <-[t IS teaches]- (p IS professor)
    COLUMNS (
        p.full_name   AS professor_name,
        s.full_name   AS student_name,
        c.course_name AS course_name,
        e.final_grade AS final_grade
    )
);
--================================================================
-- Truy vấn lấy : Tên giáo viên, Tên sinh viên, Tên môn học, Điểm và tên khoa
SELECT 
    professor_name,
    student_name,
    course_name,
    dept_name,
    final_grade
FROM GRAPH_TABLE(g_graph01
    MATCH (s IS students) -[e IS enrolled_in]-> (c IS courses)
          <-[t IS teaches]- (p IS professor),
          (d IS departments)        -- Thêm bảng departments vào truy vấn
    WHERE c.dept_id = d.dept_id     -- Đặt điều kiện lọc giống lệnh kết thông thường
    COLUMNS (
        p.full_name   AS professor_name,
        s.full_name   AS student_name,
        c.course_name AS course_name,
        d.dept_name   AS dept_name,
        e.final_grade AS final_grade
    )
);