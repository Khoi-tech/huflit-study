-- ============================================================================
-- ĐỀ TÀI SỐ 14: HỆ THỐNG KẾT NỐI NHÂN SỰ THỜI VỤ SHIFTCONNECT
-- HỌC PHẦN: HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU - ORACLE DATABASE 23ai
-- FILE 02: CÀI ĐẶT 3 PACKAGES PL/SQL CHỨA TOÀN BỘ LOGIC NGHIỆP VỤ CỐT LÕI
-- (Tách chạy trước file Views & Triggers để thỏa mãn ràng buộc biên dịch)
-- ============================================================================

-- ============================================================================
-- PACKAGE 1: PKG_ADMIN_KYC (ĐỊNH DANH & DUYỆT TÀI KHOẢN NGƯỜI DÙNG)
-- ============================================================================
SET DEFINE OFF;
CREATE OR REPLACE PACKAGE PKG_ADMIN_KYC AS
    -- Duyệt hồ sơ đối tác doanh nghiệp F&B
    PROCEDURE APPROVE_CLIENT_KYC(
        p_staff_id   IN NUMBER,
        p_client_id  IN NUMBER,
        p_note       IN VARCHAR2 DEFAULT NULL
    );

    -- Duyệt hồ sơ sinh viên ứng viên
    PROCEDURE APPROVE_WORKER_KYC(
        p_staff_id   IN NUMBER,
        p_worker_id  IN NUMBER,
        p_note       IN VARCHAR2 DEFAULT NULL
    );

    -- Từ chối hồ sơ kèm lý do
    PROCEDURE REJECT_KYC(
        p_staff_id    IN NUMBER,
        p_target_type IN VARCHAR2,
        p_target_id   IN NUMBER,
        p_reason      IN VARCHAR2
    );
END PKG_ADMIN_KYC;
/

CREATE OR REPLACE PACKAGE BODY PKG_ADMIN_KYC AS

    PROCEDURE APPROVE_CLIENT_KYC(
        p_staff_id   IN NUMBER,
        p_client_id  IN NUMBER,
        p_note       IN VARCHAR2 DEFAULT NULL
    ) IS
        v_staff_status VARCHAR2(20);
        v_client_status VARCHAR2(20);
    BEGIN
        -- 1. Kiểm tra nhân viên vận hành hợp lệ
        BEGIN
            SELECT STATUS INTO v_staff_status
            FROM ADMIN_STAFF
            WHERE STAFF_ID = p_staff_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20001, 'Nhân viên vận hành không tồn tại trong hệ thống!');
        END;

        IF v_staff_status <> 'ACTIVE' THEN
            RAISE_APPLICATION_ERROR(-20002, 'Tài khoản nhân viên vận hành đang bị khóa!');
        END IF;

        -- 2. Kiểm tra doanh nghiệp tồn tại
        BEGIN
            SELECT KYC_STATUS INTO v_client_status
            FROM BUSINESS_CLIENTS
            WHERE CLIENT_ID = p_client_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20003, 'Doanh nghiệp F&B không tồn tại!');
        END;

        -- 3. Cập nhật trạng thái KYC
        UPDATE BUSINESS_CLIENTS
        SET KYC_STATUS = 'VERIFIED'
        WHERE CLIENT_ID = p_client_id;

        DBMS_OUTPUT.PUT_LINE('[KYC] Nhân viên ' || p_staff_id || ' đã duyệt thành công doanh nghiệp #' || p_client_id);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(-20004, 'Lỗi hệ thống khi duyệt KYC doanh nghiệp: ' || SQLERRM);
            END IF;
    END APPROVE_CLIENT_KYC;

    PROCEDURE APPROVE_WORKER_KYC(
        p_staff_id   IN NUMBER,
        p_worker_id  IN NUMBER,
        p_note       IN VARCHAR2 DEFAULT NULL
    ) IS
        v_staff_status VARCHAR2(20);
        v_worker_status VARCHAR2(20);
    BEGIN
        -- 1. Kiểm tra quyền nhân viên
        BEGIN
            SELECT STATUS INTO v_staff_status
            FROM ADMIN_STAFF
            WHERE STAFF_ID = p_staff_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20001, 'Nhân viên vận hành không tồn tại trong hệ thống!');
        END;

        IF v_staff_status <> 'ACTIVE' THEN
            RAISE_APPLICATION_ERROR(-20002, 'Tài khoản nhân viên vận hành đang bị khóa!');
        END IF;

        -- 2. Kiểm tra sinh viên
        BEGIN
            SELECT KYC_STATUS INTO v_worker_status
            FROM WORKERS
            WHERE WORKER_ID = p_worker_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20005, 'Sinh viên ứng viên không tồn tại trong hệ thống!');
        END;

        -- 3. Cập nhật phê duyệt
        UPDATE WORKERS
        SET KYC_STATUS = 'VERIFIED'
        WHERE WORKER_ID = p_worker_id;

        DBMS_OUTPUT.PUT_LINE('[KYC] Nhân viên ' || p_staff_id || ' đã duyệt KYC cho sinh viên #' || p_worker_id);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(-20006, 'Lỗi hệ thống khi duyệt KYC sinh viên: ' || SQLERRM);
            END IF;
    END APPROVE_WORKER_KYC;

    PROCEDURE REJECT_KYC(
        p_staff_id    IN NUMBER,
        p_target_type IN VARCHAR2,
        p_target_id   IN NUMBER,
        p_reason      IN VARCHAR2
    ) IS
    BEGIN
        IF p_target_type = 'CLIENT' THEN
            UPDATE BUSINESS_CLIENTS
            SET KYC_STATUS = 'REJECTED'
            WHERE CLIENT_ID = p_target_id;
        ELSIF p_target_type = 'WORKER' THEN
            UPDATE WORKERS
            SET KYC_STATUS = 'REJECTED'
            WHERE WORKER_ID = p_target_id;
        ELSE
            RAISE_APPLICATION_ERROR(-20007, 'Loại đối tượng từ chối không hợp lệ (chỉ chấp nhận CLIENT hoặc WORKER)!');
        END IF;

        DBMS_OUTPUT.PUT_LINE('[KYC] Từ chối KYC đối tượng ' || p_target_type || ' #' || p_target_id || '. Lý do: ' || p_reason);
    END REJECT_KYC;

END PKG_ADMIN_KYC;
/

-- ============================================================================
-- PACKAGE 2: PKG_SHIFT_OPERATIONS (QUẢN LÝ VÒNG ĐỜI CA, ESCROW & BOM CA)
-- ============================================================================
CREATE OR REPLACE PACKAGE PKG_SHIFT_OPERATIONS AS
    -- Đăng ca làm việc và tự động trích tiền khóa ký quỹ Escrow
    PROCEDURE POST_SHIFT_AND_LOCK_ESCROW(
        p_client_id     IN NUMBER,
        p_title         IN VARCHAR2,
        p_category      IN VARCHAR2,
        p_start_time    IN DATE,
        p_end_time      IN DATE,
        p_slots         IN NUMBER,
        p_hourly_rate   IN NUMBER,
        p_desc_text     IN CLOB DEFAULT NULL,
        p_desc_vector   IN VECTOR DEFAULT NULL,
        p_banner_blob   IN BLOB DEFAULT NULL,
        p_img_vector    IN VECTOR DEFAULT NULL,
        o_shift_id      OUT NUMBER
    );

    -- Sinh viên ứng tuyển / nhận ca làm
    PROCEDURE APPLY_SHIFT(
        p_worker_id     IN NUMBER,
        p_shift_id      IN NUMBER,
        p_notes         IN VARCHAR2 DEFAULT NULL,
        o_app_id        OUT NUMBER
    );

    -- Điểm danh Check-in khi có mặt tại nơi làm
    PROCEDURE CHECK_IN_SHIFT(
        p_worker_id     IN NUMBER,
        p_shift_id      IN NUMBER
    );

    -- Hoàn tất ca làm, trích 10% phí sàn, giải ngân 90% Escrow vào ví sinh viên
    PROCEDURE COMPLETE_SHIFT_AND_PAYOUT(
        p_shift_id      IN NUMBER,
        p_worker_id     IN NUMBER,
        p_actual_hours  IN NUMBER,
        p_notes         IN VARCHAR2 DEFAULT NULL
    );

    -- Xử lý sinh viên bom ca: Trừ 20 điểm uy tín, hoàn 100% Escrow và cập nhật JSON_TRANSFORM
    PROCEDURE REPORT_NO_SHOW_PENALTY(
        p_client_id     IN NUMBER,
        p_shift_id      IN NUMBER,
        p_worker_id     IN NUMBER,
        p_reason        IN VARCHAR2 DEFAULT 'Sinh viên không đến nhận ca (bùng ca/bom ca)'
    );
END PKG_SHIFT_OPERATIONS;
/

CREATE OR REPLACE PACKAGE BODY PKG_SHIFT_OPERATIONS AS

    PROCEDURE POST_SHIFT_AND_LOCK_ESCROW(
        p_client_id     IN NUMBER,
        p_title         IN VARCHAR2,
        p_category      IN VARCHAR2,
        p_start_time    IN DATE,
        p_end_time      IN DATE,
        p_slots         IN NUMBER,
        p_hourly_rate   IN NUMBER,
        p_desc_text     IN CLOB DEFAULT NULL,
        p_desc_vector   IN VECTOR DEFAULT NULL,
        p_banner_blob   IN BLOB DEFAULT NULL,
        p_img_vector    IN VECTOR DEFAULT NULL,
        o_shift_id      OUT NUMBER
    ) IS
        v_kyc_status    VARCHAR2(20);
        v_balance       NUMBER(15, 2);
        v_duration_hrs  NUMBER(6, 2);
        v_escrow_total  NUMBER(15, 2);
    BEGIN
        -- 1. Kiểm tra trạng thái doanh nghiệp
        BEGIN
            SELECT KYC_STATUS, WALLET_BALANCE
            INTO v_kyc_status, v_balance
            FROM BUSINESS_CLIENTS
            WHERE CLIENT_ID = p_client_id
            FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20010, 'Doanh nghiệp không tồn tại!');
        END;

        IF v_kyc_status <> 'VERIFIED' THEN
            RAISE_APPLICATION_ERROR(-20011, 'Doanh nghiệp chưa được xác thực KYC! Vui lòng chờ quản trị viên duyệt.');
        END IF;

        IF p_end_time <= p_start_time THEN
            RAISE_APPLICATION_ERROR(-20012, 'Thời gian kết thúc ca phải sau thời gian bắt đầu!');
        END IF;

        -- 2. Tính toán tổng số tiền ký quỹ Escrow bắt buộc
        v_duration_hrs := ROUND((p_end_time - p_start_time) * 24, 2);
        v_escrow_total := ROUND(p_slots * v_duration_hrs * p_hourly_rate, 2);

        IF v_balance < v_escrow_total THEN
            RAISE_APPLICATION_ERROR(-20013, 'Số dư ví hiện tại (' || TO_CHAR(v_balance, '999,999,999') || 
                                           ' đ) không đủ để ký quỹ Escrow cho ca làm này (Cần: ' || 
                                           TO_CHAR(v_escrow_total, '999,999,999') || ' đ)! Vui lòng nạp thêm tiền.');
        END IF;

        -- 3. Khóa tiền Escrow: Trừ tiền ví của doanh nghiệp
        UPDATE BUSINESS_CLIENTS
        SET WALLET_BALANCE = WALLET_BALANCE - v_escrow_total
        WHERE CLIENT_ID = p_client_id;

        -- 4. Tạo ca làm việc mới
        INSERT INTO JOB_SHIFTS (
            CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME,
            SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS,
            DESCRIPTION_TEXT, DESC_VECTOR, BANNER_IMG_BLOB, IMG_VECTOR
        ) VALUES (
            p_client_id, p_title, p_category, p_start_time, p_end_time,
            p_slots, p_hourly_rate, v_escrow_total, 'OPEN',
            p_desc_text, p_desc_vector, p_banner_blob, p_img_vector
        ) RETURNING SHIFT_ID INTO o_shift_id;

        -- 5. Ghi nhật ký giao dịch Escrow
        INSERT INTO ESCROW_TRANSACTIONS (
            SHIFT_ID, CLIENT_ID, TARGET_TYPE, TXN_TYPE,
            AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION
        ) VALUES (
            o_shift_id, p_client_id, 'CLIENT', 'LOCK_ESCROW',
            v_escrow_total, v_balance, v_balance - v_escrow_total,
            'Khóa tiền ký quỹ Escrow cho ca #' || o_shift_id || ': ' || p_title
        );

        DBMS_OUTPUT.PUT_LINE('[ESCROW] Đăng ca #' || o_shift_id || ' thành công. Đã khóa ký quỹ: ' || 
                             TO_CHAR(v_escrow_total, '999,999,999') || ' đ');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(-20014, 'Lỗi hệ thống khi đăng ca và khóa Escrow: ' || SQLERRM);
            END IF;
    END POST_SHIFT_AND_LOCK_ESCROW;

    PROCEDURE APPLY_SHIFT(
        p_worker_id     IN NUMBER,
        p_shift_id      IN NUMBER,
        p_notes         IN VARCHAR2 DEFAULT NULL,
        o_app_id        OUT NUMBER
    ) IS
        v_worker_kyc    VARCHAR2(20);
        v_worker_rep    NUMBER(4, 1);
        v_shift_status  VARCHAR2(20);
        v_slots_req     NUMBER;
        v_slots_filled  NUMBER;
    BEGIN
        -- 1. Kiểm tra ứng viên
        BEGIN
            SELECT KYC_STATUS, REPUTATION_SCORE
            INTO v_worker_kyc, v_worker_rep
            FROM WORKERS
            WHERE WORKER_ID = p_worker_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20020, 'Sinh viên không tồn tại trong hệ thống!');
        END;

        IF v_worker_kyc <> 'VERIFIED' THEN
            RAISE_APPLICATION_ERROR(-20021, 'Tài khoản sinh viên chưa được duyệt KYC hoặc đang bị khóa!');
        END IF;

        IF v_worker_rep < 30.0 THEN
            RAISE_APPLICATION_ERROR(-20022, 'Điểm uy tín của sinh viên quá thấp (' || v_worker_rep || 
                                           '/100). Không đủ điều kiện nhận ca!');
        END IF;

        -- 2. Kiểm tra ca làm việc
        BEGIN
            SELECT STATUS, SLOTS_REQUIRED
            INTO v_shift_status, v_slots_req
            FROM JOB_SHIFTS
            WHERE SHIFT_ID = p_shift_id
            FOR UPDATE;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20023, 'Ca làm việc không tồn tại!');
        END;

        IF v_shift_status <> 'OPEN' THEN
            RAISE_APPLICATION_ERROR(-20024, 'Ca làm việc không ở trạng thái mở tuyển (Trạng thái hiện tại: ' || 
                                           v_shift_status || ')!');
        END IF;

        -- 3. Kiểm tra số lượng slot còn lại
        SELECT COUNT(*) INTO v_slots_filled
        FROM SHIFT_APPLICATIONS
        WHERE SHIFT_ID = p_shift_id
          AND STATUS IN ('APPLIED', 'ACCEPTED', 'CHECKED_IN', 'COMPLETED');

        IF v_slots_filled >= v_slots_req THEN
            RAISE_APPLICATION_ERROR(-20025, 'Ca làm việc đã đủ số lượng nhân sự đăng ký!');
        END IF;

        -- 4. Chèn đơn nhận ca (Compound Trigger TRG_SHIFT_APP_OVERLAP_CHECK sẽ kiểm tra trùng ca tại đây)
        INSERT INTO SHIFT_APPLICATIONS (
            SHIFT_ID, WORKER_ID, STATUS, NOTES
        ) VALUES (
            p_shift_id, p_worker_id, 'ACCEPTED', p_notes
        ) RETURNING APPLICATION_ID INTO o_app_id;

        -- 5. Nếu đủ slot, cập nhật trạng thái ca sang FILLED
        IF (v_slots_filled + 1) >= v_slots_req THEN
            UPDATE JOB_SHIFTS
            SET STATUS = 'FILLED'
            WHERE SHIFT_ID = p_shift_id;
        END IF;

        DBMS_OUTPUT.PUT_LINE('[APPLY] Sinh viên #' || p_worker_id || ' đã nhận thành công ca #' || p_shift_id || 
                             ' (Mã đơn: #' || o_app_id || ')');
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            RAISE_APPLICATION_ERROR(-20026, 'Sinh viên đã đăng ký ca làm việc này rồi!');
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(-20027, 'Lỗi hệ thống khi nhận ca: ' || SQLERRM);
            END IF;
    END APPLY_SHIFT;

    PROCEDURE CHECK_IN_SHIFT(
        p_worker_id     IN NUMBER,
        p_shift_id      IN NUMBER
    ) IS
        v_app_status VARCHAR2(25);
    BEGIN
        SELECT STATUS INTO v_app_status
        FROM SHIFT_APPLICATIONS
        WHERE SHIFT_ID = p_shift_id AND WORKER_ID = p_worker_id;

        IF v_app_status <> 'ACCEPTED' THEN
            RAISE_APPLICATION_ERROR(-20030, 'Chỉ có thể check-in cho ca đã được chấp nhận!');
        END IF;

        UPDATE SHIFT_APPLICATIONS
        SET STATUS = 'CHECKED_IN',
            CHECK_IN_TIME = SYSDATE
        WHERE SHIFT_ID = p_shift_id AND WORKER_ID = p_worker_id;

        UPDATE JOB_SHIFTS
        SET STATUS = 'IN_PROGRESS'
        WHERE SHIFT_ID = p_shift_id;

        DBMS_OUTPUT.PUT_LINE('[CHECK-IN] Sinh viên #' || p_worker_id || ' đã điểm danh ca #' || p_shift_id);
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20031, 'Không tìm thấy thông tin đăng ký ca của sinh viên!');
    END CHECK_IN_SHIFT;

    PROCEDURE COMPLETE_SHIFT_AND_PAYOUT(
        p_shift_id      IN NUMBER,
        p_worker_id     IN NUMBER,
        p_actual_hours  IN NUMBER,
        p_notes         IN VARCHAR2 DEFAULT NULL
    ) IS
        v_hourly_rate   NUMBER(12, 2);
        v_gross_pay     NUMBER(15, 2);
        v_platform_fee  NUMBER(15, 2);
        v_net_payout    NUMBER(15, 2);
        v_worker_bal    NUMBER(15, 2);
        v_client_id     NUMBER;
    BEGIN
        IF p_actual_hours <= 0 THEN
            RAISE_APPLICATION_ERROR(-20040, 'Số giờ làm thực tế phải lớn hơn 0!');
        END IF;

        -- 1. Lấy thông tin ca làm
        BEGIN
            SELECT CLIENT_ID, HOURLY_RATE
            INTO v_client_id, v_hourly_rate
            FROM JOB_SHIFTS
            WHERE SHIFT_ID = p_shift_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                RAISE_APPLICATION_ERROR(-20041, 'Ca làm việc không tồn tại!');
        END;

        -- 2. Tính tiền công và phí sàn (10%)
        v_gross_pay    := ROUND(p_actual_hours * v_hourly_rate, 2);
        v_platform_fee := ROUND(v_gross_pay * 0.10, 2);
        v_net_payout   := v_gross_pay - v_platform_fee;

        -- 3. Cộng tiền vào ví sinh viên
        SELECT WALLET_BALANCE INTO v_worker_bal
        FROM WORKERS
        WHERE WORKER_ID = p_worker_id
        FOR UPDATE;

        UPDATE WORKERS
        SET WALLET_BALANCE = WALLET_BALANCE + v_net_payout
        WHERE WORKER_ID = p_worker_id;

        -- 4. Cập nhật trạng thái đơn làm việc
        UPDATE SHIFT_APPLICATIONS
        SET STATUS = 'COMPLETED',
            CHECK_OUT_TIME = SYSDATE,
            ACTUAL_HOURS = p_actual_hours,
            PAYOUT_AMOUNT = v_net_payout,
            PLATFORM_FEE = v_platform_fee,
            NOTES = p_notes
        WHERE SHIFT_ID = p_shift_id AND WORKER_ID = p_worker_id;

        -- 5. Ghi nhật ký giao dịch chi trả ví cho sinh viên
        INSERT INTO ESCROW_TRANSACTIONS (
            SHIFT_ID, WORKER_ID, TARGET_TYPE, TXN_TYPE,
            AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION
        ) VALUES (
            p_shift_id, p_worker_id, 'WORKER', 'PAYOUT',
            v_net_payout, v_worker_bal, v_worker_bal + v_net_payout,
            'Giải ngân tiền lương ca #' || p_shift_id || ' (' || p_actual_hours || 'h thực tế)'
        );

        -- 6. Ghi nhật ký thu phí nền tảng
        INSERT INTO ESCROW_TRANSACTIONS (
            SHIFT_ID, TARGET_TYPE, TXN_TYPE,
            AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION
        ) VALUES (
            p_shift_id, 'PLATFORM', 'FEE',
            v_platform_fee, 0, 0,
            'Phí dịch vụ nền tảng 10% từ ca #' || p_shift_id
        );

        -- Đánh dấu hoàn tất ca nếu đã thanh toán
        UPDATE JOB_SHIFTS SET STATUS = 'COMPLETED' WHERE SHIFT_ID = p_shift_id;

        DBMS_OUTPUT.PUT_LINE('[PAYOUT] Giải ngân thành công: Sinh viên nhận ' || 
                             TO_CHAR(v_net_payout, '999,999,999') || ' đ, Sàn thu phí: ' || 
                             TO_CHAR(v_platform_fee, '999,999,999') || ' đ');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(-20042, 'Lỗi hệ thống khi giải ngân ca làm: ' || SQLERRM);
            END IF;
    END COMPLETE_SHIFT_AND_PAYOUT;

    PROCEDURE REPORT_NO_SHOW_PENALTY(
        p_client_id     IN NUMBER,
        p_shift_id      IN NUMBER,
        p_worker_id     IN NUMBER,
        p_reason        IN VARCHAR2 DEFAULT 'Sinh viên không đến nhận ca (bùng ca/bom ca)'
    ) IS
        v_hourly_rate   NUMBER(12, 2);
        v_start_time    DATE;
        v_end_time      DATE;
        v_hours         NUMBER(6, 2);
        v_refund_amt    NUMBER(15, 2);
        v_client_bal    NUMBER(15, 2);
        v_worker_rep    NUMBER(4, 1);
        v_old_no_show   NUMBER := 0;
        v_new_no_show   NUMBER := 1;
    BEGIN
        -- 1. Kiểm tra đơn đăng ký
        UPDATE SHIFT_APPLICATIONS
        SET STATUS = 'NO_SHOW',
            NOTES = p_reason
        WHERE SHIFT_ID = p_shift_id AND WORKER_ID = p_worker_id;

        IF SQL%ROWCOUNT = 0 THEN
            RAISE_APPLICATION_ERROR(-20050, 'Không tìm thấy đăng ký ca của sinh viên này để báo bom ca!');
        END IF;

        -- 2. Phạt sinh viên: Trừ 20 điểm uy tín, tăng số lần no-show
        SELECT REPUTATION_SCORE INTO v_worker_rep
        FROM WORKERS
        WHERE WORKER_ID = p_worker_id
        FOR UPDATE;

        UPDATE WORKERS
        SET REPUTATION_SCORE = GREATEST(0, REPUTATION_SCORE - 20),
            NO_SHOW_COUNT = NO_SHOW_COUNT + 1
        WHERE WORKER_ID = p_worker_id;

        -- 3. Tính toán số tiền Escrow tương ứng để hoàn lại cho chủ quán
        SELECT HOURLY_RATE, START_TIME, END_TIME
        INTO v_hourly_rate, v_start_time, v_end_time
        FROM JOB_SHIFTS
        WHERE SHIFT_ID = p_shift_id;

        v_hours := ROUND((v_end_time - v_start_time) * 24, 2);
        v_refund_amt := ROUND(v_hours * v_hourly_rate, 2);

        -- 4. Hoàn 100% tiền Escrow về ví doanh nghiệp
        SELECT WALLET_BALANCE INTO v_client_bal
        FROM BUSINESS_CLIENTS
        WHERE CLIENT_ID = p_client_id
        FOR UPDATE;

        UPDATE BUSINESS_CLIENTS
        SET WALLET_BALANCE = WALLET_BALANCE + v_refund_amt
        WHERE CLIENT_ID = p_client_id;

        -- Ghi nhật ký hoàn tiền Escrow
        INSERT INTO ESCROW_TRANSACTIONS (
            SHIFT_ID, CLIENT_ID, TARGET_TYPE, TXN_TYPE,
            AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION
        ) VALUES (
            p_shift_id, p_client_id, 'CLIENT', 'REFUND_ESCROW',
            v_refund_amt, v_client_bal, v_client_bal + v_refund_amt,
            'Hoàn trả 100% tiền Escrow ca #' || p_shift_id || ' do sinh viên #' || p_worker_id || ' bùng ca'
        );

        -- 5. Ghi nhận báo cáo sự cố (Incident Report)
        INSERT INTO INCIDENT_REPORTS (
            SHIFT_ID, REPORTER_TYPE, REPORTER_ID, TARGET_ID,
            INCIDENT_TYPE, DESCRIPTION, STATUS, PENALTY_POINTS
        ) VALUES (
            p_shift_id, 'CLIENT', p_client_id, p_worker_id,
            'NO_SHOW', p_reason, 'RESOLVED', 20.0
        );

        -- 6. CẬP NHẬT JSON BẰNG JSON_TRANSFORM (Đọc giá trị cũ qua JSON_VALUE trước khi cộng dồn)
        BEGIN
            SELECT NVL(JSON_VALUE(METADATA, '$.summary.no_show_total' RETURNING NUMBER), 0)
            INTO v_old_no_show
            FROM WORKER_METADATA
            WHERE WORKER_ID = p_worker_id;

            v_new_no_show := v_old_no_show + 1;

            UPDATE WORKER_METADATA
            SET METADATA = JSON_TRANSFORM(
                METADATA,
                SET '$.summary.no_show_total' = v_new_no_show,
                APPEND '$.incident_history' = JSON_OBJECT(
                    'shift_id' VALUE p_shift_id,
                    'incident_type' VALUE 'NO_SHOW',
                    'penalty_points' VALUE 20,
                    'reported_at' VALUE TO_CHAR(SYSDATE, 'YYYY-MM-DD HH24:MI:SS')
                )
            ),
            UPDATED_AT = SYSDATE
            WHERE WORKER_ID = p_worker_id;
        EXCEPTION
            WHEN NO_DATA_FOUND THEN
                NULL; -- Bỏ qua nếu sinh viên chưa có metadata
        END;

        DBMS_OUTPUT.PUT_LINE('[NO-SHOW PHẠT] Sinh viên #' || p_worker_id || ' bị trừ 20 điểm uy tín. Hoàn ' || 
                             TO_CHAR(v_refund_amt, '999,999,999') || ' đ Escrow về ví quán #' || p_client_id);
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE BETWEEN -20999 AND -20000 THEN
                RAISE;
            ELSE
                RAISE_APPLICATION_ERROR(-20051, 'Lỗi hệ thống khi xử lý bom ca: ' || SQLERRM);
            END IF;
    END REPORT_NO_SHOW_PENALTY;

END PKG_SHIFT_OPERATIONS;
/

-- ============================================================================
-- PACKAGE 3: PKG_BUSINESS_ANALYTICS (THỐNG KÊ & BÁO CÁO QUA WINDOW FUNCTIONS)
-- ============================================================================
CREATE OR REPLACE PACKAGE PKG_BUSINESS_ANALYTICS AS
    -- Lấy danh sách Top sinh viên uy tín và thu nhập cao nhất (dùng RANK() OVER)
    PROCEDURE GET_TOP_WORKERS(
        p_limit  IN NUMBER DEFAULT 10,
        o_cursor OUT SYS_REFCURSOR
    );

    -- Phân tích tổng chi tiêu và xếp hạng đối tác doanh nghiệp F&B
    PROCEDURE GET_CLIENT_SPENDING_REPORT(
        o_cursor OUT SYS_REFCURSOR
    );

    -- Thống kê doanh thu phí dịch vụ tích lũy theo ngày (dùng SUM() OVER)
    PROCEDURE GET_DAILY_REVENUE_TREND(
        o_cursor OUT SYS_REFCURSOR
    );
END PKG_BUSINESS_ANALYTICS;
/

CREATE OR REPLACE PACKAGE BODY PKG_BUSINESS_ANALYTICS AS

    PROCEDURE GET_TOP_WORKERS(
        p_limit  IN NUMBER DEFAULT 10,
        o_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN o_cursor FOR
            SELECT 
                WORKER_ID,
                FULL_NAME,
                PHONE_NUMBER,
                REPUTATION_SCORE,
                WALLET_BALANCE,
                COMPLETED_SHIFTS,
                TOTAL_EARNINGS,
                RANK_POSITION
            FROM (
                SELECT 
                    w.WORKER_ID,
                    w.FULL_NAME,
                    w.PHONE_NUMBER,
                    w.REPUTATION_SCORE,
                    w.WALLET_BALANCE,
                    COUNT(a.APPLICATION_ID) AS COMPLETED_SHIFTS,
                    NVL(SUM(a.PAYOUT_AMOUNT), 0) AS TOTAL_EARNINGS,
                    RANK() OVER (
                        ORDER BY w.REPUTATION_SCORE DESC, NVL(SUM(a.PAYOUT_AMOUNT), 0) DESC
                    ) AS RANK_POSITION
                FROM WORKERS w
                LEFT JOIN SHIFT_APPLICATIONS a 
                       ON w.WORKER_ID = a.WORKER_ID AND a.STATUS = 'COMPLETED'
                WHERE w.KYC_STATUS = 'VERIFIED'
                GROUP BY w.WORKER_ID, w.FULL_NAME, w.PHONE_NUMBER, w.REPUTATION_SCORE, w.WALLET_BALANCE
            )
            WHERE RANK_POSITION <= p_limit
            ORDER BY RANK_POSITION;
    END GET_TOP_WORKERS;

    PROCEDURE GET_CLIENT_SPENDING_REPORT(
        o_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN o_cursor FOR
            SELECT 
                CLIENT_ID,
                COMPANY_NAME,
                CONTACT_PERSON,
                TOTAL_POSTED_SHIFTS,
                TOTAL_ESCROW_LOCKED,
                CLIENT_RANK
            FROM (
                SELECT 
                    c.CLIENT_ID,
                    c.COMPANY_NAME,
                    c.CONTACT_PERSON,
                    COUNT(s.SHIFT_ID) AS TOTAL_POSTED_SHIFTS,
                    NVL(SUM(s.TOTAL_ESCROW_AMOUNT), 0) AS TOTAL_ESCROW_LOCKED,
                    DENSE_RANK() OVER (
                        ORDER BY NVL(SUM(s.TOTAL_ESCROW_AMOUNT), 0) DESC
                    ) AS CLIENT_RANK
                FROM BUSINESS_CLIENTS c
                LEFT JOIN JOB_SHIFTS s ON c.CLIENT_ID = s.CLIENT_ID
                GROUP BY c.CLIENT_ID, c.COMPANY_NAME, c.CONTACT_PERSON
            )
            ORDER BY CLIENT_RANK;
    END GET_CLIENT_SPENDING_REPORT;

    PROCEDURE GET_DAILY_REVENUE_TREND(
        o_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN o_cursor FOR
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
            )
            ORDER BY TXN_DAY;
    END GET_DAILY_REVENUE_TREND;

END PKG_BUSINESS_ANALYTICS;
/
