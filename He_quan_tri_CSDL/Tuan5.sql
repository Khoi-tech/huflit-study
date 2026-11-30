-- ============================================================================
-- BƯỚC 0: TẠO VÀ CHUẨN BỊ BẢNG NỀN TẢNG (CHẠY TRƯỚC KHI LÀM LAB 5)
-- ============================================================================

-- Xóa các bảng cũ theo thứ tự khóa ngoại (từ bảng con đến bảng cha) để tránh lỗi xung đột FK
DROP TABLE enrollments CASCADE CONSTRAINTS PURGE;
DROP TABLE students CASCADE CONSTRAINTS PURGE;
DROP TABLE courses CASCADE CONSTRAINTS PURGE;
DROP TABLE professors CASCADE CONSTRAINTS PURGE;
DROP TABLE departments CASCADE CONSTRAINTS PURGE;

-- 1. Bảng DEPARTMENTS (Khoa)
CREATE TABLE departments (
  dept_id     NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY, -- Khóa chính tự tăng từ 1
  dept_name   VARCHAR2(100) UNIQUE NOT NULL,                                                -- Tên khoa là duy nhất, không rỗng
  location    VARCHAR2(100),                                                                -- Vị trí văn phòng khoa
  budget      NUMBER(15, 2),                                                                -- Ngân sách khoa
  created_at  TIMESTAMP DEFAULT SYSTIMESTAMP                                                -- Ngày giờ tạo bản ghi mặc định là hiện tại
);

-- 2. Bảng PROFESSORS (Giảng viên)
CREATE TABLE professors (
  prof_id     NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY, -- Khóa chính mã giảng viên tự tăng
  full_name   VARCHAR2(100) NOT NULL,                                                       -- Họ tên giảng viên
  email       VARCHAR2(150) UNIQUE,                                                         -- Email định danh duy nhất
  dept_id     NUMBER REFERENCES departments(dept_id),                                       -- Khóa ngoại liên kết tới phòng ban
  salary      NUMBER(12,2),                                                                 -- Mức lương
  hire_date   DATE                                                                          -- Ngày tuyển dụng
);

-- 3. Bảng STUDENTS (Sinh viên)
CREATE TABLE students (
  student_id  NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY, -- Khóa chính mã sinh viên tự tăng
  full_name   VARCHAR2(100) NOT NULL,                                                       -- Họ tên sinh viên
  email       VARCHAR2(150) UNIQUE NOT NULL,                                                -- Email sinh viên duy nhất
  birth_date  DATE,                                                                         -- Ngày sinh
  dept_id     NUMBER REFERENCES departments(dept_id),                                       -- Khóa ngoại tham chiếu bảng departments
  gpa         NUMBER(3,2) CHECK (gpa BETWEEN 0 AND 4),                                      -- Điểm trung bình từ 0.00 đến 4.00
  enrolled_at DATE DEFAULT SYSDATE                                                          -- Ngày nhập học, mặc định là ngày hiện tại
);

-- 4. Bảng COURSES (Khóa học / Môn học)
CREATE TABLE courses (
  course_id    NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY,-- Khóa chính môn học tự tăng
  course_code  VARCHAR2(20) UNIQUE,                                                         -- Mã môn học
  course_name  VARCHAR2(150) NOT NULL,                                                      -- Tên môn học
  credits      NUMBER(1) CHECK (credits BETWEEN 1 AND 5),                                   -- Số tín chỉ từ 1 đến 5
  dept_id      NUMBER REFERENCES departments(dept_id),                                      -- Thuộc khoa nào
  prof_id      NUMBER REFERENCES professors(prof_id),                                       -- Giảng viên phụ trách
  max_seats    NUMBER                                                                       -- Số lượng chỗ tối đa
);

-- 5. Bảng ENROLLMENTS (Đăng ký môn học)
CREATE TABLE enrollments (
  enroll_id     NUMBER GENERATED ALWAYS AS IDENTITY(START WITH 1 INCREMENT BY 1) PRIMARY KEY,-- Khóa chính lượt đăng ký
  student_id    NUMBER NOT NULL REFERENCES students(student_id) ON DELETE CASCADE,           -- Khóa ngoại SV, xóa SV tự động xóa đăng ký
  course_id     NUMBER NOT NULL REFERENCES courses(course_id) ON DELETE CASCADE,             -- Khóa ngoại môn học
  enroll_date   DATE DEFAULT SYSDATE,                                                        -- Ngày đăng ký
  final_grade   NUMBER(3,1) CHECK (final_grade BETWEEN 0 AND 10),                            -- Điểm tổng kết thang điểm 10
  status        VARCHAR2(20) DEFAULT 'ACTIVE',                                               -- Trạng thái: ACTIVE, COMPLETED, CANCELLED
  CONSTRAINT uq_enrollment UNIQUE (student_id, course_id)                                    -- Một SV chỉ đăng ký 1 môn 1 lần
);

COMMIT;