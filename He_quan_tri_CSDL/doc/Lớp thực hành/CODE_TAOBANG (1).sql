--
DROP TABLE enrollments;
DROP TABLE  students;
DROP TABLE courses;
DROP TABLE professors;
DROP TABLE departments;
-- 1. Bảng Departments (giữ nguyên, không xung đột)
CREATE TABLE departments (
  dept_id     NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY,
  dept_name   VARCHAR2(100) UNIQUE NOT NULL,
  location    VARCHAR2(100),
  budget      NUMBER(15, 2),
  created_at  TIMESTAMP DEFAULT SYSTIMESTAMP
);

-- 2. Bảng Students (thêm dept_id, đổi created_at -> enrolled_at)
CREATE TABLE students (
  student_id  NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY,
  full_name   VARCHAR2(100) NOT NULL,
  email       VARCHAR2(150) UNIQUE NOT NULL,
  birth_date  DATE,
  dept_id     NUMBER REFERENCES departments(dept_id),
  gpa         NUMBER(3,2) CHECK (gpa BETWEEN 0 AND 4),
  enrolled_at DATE DEFAULT SYSDATE
);

-- 3. Bảng Professors (thêm salary, hire_date)
CREATE TABLE professors (
  professor_id NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY,
  full_name    VARCHAR2(100) NOT NULL,
  email        VARCHAR2(150) UNIQUE,
  dept_id      NUMBER REFERENCES departments(dept_id),
  salary       NUMBER(12,2),
  hire_date    DATE
);

-- 4. Bảng Courses (đổi professor_id -> prof_id, thêm dept_id, max_seats,
--    cho phép course_code NULL vì INSERT không cung cấp giá trị này)
CREATE TABLE courses (
  course_id    NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY,
  course_code  VARCHAR2(20) UNIQUE,          -- bỏ NOT NULL vì INSERT không có giá trị
  course_name  VARCHAR2(150) NOT NULL,
  credits      NUMBER(1) CHECK (credits BETWEEN 1 AND 5),
  dept_id      NUMBER REFERENCES departments(dept_id),
  prof_id      NUMBER REFERENCES professors(professor_id),
  max_seats    NUMBER
);

-- 5. Bảng Enrollments (đổi enrolled_at -> enroll_date, grade -> final_grade
--    kiểu NUMBER, thêm status)
CREATE TABLE enrollments (
  enrollment_id NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY,
  student_id    NUMBER NOT NULL REFERENCES students(student_id),
  course_id     NUMBER NOT NULL REFERENCES courses(course_id),
  enroll_date   DATE DEFAULT SYSDATE,
  final_grade   NUMBER(3,1) CHECK (final_grade BETWEEN 0 AND 10),
  status        VARCHAR2(20) DEFAULT 'ACTIVE',
  CONSTRAINT uq_enrollment UNIQUE (student_id, course_id)
);

COMMIT;
--
DELETE FROM enrollments;
DELETE FROM students;
DELETE FROM courses;
DELETE FROM professors;
DELETE FROM departments;
COMMIT;
--
-- ════════════════════════════════════════════════════════
-- STEP 1: INSERT DEPARTMENTS (5 khoa)
-- ════════════════════════════════════════════════════════
INSERT INTO departments (dept_name, location, budget) VALUES (N'Công Nghệ Thông Tin', N'Tòa A, Tầng 3', 850000000);
INSERT INTO departments (dept_name, location, budget) VALUES (N'Kế Toán Tài Chính',   N'Tòa B, Tầng 2', 620000000);
INSERT INTO departments (dept_name, location, budget) VALUES (N'Marketing',            N'Tòa C, Tầng 1', 430000000);
INSERT INTO departments (dept_name, location, budget) VALUES (N'Quản Trị Kinh Doanh',  N'Tòa D, Tầng 4', 510000000);
INSERT INTO departments (dept_name, location, budget) VALUES (N'Kỹ Thuật Điện Tử',     N'Tòa A, Tầng 1', 720000000);
COMMIT;
 
-- ════════════════════════════════════════════════════════
-- STEP 2: INSERT PROFESSORS (8 giảng viên)
-- ════════════════════════════════════════════════════════
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Nguyễn Văn An',    'an.nv@uni.edu.vn',    1, 28000000, DATE '2016-09-01');
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Trần Thị Bích',   'bich.tt@uni.edu.vn',  1, 32000000, DATE '2014-03-15');
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Lê Minh Cường',   'cuong.lm@uni.edu.vn', 2, 24000000, DATE '2018-01-10');
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Phạm Thị Dung',   'dung.pt@uni.edu.vn',  2, 26000000, DATE '2019-07-20');
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Hoàng Văn Em',    'em.hv@uni.edu.vn',    3, 22000000, DATE '2020-02-14');
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Võ Thị Phượng',   'phuong.vt@uni.edu.vn',4, 27000000, DATE '2017-08-30');
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Đặng Quốc Hùng',  'hung.dq@uni.edu.vn',  1, 35000000, DATE '2012-01-05');
INSERT INTO professors (full_name, email, dept_id, salary, hire_date) VALUES
  (N'Nguyễn Thị Lan',  'lan.nt@uni.edu.vn',   5, 29000000, DATE '2015-06-18');
COMMIT;
 
-- ════════════════════════════════════════════════════════
-- STEP 3: INSERT STUDENTS (15 sinh viên, trải đều các khoa)
-- Lưu ý: một số sinh viên cùng khoa có GPA TRÙNG NHAU để
-- quan sát sự khác biệt giữa RANK() và DENSE_RANK().
-- ════════════════════════════════════════════════════════
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Nguyễn Minh Anh',  'anh.nm@sv.edu.vn',  DATE '2002-05-12', 1, 3.75, DATE '2021-09-01');
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Trần Văn Bình',    'binh.tv@sv.edu.vn', DATE '2002-11-23', 1, 3.20, DATE '2021-09-01');
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Lê Thị Cẩm',       'cam.lt@sv.edu.vn',  DATE '2003-01-08', 1, 3.55, DATE '2022-09-01');  -- GPA trùng với Phạm Đức Đạt
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Phạm Đức Đạt',     'dat.pd@sv.edu.vn',  DATE '2002-07-30', 1, 3.55, DATE '2021-09-01');  -- GPA trùng với Lê Thị Cẩm
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Hoàng Thị Em',     'em.ht@sv.edu.vn',   DATE '2003-04-15', 2, 3.40, DATE '2022-09-01');  -- GPA trùng với Võ Văn Phong
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Võ Văn Phong',     'phong.vv@sv.edu.vn',DATE '2002-09-01', 2, 3.40, DATE '2021-09-01');  -- GPA trùng với Hoàng Thị Em
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Đỗ Thị Giang',     'giang.dt@sv.edu.vn',DATE '2003-06-22', 2, 3.85, DATE '2022-09-01');
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Bùi Minh Hảo',     'hao.bm@sv.edu.vn',  DATE '2002-12-10', 3, 3.10, DATE '2021-09-01');  -- GPA trùng với Ngô Thị Hương
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Ngô Thị Hương',    'huong.nt@sv.edu.vn',DATE '2003-02-28', 3, 3.10, DATE '2022-09-01');  -- GPA trùng với Bùi Minh Hảo
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Trịnh Văn Khoa',   'khoa.tv@sv.edu.vn', DATE '2002-08-19', 3, 3.95, DATE '2021-09-01');
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Mai Thị Lan',      'lan.mt@sv.edu.vn',  DATE '2003-03-07', 4, 3.60, DATE '2022-09-01');  -- GPA trùng với Đinh Văn Minh
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Đinh Văn Minh',    'minh.dv@sv.edu.vn', DATE '2002-10-14', 4, 3.60, DATE '2021-09-01');  -- GPA trùng với Mai Thị Lan
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Trương Thị Ngọc',  'ngoc.tt@sv.edu.vn', DATE '2003-07-03', 5, 3.30, DATE '2022-09-01');  -- GPA trùng với Hà Văn Oanh
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Hà Văn Oanh',      'oanh.hv@sv.edu.vn', DATE '2002-06-25', 5, 3.30, DATE '2021-09-01');  -- GPA trùng với Trương Thị Ngọc
INSERT INTO students (full_name, email, birth_date, dept_id, gpa, enrolled_at) VALUES
  (N'Lý Thị Phượng',    'phuong.lt@sv.edu.vn',DATE '2003-09-11',1, 1.95, DATE '2022-09-01');
COMMIT;
 
-- ════════════════════════════════════════════════════════
-- STEP 4: INSERT COURSES (8 môn học)
-- ════════════════════════════════════════════════════════
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Cơ Sở Dữ Liệu',             3, 1, 1, 45);
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Lập Trình Hướng Đối Tượng', 4, 1, 2, 40);
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Mạng Máy Tính',             3, 1, 7, 35);
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Kế Toán Tài Chính',         4, 2, 3, 50);
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Kiểm Toán Nội Bộ',          2, 2, 4, 30);
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Marketing Căn Bản',         3, 3, 5, 55);
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Quản Trị Chiến Lược',       3, 4, 6, 40);
INSERT INTO courses (course_name, credits, dept_id, prof_id, max_seats) VALUES
  (N'Điện Tử Căn Bản',           4, 5, 8, 35);
COMMIT;
-- ════════════════════════════════════════════════════════
-- STEP 5: INSERT ENROLLMENTS (22 records, varied grades)
-- ════════════════════════════════════════════════════════
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (1, 1, DATE '2023-09-05',  8.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (1, 2, DATE '2023-09-05',  7.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (2, 1, DATE '2023-09-05',  6.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (2, 3, DATE '2023-09-06',  5.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (3, 1, DATE '2023-09-06',  4.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (3, 2, DATE '2023-09-07',  5.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (4, 1, DATE '2023-09-07',  9.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (4, 3, DATE '2023-09-08',  8.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (5, 4, DATE '2023-09-08',  7.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (5, 5, DATE '2023-09-09',  6.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (6, 4, DATE '2023-09-09',  3.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (7, 4, DATE '2023-09-10',  9.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (7, 5, DATE '2023-09-10',  8.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (8, 6, DATE '2023-09-11',  7.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (9, 6, DATE '2023-09-11',  4.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (10,6, DATE '2023-09-12', 10.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (11,7, DATE '2023-09-12',  8.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (12,7, DATE '2023-09-13',  6.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (13,8, DATE '2023-09-13',  7.5, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (14,8, DATE '2023-09-14',  9.0, 'COMPLETED');
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (15,1, DATE '2023-09-14',  NULL,'ACTIVE');   -- No grade yet
INSERT INTO enrollments (student_id, course_id, enroll_date, final_grade, status) VALUES
  (1, 3, DATE '2024-02-10',  7.5, 'COMPLETED');
COMMIT;
 
-- ════════════════════════════════════════════════════════
-- STEP 6: Create the ORG_TREE hierarchy table
-- ════════════════════════════════════════════════════════
CREATE TABLE org_tree (
  node_id    NUMBER PRIMARY KEY,
  node_name  VARCHAR2(100),
  parent_id  NUMBER REFERENCES org_tree(node_id),
  node_level VARCHAR2(20)
);
 
INSERT INTO org_tree VALUES (1,  N'Trường Đại Học ABC',     NULL, 'TRUONG');
INSERT INTO org_tree VALUES (2,  N'Khoa CNTT',              1,    'KHOA');
INSERT INTO org_tree VALUES (3,  N'Khoa Kinh Tế',           1,    'KHOA');
INSERT INTO org_tree VALUES (4,  N'Khoa Kỹ Thuật',          1,    'KHOA');
INSERT INTO org_tree VALUES (5,  N'Bộ Môn HTTT',            2,    'BOMON');
INSERT INTO org_tree VALUES (6,  N'Bộ Môn KTPM',            2,    'BOMON');
INSERT INTO org_tree VALUES (7,  N'Bộ Môn TTNT',            2,    'BOMON');
INSERT INTO org_tree VALUES (8,  N'Bộ Môn Kế Toán',         3,    'BOMON');
INSERT INTO org_tree VALUES (9,  N'Bộ Môn Tài Chính',       3,    'BOMON');
INSERT INTO org_tree VALUES (10, N'Bộ Môn Điện Tử',         4,    'BOMON');
INSERT INTO org_tree VALUES (11, N'Tổ Giảng Viên HTTT',     5,    'TONGV');
INSERT INTO org_tree VALUES (12, N'Tổ Giảng Viên KTPM',     6,    'TONGV');
COMMIT;
 
-- Verify data:
SELECT 'OK - departments:' || COUNT(*) AS result FROM departments UNION ALL
SELECT 'OK - professors: ' || COUNT(*) FROM professors UNION ALL
SELECT 'OK - students:   ' || COUNT(*) FROM students UNION ALL
SELECT 'OK - courses:    ' || COUNT(*) FROM courses UNION ALL
SELECT 'OK - enrollments:' || COUNT(*) FROM enrollments UNION ALL
SELECT 'OK - org_tree:   ' || COUNT(*) FROM org_tree;