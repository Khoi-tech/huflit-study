SET SERVEROUTPUT ON;
--=================================================================================
DECLARE
    -- Bên trong khối DECLARE sẽ là các khai báo những đối tượng được sử dụng trong  toàn khối,
BEGIN
    -- Bên trong khối BEGIN-END là toàn bộ chương trình
    DBMS_OUTPUT.PUT_LINE('Thực thi khối lệnh trong khối');
    --EXCEPTION 
    -- Bên trong khối EXCEPTION là những câu lệnh xử lý ngoại lệ/lỗi phát sinh trong toàn bộ khối
END; 
--=================================================================================
CREATE OR REPLACE PROCEDURE ThucThiKhoi
is
begin
    DECLARE
    -- Bên trong khối DECLARE sẽ là các khai báo những đối tượng được sử dụng trong  toàn khối,
    BEGIN
    -- Bên trong khối BEGIN-END là toàn bộ chương trình
    DBMS_OUTPUT.PUT_LINE('Thực thi khối lệnh trong khối');
    --EXCEPTION 
    -- Bên trong khối EXCEPTION là những câu lệnh xử lý ngoại lệ/lỗi phát sinh trong toàn bộ khối
    END; 
end ThucThiKhoi;

exec ThucThiKhoi;

drop procedure ThucThiKhoi;
-- ===============================================================
DECLARE
    -- 1. Biến kiểu số
    v_number      NUMBER := 123456.789;
    v_number_ps   NUMBER(5, 2) := 123.45;  -- Tối đa 5 chữ số, trong đó có 2 chữ số phần thập phân
    v_pls_integer PLS_INTEGER := 1500;     -- Số nguyên xử lý nhanh bằng phần cứng

    -- 2. Biến kiểu chữ
    v_varchar2    VARCHAR2(50) := 'Chào mừng đến với Oracle PL/SQL';
    v_char        CHAR(5) := 'ORCL';       -- Độ dài cố định, tự động đệm khoảng trắng nếu thiếu

    -- 3. Biến kiểu ngày giờ
    v_date        DATE := SYSDATE;         -- Ngày giờ hiện tại (độ chính xác đến giây)
    v_timestamp   TIMESTAMP := SYSTIMESTAMP; -- Ngày giờ chi tiết đến mili-giây và múi giờ

    -- 4. Biến kiểu BOOLEAN
    v_boolean     BOOLEAN := TRUE;         -- Nhận giá trị TRUE, FALSE hoặc NULL

BEGIN
    -- In biến kiểu số
    DBMS_OUTPUT.PUT_LINE('1. NUMBER: ' || v_number);
    DBMS_OUTPUT.PUT_LINE ('2. NUMBER(5,2): ' || v_number_ps);
    DBMS_OUTPUT.PUT_LINE ('3. PLS_INTEGER: ' || v_pls_integer);
    
    -- In biến kiểu chữ
    DBMS_OUTPUT.PUT_LINE ('4. VARCHAR2: ' || v_varchar2);
    DBMS_OUTPUT.PUT_LINE ('5. CHAR: [' || v_char || ']');
    
    -- In biến kiểu ngày giờ (dùng TO_CHAR để định dạng hiển thị theo mẫu)
    DBMS_OUTPUT.PUT_LINE ('6. DATE: ' || TO_CHAR(v_date, 'DD/MM/YYYY HH24:MI:SS'));
    DBMS_OUTPUT.PUT_LINE ('7. TIMESTAMP: ' || v_timestamp);
    
    -- In biến kiểu BOOLEAN (Lưu ý: DBMS_OUTPUT không hỗ trợ in trực tiếp BOOLEAN, phải dùng điều kiện)
    IF v_boolean THEN
        DBMS_OUTPUT.PUT_LINE ('8. BOOLEAN: TRUE');
    ELSE
        DBMS_OUTPUT.PUT_LINE ('8. BOOLEAN: FALSE');
    END IF;

END;
--====================================================================================
DECLARE
    v_name1 VARCHAR2(100 BYTE);
    v_name2 employees.name%type;
BEGIN
    Select name  into v_name1  from employees   where emp_id=1;
    Select name  into v_name2  from employees   where emp_id=1;
    DBMS_OUTPUT.PUT_LINE ('V_NAME 1:'||v_name1);
    DBMS_OUTPUT.PUT_LINE ('V_NAME 2:'||v_name2);
END;
-- =====================================================
DECLARE
    v_emp_row employees%ROWTYPE; 
BEGIN
    SELECT *
    INTO v_emp_row
    FROM employees
    WHERE emp_id=1;
    
    DBMS_OUTPUT.PUT_LINE('EMP_ID :'||v_emp_row.emp_id);
    DBMS_OUTPUT.PUT_LINE('NAME :'||v_emp_row.name);
    DBMS_OUTPUT.PUT_LINE('MANAGER_ID :'||v_emp_row.manager_id);
    DBMS_OUTPUT.PUT_LINE('DEPT_ID :'||v_emp_row.dept_id);
    DBMS_OUTPUT.PUT_LINE('SALARY :'||v_emp_row.salary);
    DBMS_OUTPUT.PUT_LINE('HIRE_DATE :'||TO_CHAR(v_emp_row.hire_date, 'DD/MM/YYYY'));
END;
--===================================================================================
CREATE OR REPLACE PROCEDURE sp_demo_var(p_var OUT NUMBER)
IS BEGIN 
    p_var := 15;
END sp_demo_var;
-- ==========================================================
DECLARE
    v_regular_var NUMBER;
    v_in_table_var employees.name%TYPE;
    c_cons_var CONSTANT NUMBER:=5;
    v_from_sp_var NUMBER;
BEGIN
    v_regular_var:=10;
    SELECT name INTO v_in_table_var FROM employees WHERE emp_id=1;
    sp_demo_var(p_var => v_from_sp_var);
    DBMS_OUTPUT.PUT_LINE('Bien Thong Thuong : '||v_regular_var);
    DBMS_OUTPUT.PUT_LINE('Bien Hang : '||c_cons_var);
    DBMS_OUTPUT.PUT_LINE('Bien Tu Bang : '||v_in_table_var);
    DBMS_OUTPUT.PUT_LINE('Bien Tu Procedure : '||v_from_sp_var);
END;
DROP PROCEDURE sp_demo_var;
--==================================================================
DECLARE
    v_salary employees.salary%type;
BEGIN
    SELECT salary INTO v_salary FROM employees WHERE emp_id = 1;

    -- Cấu trúc IF - THEN - END IF;
    IF v_salary >= 200 THEN
        DBMS_OUTPUT.PUT_LINE('Thu nhập cao (CEO/Quản lý cấp cao).');
    END IF;
END;
--===========================================
DECLARE
    v_emp employees%ROWTYPE;
BEGIN
    SELECT * INTO v_emp FROM employees WHERE emp_id = 5;

    -- Cấu trúc IF - ELSE
    IF v_emp.manager_id IS NULL THEN
        DBMS_OUTPUT.PUT_LINE(v_emp.name || ' là cấp lãnh đạo cao nhất (Không có quản lý trực tiếp).');
    ELSE
        DBMS_OUTPUT.PUT_LINE(v_emp.name || ' là nhân viên trực thuộc (Có manager quản lý).');
    END IF;
END;
--==========================================
DECLARE
    v_emp employees%ROWTYPE;
BEGIN
    SELECT * INTO v_emp FROM employees WHERE emp_id = 7;

    -- Cấu trúc IF - ELSIF - ELSE nhiều nhánh
    IF v_emp.salary > 30000000 THEN
        DBMS_OUTPUT.PUT_LINE(v_emp.name || ' có mức lương: CAO (' || v_emp.salary || ')');
    ELSIF v_emp.salary >= 20000000 THEN
        DBMS_OUTPUT.PUT_LINE(v_emp.name || ' có mức lương: TRUNG BÌNH (' || v_emp.salary || ')');
    ELSE
        DBMS_OUTPUT.PUT_LINE(v_emp.name || ' có mức lương: THẤP (' || v_emp.salary || ')');
    END IF;
END;
--===========================================
DECLARE
    v_status NUMBER := 1;
    v_label   VARCHAR2(30);
BEGIN
    v_label:=CASE v_status 
        WHEN 1 THEN 'Processing'
        WHEN 2 THEN 'Shipped'
        WHEN 3 THEN 'Delivered'
        ELSE 'Unknown'
        END;
    DBMS_OUTPUT.PUT_LINE(v_label);
END;
--==========================================
DECLARE
    v_status NUMBER := 1;
    v_label   VARCHAR2(30);
BEGIN
    v_label:=CASE  
        WHEN v_status=1 THEN 'Processing'
        WHEN v_status=2 THEN 'Shipped'
        WHEN v_status=3 THEN 'Delivered'
        ELSE 'Unknown'
        END;
    DBMS_OUTPUT.PUT_LINE(v_label);
END;
--====================================
SELECT emp_id,name,CASE 
        WHEN manager_id is NULL THEN 'Quản lý cao cấp'
        ELSE 'Nhân viên'
        END AS ChucDanh
FROM employees
ORDER BY emp_id;
--=====================================
DECLARE
    v_ind NUMBER :=1;
BEGIN
    LOOP
        EXIT WHEN v_ind >10;
        DBMS_OUTPUT.PUT_LINE(v_ind);
        v_ind:=v_ind+1;
    END LOOP;
END;

DECLARE
    v_ind NUMBER :=1;
    v_emp employees%ROWTYPE;
BEGIN
    LOOP
        EXIT WHEN v_ind >10;
        
        SELECT * INTO v_emp FROM employees WHERE emp_id = v_ind;
        
        DBMS_OUTPUT.PUT_LINE(v_emp.emp_id ||' '||v_emp.name||' '||v_emp.salary);
        v_ind:=v_ind+1;
    END LOOP;
END;
--=================================================================================
SELECT emp_id,name,salary FROM employees WHERE emp_id<=10;
-- ================================================================================
DECLARE
    CURSOR c_emp IS SELECT emp_id,name,salary FROM employees WHERE emp_id<=10;
    v_id employees.emp_id%type;
    v_name employees.name%type;
    v_salary employees.salary%type;
BEGIN
    OPEN c_emp;
    LOOP
    FETCH c_emp INTO v_id,v_name, v_salary; 
    EXIT WHEN c_emp%NOTFOUND; 
    DBMS_OUTPUT.PUT_LINE(v_id ||' '||v_name||' '||v_salary);
    END LOOP;
    CLOSE c_emp;
END;
--===========================================================================
DECLARE
    CURSOR c_emp IS SELECT * FROM employees WHERE emp_id<=10;
    v_emp employees%rowtype;    
BEGIN
    OPEN c_emp;
    LOOP
    FETCH c_emp INTO v_emp; 
    EXIT WHEN c_emp%NOTFOUND; 
    DBMS_OUTPUT.PUT_LINE(v_emp.emp_id ||' '||v_emp.name||' '||v_emp.salary);
    END LOOP;
    CLOSE c_emp;
END;
--===========================================================================
DECLARE
    v_cursor SYS_REFCURSOR;
    v_id employees.emp_id%type;
    v_name employees.name%type;
    v_salary employees.salary%type;    
BEGIN
    OPEN v_cursor FOR 
        SELECT emp_id,name,salary 
        FROM employees 
        WHERE emp_id<=10;
    LOOP
        FETCH v_cursor INTO v_id,v_name, v_salary; 
        EXIT WHEN v_cursor%NOTFOUND; 
        DBMS_OUTPUT.PUT_LINE(v_id ||' '||v_name||' '||v_salary);
    END LOOP;
    CLOSE v_cursor;
END;
--=========================================================
CREATE OR REPLACE PROCEDURE ListEmployee (p_cur OUT SYS_REFCURSOR)
IS
BEGIN
    OPEN p_cur FOR
        SELECT emp_id,name,salary FROM employees;
END ListEmployee;

DECLARE
    v_cursor SYS_REFCURSOR;
    v_id employees.emp_id%type;
    v_name employees.name%type;
    v_salary employees.salary%type; 
BEGIN
    ListEmployee(p_cur=>v_cursor);
    LOOP
        FETCH v_cursor INTO v_id,v_name, v_salary; 
        EXIT WHEN v_cursor%NOTFOUND; 
        DBMS_OUTPUT.PUT_LINE(v_id ||' '||v_name||' '||v_salary);
    END LOOP;
    CLOSE v_cursor;
END;
--=========================================================
DROP PROCEDURE ListEmployee;
-- ========================================================
BEGIN
FOR v_emp IN (SELECT emp_id,name,salary FROM employees)
LOOP
    DBMS_OUTPUT.PUT_LINE(v_emp.emp_id ||' '||v_emp.name||' '||v_emp.salary);
END LOOP;
END;