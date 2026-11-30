-- ============================================================================
-- ĐỀ TÀI SỐ 14: HỆ THỐNG KẾT NỐI NHÂN SỰ THỜI VỤ SHIFTCONNECT
-- HỌC PHẦN: HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU - ORACLE DATABASE 23ai
-- FILE 03: VIEWS & TRIGGERS NGHIỆP VỤ (INSTEAD OF TRIGGER & COMPOUND TRIGGER)
-- ============================================================================

-- ============================================================================
-- PHẦN 1: TẠO ĐỦ 8 STANDARD VIEWS CHO 8 BẢNG QUAN HỆ CHÍNH
-- ============================================================================

-- 1. View nhân viên vận hành
CREATE OR REPLACE VIEW V_ADMIN_STAFF AS
SELECT 
    STAFF_ID, FULL_NAME, EMAIL, PHONE_NUMBER, ROLE, STATUS, CREATED_AT
FROM ADMIN_STAFF;
/

-- 2. View doanh nghiệp / quán F&B
CREATE OR REPLACE VIEW V_BUSINESS_CLIENTS AS
SELECT 
    CLIENT_ID, COMPANY_NAME, CONTACT_PERSON, PHONE_NUMBER, EMAIL,
    ADDRESS, LATITUDE, LONGITUDE, WALLET_BALANCE, REPUTATION_SCORE,
    KYC_STATUS, CREATED_AT
FROM BUSINESS_CLIENTS;
/

-- 3. View sinh viên ứng viên
CREATE OR REPLACE VIEW V_WORKERS AS
SELECT 
    WORKER_ID, FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL,
    DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT,
    KYC_STATUS, PROFILE_BIO, CREATED_AT
FROM WORKERS;
/

-- 4. View ca làm việc chi tiết (kèm tên doanh nghiệp và địa chỉ)
CREATE OR REPLACE VIEW V_JOB_SHIFTS AS
SELECT 
    s.SHIFT_ID, s.CLIENT_ID, c.COMPANY_NAME, c.ADDRESS,
    s.TITLE, s.CATEGORY, s.START_TIME, s.END_TIME,
    ROUND((s.END_TIME - s.START_TIME) * 24, 2) AS DURATION_HOURS,
    s.SLOTS_REQUIRED, s.HOURLY_RATE, s.TOTAL_ESCROW_AMOUNT, s.STATUS,
    s.DESCRIPTION_TEXT, s.CREATED_AT
FROM JOB_SHIFTS s
JOIN BUSINESS_CLIENTS c ON s.CLIENT_ID = c.CLIENT_ID;
/

-- 5. View đơn nhận ca (kèm tên sinh viên và tiêu đề ca)
CREATE OR REPLACE VIEW V_SHIFT_APPLICATIONS AS
SELECT 
    a.APPLICATION_ID, a.SHIFT_ID, s.TITLE AS SHIFT_TITLE,
    a.WORKER_ID, w.FULL_NAME AS WORKER_NAME, w.PHONE_NUMBER AS WORKER_PHONE,
    a.APPLIED_AT, a.STATUS, a.CHECK_IN_TIME, a.CHECK_OUT_TIME,
    a.ACTUAL_HOURS, a.PAYOUT_AMOUNT, a.PLATFORM_FEE, a.NOTES
FROM SHIFT_APPLICATIONS a
JOIN JOB_SHIFTS s ON a.SHIFT_ID = s.SHIFT_ID
JOIN WORKERS w ON a.WORKER_ID = w.WORKER_ID;
/

-- 6. View nhật ký giao dịch ví Escrow
CREATE OR REPLACE VIEW V_ESCROW_TRANSACTIONS AS
SELECT 
    t.TXN_ID, t.SHIFT_ID, s.TITLE AS SHIFT_TITLE,
    t.CLIENT_ID, c.COMPANY_NAME,
    t.WORKER_ID, w.FULL_NAME AS WORKER_NAME,
    t.TARGET_TYPE, t.TXN_TYPE, t.AMOUNT,
    t.BALANCE_BEFORE, t.BALANCE_AFTER, t.DESCRIPTION, t.CREATED_AT
FROM ESCROW_TRANSACTIONS t
LEFT JOIN JOB_SHIFTS s ON t.SHIFT_ID = s.SHIFT_ID
LEFT JOIN BUSINESS_CLIENTS c ON t.CLIENT_ID = c.CLIENT_ID
LEFT JOIN WORKERS w ON t.WORKER_ID = w.WORKER_ID;
/

-- 7. View báo cáo sự cố & bùng ca
CREATE OR REPLACE VIEW V_INCIDENT_REPORTS AS
SELECT 
    i.REPORT_ID, i.SHIFT_ID, s.TITLE AS SHIFT_TITLE,
    i.REPORTER_TYPE, i.REPORTER_ID, i.TARGET_ID,
    i.INCIDENT_TYPE, i.DESCRIPTION, i.STATUS,
    i.RESOLVED_BY_STAFF_ID, st.FULL_NAME AS RESOLVED_BY_STAFF,
    i.RESOLUTION_NOTE, i.PENALTY_POINTS, i.CREATED_AT
FROM INCIDENT_REPORTS i
JOIN JOB_SHIFTS s ON i.SHIFT_ID = s.SHIFT_ID
LEFT JOIN ADMIN_STAFF st ON i.RESOLVED_BY_STAFF_ID = st.STAFF_ID;
/

-- 8. View đánh giá 2 chiều
CREATE OR REPLACE VIEW V_REVIEWS AS
SELECT 
    r.REVIEW_ID, r.SHIFT_ID, s.TITLE AS SHIFT_TITLE,
    r.CLIENT_ID, c.COMPANY_NAME,
    r.WORKER_ID, w.FULL_NAME AS WORKER_NAME,
    r.REVIEW_DIRECTION, r.RATING, r.COMMENT_TEXT, r.CREATED_AT
FROM REVIEWS r
JOIN JOB_SHIFTS s ON r.SHIFT_ID = s.SHIFT_ID
JOIN BUSINESS_CLIENTS c ON r.CLIENT_ID = c.CLIENT_ID
JOIN WORKERS w ON r.WORKER_ID = w.WORKER_ID;
/

-- ============================================================================
-- PHẦN 2: CÁC VIEW THỐNG KÊ & BÁO CÁO PHÂN TÍCH
-- ============================================================================

-- View thống kê xếp hạng sinh viên xuất sắc (Window Function RANK() OVER)
CREATE OR REPLACE VIEW V_TOP_WORKERS_LEADERBOARD AS
SELECT 
    w.WORKER_ID,
    w.FULL_NAME,
    w.PHONE_NUMBER,
    w.REPUTATION_SCORE,
    w.WALLET_BALANCE,
    COUNT(a.APPLICATION_ID) AS COMPLETED_SHIFTS,
    NVL(SUM(a.PAYOUT_AMOUNT), 0) AS TOTAL_EARNINGS,
    RANK() OVER (ORDER BY w.REPUTATION_SCORE DESC, NVL(SUM(a.PAYOUT_AMOUNT), 0) DESC) AS LEADERBOARD_RANK
FROM WORKERS w
LEFT JOIN SHIFT_APPLICATIONS a ON w.WORKER_ID = a.WORKER_ID AND a.STATUS = 'COMPLETED'
WHERE w.KYC_STATUS = 'VERIFIED'
GROUP BY w.WORKER_ID, w.FULL_NAME, w.PHONE_NUMBER, w.REPUTATION_SCORE, w.WALLET_BALANCE;
/

-- View thống kê chi tiêu và phân hạng đối tác F&B (Window Function DENSE_RANK() OVER)
CREATE OR REPLACE VIEW V_CLIENT_SPENDING_SUMMARY AS
SELECT 
    c.CLIENT_ID,
    c.COMPANY_NAME,
    c.CONTACT_PERSON,
    c.REPUTATION_SCORE,
    COUNT(s.SHIFT_ID) AS TOTAL_POSTED_SHIFTS,
    NVL(SUM(s.TOTAL_ESCROW_AMOUNT), 0) AS TOTAL_ESCROW_LOCKED,
    DENSE_RANK() OVER (ORDER BY NVL(SUM(s.TOTAL_ESCROW_AMOUNT), 0) DESC) AS SPENDING_RANK
FROM BUSINESS_CLIENTS c
LEFT JOIN JOB_SHIFTS s ON c.CLIENT_ID = s.CLIENT_ID
GROUP BY c.CLIENT_ID, c.COMPANY_NAME, c.CONTACT_PERSON, c.REPUTATION_SCORE;
/

-- View thống kê doanh thu phí dịch vụ nền tảng tích lũy theo ngày
CREATE OR REPLACE VIEW V_DAILY_PLATFORM_REVENUE AS
SELECT 
    TXN_DAY,
    DAILY_FEE_REVENUE,
    DAILY_TXN_COUNT,
    SUM(DAILY_FEE_REVENUE) OVER (
        ORDER BY TXN_DAY 
        ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW
    ) AS CUMULATIVE_REVENUE
FROM (
    SELECT 
        TRUNC(CREATED_AT) AS TXN_DAY,
        SUM(AMOUNT) AS DAILY_FEE_REVENUE,
        COUNT(*) AS DAILY_TXN_COUNT
    FROM ESCROW_TRANSACTIONS
    WHERE TXN_TYPE = 'FEE'
    GROUP BY TRUNC(CREATED_AT)
);
/

-- View danh sách ca đang mở tuyển và số slot còn lại
CREATE OR REPLACE VIEW V_ACTIVE_SHIFT_SUMMARY AS
SELECT 
    s.SHIFT_ID,
    s.TITLE,
    c.COMPANY_NAME,
    c.ADDRESS,
    s.CATEGORY,
    s.START_TIME,
    s.END_TIME,
    s.HOURLY_RATE,
    s.SLOTS_REQUIRED,
    COUNT(a.APPLICATION_ID) AS FILLED_SLOTS,
    (s.SLOTS_REQUIRED - COUNT(a.APPLICATION_ID)) AS REMAINING_SLOTS
FROM JOB_SHIFTS s
JOIN BUSINESS_CLIENTS c ON s.CLIENT_ID = c.CLIENT_ID
LEFT JOIN SHIFT_APPLICATIONS a ON s.SHIFT_ID = a.SHIFT_ID AND a.STATUS IN ('APPLIED', 'ACCEPTED', 'CHECKED_IN')
WHERE s.STATUS = 'OPEN'
GROUP BY s.SHIFT_ID, s.TITLE, c.COMPANY_NAME, c.ADDRESS, s.CATEGORY, s.START_TIME, s.END_TIME, s.HOURLY_RATE, s.SLOTS_REQUIRED;
/

-- ============================================================================
-- PHẦN 3: VIEW NGHIỆP VỤ V_SHIFT_BOOKING & INSTEAD OF INSERT TRIGGER
-- ============================================================================

-- View chuyên dụng phục vụ việc đặt ca và xem lịch của Frontend
CREATE OR REPLACE VIEW V_SHIFT_BOOKING AS
SELECT 
    a.APPLICATION_ID,
    a.WORKER_ID,
    w.FULL_NAME AS WORKER_NAME,
    w.PHONE_NUMBER AS WORKER_PHONE,
    a.SHIFT_ID,
    s.TITLE AS SHIFT_TITLE,
    s.CATEGORY,
    s.START_TIME,
    s.END_TIME,
    s.HOURLY_RATE,
    s.CLIENT_ID,
    c.COMPANY_NAME AS CLIENT_NAME,
    c.ADDRESS AS WORK_LOCATION,
    a.STATUS AS APPLICATION_STATUS,
    a.APPLIED_AT,
    a.NOTES
FROM SHIFT_APPLICATIONS a
JOIN JOB_SHIFTS s ON a.SHIFT_ID = s.SHIFT_ID
JOIN BUSINESS_CLIENTS c ON s.CLIENT_ID = c.CLIENT_ID
JOIN WORKERS w ON a.WORKER_ID = w.WORKER_ID;
/

-- Trigger INSTEAD OF INSERT trên View V_SHIFT_BOOKING
-- Cho phép Frontend chỉ cần thực hiện lệnh INSERT đơn giản vào View,
-- Trigger sẽ tiếp nhận và chuyển tiếp gọi thủ tục chuẩn PKG_SHIFT_OPERATIONS.APPLY_SHIFT
CREATE OR REPLACE TRIGGER TRG_IOI_SHIFT_BOOKING
INSTEAD OF INSERT ON V_SHIFT_BOOKING
FOR EACH ROW
DECLARE
    v_new_app_id NUMBER;
BEGIN
    PKG_SHIFT_OPERATIONS.APPLY_SHIFT(
        p_worker_id => :NEW.WORKER_ID,
        p_shift_id  => :NEW.SHIFT_ID,
        p_notes     => :NEW.NOTES,
        o_app_id    => v_new_app_id
    );
END;
/

-- ============================================================================
-- PHẦN 4: COMPOUND TRIGGER CHỐNG TRÙNG KHUNG GIỜ LÀM VIỆC CỦA SINH VIÊN
-- (Xử lý triệt để lỗi ORA-04091 Mutating Table & Có điều kiện sa.SHIFT_ID != ...)
-- ============================================================================

CREATE OR REPLACE TRIGGER TRG_SHIFT_APP_OVERLAP_CHECK
FOR INSERT OR UPDATE OF STATUS ON SHIFT_APPLICATIONS
COMPOUND TRIGGER

    -- Định nghĩa cấu trúc lưu trữ thông tin các đơn ca đang xét
    TYPE t_app_record IS RECORD (
        worker_id NUMBER,
        shift_id  NUMBER
    );
    TYPE t_app_list IS TABLE OF t_app_record;
    g_apps t_app_list := t_app_list();

    -- 1. Pha BEFORE STATEMENT: Xóa dữ liệu tạm của câu lệnh trước
    BEFORE STATEMENT IS
    BEGIN
        g_apps.DELETE;
    END BEFORE STATEMENT;

    -- 2. Pha BEFORE EACH ROW: Thu thập các ca có trạng thái hợp lệ
    BEFORE EACH ROW IS
    BEGIN
        IF :NEW.STATUS IN ('APPLIED', 'ACCEPTED', 'CHECKED_IN') THEN
            g_apps.EXTEND;
            g_apps(g_apps.LAST).worker_id := :NEW.WORKER_ID;
            g_apps(g_apps.LAST).shift_id  := :NEW.SHIFT_ID;
        END IF;
    END BEFORE EACH ROW;

    -- 3. Pha AFTER STATEMENT: Kiểm tra giao thoa thời gian an toàn không bị Mutating Table
    AFTER STATEMENT IS
        v_target_start   DATE;
        v_target_end     DATE;
        v_conflict_count NUMBER;
    BEGIN
        FOR i IN 1 .. g_apps.COUNT LOOP
            -- Lấy khung giờ ca đang xét tuyển
            SELECT START_TIME, END_TIME 
            INTO v_target_start, v_target_end
            FROM JOB_SHIFTS 
            WHERE SHIFT_ID = g_apps(i).shift_id;

            -- Kiểm tra xem sinh viên có ca làm nào khác trùng thời gian không
            -- BẮT BUỘC: sa.SHIFT_ID != g_apps(i).shift_id để không bị tính trùng với chính nó!
            SELECT COUNT(*) INTO v_conflict_count
            FROM SHIFT_APPLICATIONS sa
            JOIN JOB_SHIFTS js ON sa.SHIFT_ID = js.SHIFT_ID
            WHERE sa.WORKER_ID = g_apps(i).worker_id
              AND sa.SHIFT_ID != g_apps(i).shift_id
              AND sa.STATUS IN ('APPLIED', 'ACCEPTED', 'CHECKED_IN')
              AND (js.START_TIME < v_target_end AND js.END_TIME > v_target_start);

            IF v_conflict_count > 0 THEN
                RAISE_APPLICATION_ERROR(
                    -20001, 
                    'Sinh viên đã có ca làm việc khác trùng khung giờ! Không thể nhận ca này.'
                );
            END IF;
        END LOOP;
    END AFTER STATEMENT;

END TRG_SHIFT_APP_OVERLAP_CHECK;
/
