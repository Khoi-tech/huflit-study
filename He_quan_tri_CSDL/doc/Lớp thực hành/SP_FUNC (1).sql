SET SERVEROUTPUT ON; 
--===================================================================
-- KHAI BÁO THỦ TỤC KHÔNG CÓ TRUYỀN THAM SỐ
CREATE OR REPLACE PROCEDURE proc1
IS
    -- Khai báo biến kiểu chuỗi
    v_proc_name VARCHAR2(50):='THU TUC 1: IN MA SO SINH VIEN';
    -- Khai báo biến kiểu số nguyên
    v_student_id NUMBER :=1;
BEGIN
    DBMS_OUTPUT.PUT_LINE(v_proc_name);
    DBMS_OUTPUT.PUT_LINE('Ma sinh vien la :'||v_student_id);
END proc1;
-- GỌI THỦ TỤC
EXEC proc1;
-- XÓA THỦ TỤC 
DROP PROCEDURE proc1;
--===================================================================
CREATE OR REPLACE PROCEDURE proc1_1
IS
    -- Khai báo biến kiểu chuỗi
    v_proc_name VARCHAR2(50):='THU TUC 1: IN MA SO SINH VIEN VA TEN SINH VIEN';
    -- Khai báo biến kiểu số nguyên
    v_student_id NUMBER :=1;
    -- Khai báo biến chứa dữ liệu tên sinh viên
    v_student_name students.full_name%type;
BEGIN
    DBMS_OUTPUT.PUT_LINE(v_proc_name);
    DBMS_OUTPUT.PUT_LINE('Ma sinh vien la :'||v_student_id);
    -- Lấy dữ liệu từ bảng gán vào biến v_student_name
    SELECT full_name INTO v_student_name FROM students WHERE student_id=v_student_id;
    DBMS_OUTPUT.PUT_LINE('Ten sinh vien la :'||v_student_name);
END proc1_1;
-- GỌI THỦ TỤC
EXEC proc1_1;
-- XÓA THỦ TỤC 
DROP PROCEDURE proc1_1;
--===================================================================
-- KHAI BÁO THỦ TỤC CÓ TRUYỀN THAM SỐ IN
CREATE OR REPLACE PROCEDURE proc2 (p_student_id IN students.student_id%type)
IS
    -- Khai báo biến kiểu chuỗi
    v_proc_name VARCHAR2(50):='THU TUC 2: IN TEN SINH VIEN';
    -- Khai báo biến chứa dữ liệu tên sinh viên
    v_student_name students.full_name%type;
BEGIN
    DBMS_OUTPUT.PUT_LINE(v_proc_name);
    DBMS_OUTPUT.PUT_LINE('Ma sinh vien la :'||p_student_id);
    SELECT full_name INTO v_student_name FROM students WHERE student_id=p_student_id;
    DBMS_OUTPUT.PUT_LINE('Ten sinh vien la :'||v_student_name);
END proc2;
-- GỌI THỦ TỤC CÁCH 1 
EXEC proc2(1);
-- GỌI THỦ TỤC CÁCH 2
EXEC proc2(p_student_id=>1);
-- GỌI THỦ TỤC CÁCH 3-- KHÔNG SỬ DỤNG BIẾN
BEGIN
    proc2(p_student_id=>1);
END;
-- GỌI THỦ TỤC CÁCH 4 -- CÓ SỬ DỤNG BIẾN
DECLARE
    v_id students.student_id%type:=1;
BEGIN
    PROC2(v_id);
    proc2(p_student_id=>v_id);
END;
-- XÓA THỦ TỤC 
DROP PROCEDURE proc2;
--===================================================================
-- KHAI BÁO THỦ TỤC CÓ TRUYỀN THAM SỐ OUT
CREATE OR REPLACE PROCEDURE proc3 (p_number OUT NUMBER)
IS
    -- Khai báo biến kiểu chuỗi
    v_proc_name VARCHAR2(50):='THU TUC 3: DEM SO LUONG SINH VIEN';
BEGIN
    DBMS_OUTPUT.PUT_LINE(v_proc_name);
    SELECT COUNT(*) INTO p_number FROM students;
END proc3;
-- GỌI THỦ TỤC
DECLARE
    v_number NUMBER;
BEGIN
    -- Gọi thủ tục và gán giá trị vào biến v_number
    proc3(v_number);
    DBMS_OUTPUT.PUT_LINE('So luong sinh vien la:'||v_number);
    proc3(p_number => v_number);
    DBMS_OUTPUT.PUT_LINE('So luong sinh vien la:'||v_number);
END;
-- XÓA THỦ TỤC
DROP PROCEDURE proc3;
-- ===============================================================
CREATE OR REPLACE FUNCTION func1 (
            p_id_stu enrollments.student_id%type,
            p_id_cou enrollments.course_id%type)
RETURN enrollments.final_grade%type
IS
    -- Khai báo biến kiểu chuỗi
    v_proc_name VARCHAR2(50):='HAM 1: LAY RA DIEM THI CUA SINH VIEN';
    -- Khai báo biến trả về kết quả
    v_grade enrollments.final_grade%type;
BEGIN
    DBMS_OUTPUT.PUT_LINE(v_proc_name);
    SELECT final_grade
    INTO v_grade
    FROM enrollments
    WHERE student_id=p_id_stu
    AND course_id=p_id_cou;
    -- Tra ve ket qua
    RETURN v_grade;
END;
-- GỌI HÀM
SELECT student_id,full_name,func1(student_id,1) AS DIEM
FROM students
WHERE student_id=1;
-- GỌI HÀM KHI KHÔNG TÌM THẤY DỮ LIỆU
SELECT student_id,full_name,func1(student_id,4) AS DIEM
FROM students
WHERE student_id=1;
-- SỬA LẠI KHAI BÁO HÀM
CREATE OR REPLACE FUNCTION func1 (
            p_id_stu enrollments.student_id%type,
            p_id_cou enrollments.course_id%type)
RETURN enrollments.final_grade%type
IS
    -- Khai báo biến kiểu chuỗi
    v_proc_name VARCHAR2(50):='HAM 1: LAY RA DIEM THI CUA SINH VIEN';
    -- Khai báo biến trả về kết quả
    v_grade enrollments.final_grade%type;
BEGIN
    DBMS_OUTPUT.PUT_LINE(v_proc_name);
    SELECT final_grade
    INTO v_grade
    FROM enrollments
    WHERE student_id=p_id_stu
    AND course_id=p_id_cou;
    -- Tra ve ket qua
    RETURN v_grade;
    
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RETURN NULL;

END func1;
-- ============================================
-- SỬ DỤNG CON TRỎ ĐỂ HIỂN THỊ DỮ LIỆU TRONG BẢNG
CREATE OR REPLACE PROCEDURE proc4
IS
    CURSOR c_list IS SELECT * FROM students;
BEGIN 
    FOR rec IN c_list LOOP
        DBMS_OUTPUT.PUT_LINE(rec.student_id ||' '||rec.full_name||' '||rec.email);
    END LOOP;
END proc4;
-- GỌI THỦ TỤC
EXEC proc4;    
-- XÓA THỦ TỤC
DROP PROCEDURE proc4;
-- ============================================
-- SỬ DỤNG CON TRỎ ĐỂ HIỂN THỊ DỮ LIỆU TRONG BẢNG
CREATE OR REPLACE PROCEDURE proc5
IS
    c_list SYS_REFCURSOR;
    v_id students.student_id%type;
    v_name students.full_name%type;
    v_email students.email%type;
BEGIN 
    OPEN c_list FOR SELECT student_id,full_name,email FROM students;
    
    LOOP
        FETCH c_list INTO v_id,v_name,v_email;
        EXIT WHEN c_list%NOTFOUND; 
        DBMS_OUTPUT.PUT_LINE( v_id||' '||v_name||' '||v_email);
    END LOOP;
    CLOSE c_list;
END proc5;
-- GỌI THỦ TỤC
EXEC proc5;    
-- XÓA THỦ TỤC
DROP PROCEDURE proc5;
