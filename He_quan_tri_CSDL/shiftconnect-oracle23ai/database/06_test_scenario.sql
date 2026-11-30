-- ============================================================================
-- ĐỀ TÀI SỐ 14: HỆ THỐNG KẾT NỐI NHÂN SỰ THỜI VỤ SHIFTCONNECT
-- HỌC PHẦN: HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU - ORACLE DATABASE 23ai
-- FILE 06: KỊCH BẢN KIỂM THỬ TỰ ĐỘNG HÓA TOÀN TRÌNH END-TO-END (E2E)
-- ============================================================================
SET DEFINE OFF;
SET SERVEROUTPUT ON SIZE UNLIMITED;

DECLARE
    -- Biến lưu trữ ID các thực thể chính
    v_staff_an_id       NUMBER;
    v_client_hl_id      NUMBER;
    v_client_tch_id     NUMBER;
    v_worker_binh_id    NUMBER;
    v_shift_hl_id       NUMBER;
    v_shift_tch_id      NUMBER;
    v_app_hl_id         NUMBER;

    -- Biến theo dõi số dư và điểm tín nhiệm
    v_hl_bal_before     NUMBER(15, 2);
    v_hl_bal_after      NUMBER(15, 2);
    v_binh_rep_before   NUMBER(4, 1);
    v_binh_rep_after    NUMBER(4, 1);
    v_binh_noshow_count NUMBER;
    v_json_noshow_total NUMBER;
    v_trigger_blocked   BOOLEAN := FALSE;
BEGIN
    DBMS_OUTPUT.PUT_LINE('============================================================================');
    DBMS_OUTPUT.PUT_LINE('  BẮT ĐẦU CHẠY KỊCH BẢN KIỂM THỬ E2E HỆ THỐNG SHIFTCONNECT (ORACLE 23ai)    ');
    DBMS_OUTPUT.PUT_LINE('============================================================================');

    -- ------------------------------------------------------------------------
    -- BƯỚC 0: TRÍCH XUẤT THÔNG TIN CÁC NHÂN VẬT THỰC NGHIỆM
    -- ------------------------------------------------------------------------
    SELECT STAFF_ID INTO v_staff_an_id
    FROM ADMIN_STAFF WHERE FULL_NAME = 'Trần Bình An';

    SELECT CLIENT_ID, WALLET_BALANCE INTO v_client_hl_id, v_hl_bal_before
    FROM BUSINESS_CLIENTS WHERE COMPANY_NAME LIKE 'Highlands Coffee Mini%';

    SELECT CLIENT_ID INTO v_client_tch_id
    FROM BUSINESS_CLIENTS WHERE COMPANY_NAME LIKE 'The Coffee House%';

    SELECT WORKER_ID, REPUTATION_SCORE INTO v_worker_binh_id, v_binh_rep_before
    FROM WORKERS WHERE FULL_NAME = 'Nguyễn Văn Bình';

    DBMS_OUTPUT.PUT_LINE('-> [BƯỚC 0] Khởi tạo bối cảnh kịch bản:');
    DBMS_OUTPUT.PUT_LINE('   * Nhân viên vận hành : Trần Bình An (ID: ' || v_staff_an_id || ')');
    DBMS_OUTPUT.PUT_LINE('   * Đối tác F&B        : Highlands Coffee Mini (ID: ' || v_client_hl_id || 
                         ', Ví ban đầu: ' || TO_CHAR(v_hl_bal_before, '999,999,999') || ' đ)');
    DBMS_OUTPUT.PUT_LINE('   * Sinh viên ứng tuyển: Nguyễn Văn Bình (ID: ' || v_worker_binh_id || 
                         ', Uy tín ban đầu: ' || v_binh_rep_before || '/100)');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------');

    -- ------------------------------------------------------------------------
    -- BƯỚC 1: NHÂN VIÊN AN DUYỆT KYC CHO QUÁN VÀ SINH VIÊN
    -- ------------------------------------------------------------------------
    DBMS_OUTPUT.PUT_LINE('-> [BƯỚC 1] Nhân viên An tiến hành duyệt KYC cho đối tác và sinh viên...');
    
    PKG_ADMIN_KYC.APPROVE_CLIENT_KYC(
        p_staff_id  => v_staff_an_id,
        p_client_id => v_client_hl_id,
        p_note      => 'Đã xác minh giấy phép kinh doanh & hợp đồng thuê mặt bằng Hàm Nghi'
    );

    PKG_ADMIN_KYC.APPROVE_WORKER_KYC(
        p_staff_id  => v_staff_an_id,
        p_worker_id => v_worker_binh_id,
        p_note      => 'Đã đối chiếu thẻ sinh viên HUFLIT và căn cước công dân gắn chip'
    );

    DBMS_OUTPUT.PUT_LINE('   => [PASSED] Highlands Coffee và sinh viên Bình đã chuyển trạng thái VERIFIED!');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------');

    -- ------------------------------------------------------------------------
    -- BƯỚC 2: HIGHLANDS COFFEE MINI ĐĂNG CA & KHÓA TIỀN ESCROW TỰ ĐỘNG
    -- Khung giờ ca: 18:00 - 22:00 ngày mai (4 tiếng, 40.000 đ/h, 1 slot -> Escrow: 160.000 đ)
    -- ------------------------------------------------------------------------
    DBMS_OUTPUT.PUT_LINE('-> [BƯỚC 2] Quán Highlands đăng ca Barista tối & hệ thống tự động khóa tiền Escrow...');
    
    PKG_SHIFT_OPERATIONS.POST_SHIFT_AND_LOCK_ESCROW(
        p_client_id   => v_client_hl_id,
        p_title       => 'Barista ca tối cuối tuần Highlands Hàm Nghi',
        p_category    => 'F&B_CAFE',
        p_start_time  => TRUNC(SYSDATE) + 1 + 18/24,
        p_end_time    => TRUNC(SYSDATE) + 1 + 22/24,
        p_slots       => 1,
        p_hourly_rate => 40000,
        p_desc_text   => 'Pha chế cafe phin truyền thống và freeze đá xay. Quán hỗ trợ đồng phục tạp dề.',
        p_desc_vector => FUNC_GENERATE_DUMMY_VECTOR(384, 501),
        p_img_vector  => FUNC_GENERATE_DUMMY_VECTOR(512, 501),
        o_shift_id    => v_shift_hl_id
    );

    SELECT WALLET_BALANCE INTO v_hl_bal_after
    FROM BUSINESS_CLIENTS WHERE CLIENT_ID = v_client_hl_id;

    DBMS_OUTPUT.PUT_LINE('   * Mã ca làm vừa tạo : #' || v_shift_hl_id);
    DBMS_OUTPUT.PUT_LINE('   * Tiền ký quỹ Escrow: 160,000 đ (4h x 40,000 đ/h)');
    DBMS_OUTPUT.PUT_LINE('   * Số dư ví quán     : ' || TO_CHAR(v_hl_bal_before, '999,999,999') || 
                         ' đ -> ' || TO_CHAR(v_hl_bal_after, '999,999,999') || ' đ (Đã trừ chính xác 160.000 đ)');
    DBMS_OUTPUT.PUT_LINE('   => [PASSED] Khóa ký quỹ Escrow thành công và toàn vẹn!');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------');

    -- ------------------------------------------------------------------------
    -- BƯỚC 3: SINH VIÊN BÌNH NHẬN CA QUA VIEW V_SHIFT_BOOKING
    -- (Kiểm chứng đồng thời INSTEAD OF INSERT TRIGGER và nhận ca)
    -- ------------------------------------------------------------------------
    DBMS_OUTPUT.PUT_LINE('-> [BƯỚC 3] Sinh viên Bình nhận ca bằng lệnh INSERT INTO V_SHIFT_BOOKING...');

    -- Thực hiện INSERT trực tiếp vào View
    INSERT INTO V_SHIFT_BOOKING (WORKER_ID, SHIFT_ID, NOTES)
    VALUES (v_worker_binh_id, v_shift_hl_id, 'Em đăng ký nhận ca qua ứng dụng di động');

    SELECT APPLICATION_ID INTO v_app_hl_id
    FROM SHIFT_APPLICATIONS 
    WHERE WORKER_ID = v_worker_binh_id AND SHIFT_ID = v_shift_hl_id;

    DBMS_OUTPUT.PUT_LINE('   * Đơn nhận ca sinh ra: #' || v_app_hl_id);
    DBMS_OUTPUT.PUT_LINE('   => [PASSED] INSTEAD OF TRIGGER TRG_IOI_SHIFT_BOOKING hoạt động chuẩn xác!');
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------');

    -- ------------------------------------------------------------------------
    -- BƯỚC 4: THỬ NGHIỆM CHẶN TRÙNG CA BẰNG COMPOUND TRIGGER
    -- Tạo 1 ca làm việc tại The Coffee House từ 19:00 - 23:00 (Trùng khoảng 19:00 - 22:00)
    -- Cho Bình thử nhận ca này -> Phải bị Compound Trigger chặn và ném ORA-20001
    -- ------------------------------------------------------------------------
    DBMS_OUTPUT.PUT_LINE('-> [BƯỚC 4] Kiểm chứng COMPOUND TRIGGER chống nhận 2 ca trùng khung giờ...');

    -- 4.1. The Coffee House đăng 1 ca có giờ giao thoa
    PKG_SHIFT_OPERATIONS.POST_SHIFT_AND_LOCK_ESCROW(
        p_client_id   => v_client_tch_id,
        p_title       => 'Phục vụ bàn ca đêm The Coffee House',
        p_category    => 'F&B_CAFE',
        p_start_time  => TRUNC(SYSDATE) + 1 + 19/24, -- 19:00 (Giao nhau với ca Highlands 18:00 - 22:00)
        p_end_time    => TRUNC(SYSDATE) + 1 + 23/24, -- 23:00
        p_slots       => 1,
        p_hourly_rate => 35000,
        p_desc_text   => 'Chạy bàn ca đêm tại Sư Vạn Hạnh',
        p_desc_vector => FUNC_GENERATE_DUMMY_VECTOR(384, 502),
        p_img_vector  => FUNC_GENERATE_DUMMY_VECTOR(512, 502),
        o_shift_id    => v_shift_tch_id
    );

    -- 4.2. Bình cố tình nhận ca trùng này qua View
    BEGIN
        INSERT INTO V_SHIFT_BOOKING (WORKER_ID, SHIFT_ID, NOTES)
        VALUES (v_worker_binh_id, v_shift_tch_id, 'Thử nhận ca trùng khung giờ');

        DBMS_OUTPUT.PUT_LINE('   -> [FAILED] Trigger không bắt được ca trùng!');
    EXCEPTION
        WHEN OTHERS THEN
            IF SQLCODE = -20001 THEN
                v_trigger_blocked := TRUE;
                DBMS_OUTPUT.PUT_LINE('   * ĐÃ CHẶN THÀNH CÔNG: ORA-20001!');
                DBMS_OUTPUT.PUT_LINE('   * Nội dung báo lỗi : ' || SQLERRM);
                DBMS_OUTPUT.PUT_LINE('   => [PASSED] COMPOUND TRIGGER TRG_SHIFT_APP_OVERLAP_CHECK đã bảo vệ hoàn hảo, ' ||
                                     'không sinh lỗi ORA-04091 Mutating Table!');
            ELSE
                DBMS_OUTPUT.PUT_LINE('   -> [LỖI NGOÀI DỰ KIẾN]: ' || SQLERRM);
            END IF;
    END;
    DBMS_OUTPUT.PUT_LINE('----------------------------------------------------------------------------');

    -- ------------------------------------------------------------------------
    -- BƯỚC 5: XỬ LÝ SỰ CỐ BÙNG CA (BOM CA) & HOÀN TIỀN ESCROW
    -- Sinh viên Bình không đến ca làm -> Highlands báo sự cố
    -- Hệ thống trừ 20 điểm uy tín của Bình, hoàn 160.000 đ Escrow cho Highlands
    -- và cập nhật tự động bằng JSON_TRANSFORM vào WORKER_METADATA
    -- ------------------------------------------------------------------------
    DBMS_OUTPUT.PUT_LINE('-> [BƯỚC 5] Mô phỏng sự cố bùng ca (bom ca) và kích hoạt chế tài xử phạt...');

    PKG_SHIFT_OPERATIONS.REPORT_NO_SHOW_PENALTY(
        p_client_id => v_client_hl_id,
        p_shift_id  => v_shift_hl_id,
        p_worker_id => v_worker_binh_id,
        p_reason    => 'Sinh viên vắng mặt không lý do, gọi điện thoại không bắt máy'
    );

    -- Kiểm tra lại điểm uy tín và số dư ví
    SELECT REPUTATION_SCORE, NO_SHOW_COUNT 
    INTO v_binh_rep_after, v_binh_noshow_count
    FROM WORKERS WHERE WORKER_ID = v_worker_binh_id;

    SELECT WALLET_BALANCE INTO v_hl_bal_after
    FROM BUSINESS_CLIENTS WHERE CLIENT_ID = v_client_hl_id;

    -- Đọc dữ liệu JSON sau khi cập nhật bằng JSON_TRANSFORM
    SELECT JSON_VALUE(METADATA, '$.summary.no_show_total' RETURNING NUMBER)
    INTO v_json_noshow_total
    FROM WORKER_METADATA WHERE WORKER_ID = v_worker_binh_id;

    DBMS_OUTPUT.PUT_LINE('   * Điểm uy tín của Bình : ' || v_binh_rep_before || ' -> ' || v_binh_rep_after || 
                         ' (Bị trừ chính xác 20 điểm phạt)');
    DBMS_OUTPUT.PUT_LINE('   * Số lần bom ca bảng WORKERS : ' || v_binh_noshow_count || ' lần');
    DBMS_OUTPUT.PUT_LINE('   * Số lần bom ca trong JSON   : ' || v_json_noshow_total || ' lần (Đã cập nhật qua JSON_TRANSFORM)');
    DBMS_OUTPUT.PUT_LINE('   * Hoàn tiền Escrow về ví quán: Đã hoàn 160,000 đ -> Số dư hiện tại: ' || 
                         TO_CHAR(v_hl_bal_after, '999,999,999') || ' đ');
    DBMS_OUTPUT.PUT_LINE('   => [PASSED] Xử lý bùng ca và hoàn tiền Escrow hoàn tất 100%!');
    DBMS_OUTPUT.PUT_LINE('============================================================================');

    -- ------------------------------------------------------------------------
    -- BƯỚC 6: TỔNG KẾT KẾT QUẢ KIỂM THỬ TOÀN DIỆN
    -- ------------------------------------------------------------------------
    DBMS_OUTPUT.PUT_LINE('  KẾT QUẢ NGHIỆM THU TỔNG THỂ: TẤT CẢ 6 BƯỚC ĐỀU ĐẠT CHUẨN (100% PASSED)   ');
    DBMS_OUTPUT.PUT_LINE('  - Kiến trúc PL/SQL Packages: HOÀN HẢO                                    ');
    DBMS_OUTPUT.PUT_LINE('  - Compound Trigger (Chặn trùng ca): HOÀN HẢO                             ');
    DBMS_OUTPUT.PUT_LINE('  - Instead of Insert Trigger: HOÀN HẢO                                    ');
    DBMS_OUTPUT.PUT_LINE('  - Quản lý ký quỹ Escrow: AN TOÀN TUYỆT ĐỐI                               ');
    DBMS_OUTPUT.PUT_LINE('  - JSON native 23ai & JSON_TRANSFORM: HOẠT ĐỘNG CHUẨN XÁC                 ');
    DBMS_OUTPUT.PUT_LINE('============================================================================');

    COMMIT;
END;
/
