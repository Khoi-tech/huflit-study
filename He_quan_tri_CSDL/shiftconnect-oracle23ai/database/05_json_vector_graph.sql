-- ============================================================================
-- ĐỀ TÀI SỐ 14: HỆ THỐNG KẾT NỐI NHÂN SỰ THỜI VỤ SHIFTCONNECT
-- HỌC PHẦN: HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU - ORACLE DATABASE 23ai
-- FILE 05: VECTOR INDEX, TRUY VẤN JSON BẢN ĐỊA, VECTOR SEARCH & PROPERTY GRAPH
-- ============================================================================

SET SERVEROUTPUT ON;

-- ============================================================================
-- PHẦN 1: KHỞI TẠO VECTOR INDEXES (BỌC KHỐI AN TOÀN PHÒNG VECTOR_MEMORY_SIZE = 0)
-- ============================================================================

BEGIN
    -- 1. Thử tạo HNSW Vector Index cho cột mô tả văn bản (DESC_VECTOR)
    BEGIN
        EXECUTE IMMEDIATE 'CREATE VECTOR INDEX IDX_JOB_SHIFTS_DESC_VEC ON JOB_SHIFTS (DESC_VECTOR)
            ORGANIZATION INMEMORY NEIGHBOR GRAPH
            DISTANCE COSINE
            WITH TARGET ACCURACY 95';
        DBMS_OUTPUT.PUT_LINE('[INDEX THÀNH CÔNG] Đã tạo HNSW Vector Index cho cột DESC_VECTOR.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[LƯU Ý VECTOR INDEX] Không thể tạo HNSW Index (DB có thể chưa bật VECTOR_MEMORY_SIZE > 0): ' || SQLERRM);
            DBMS_OUTPUT.PUT_LINE('-> Hệ thống vẫn chạy tìm kiếm Exact Vector Search (Flat Scan) hoàn toàn bình thường.');
    END;

    -- 2. Thử tạo IVF Vector Index cho cột hình ảnh môi trường (IMG_VECTOR)
    BEGIN
        EXECUTE IMMEDIATE 'CREATE VECTOR INDEX IDX_JOB_SHIFTS_IMG_VEC ON JOB_SHIFTS (IMG_VECTOR)
            ORGANIZATION NEIGHBOR PARTITIONS
            DISTANCE COSINE
            WITH TARGET ACCURACY 90';
        DBMS_OUTPUT.PUT_LINE('[INDEX THÀNH CÔNG] Đã tạo IVF Vector Index cho cột IMG_VECTOR.');
    EXCEPTION
        WHEN OTHERS THEN
            DBMS_OUTPUT.PUT_LINE('[LƯU Ý VECTOR INDEX] Không thể tạo IVF Index: ' || SQLERRM);
    END;
END;
/

-- ============================================================================
-- PHẦN 2: TRUY VẤN JSON BẢN ĐỊA ORACLE 23ai (JSON_VALUE, JSON_TABLE, JSON_QUERY)
-- ============================================================================

-- Truy vấn 2.1: Sử dụng JSON_VALUE để trích xuất trường trường ĐH, năm học và tổng thu nhập
SELECT 
    w.WORKER_ID,
    w.FULL_NAME,
    JSON_VALUE(wm.METADATA, '$.university') AS TRUONG_DAI_HOC,
    JSON_VALUE(wm.METADATA, '$.major') AS CHUYEN_NGANH,
    JSON_VALUE(wm.METADATA, '$.student_year' RETURNING NUMBER) AS SINH_VIEN_NAM,
    JSON_VALUE(wm.METADATA, '$.summary.total_earnings' RETURNING NUMBER) AS TONG_THU_NHAP_JSON,
    w.REPUTATION_SCORE AS DIEM_UY_TIN
FROM WORKERS w
JOIN WORKER_METADATA wm ON w.WORKER_ID = wm.WORKER_ID
WHERE JSON_VALUE(wm.METADATA, '$.student_year' RETURNING NUMBER) >= 3;

-- Truy vấn 2.2: Sử dụng JSON_TABLE biến mảng lịch sử hàng tháng (monthly_history) thành bảng quan hệ
SELECT 
    w.WORKER_ID,
    w.FULL_NAME,
    jt.MONTH_PERIOD,
    jt.SHIFTS_COUNT,
    jt.EARNINGS,
    jt.NO_SHOW_COUNT
FROM WORKERS w
JOIN WORKER_METADATA wm ON w.WORKER_ID = wm.WORKER_ID,
JSON_TABLE(wm.METADATA, '$.monthly_history[*]'
    COLUMNS (
        MONTH_PERIOD   VARCHAR2(10) PATH '$.month',
        SHIFTS_COUNT   NUMBER       PATH '$.shifts_count',
        EARNINGS       NUMBER       PATH '$.earnings',
        NO_SHOW_COUNT  NUMBER       PATH '$.no_show_count'
    )
) jt
ORDER BY w.WORKER_ID, jt.MONTH_PERIOD DESC;

-- Truy vấn 2.3: Bóc tách mảng kỹ năng và khu vực làm việc mong muốn
SELECT 
    w.WORKER_ID,
    w.FULL_NAME,
    sk.SKILL_NAME,
    dst.DISTRICT_NAME
FROM WORKERS w
JOIN WORKER_METADATA wm ON w.WORKER_ID = wm.WORKER_ID,
JSON_TABLE(wm.METADATA, '$.skills[*]' COLUMNS (SKILL_NAME VARCHAR2(50) PATH '$')) sk,
JSON_TABLE(wm.METADATA, '$.preferred_districts[*]' COLUMNS (DISTRICT_NAME VARCHAR2(50) PATH '$')) dst
WHERE w.WORKER_ID = 1;

-- ============================================================================
-- PHẦN 3: TRUY VẤN AI VECTOR SEARCH TƯƠNG ĐỒNG NGỮ NGHĨA (COSINE DISTANCE)
-- ============================================================================

-- Truy vấn 3.1: Tìm kiếm ca làm việc bằng Vector văn bản mô tả (Mô phỏng truy vấn Barista/Cà phê)
-- So khớp khoảng cách COSINE giữa các ca với vector mẫu của Ca #1 (Barista The Coffee House)
SELECT 
    s.SHIFT_ID,
    s.TITLE,
    c.COMPANY_NAME,
    s.HOURLY_RATE,
    ROUND(VECTOR_DISTANCE(s.DESC_VECTOR, (SELECT DESC_VECTOR FROM JOB_SHIFTS WHERE SHIFT_ID = 1), COSINE), 4) AS KHOANG_CACH_COSINE,
    ROUND((1 - VECTOR_DISTANCE(s.DESC_VECTOR, (SELECT DESC_VECTOR FROM JOB_SHIFTS WHERE SHIFT_ID = 1), COSINE)) * 100, 2) AS DO_TUONG_DONG_PERCENT
FROM JOB_SHIFTS s
JOIN BUSINESS_CLIENTS c ON s.CLIENT_ID = c.CLIENT_ID
WHERE s.SHIFT_ID != 1
ORDER BY KHOANG_CACH_COSINE ASC
FETCH FIRST 4 ROWS ONLY;

-- Truy vấn 3.2: Tìm kiếm đa phương thức kết hợp (Hybrid Multimodal Search + Bộ lọc quan hệ)
-- Kết hợp 60% tương đồng văn bản + 40% tương đồng hình ảnh + Lương >= 35.000 đ/h
SELECT 
    s.SHIFT_ID,
    s.TITLE,
    c.COMPANY_NAME,
    c.ADDRESS,
    s.HOURLY_RATE,
    ROUND((
        0.60 * (1 - VECTOR_DISTANCE(s.DESC_VECTOR, (SELECT DESC_VECTOR FROM JOB_SHIFTS WHERE SHIFT_ID = 2), COSINE)) +
        0.40 * (1 - VECTOR_DISTANCE(s.IMG_VECTOR, (SELECT IMG_VECTOR FROM JOB_SHIFTS WHERE SHIFT_ID = 2), COSINE))
    ) * 100, 2) AS DIEM_PHU_HOP_TONG_THE_PERCENT
FROM JOB_SHIFTS s
JOIN BUSINESS_CLIENTS c ON s.CLIENT_ID = c.CLIENT_ID
WHERE s.STATUS = 'OPEN'
  AND s.HOURLY_RATE >= 35000
ORDER BY DIEM_PHU_HOP_TONG_THE_PERCENT DESC
FETCH FIRST 5 ROWS ONLY;

-- ============================================================================
-- PHẦN 4: ĐỒ THỊ THUỘC TÍNH (PROPERTY GRAPH) & GRAPH_TABLE THEO CHUẨN ISO SQL/PGQ
-- (Sử dụng alias riêng cho bảng cạnh POSTED và APPLIED để không trùng bảng đỉnh)
-- ============================================================================

-- Xóa đồ thị cũ nếu có trước khi tạo lại
BEGIN
    EXECUTE IMMEDIATE 'DROP PROPERTY GRAPH shift_network_graph';
EXCEPTION
    WHEN OTHERS THEN
        NULL;
END;
/

-- Tạo Property Graph liên kết Doanh nghiệp, Ca làm việc và Sinh viên
CREATE PROPERTY GRAPH shift_network_graph
    VERTEX TABLES (
        BUSINESS_CLIENTS
            KEY (CLIENT_ID)
            LABEL CLIENT
            PROPERTIES (CLIENT_ID, COMPANY_NAME, REPUTATION_SCORE),
        WORKERS
            KEY (WORKER_ID)
            LABEL WORKER
            PROPERTIES (WORKER_ID, FULL_NAME, REPUTATION_SCORE),
        JOB_SHIFTS
            KEY (SHIFT_ID)
            LABEL SHIFT
            PROPERTIES (SHIFT_ID, TITLE, CATEGORY, HOURLY_RATE)
    )
    EDGE TABLES (
        -- Bảng cạnh ĐĂNG CA: Dùng alias POSTED để không trùng tên bảng đỉnh JOB_SHIFTS
        JOB_SHIFTS AS POSTED
            KEY (SHIFT_ID)
            SOURCE KEY (CLIENT_ID) REFERENCES BUSINESS_CLIENTS(CLIENT_ID)
            DESTINATION KEY (SHIFT_ID) REFERENCES JOB_SHIFTS(SHIFT_ID)
            LABEL POSTED_BY,
        -- Bảng cạnh NHẬN CA: Dùng alias APPLIED
        SHIFT_APPLICATIONS AS APPLIED
            KEY (APPLICATION_ID)
            SOURCE KEY (WORKER_ID) REFERENCES WORKERS(WORKER_ID)
            DESTINATION KEY (SHIFT_ID) REFERENCES JOB_SHIFTS(SHIFT_ID)
            LABEL WORKED_IN
    );
/

-- Truy vấn GRAPH_TABLE: Gợi ý các quán F&B tương đồng trong mạng lưới cho sinh viên
-- (Tìm quán khác mà những sinh viên cùng làm ngành F&B đã từng làm việc thành công)
SELECT 
    gt.WORKER_NAME,
    gt.CURRENT_VENUE,
    gt.COMPLETED_SHIFT,
    gt.RECOMMENDED_VENUE,
    gt.RECOMMENDED_SHIFT,
    gt.HOURLY_PAY
FROM GRAPH_TABLE (
    shift_network_graph
    MATCH (w IS WORKER WHERE w.WORKER_ID = 2)-[a1 IS WORKED_IN]->(s1 IS SHIFT)<-[p1 IS POSTED_BY]-(c1 IS CLIENT),
          (w2 IS WORKER)-[a2 IS WORKED_IN]->(s2 IS SHIFT)<-[p2 IS POSTED_BY]-(c2 IS CLIENT)
    WHERE c2.CLIENT_ID <> c1.CLIENT_ID
    COLUMNS (
        w.FULL_NAME AS WORKER_NAME,
        c1.COMPANY_NAME AS CURRENT_VENUE,
        s1.TITLE AS COMPLETED_SHIFT,
        c2.COMPANY_NAME AS RECOMMENDED_VENUE,
        s2.TITLE AS RECOMMENDED_SHIFT,
        s2.HOURLY_RATE AS HOURLY_PAY
    )
) gt;
/

