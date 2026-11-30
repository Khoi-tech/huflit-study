SET SERVEROUTPUT ON;
--===================================
-- Kiểm tra dữ liệu bảng khách hàng
select * from customers;
-- Khai báo kiến trúc khối 
DECLARE
    v_name customers.customer_name%type;
BEGIN
    SELECT customer_name 
    INTO v_name
    FROM customers
    WHERE customer_id=7;
    
    DBMS_OUTPUT.PUT_LINE('TIEP TUC CHUONG TRINH');
    EXCEPTION
        WHEN NO_DATA_FOUND THEN 
            DBMS_OUTPUT.PUT_LINE('KHACH HANG KHONG TON TAI !!!');
END;
-- =======================================
-- Câu lệnh xem doanh số của nhân viên
SELECT emp_id,SUM(amount)AS doanhso
FROM sales
GROUP BY emp_id;
-- =======================================
DECLARE
    v_tongtienthuong NUMBER := 25000000;
    v_sonhanvien NUMBER:=0;
    v_tienthuong NUMBER:=0;
BEGIN
    WITH tonghop_doanhso AS (
        SELECT emp_id, SUM(amount)AS doanhso
        FROM sales
        GROUP BY emp_id
    )
    SELECT COUNT(*)
    INTO v_sonhanvien
    FROM tonghop_doanhso
    WHERE doanhso >=300000000;
    -- Tính tiền thưởng
    v_tienthuong:=v_tongtienthuong/v_sonhanvien;
    DBMS_OUTPUT.PUT_LINE('SO TIEN MOI NHAN VIEN NHAN DUOC LA:'||v_tienthuong);
    EXCEPTION
        WHEN ZERO_DIVIDE THEN 
            --DBMS_OUTPUT.PUT_LINE('CHIA CHO SO 0 !!!');
            DBMS_OUTPUT.PUT_LINE('KHONG CO NHAN VIEN NAO DAT KPI.');
END;
-- =======================================
DECLARE
    v_tongtienthuong NUMBER := 25000000;
    v_sonhanvien NUMBER:=0;
    v_tienthuong NUMBER:=0;
BEGIN
    WITH tonghop_doanhso AS (
        SELECT emp_id, SUM(amount)AS doanhso
        FROM sales
        GROUP BY emp_id
    )
    SELECT COUNT(*)
    INTO v_sonhanvien
    FROM tonghop_doanhso
    WHERE doanhso >=300000000;
    -- Tính tiền thưởng
    v_tienthuong:=v_tongtienthuong/v_sonhanvien;
    DBMS_OUTPUT.PUT_LINE('SO TIEN MOI NHAN VIEN NHAN DUOC LA:'||v_tienthuong);
END;
--====================================================
select * from employees WHERE emp_id=1;
-- ===================================================
UPDATE employees
SET salary=10000000
WHERE emp_id=1;
commit;
--====================================================
DECLARE
    v_muctangluong NUMBER:=0.4;
    e_gioihantangluong EXCEPTION;
BEGIN
    IF v_muctangluong>0.3 THEN
        RAISE e_gioihantangluong;
    END IF;
    -- Nếu dữ liệu không bị lỗi thì tăng bình thường
    UPDATE employees    SET salary=salary*(1+v_muctangluong)    WHERE emp_id=1;
    -- Thông báo khi xử lý thành công
    DBMS_OUTPUT.PUT_LINE('DA TANG LUONG CHO NHAN VIEN CÓ MA LA 1');
    -- Xử lý lỗi
    EXCEPTION
        WHEN e_gioihantangluong THEN
            DBMS_OUTPUT.PUT_LINE('MUC TANG '||v_muctangluong||' QUA CAO!!!');
END;
--=============================================================================
DECLARE
    v_muctangluong NUMBER:=0.4;
    e_gioihantangluong EXCEPTION;
BEGIN
    UPDATE employees    SET salary=0    WHERE emp_id=1;
    --===================================================
    IF v_muctangluong>0.3 THEN
        RAISE e_gioihantangluong;
    END IF;
    -- Nếu dữ liệu không bị lỗi thì tăng bình thường
    UPDATE employees    SET salary=salary*(1+v_muctangluong)    WHERE emp_id=1;
    -- Thông báo khi xử lý thành công
    DBMS_OUTPUT.PUT_LINE('DA TANG LUONG CHO NHAN VIEN CÓ MA LA 1');
    -- Xử lý lỗi
    EXCEPTION
        WHEN e_gioihantangluong THEN
            DBMS_OUTPUT.PUT_LINE('MUC TANG '||v_muctangluong||' QUA CAO!!!');
END;
--====================================================
select * from employees WHERE emp_id=1;
-- ===================================================
-- ===================================================
UPDATE employees
SET salary=10000000
WHERE emp_id=1;
commit;
--====================================================
DECLARE
    v_muctangluong NUMBER:=0.4;
    e_gioihantangluong EXCEPTION;
BEGIN
    UPDATE employees    SET salary=0    WHERE emp_id=1;
    --===================================================
    IF v_muctangluong>0.3 THEN
        RAISE e_gioihantangluong;
    END IF;
    -- Nếu dữ liệu không bị lỗi thì tăng bình thường
    UPDATE employees    SET salary=salary*(1+v_muctangluong)    WHERE emp_id=1;
    -- Thông báo khi xử lý thành công
    DBMS_OUTPUT.PUT_LINE('DA TANG LUONG CHO NHAN VIEN CÓ MA LA 1');
    -- Xử lý lỗi
    EXCEPTION
        WHEN e_gioihantangluong THEN
            DBMS_OUTPUT.PUT_LINE('MUC TANG '||v_muctangluong||' QUA CAO!!!');
            ROLLBACK;
END;
--======================================================
CREATE OR REPLACE PROCEDURE sp_TangLuong(
    p_emp_id employees.emp_id%type, 
    p_number NUMBER)
AS
BEGIN
    IF p_number >= 2000000 THEN
        RAISE_APPLICATION_ERROR(-20001,'MUC TANG KHÔNG DUOC VUOT QUA 2 TRIEU');
    END IF;
    -- ================================
    UPDATE employees 
    SET salary = salary + p_number
    WHERE emp_id=p_emp_id;
END sp_TangLuong;
--======================================================
EXEC sp_TangLuong(1,3000000);
--======================================================
DROP PROCEDURE sp_TangLuong;
--======================================================
CREATE OR REPLACE TRIGGER tr_checknewemployees
BEFORE INSERT
ON employees
FOR EACH ROW -- Cho phép truy cập :NEW và :OLD
DECLARE
    v_luong employees.salary%type;
BEGIN
    v_luong := :NEW.salary;
    IF v_luong >= 5000000 THEN
        RAISE_APPLICATION_ERROR(-20002, 'lUONG KHONG HOP LE');
    END IF;    
END;
--=====================================================
-- Câu lệnh kiểm tra
INSERT INTO employees (name, manager_id, dept_id, salary, hire_date) 
VALUES ('LÊ VĂN NAM', NULL, 2, 50000000, TO_DATE('2018-01-15','YYYY-MM-DD'));
-- ====================================================
SELECT * FROM employees;
--======================================================
CREATE OR REPLACE TRIGGER tr_checkUpdateEmployees
BEFORE UPDATE
ON employees
FOR EACH ROW -- Cho phép truy cập :NEW và :OLD
DECLARE
BEGIN
    DBMS_OUTPUT.PUT_LINE ('DU LIEU CU:'||:OLD.emp_id||' '||:OLD.name||' '||:OLD.salary);
    DBMS_OUTPUT.PUT_LINE ('DU LIEU MOI:'||:NEW.emp_id||' '||:NEW.name||' '||:NEW.salary);
    -- Chặn thao tác cập nhật
    RAISE_APPLICATION_ERROR(-20002, 'HUY CAP NHAT');
END;
--=====================================================
UPDATE employees
SET name='Le Minh',salary=300000
WHERE emp_id=1;
-- ====================================================
DROP TRIGGER tr_checknewemployees;
DROP TRIGGER tr_checkUpdateEmployees;