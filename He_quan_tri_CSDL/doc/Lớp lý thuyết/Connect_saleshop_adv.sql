--Lọc ra danh sách những nhân viên có mức lương cao hơn mức lương trung bình của chính phòng ban mà họ đang trực thuộc.
SELECT emp_id, name,dept_id, salary
FROM employees e1
WHERE salary > (
    SELECT AVG(salary) 
    FROM employees e2 
    WHERE e2.dept_id = e1.dept_id
);
-- CTE
WITH DeptAvgSalary AS (
    SELECT 
        dept_id,
        ROUND(AVG(salary), 2) AS avg_dept_salary
    FROM employees
    GROUP BY dept_id
)
SELECT e.emp_id, e.name, e.dept_id, e.salary, d.avg_dept_salary
FROM employees e
JOIN DeptAvgSalary d ON e.dept_id = d.dept_id
WHERE e.salary > d.avg_dept_salary;
-- ----------------------------------------------
-- Xác định và liệt kê danh sách các phòng ban có quy mô tài chính (tổng quỹ lương) lớn hơn mức trung bình chung của toàn công ty nhằm phục vụ công tác đánh giá chi phí nhân sự và phân bổ ngân sách.
WITH 
dept_totals AS (
SELECT dept_id, SUM(salary) AS total FROM 
employees GROUP BY dept_id
),
company_avg AS (
SELECT AVG(total) AS avg_total FROM dept_totals
),
above_avg AS (
SELECT d.*, c.avg_total FROM dept_totals d, 
company_avg c
WHERE d.total > c.avg_total
)
SELECT dp.dept_name,
    a.total AS total_dept_salary,
    ROUND(a.avg_total, 2) AS company_avg_dept_salary 
FROM above_avg a
JOIN departments dp ON a.dept_id = dp.dept_id;
-- ----------------------------------------------
SELECT * FROM employees;
-- hãy báo cáo sơ đồ tổ chức và phân cấp nhân sự toàn doanh nghiệp.
WITH org_tree(emp_id, name, lvl) AS (
-- ① Anchor: top-level employees (no manager)
SELECT emp_id, name, 1 AS lvl
FROM   employees WHERE manager_id IS NULL
UNION ALL
-- ② Recursive: one level deeper each iteration
SELECT e.emp_id, e.name, o.lvl + 1
FROM   employees e
JOIN   org_tree o ON e.manager_id = o.emp_id
-- ③ Stops when no child rows are returned
)
SELECT emp_id,
    name,
    'Level ' || lvl  AS level_display
FROM org_tree 
ORDER BY lvl, name;
-- ----------------------------------------------
SELECT emp_id, name, manager_id,LEVEL
FROM employees
START WITH manager_id IS NULL
CONNECT BY PRIOR emp_id = manager_id;
-- ----------------------------------------------
-- Analytic function
select * from sales;
-- Tính tổng số lượng sản phẩm đã bán và tổng doanh thu thu về cho từng sản phẩm cụ thể trong toàn bộ hệ thống.
SELECT 
    product_id,
    SUM(quantity) AS total_quantity_sold,
    SUM(amount) AS total_revenue
FROM sales
GROUP BY product_id
ORDER BY total_revenue DESC;
-- Liệt kê chi tiết từng giao dịch bán hàng, đồng thời hiển thị kèm tổng doanh thu tích lũy của chính sản phẩm đó trong toàn bộ hệ thống để dễ dàng so sánh.
SELECT 
    s1.sale_id,
    s1.product_id,
    s1.sale_date,
    s1.quantity,
    s1.amount AS transaction_amount,
    -- Truy vấn con tính tổng doanh thu cho từng mã sản phẩm
    (
        SELECT SUM(s2.amount) 
        FROM sales s2 
        WHERE s2.product_id = s1.product_id
    ) AS total_product_revenue
FROM sales s1
ORDER BY s1.product_id, s1.sale_date;
-- Liệt kê chi tiết từng giao dịch bán hàng, đồng thời hiển thị kèm tổng doanh thu tích lũy của chính sản phẩm đó trong toàn bộ hệ thống để dễ dàng so sánh.
SELECT 
    sale_id,
    product_id,
    sale_date,
    quantity,
    amount AS transaction_amount,
    Sum(amount) OVER(PARTITION BY product_id) AS total_product_revenue
FROM sales
order by product_id, sale_date;
-- Liệt kê chi tiết từng giao dịch, đồng thời tính tổng doanh thu toàn công ty và tỷ trọng phần trăm (%) mà mỗi giao dịch đóng góp vào tổng doanh thu đó
SELECT 
    sale_id,
    product_id,sale_date,
    quantity,
    amount AS transaction_amount,
    -- Tính tổng doanh thu toàn bảng (dùng OVER() trống)
    SUM(amount) OVER () AS total_company_revenue,
    -- Tính tỷ trọng đóng góp của từng giao dịch so với tổng công ty
    ROUND((amount / SUM(amount) OVER ()) * 100, 2) AS contribution_percentage
FROM sales
ORDER BY amount DESC;
--
SELECT SUM(amount) AS total_amount FROM sales;
-- Đánh số thứ tự cho các giao dịch của từng sản phẩm dựa trên giá trị đơn hàng (amount) từ cao xuống thấp, sao cho mỗi giao dịch nhận một số thứ tự duy nhất ngay cả khi có các đơn hàng trùng giá trị tiền.
SELECT sale_id, product_id, amount,
    ROW_NUMBER() OVER (PARTITION BY product_id ORDER BY amount DESC) AS row_num
FROM sales;
-- Xếp hạng toàn bộ các giao dịch bán hàng trong toàn công ty dựa theo giá trị amount từ cao xuống thấp để tìm ra các đơn hàng lớn nhất, đồng thời nếu các đơn hàng có giá trị bằng nhau thì nhận cùng một thứ hạng.
SELECT sale_id, product_id, amount,
    RANK() OVER (ORDER BY amount DESC) AS ranking
FROM sales;
--
SELECT  sale_id, product_id, amount,
    DENSE_RANK() OVER (ORDER BY amount DESC) AS dense_ranking
FROM sales;
--Liệt kê chi tiết các giao dịch bán hàng của từng sản phẩm theo thứ tự thời gian (sale_date), đồng thời hiển thị thêm giá trị của đơn hàng liền trước ngay trên cùng một dòng để dễ dàng so sánh mức độ tăng trưởng hoặc sụt giảm doanh thu.
SELECT sale_id,customer_id,sale_date,
    amount AS current_amount,
    -- Lấy giá trị amount của giao dịch liền trước (cùng khách hàng, sắp xếp theo ngày)
    LAG(amount, 1, 0) OVER (PARTITION BY customer_id ORDER BY sale_date) AS previous_amount,
    amount - LAG(amount, 1, 0) OVER (PARTITION BY customer_id ORDER BY sale_date)  AS diff_sale
FROM sales;
-- Theo dõi các giao dịch bán hàng theo thời gian, đồng thời 'nhìn trước' giá trị của đơn hàng liền sau của cùng một sản phẩm để đánh giá sự biến động giữa các lần phát sinh giao dịch
SELECT sale_id, product_id, sale_date,
    amount AS current_amount,
    -- Lấy giá trị amount của giao dịch liền sau (cùng sản phẩm, sắp xếp theo ngày)
    LEAD(amount, 1, 0) OVER (PARTITION BY product_id ORDER BY sale_date) AS next_amount
FROM sales;
-- Tính tổng doanh thu trượt (rolling sum) của 3 lần giao dịch gần nhất cho từng sản phẩm.
SELECT sale_id, product_id, sale_date, amount,
    -- Tính tổng của dòng hiện tại và 2 dòng liền trước trong cùng một sản phẩm
    SUM(amount) OVER (
        PARTITION BY product_id 
        ORDER BY sale_date 
        ROWS BETWEEN 2 PRECEDING AND CURRENT ROW
    ) AS rolling_3_sales_sum
FROM sales;
--Xác định vị trí tương đối của từng giao dịch bán hàng so với toàn bộ hệ thống dựa theo giá trị amount, trả về giá trị phần trăm từ 0 đến 1 để biết giao dịch đó đứng ở top bao nhiêu.
SELECT sale_id, product_id, amount,
    PERCENT_RANK() OVER (ORDER BY amount DESC) AS pct_rank
FROM sales;
--Chia toàn bộ danh sách giao dịch thành 4 nhóm (ví dụ: 4 phân khúc Quartiles từ nhóm mua lớn nhất đến nhóm mua nhỏ nhất) dựa trên giá trị amount để phục vụ chiến lược chăm sóc khách hàng.
SELECT sale_id, product_id, amount,
    -- Chia thành 4 nhóm (1 là nhóm cao nhất, 4 là nhóm thấp nhất)
    NTILE(4) OVER (ORDER BY amount DESC) AS quartile_group
FROM sales;
--------------------------------------------------------------------
-- Kết hợp CTE và WF
-- 
-- Thống kê doanh thu theo tháng
WITH monthly_rev AS (
    SELECT TO_CHAR(sale_date,'YYYY-MM') AS month, SUM(amount) AS revenue
    FROM   sales
    GROUP  BY TO_CHAR(sale_date,'YYYY-MM')
)
select month, revenue,
    SUM(revenue) OVER (ORDER BY month) AS total_rev,
    LAG(revenue,1) OVER (ORDER BY month) AS pre_rev,
    ROUND((revenue - LAG(revenue,1) OVER (ORDER BY month))
       / LAG(revenue,1) OVER (ORDER BY month) * 100 , 1) AS growth_pct
FROM monthly_rev
ORDER BY month;
-- Tổng hợp doanh thu theo từng giai đoạn : tháng trước, 3 tháng trước đó
WITH monthly_rev AS (
    SELECT TO_CHAR(sale_date,'YYYY-MM') AS month, SUM(amount) AS revenue
    FROM   sales
    GROUP  BY TO_CHAR(sale_date,'YYYY-MM')
),
base AS (
    SELECT month,revenue,
        LAG(revenue,1) OVER (ORDER BY month) AS m_prev,
        -- So với tháng đó của quý trước
        LAG(revenue,3) OVER (ORDER BY month) AS m3_prev,
        -- So với tháng đó của năm trước
        LAG(revenue,12) OVER (ORDER BY month) AS m12_prev
    FROM monthly_rev
)SELECT month, revenue,m_prev,m3_prev,m12_prev,
    ROUND((revenue - m_prev) / m_prev * 100, 1) AS MoM_pct,
    ROUND((revenue - m3_prev)  / m3_prev  * 100, 1) AS AGO3_pct,
    ROUND((revenue - m12_prev)  / m12_prev  * 100, 1) AS AGO12_pct
FROM  base;
