-- Thông báo với hệ thống sẽ xuất ra thông báo trên giao diện chương trình
SET SERVEROUTPUT ON;
-- Hệ thống nhân sự
SELECT * FROM regions;
SELECT * FROM departments;
SELECT * FROM employees;
-- Hệ thống bán hàng
SELECT * FROM categories;
SELECT * FROM products WHERE category_id=1;
SELECT * FROM customers;
SELECT * FROM sales;
SELECT * FROM bill_of_materials;
-- Hệ thống quản lý dự án
SELECT * FROM projects;
SELECT * FROM project_assignments;
-- ---------------------------------------
-- Ví dụ 1- Thủ tục KHÔNG CÓ THAM SỐ: Tự động tăng 5% giá bán cho tất cả các sản phẩm thuộc danh mục thiết bị điện tử (category_id = 1) do biến động thị trường.  
CREATE OR REPLACE PROCEDURE prc_update_electronic_prices
IS
BEGIN    
    UPDATE products
    SET unit_price = unit_price * 1.05
    WHERE category_id = 1;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Đã cập nhật tăng 5% giá cho các sản phẩm thuộc danh mục Thiết bị điện tử.');
END prc_update_electronic_prices;
--============================================================================
SELECT * FROM products WHERE category_id=1;
-- Gọi thủ tục bằng EXEC
EXEC prc_update_electronic_prices;
-- Gọi thủ tục bằng BEGIN-END
BEGIN
    prc_update_electronic_prices;
END;
-- Khôi phục dữ liệu
    UPDATE products   SET unit_price = 25000000    WHERE product_id = 1;
    UPDATE products   SET unit_price = 18000000    WHERE product_id = 2;
    UPDATE products   SET unit_price = 9000000    WHERE product_id = 8;
-- 1. Xóa thủ tục cập nhật giá điện tử
DROP PROCEDURE prc_update_electronic_prices;
--============================================================================
-- Ví dụ 2- Thủ tục có tham số đầu vào IN: Cập nhật mức lương mới cho một nhân viên dựa vào mã nhân viên (emp_id) và mức lương mới truyền vào.
CREATE OR REPLACE PROCEDURE prc_update_emp_salary (
    p_emp_id     IN NUMBER,
    p_new_salary IN NUMBER
)
IS
BEGIN
    UPDATE employees
    SET salary = p_new_salary
    WHERE emp_id = p_emp_id;
    
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('Đã cập nhật lương mới thành công cho nhân viên ID: ' || p_emp_id);
END prc_update_emp_salary;
-- ======================================================================
SELECT * FROM employees WHERE emp_id=1;
-- Gọi thủ tục bằng BEGIN-END
BEGIN
    prc_update_emp_salary(p_emp_id => 1, p_new_salary => 300);
END;
-- Khôi phục dữ liệu
EXEC prc_update_emp_salary(1,5000000);
-- 2. Xóa thủ tục cập nhật lương nhân viên
DROP PROCEDURE prc_update_emp_salary;
-- ======================================================================
CREATE OR REPLACE PROCEDURE prc_get_total_revenue (
    p_total_revenue OUT NUMBER
)
IS
BEGIN
    -- Tính tổng doanh thu từ bảng sales
    SELECT SUM(amount) 
    INTO p_total_revenue 
    FROM sales;    
    
    IF p_total_revenue IS NULL THEN
        p_total_revenue := 0;
    END IF;
END prc_get_total_revenue;
-- ======================================================================
-- Gọi thủ tục
DECLARE
    v_revenue NUMBER;
BEGIN
    prc_get_total_revenue(p_total_revenue => v_revenue);
    DBMS_OUTPUT.PUT_LINE('Tổng doanh thu toàn hệ thống là: ' || TO_CHAR(v_revenue, '999,999,999,999') || ' VNĐ');
END;
-- 3. Xóa thủ tục lấy tổng doanh thu (tham số OUT)
DROP PROCEDURE prc_get_total_revenue;
-- ======================================================================
-- Ví dụ- Thủ tục có 1 tham số IN OUT:  Nhận vào một khoản tiền quỹ dự án hiện tại, tự động tính toán cộng thêm 10% tiền thưởng hiệu suất vào chính khoản tiền đó và ghi đè giá trị mới trả về như tham số đầu ra.
CREATE OR REPLACE PROCEDURE prc_apply_performance_bonus (
    p_amount IN OUT NUMBER
)
IS
BEGIN
    -- Kiểm tra nếu giá trị hợp lệ thì cộng thêm 10% thưởng
    IF p_amount > 0 THEN
        p_amount := p_amount * 1.10;
    ELSE
        p_amount := 0;
    END IF;
END prc_apply_performance_bonus;
-- ======================================================================
-- Gọi thủ tục:  Do thủ tục có tham số đầu ra nên khi thực hiện cần tạo biến nội bộ để lưu trữ
DECLARE
    v_my_budget NUMBER := 50000000; -- Khởi tạo quỹ ban đầu là 50 triệu
BEGIN
    DBMS_OUTPUT.PUT_LINE('Ngân sách ban đầu: ' || v_my_budget);
    
    -- Gọi thủ tục truyền vào biến có cơ chế IN OUT
    prc_apply_performance_bonus(p_amount => v_my_budget);
    
    -- Giá trị v_my_budget sẽ tự động thay đổi sau khi thủ tục chạy xong
    DBMS_OUTPUT.PUT_LINE('Ngân sách sau khi thưởng 10%: ' || v_my_budget);
END;
-- 4. Xóa thủ tục thưởng hiệu suất (tham số IN OUT)
DROP PROCEDURE prc_apply_performance_bonus;
-- ======================================================================
-- Ví dụ: Viết một hàm nhận vào mã nhân viên (emp_id), tính toán tổng doanh thu từ tất cả các đơn hàng mà nhân viên đó đã bán được trong bảng sales, và trả về tổng số tiền (NUMBER).
CREATE OR REPLACE FUNCTION fn_get_employee_revenue (
    p_emp_id IN NUMBER
) 
RETURN NUMBER 
IS
    v_total_revenue NUMBER := 0;
BEGIN
    -- Tính tổng số tiền bán hàng của nhân viên
    -- Sử dụng NVL để trả về 0 nếu nhân viên chưa bán được đơn nào
    SELECT NVL(SUM(amount), 0)
    INTO v_total_revenue
    FROM sales
    WHERE emp_id = p_emp_id;
    
    RETURN v_total_revenue;
END fn_get_employee_revenue;
-- •	Gọi trực tiếp trong câu lệnh SELECT
SELECT emp_id,name,
    fn_get_employee_revenue(emp_id) AS total_revenue_generated
FROM employees;
-- Gọi trong một khối lệnh ẩn (Anonymous Block) để in ra màn hình
DECLARE
    v_revenue NUMBER;
BEGIN
    -- Gọi hàm và gán giá trị trả về cho biến v_revenue
    v_revenue := fn_get_employee_revenue(p_emp_id => 5);
    
    DBMS_OUTPUT.PUT_LINE('Tổng doanh thu nhân viên ID 5 mang lại là: ' || TO_CHAR(v_revenue, '999,999,999,999') || ' VNĐ');
END;
-- Xóa function
DROP FUNCTION fn_get_employee_revenue;
-- ======================================================================
-- Tình huống
CREATE OR REPLACE PACKAGE pkg_employee_management AS
-- 1. Thêm nhân viên mới
    PROCEDURE add_employee (
        p_name       IN employees.name%TYPE,
        p_manager_id IN employees.manager_id%TYPE,
        p_dept_id    IN employees.dept_id%TYPE,
        p_salary     IN employees.salary%TYPE,
        p_hire_date  IN employees.hire_date%TYPE
    );
-- 2. Tăng lương cho nhân viên theo tỷ lệ phần trăm
    PROCEDURE update_employee_salary (
        p_emp_id     IN employees.emp_id%TYPE,
        p_percent    IN NUMBER
    );
-- 3. Xem doanh số bán hàng của nhân viên theo nhiều tháng (Trả về Converted Ref Cursor / Table kiểu Pipe, hoặc ta dùng thủ tục in/trả về cursor)
-- Ở đây ta dùng kiểu SYS_REFCURSOR để trả về danh sách nhiều dòng.
    PROCEDURE get_sales_by_months (
        p_emp_id     IN  employees.emp_id%TYPE,
        p_cursor     OUT SYS_REFCURSOR
    );
-- 4. Xem tổng số tiền bán hàng của nhân viên khi truyền vào mã nhân viên và tháng (YYYY-MM)
    FUNCTION get_sales_by_emp_and_month (
        p_emp_id     IN employees.emp_id%TYPE,
        p_year_month IN VARCHAR2 -- Định dạng 'YYYY-MM'
    ) RETURN NUMBER;
-- 5. Xem doanh số bán hàng tăng/giảm so với tháng trước (sử dụng Window Function LAG)
    PROCEDURE get_sales_growth_comparison (
        p_emp_id     IN  employees.emp_id%TYPE,
        p_cursor     OUT SYS_REFCURSOR
    );
-- 6. Truy vấn thông tin nhân viên kết hợp CTE và Window Function (Xếp hạng lương trong phòng ban)
    PROCEDURE get_emp_salary_ranking (
        p_cursor     OUT SYS_REFCURSOR
    );
-- 7. Thống kê chi tiết thành phần nguyên liệu (BOM) từ các sản phẩm mà nhân viên đã bán (Recursive CTE + Window Function)
    PROCEDURE get_emp_sold_components_breakdown (
        p_emp_id     IN  employees.emp_id%TYPE,
        p_cursor     OUT SYS_REFCURSOR
    );
-- Thủ tục chuyên in báo cáo bóc tách linh kiện ra màn hình 
    PROCEDURE print_emp_sold_components ( p_emp_id IN employees.emp_id%TYPE );

END pkg_employee_management;
-- ========================================================================
-- Khai báo nôi dung package
CREATE OR REPLACE PACKAGE BODY pkg_employee_management AS
-- 1. Thêm nhân viên mới
    PROCEDURE add_employee (
        p_name       IN employees.name%TYPE,
        p_manager_id IN employees.manager_id%TYPE,
        p_dept_id    IN employees.dept_id%TYPE,
        p_salary     IN employees.salary%TYPE,
        p_hire_date  IN employees.hire_date%TYPE
    ) IS
    BEGIN
        INSERT INTO employees (name, manager_id, dept_id, salary, hire_date)
        VALUES (p_name, p_manager_id, p_dept_id, p_salary, p_hire_date);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Thêm thành công nhân viên: ' || p_name);
    END add_employee;
-- 2. Tăng lương cho nhân viên
    PROCEDURE update_employee_salary (
        p_emp_id     IN employees.emp_id%TYPE,
        p_percent    IN NUMBER
    ) IS
    BEGIN
        UPDATE employees
        SET salary = salary + (salary * p_percent / 100)
        WHERE emp_id = p_emp_id;        
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Đã tăng ' || p_percent || '% lương cho nhân viên ID: ' || p_emp_id);
    END update_employee_salary;
-- 3. Xem doanh số bán hàng của nhân viên theo nhiều tháng
    PROCEDURE get_sales_by_months (
        p_emp_id     IN  employees.emp_id%TYPE,
        p_cursor     OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT 
                TO_CHAR(sale_date, 'YYYY-MM') AS sale_month,
                COUNT(sale_id) AS total_orders,
                SUM(quantity) AS total_quantity,
                SUM(amount) AS total_amount
            FROM sales
            WHERE emp_id = p_emp_id
            GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
            ORDER BY sale_month DESC;
    END get_sales_by_months;
-- 4. Xem tổng số tiền bán hàng theo nhân viên và tháng cụ thể
    FUNCTION get_sales_by_emp_and_month (
        p_emp_id     IN employees.emp_id%TYPE,
        p_year_month IN VARCHAR2
    ) RETURN NUMBER IS
        v_total NUMBER := 0;
    BEGIN
        SELECT NVL(SUM(amount), 0)
        INTO v_total
        FROM sales
        WHERE emp_id = p_emp_id
          AND TO_CHAR(sale_date, 'YYYY-MM') = p_year_month;
          
        RETURN v_total;
    END get_sales_by_emp_and_month;
-- 5. Xem doanh số tăng/giảm so với tháng trước (Dùng LAG)
    PROCEDURE get_sales_growth_comparison (
        p_emp_id     IN  employees.emp_id%TYPE,
        p_cursor     OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            WITH monthly_sales AS (
                SELECT 
                    TO_CHAR(sale_date, 'YYYY-MM') AS sale_month,
                    SUM(amount) AS current_month_amount
                FROM sales
                WHERE emp_id = p_emp_id
                GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
            )
            SELECT 
                sale_month,
                current_month_amount,
                LAG(current_month_amount, 1, 0) OVER (ORDER BY sale_month) AS prev_month_amount,
                current_month_amount - LAG(current_month_amount, 1, current_month_amount) OVER (ORDER BY sale_month) AS growth_amount
            FROM monthly_sales
            ORDER BY sale_month;
    END get_sales_growth_comparison;
-- 6. Tạo CTE kết hợp Window Function xếp hạng lương nhân viên trong phòng ban
    PROCEDURE get_emp_salary_ranking (
        p_cursor     OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            WITH dept_ranked_emp AS (
                SELECT 
                    e.emp_id,
                    e.name AS emp_name,
                    d.dept_name,
                    e.salary,
                    RANK() OVER (PARTITION BY e.dept_id ORDER BY e.salary DESC) AS salary_rank_in_dept
                FROM employees e
                JOIN departments d ON e.dept_id = d.dept_id
            )
            SELECT * FROM dept_ranked_emp
            ORDER BY dept_name, salary_rank_in_dept;
    END get_emp_salary_ranking;
-- 7. Tạo CTE đệ quy (Recursive CTE) bóc tách linh kiện (BOM) sản phẩm nhân viên đã bán
    PROCEDURE get_emp_sold_components_breakdown (
        p_emp_id     IN  employees.emp_id%TYPE,
        p_cursor     OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            WITH sold_products AS (
                -- Lấy danh sách các sản phẩm gốc mà nhân viên này đã bán
                SELECT DISTINCT product_id 
                FROM sales 
                WHERE emp_id = p_emp_id
            ),
            bom_recursive (assembly_id, component_id, level_depth, total_qty_needed, root_product_id) AS (
                -- Khởi tạo Anchor Member: Lấy cấu kiện cấp 1 trực tiếp của sản phẩm đã bán
                SELECT 
                    b.assembly_id, 
                    b.component_id, 
                    1 AS level_depth,
                    b.quantity_needed AS total_qty_needed,
                    b.assembly_id AS root_product_id
                FROM bill_of_materials b
                JOIN sold_products sp ON b.assembly_id = sp.product_id
                
                UNION ALL
                
                -- Recursive Member: Đệ quy tìm tiếp linh kiện con bên trong linh kiện
                SELECT 
                    b.assembly_id, 
                    b.component_id, 
                    r.level_depth + 1,
                    r.total_qty_needed * b.quantity_needed,
                    r.root_product_id
                FROM bill_of_materials b
                JOIN bom_recursive r ON b.assembly_id = r.component_id
            )
            SELECT 
                r.root_product_id AS sold_product_id,
                p_root.product_name AS sold_product_name,
                r.component_id,
                p_comp.product_name AS component_name,
                r.level_depth,
                SUM(r.total_qty_needed) AS total_component_required
            FROM bom_recursive r
            JOIN products p_root ON r.root_product_id = p_root.product_id
            JOIN products p_comp ON r.component_id = p_comp.product_id
            GROUP BY r.root_product_id, p_root.product_name, r.component_id, p_comp.product_name, r.level_depth
            ORDER BY sold_product_id, r.level_depth;
    END get_emp_sold_components_breakdown;
-- Triển khai thủ tục in báo cáo bóc tách linh kiện
    PROCEDURE print_emp_sold_components (
        p_emp_id IN employees.emp_id%TYPE
    ) IS
        v_cursor               SYS_REFCURSOR;
        v_sold_product_id      products.product_id%TYPE;
        v_sold_product_name    products.product_name%TYPE;
        v_component_id         products.product_id%TYPE;
        v_component_name       products.product_name%TYPE;
        v_level_depth          NUMBER;
        v_total_required       NUMBER;
    BEGIN
        -- Gọi lại hàm lấy dữ liệu con trỏ (Nghiệp vụ 7 đã viết trước đó)
        get_emp_sold_components_breakdown(
            p_emp_id => p_emp_id, 
            p_cursor => v_cursor
        );
        
        DBMS_OUTPUT.PUT_LINE('==================================================================================================');
        DBMS_OUTPUT.PUT_LINE('          BÁO CÁO CHI TIẾT LINH KIỆN CỦA NHÂN VIÊN (ID: ' || p_emp_id || ')                      ');
        DBMS_OUTPUT.PUT_LINE('==================================================================================================');
        DBMS_OUTPUT.PUT_LINE(RPAD('SP GỐC BÁN', 20) || RPAD('LINH KIỆN CẤU THÀNH', 25) || RPAD('CẤP (LEVEL)', 12) || 'TỔNG SỐ LƯỢNG');
        DBMS_OUTPUT.PUT_LINE('--------------------------------------------------------------------------------------------------');
        
        -- Vòng lặp duyệt và in kết quả
        LOOP
            FETCH v_cursor INTO v_sold_product_id, v_sold_product_name, v_component_id, v_component_name, v_level_depth, v_total_required;
            EXIT WHEN v_cursor%NOTFOUND;
            
            DBMS_OUTPUT.PUT_LINE(
                RPAD(v_sold_product_name, 20) || 
                RPAD(v_component_name, 25) || 
                RPAD(v_level_depth, 12) || 
                v_total_required
            );
        END LOOP;
        
        DBMS_OUTPUT.PUT_LINE('==================================================================================================');
        CLOSE v_cursor;
        
    EXCEPTION
        WHEN OTHERS THEN
            IF v_cursor%ISOPEN THEN 
                CLOSE v_cursor; 
            END IF;
            DBMS_OUTPUT.PUT_LINE('Đã xảy ra lỗi khi in báo cáo: ' || SQLERRM);
    END print_emp_sold_components;
END pkg_employee_management;
-- ==================================================================================
BEGIN
    -- 1. Thêm nhân viên
    pkg_employee_management.add_employee(
        p_name       => 'Nguyễn Văn BINH AN', 
        p_manager_id => 2, 
        p_dept_id    => 2, 
        p_salary     => 19000000, 
        p_hire_date  => SYSDATE
    );
END;
-- Kiểm tra
SELECT * FROM employees WHERE name='Nguyễn Văn BINH AN';
-- ===========================================================
BEGIN
    -- 2. Tăng 10% lương cho nhân viên có emp_id = 5
    pkg_employee_management.update_employee_salary(
        p_emp_id  => 21, 
        p_percent => 10
    );
END;
-- ===========================================================
DECLARE
    v_revenue NUMBER;
BEGIN
    -- Kiểm tra doanh số của nhân viên ID = 5 trong tháng '2025-03'
    v_revenue := pkg_employee_management.get_sales_by_emp_and_month(
        p_emp_id     => 5, 
        p_year_month => '2025-03'
    );
    
    DBMS_OUTPUT.PUT_LINE('Doanh số tháng 03/2025 của nhân viên ID 5 là: ' || TO_CHAR(v_revenue, '999,999,999') || ' VNĐ');
END;
-- Kiểm tra 
SELECT SUM(amount) FROM sales WHERE emp_id =5 AND TO_CHAR(sale_date, 'YYYY-MM')='2025-03';
-- ===========================================================
DECLARE
    -- Khai báo biến con trỏ để hứng dữ liệu trả về từ thủ tục
    v_cursor       SYS_REFCURSOR;
    
    -- Khai báo các biến tương ứng với các cột trong câu lệnh SELECT của thủ tục
    v_sale_month   VARCHAR2(20);
    v_total_orders NUMBER;
    v_total_qty    NUMBER;
    v_total_amount NUMBER;
BEGIN
    -- Gọi thủ tục xem doanh số theo tháng cho nhân viên (Ví dụ: emp_id = 5)
    pkg_employee_management.get_sales_by_months(
        p_emp_id => 5, 
        p_cursor => v_cursor
    );
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('       BÁO CÁO DOANH SỐ THEO THÁNG CỦA NHÂN VIÊN (ID: 5)     ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    -- Duyệt vòng lặp qua từng dòng dữ liệu trong con trỏ
    LOOP
        FETCH v_cursor INTO v_sale_month, v_total_orders, v_total_qty, v_total_amount;
        EXIT WHEN v_cursor%NOTFOUND; -- Thoát vòng lặp khi đã đọc hết dữ liệu
        
        -- In kết quả ra màn hình (định dạng số tiền có phân tách hàng nghìn)
        DBMS_OUTPUT.PUT_LINE(
            'Tháng: ' || v_sale_month || 
            ' | Số đơn: ' || RPAD(v_total_orders, 4) || 
            ' | SL bán: ' || RPAD(v_total_qty, 4) || 
            ' | Tổng tiền: ' || TO_CHAR(v_total_amount, '999,999,999,999') || ' VNĐ'
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    
    -- Đóng con trỏ để giải phóng tài nguyên bộ nhớ cơ sở dữ liệu
    CLOSE v_cursor;
    
EXCEPTION
    WHEN OTHERS THEN
        -- Đảm bảo đóng con trỏ nếu có lỗi bất ngờ xảy ra để tránh rò rỉ bộ nhớ
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
        DBMS_OUTPUT.PUT_LINE('Đã xảy ra lỗi: ' || SQLERRM);
END;
-- Kiểm tra
SELECT 
    TO_CHAR(sale_date, 'YYYY-MM') AS sale_month,
    COUNT(sale_id) AS total_orders,
    SUM(quantity) AS total_quantity,
    SUM(amount) AS total_amount
FROM sales
WHERE emp_id = 5
GROUP BY TO_CHAR(sale_date, 'YYYY-MM')
ORDER BY sale_month DESC;
--===================================================================
--4. Xem tổng số tiền bán hàng theo nhân viên và tháng cụ thể
DECLARE
    -- Khai báo biến để hứng giá trị tổng tiền trả về từ hàm
    v_total_amount NUMBER;
    v_emp_id       NUMBER := 5;         -- Mã nhân viên cần kiểm tra
    v_target_month VARCHAR2(7) := '2025-01'; -- Tháng cần kiểm tra theo định dạng 'YYYY-MM'
BEGIN
    -- Gọi trực tiếp hàm nằm trong Package và gán kết quả vào biến
    v_total_amount := pkg_employee_management.get_sales_by_emp_and_month(
        p_emp_id     => v_emp_id, 
        p_year_month => v_target_month
    );
    
    -- In kết quả ra màn hình
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('           BÁO CÁO DOANH SỐ THEO THÁNG CỤ THỂ               ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('Mã nhân viên: ' || v_emp_id);
    DBMS_OUTPUT.PUT_LINE('Tháng thống kê: ' || v_target_month);
    DBMS_OUTPUT.PUT_LINE('Tổng số tiền bán được: ' || TO_CHAR(v_total_amount, '999,999,999,999') || ' VNĐ');
    DBMS_OUTPUT.PUT_LINE('------------------------------------------------------------');
END;
--==============================================================================
-- 5. Xem doanh số tăng/giảm so với tháng trước
DECLARE
    -- Khai báo biến con trỏ để hứng dữ liệu trả về từ thủ tục
    v_cursor            SYS_REFCURSOR;
    
    -- Khai báo các biến tương ứng với các cột trong câu lệnh SELECT của thủ tục
    v_sale_month        VARCHAR2(20);
    v_current_amount    NUMBER;
    v_prev_amount       NUMBER;
    v_growth_amount     NUMBER;
    
    v_emp_id            NUMBER := 5; -- Mã nhân viên cần kiểm tra (ví dụ: nhân viên ID = 5)
BEGIN
    -- Gọi thủ tục so sánh doanh số tăng giảm theo tháng cho nhân viên
    pkg_employee_management.get_sales_growth_comparison(
        p_emp_id => v_emp_id, 
        p_cursor => v_cursor
    );
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE('          BÁO CÁO TĂNG/GIẢM DOANH SỐ SO VỚI THÁNG TRƯỚC (NHÂN VIÊN ID: ' || v_emp_id || ')     ');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------------');
    DBMS_OUTPUT.PUT_LINE(RPAD('THÁNG', 12) || RPAD('DOANH SỐ HIỆN TẠI', 22) || RPAD('THÁNG TRƯỚC', 22) || 'CHÊNH LỆCH');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------------');
    
    -- Duyệt vòng lặp qua từng dòng dữ liệu trong con trỏ
    LOOP
        FETCH v_cursor INTO v_sale_month, v_current_amount, v_prev_amount, v_growth_amount;
        EXIT WHEN v_cursor%NOTFOUND; -- Thoát vòng lặp khi đã đọc hết dữ liệu
        
        -- In kết quả ra màn hình với định dạng cột ngay ngắn
        DBMS_OUTPUT.PUT_LINE(
            RPAD(v_sale_month, 12) || 
            RPAD(TO_CHAR(v_current_amount, '999,999,999'), 22) || 
            RPAD(TO_CHAR(v_prev_amount, '999,999,999'), 22) || 
            TO_CHAR(v_growth_amount, '999,999,999')
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------------');
    
    -- Đóng con trỏ để giải phóng bộ nhớ
    CLOSE v_cursor;
    
EXCEPTION
    WHEN OTHERS THEN
        IF v_cursor%ISOPEN THEN
            CLOSE v_cursor;
        END IF;
        DBMS_OUTPUT.PUT_LINE('Đã xảy ra lỗi: ' || SQLERRM);
END;
--==============================================================================
--6.Xếp hạng lương nhân viên theo phòng ban
DECLARE
    v_cursor       SYS_REFCURSOR;
    v_emp_id       employees.emp_id%TYPE;
    v_emp_name     employees.name%TYPE;
    v_dept_name    departments.dept_name%TYPE;
    v_salary       employees.salary%TYPE;
    v_salary_rank  NUMBER;
BEGIN
    -- Gọi thủ tục xếp hạng lương (Nghiệp vụ 6)
    pkg_employee_management.get_emp_salary_ranking(p_cursor => v_cursor);
    
    DBMS_OUTPUT.PUT_LINE('================================================================================');
    DBMS_OUTPUT.PUT_LINE('               YÊU CẦU 6: XẾP HẠNG LƯƠNG NHÂN VIÊN TRONG PHÒNG BAN              ');
    DBMS_OUTPUT.PUT_LINE('================================================================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('PHÒNG BAN', 22) || RPAD('TÊN NHÂN VIÊN', 28) || RPAD('LƯƠNG', 15) || 'HẠNG');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------------------------------------------');
    
    LOOP
        FETCH v_cursor INTO v_emp_id, v_emp_name, v_dept_name, v_salary, v_salary_rank;
        EXIT WHEN v_cursor%NOTFOUND;
        
        DBMS_OUTPUT.PUT_LINE(
            RPAD(v_dept_name, 22) || 
            RPAD(v_emp_name, 28) || 
            RPAD(TO_CHAR(v_salary, '999,999,999'), 15) || 
            v_salary_rank
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('================================================================================');
    CLOSE v_cursor;
EXCEPTION
    WHEN OTHERS THEN
        IF v_cursor%ISOPEN THEN CLOSE v_cursor; END IF;
        DBMS_OUTPUT.PUT_LINE('Lỗi: ' || SQLERRM);
END;

-- ============================================================
-- 7. Bóc tách chi tiết thành phần linh kiện sản phẩm nhân viên đã bán
DECLARE
    v_cursor               SYS_REFCURSOR;
    v_sold_product_id      products.product_id%TYPE;
    v_sold_product_name    products.product_name%TYPE;
    v_component_id         products.product_id%TYPE;
    v_component_name       products.product_name%TYPE;
    v_level_depth          NUMBER;
    v_total_required       NUMBER;
    
    v_target_emp_id        NUMBER := 5; -- Chọn nhân viên để kiểm tra (Ví dụ: ID = 5)
BEGIN
    -- Gọi thủ tục bóc tách linh kiện (Nghiệp vụ 7)
    pkg_employee_management.get_emp_sold_components_breakdown(
        p_emp_id => v_target_emp_id, 
        p_cursor => v_cursor
    );
    
    DBMS_OUTPUT.PUT_LINE('==================================================================================================');
    DBMS_OUTPUT.PUT_LINE('          YÊU CẦU 7: BÓC TÁCH LINH KIỆN SẢN PHẨM MÀ NHÂN VIÊN (ID: ' || v_target_emp_id || ') ĐÃ BÁN       ');
    DBMS_OUTPUT.PUT_LINE('==================================================================================================');
    DBMS_OUTPUT.PUT_LINE(RPAD('SP GỐC BÁN', 20) || RPAD('LINH KIỆN CẤU THÀNH', 25) || RPAD('CẤP (LEVEL)', 12) || 'TỔNG SỐ LƯỢNG');
    DBMS_OUTPUT.PUT_LINE('--------------------------------------------------------------------------------------------------');
    
    LOOP
        FETCH v_cursor INTO v_sold_product_id, v_sold_product_name, v_component_id, v_component_name, v_level_depth, v_total_required;
        EXIT WHEN v_cursor%NOTFOUND;
        
        DBMS_OUTPUT.PUT_LINE(
            RPAD(v_sold_product_name, 20) || 
            RPAD(v_component_name, 25) || 
            RPAD(v_level_depth, 12) || 
            v_total_required
        );
    END LOOP;
    
    DBMS_OUTPUT.PUT_LINE('==================================================================================================');
    CLOSE v_cursor;
EXCEPTION
    WHEN OTHERS THEN
        IF v_cursor%ISOPEN THEN CLOSE v_cursor; END IF;
        DBMS_OUTPUT.PUT_LINE('Lỗi: ' || SQLERRM);
END;
--======================================================
-- Đóng gói yêu cầu số 7
-- Xem báo cáo cho nhân viên có ID = 5
 EXEC pkg_employee_management.print_emp_sold_components(5);

