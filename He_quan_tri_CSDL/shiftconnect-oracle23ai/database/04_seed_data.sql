-- ============================================================================
-- ĐỀ TÀI SỐ 14: HỆ THỐNG KẾT NỐI NHÂN SỰ THỜI VỤ SHIFTCONNECT
-- HỌC PHẦN: HỆ QUẢN TRỊ CƠ SỞ DỮ LIỆU - ORACLE DATABASE 23ai
-- FILE 04: SEED DỮ LIỆU MẪU THỰC TẾ TP.HCM + HELPER SINH VECTOR L2 TỰ ĐỘNG
-- ============================================================================

-- ============================================================================
-- PHẦN 1: HÀM PL/SQL HELPER SINH VECTOR CHUẨN HÓA L2 DỰA TRÊN SEED
-- (Giúp seed dữ liệu cực nhanh, không làm phình file SQL)
-- ============================================================================
SET DEFINE OFF;
CREATE OR REPLACE FUNCTION FUNC_GENERATE_DUMMY_VECTOR(
    p_dim  IN NUMBER,
    p_seed IN NUMBER
) RETURN VECTOR IS
    v_clob    CLOB;
    v_sum_sq  NUMBER := 0;
    v_val     NUMBER;
    v_norm    NUMBER;
    TYPE t_arr IS TABLE OF NUMBER INDEX BY PLS_INTEGER;
    v_arr     t_arr;
    v_res     VECTOR;
    v_str_val VARCHAR2(30);
BEGIN
    DBMS_LOB.CREATETEMPORARY(v_clob, TRUE);
    
    -- 1. Sinh các phần tử giả lập dựa trên p_seed
    FOR i IN 1 .. p_dim LOOP
        v_val := SIN(p_seed * 1.37 + i * 0.29);
        v_arr(i) := v_val;
        v_sum_sq := v_sum_sq + (v_val * v_val);
    END LOOP;

    v_norm := SQRT(GREATEST(v_sum_sq, 0.000001));

    -- 2. Chuẩn hóa L2 và ghép chuỗi định dạng JSON mảng [x1, x2, ...]
    DBMS_LOB.WRITEAPPEND(v_clob, 1, '[');
    FOR i IN 1 .. p_dim LOOP
        v_val := ROUND(v_arr(i) / v_norm, 6);
        v_str_val := TO_CHAR(v_val, 'FM0.000000');
        IF i > 1 THEN
            DBMS_LOB.WRITEAPPEND(v_clob, 1, ',');
        END IF;
        DBMS_LOB.WRITEAPPEND(v_clob, LENGTH(v_str_val), v_str_val);
    END LOOP;
    DBMS_LOB.WRITEAPPEND(v_clob, 1, ']');

    -- 3. Gọi TO_VECTOR theo đúng cú pháp Oracle 23ai
    IF p_dim = 384 THEN
        SELECT TO_VECTOR(v_clob, 384, FLOAT32) INTO v_res FROM DUAL;
    ELSIF p_dim = 512 THEN
        SELECT TO_VECTOR(v_clob, 512, FLOAT32) INTO v_res FROM DUAL;
    ELSE
        SELECT TO_VECTOR(v_clob) INTO v_res FROM DUAL;
    END IF;

    DBMS_LOB.FREETEMPORARY(v_clob);
    RETURN v_res;
END FUNC_GENERATE_DUMMY_VECTOR;
/

-- ============================================================================
-- PHẦN 2: SEED 3 NHÂN VIÊN VẬN HÀNH (ADMIN_STAFF)
-- ============================================================================

INSERT INTO ADMIN_STAFF (FULL_NAME, EMAIL, PHONE_NUMBER, ROLE, STATUS)
VALUES ('Trần Bình An', 'an.tran@shiftconnect.vn', '0901112233', 'OPERATOR', 'ACTIVE');

INSERT INTO ADMIN_STAFF (FULL_NAME, EMAIL, PHONE_NUMBER, ROLE, STATUS)
VALUES ('Lê Hoàng Nam', 'nam.le@shiftconnect.vn', '0902223344', 'DISPUTE_OFFICER', 'ACTIVE');

INSERT INTO ADMIN_STAFF (FULL_NAME, EMAIL, PHONE_NUMBER, ROLE, STATUS)
VALUES ('Phạm Thu Thảo', 'thao.pham@shiftconnect.vn', '0903334455', 'ADMIN', 'ACTIVE');

-- Metadata cho 3 nhân viên
INSERT INTO STAFF_METADATA (STAFF_ID, METADATA) VALUES (1, JSON('{
  "department": "Vận hành hệ thống & Duyệt KYC",
  "assigned_districts": ["Quận 1", "Quận 10", "Quận 5"],
  "security": {"mfa_enabled": true, "last_login_ip": "118.69.182.10"},
  "summary": {"kyc_approved_total": 45, "disputes_handled": 12}
}'));

INSERT INTO STAFF_METADATA (STAFF_ID, METADATA) VALUES (2, JSON('{
  "department": "Pháp chế & Xử lý sự cố",
  "assigned_districts": ["Toàn TP.HCM"],
  "security": {"mfa_enabled": true, "last_login_ip": "118.69.182.15"},
  "summary": {"kyc_approved_total": 10, "disputes_handled": 38}
}'));

INSERT INTO STAFF_METADATA (STAFF_ID, METADATA) VALUES (3, JSON('{
  "department": "Ban Quản trị Nền tảng",
  "assigned_districts": ["Toàn quốc"],
  "security": {"mfa_enabled": true, "last_login_ip": "118.69.182.1"},
  "summary": {"kyc_approved_total": 150, "disputes_handled": 5}
}'));

-- ============================================================================
-- PHẦN 3: SEED 5 DOANH NGHIỆP / QUÁN F&B TẠI TP.HCM (BUSINESS_CLIENTS)
-- (Highlands Coffee Mini để PENDING để phục vụ kịch bản kiểm thử ở file 06)
-- ============================================================================

-- 1. Highlands Coffee Mini (Quận 1) - Để PENDING để nhân viên An duyệt trong Test Scenario
INSERT INTO BUSINESS_CLIENTS (COMPANY_NAME, CONTACT_PERSON, PHONE_NUMBER, EMAIL, ADDRESS, LATITUDE, LONGITUDE, WALLET_BALANCE, REPUTATION_SCORE, KYC_STATUS)
VALUES ('Highlands Coffee Mini - Hàm Nghi', 'Nguyễn Hoàng Long', '0911223344', 'highlands.hamnghi@gmail.com', 'Số 68 Hàm Nghi, Phường Bến Nghé, Quận 1, TP.HCM', 10.771234, 106.703456, 5000000, 100.0, 'PENDING');

-- 2. The Coffee House (Quận 10) - Đã VERIFIED
INSERT INTO BUSINESS_CLIENTS (COMPANY_NAME, CONTACT_PERSON, PHONE_NUMBER, EMAIL, ADDRESS, LATITUDE, LONGITUDE, WALLET_BALANCE, REPUTATION_SCORE, KYC_STATUS)
VALUES ('The Coffee House - Sư Vạn Hạnh', 'Trần Thanh Tâm', '0912334455', 'tch.suvanhanh@gmail.com', 'Số 770 Sư Vạn Hạnh, Phường 12, Quận 10, TP.HCM', 10.776543, 106.667890, 8000000, 96.0, 'VERIFIED');

-- 3. Pizza 4P''s (Quận 1) - Đã VERIFIED
INSERT INTO BUSINESS_CLIENTS (COMPANY_NAME, CONTACT_PERSON, PHONE_NUMBER, EMAIL, ADDRESS, LATITUDE, LONGITUDE, WALLET_BALANCE, REPUTATION_SCORE, KYC_STATUS)
VALUES ('Nhà hàng Pizza 4P''s - Lê Thánh Tôn', 'Võ Minh Tuấn', '0913445566', 'pizza4ps.lethanhton@gmail.com', 'Số 8/15 Lê Thánh Tôn, Phường Bến Nghé, Quận 1, TP.HCM', 10.779876, 106.704321, 15000000, 99.0, 'VERIFIED');

-- 4. Phở 24 (Quận 1) - Đã VERIFIED
INSERT INTO BUSINESS_CLIENTS (COMPANY_NAME, CONTACT_PERSON, PHONE_NUMBER, EMAIL, ADDRESS, LATITUDE, LONGITUDE, WALLET_BALANCE, REPUTATION_SCORE, KYC_STATUS)
VALUES ('Phở 24 - Nguyễn Thái Học', 'Đặng Thị Hạnh', '0914556677', 'pho24.nguyenthaihoc@gmail.com', 'Số 85 Nguyễn Thái Học, Phường Cầu Ông Lãnh, Quận 1, TP.HCM', 10.767890, 106.696543, 4000000, 92.0, 'VERIFIED');

-- 5. Trà Sữa Phúc Long (Quận 10) - Đã VERIFIED
INSERT INTO BUSINESS_CLIENTS (COMPANY_NAME, CONTACT_PERSON, PHONE_NUMBER, EMAIL, ADDRESS, LATITUDE, LONGITUDE, WALLET_BALANCE, REPUTATION_SCORE, KYC_STATUS)
VALUES ('Trà Sữa Phúc Long - Nguyễn Tri Phương', 'Lê Quốc Bảo', '0915667788', 'phuclong.nguyentriphuong@gmail.com', 'Số 314 Nguyễn Tri Phương, Phường 4, Quận 10, TP.HCM', 10.762345, 106.668765, 6000000, 95.0, 'VERIFIED');

-- Metadata cho 5 quán F&B (có trường tổng hợp & monthly_history)
INSERT INTO CLIENT_METADATA (CLIENT_ID, METADATA) VALUES (1, JSON('{
  "business_type": "Cafe & Fast Food",
  "brand_origin": "Việt Nam",
  "uniform_provided": true,
  "amenities": ["Máy lạnh", "Chỗ để xe miễn phí", "Nước uống nhân viên"],
  "summary": {"total_spent": 12500000, "total_shifts_posted": 25, "active_shifts": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_posted": 8, "amount_spent": 4000000, "incidents_reported": 0},
    {"month": "2026-10", "shifts_posted": 10, "amount_spent": 5000000, "incidents_reported": 0},
    {"month": "2026-11", "shifts_posted": 7, "amount_spent": 3500000, "incidents_reported": 0}
  ]
}'));

INSERT INTO CLIENT_METADATA (CLIENT_ID, METADATA) VALUES (2, JSON('{
  "business_type": "Specialty Coffee",
  "brand_origin": "Việt Nam",
  "uniform_provided": true,
  "amenities": ["Wifi tốc độ cao", "Hỗ trợ bữa ăn nhẹ", "Môi trường trẻ trung"],
  "summary": {"total_spent": 18200000, "total_shifts_posted": 36, "active_shifts": 2},
  "monthly_history": [
    {"month": "2026-09", "shifts_posted": 12, "amount_spent": 6000000, "incidents_reported": 0},
    {"month": "2026-10", "shifts_posted": 14, "amount_spent": 7200000, "incidents_reported": 1},
    {"month": "2026-11", "shifts_posted": 10, "amount_spent": 5000000, "incidents_reported": 0}
  ]
}'));

INSERT INTO CLIENT_METADATA (CLIENT_ID, METADATA) VALUES (3, JSON('{
  "business_type": "Nhà hàng Pizza & Dining chuẩn Nhật",
  "brand_origin": "Nhật Bản",
  "uniform_provided": true,
  "amenities": ["Máy lạnh", "Tip chia đều ca", "Đào tạo nghiệp vụ chuẩn Nhật"],
  "summary": {"total_spent": 32000000, "total_shifts_posted": 48, "active_shifts": 3},
  "monthly_history": [
    {"month": "2026-09", "shifts_posted": 15, "amount_spent": 10000000, "incidents_reported": 0},
    {"month": "2026-10", "shifts_posted": 18, "amount_spent": 12000000, "incidents_reported": 0},
    {"month": "2026-11", "shifts_posted": 15, "amount_spent": 10000000, "incidents_reported": 0}
  ]
}'));

INSERT INTO CLIENT_METADATA (CLIENT_ID, METADATA) VALUES (4, JSON('{
  "business_type": "Ẩm thực truyền thống",
  "brand_origin": "Việt Nam",
  "uniform_provided": false,
  "amenities": ["Hỗ trợ bữa trưa/tối", "Thưởng năng suất ca"],
  "summary": {"total_spent": 9800000, "total_shifts_posted": 20, "active_shifts": 1},
  "monthly_history": [
    {"month": "2026-09", "shifts_posted": 6, "amount_spent": 3000000, "incidents_reported": 0},
    {"month": "2026-10", "shifts_posted": 8, "amount_spent": 3800000, "incidents_reported": 0},
    {"month": "2026-11", "shifts_posted": 6, "amount_spent": 3000000, "incidents_reported": 0}
  ]
}'));

INSERT INTO CLIENT_METADATA (CLIENT_ID, METADATA) VALUES (5, JSON('{
  "business_type": "Trà sữa & Trà truyền thống",
  "brand_origin": "Việt Nam",
  "uniform_provided": true,
  "amenities": ["Máy lạnh", "Giảm 50% thức uống", "Phụ cấp gửi xe"],
  "summary": {"total_spent": 15400000, "total_shifts_posted": 30, "active_shifts": 2},
  "monthly_history": [
    {"month": "2026-09", "shifts_posted": 10, "amount_spent": 5000000, "incidents_reported": 0},
    {"month": "2026-10", "shifts_posted": 11, "amount_spent": 5600000, "incidents_reported": 0},
    {"month": "2026-11", "shifts_posted": 9, "amount_spent": 4800000, "incidents_reported": 0}
  ]
}'));

-- ============================================================================
-- PHẦN 4: SEED 8 SINH VIÊN TẠI TP.HCM (WORKERS)
-- (Nguyễn Văn Bình để KYC_STATUS = PENDING để kiểm thử ở file 06)
-- ============================================================================

-- 1. Nguyễn Văn Bình (HUFLIT) - Ứng viên chính kịch bản
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Nguyễn Văn Bình', '079203001234', '0981112233', 'binh.nguyen@huflit.edu.vn', TO_DATE('2003-05-15', 'YYYY-MM-DD'), 250000, 100.0, 0, 'PENDING',
'Sinh viên năm 3 ngành Công nghệ Thông tin HUFLIT, có chứng chỉ Barista căn bản, tác phong nhanh nhẹn, hòa đồng.',
FUNC_GENERATE_DUMMY_VECTOR(384, 101), FUNC_GENERATE_DUMMY_VECTOR(512, 101));

-- 2. Lê Thị Mai (UEH)
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Lê Thị Mai', '079203005678', '0982223344', 'mai.le@ueh.edu.vn', TO_DATE('2003-08-20', 'YYYY-MM-DD'), 680000, 98.0, 0, 'VERIFIED',
'Sinh viên ĐH Kinh tế TP.HCM (UEH), có 1 năm kinh nghiệm order quầy thu ngân và chăm sóc khách hàng F&B.',
FUNC_GENERATE_DUMMY_VECTOR(384, 102), FUNC_GENERATE_DUMMY_VECTOR(512, 102));

-- 3. Trần Minh Khôi (HUFLIT)
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Trần Minh Khôi', '079203009988', '0983334455', 'khoi.tran@huflit.edu.vn', TO_DATE('2004-01-10', 'YYYY-MM-DD'), 450000, 96.0, 0, 'VERIFIED',
'Sinh viên HUFLIT năng động, có chứng chỉ pha chế Specialty Coffee, kinh nghiệm phục vụ tiệc hội nghị cao cấp.',
FUNC_GENERATE_DUMMY_VECTOR(384, 103), FUNC_GENERATE_DUMMY_VECTOR(512, 103));

-- 4. Phạm Đức Anh (HCMUTE)
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Phạm Đức Anh', '079203007766', '0984445566', 'anh.pham@hcmute.edu.vn', TO_DATE('2002-11-25', 'YYYY-MM-DD'), 820000, 99.0, 0, 'VERIFIED',
'Sinh viên ĐH Sư phạm Kỹ thuật, có kinh nghiệm set-up âm thanh ánh sáng sự kiện và bốc xếp hàng hóa cẩn thận.',
FUNC_GENERATE_DUMMY_VECTOR(384, 104), FUNC_GENERATE_DUMMY_VECTOR(512, 104));

-- 5. Vũ Hoàng Yến (UEL)
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Vũ Hoàng Yến', '079203003322', '0985556677', 'yen.vu@uel.edu.vn', TO_DATE('2003-04-12', 'YYYY-MM-DD'), 530000, 95.0, 0, 'VERIFIED',
'Sinh viên ĐH Kinh tế - Luật, tiếng Anh lưu loát, ngoại hình sáng, chuyên phục vụ nhà hàng món Âu và Fine Dining.',
FUNC_GENERATE_DUMMY_VECTOR(384, 105), FUNC_GENERATE_DUMMY_VECTOR(512, 105));

-- 6. Đặng Quốc Huy (HCMUT)
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Đặng Quốc Huy', '079203004455', '0986667788', 'huy.dang@hcmut.edu.vn', TO_DATE('2002-09-30', 'YYYY-MM-DD'), 320000, 92.0, 0, 'VERIFIED',
'Sinh viên ĐH Bách Khoa TP.HCM, trung thực, tỉ mỉ, có kinh nghiệm phụ bếp và kiểm đếm hàng tồn quầy bar.',
FUNC_GENERATE_DUMMY_VECTOR(384, 106), FUNC_GENERATE_DUMMY_VECTOR(512, 106));

-- 7. Đỗ Ngọc Lan (HUTECH)
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Đỗ Ngọc Lan', '079203002211', '0987778899', 'lan.do@hutech.edu.vn', TO_DATE('2004-03-08', 'YYYY-MM-DD'), 410000, 94.0, 0, 'VERIFIED',
'Sinh viên HUTECH, vui vẻ nhiệt tình, thao tác order máy POS POSApp và iPOS thành thạo, giao tiếp tốt.',
FUNC_GENERATE_DUMMY_VECTOR(384, 107), FUNC_GENERATE_DUMMY_VECTOR(512, 107));

-- 8. Bùi Quang Khải (Văn Lang)
INSERT INTO WORKERS (FULL_NAME, CITIZEN_ID, PHONE_NUMBER, EMAIL, DATE_OF_BIRTH, WALLET_BALANCE, REPUTATION_SCORE, NO_SHOW_COUNT, KYC_STATUS, PROFILE_BIO, BIO_VECTOR, AVATAR_VECTOR)
VALUES ('Bùi Quang Khải', '079203008899', '0988889900', 'khai.bui@vanlanguni.edu.vn', TO_DATE('2003-12-05', 'YYYY-MM-DD'), 290000, 90.0, 0, 'VERIFIED',
'Sinh viên ĐH Văn Lang, linh hoạt ca kíp, có xe máy đi lại, sẵn sàng làm ca đêm và hỗ trợ dọn dẹp quán.',
FUNC_GENERATE_DUMMY_VECTOR(384, 108), FUNC_GENERATE_DUMMY_VECTOR(512, 108));

-- Metadata JSON cho 8 sinh viên (đầy đủ summary và monthly_history)
INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (1, JSON('{
  "university": "Đại học Ngoại ngữ - Tin học TP.HCM (HUFLIT)",
  "major": "Công nghệ Thông tin",
  "student_year": 3,
  "skills": ["Pha chế Barista", "Phục vụ bàn", "Giao tiếp tiếng Anh"],
  "preferred_districts": ["Quận 1", "Quận 10", "Quận 3"],
  "summary": {"total_earnings": 1200000, "shifts_completed": 6, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 2, "earnings": 400000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 3, "earnings": 600000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 1, "earnings": 200000, "no_show_count": 0, "cancelled_count": 0}
  ],
  "incident_history": []
}'));

INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (2, JSON('{
  "university": "Đại học Kinh tế TP.HCM (UEH)",
  "major": "Quản trị Kinh doanh",
  "student_year": 3,
  "skills": ["Thu ngân POS", "Kiểm kê kho", "Chăm sóc khách hàng"],
  "preferred_districts": ["Quận 1", "Quận 3", "Quận 5"],
  "summary": {"total_earnings": 3500000, "shifts_completed": 16, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 5, "earnings": 1100000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 6, "earnings": 1300000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 5, "earnings": 1100000, "no_show_count": 0, "cancelled_count": 0}
  ]
}'));

INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (3, JSON('{
  "university": "Đại học Ngoại ngữ - Tin học TP.HCM (HUFLIT)",
  "major": "Ngôn ngữ Anh",
  "student_year": 2,
  "skills": ["Specialty Coffee", "Tiếng Anh C1", "Phục vụ tiệc"],
  "preferred_districts": ["Quận 1", "Quận 10"],
  "summary": {"total_earnings": 2800000, "shifts_completed": 12, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 4, "earnings": 900000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 5, "earnings": 1200000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 3, "earnings": 700000, "no_show_count": 0, "cancelled_count": 0}
  ]
}'));

INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (4, JSON('{
  "university": "ĐH Sư phạm Kỹ thuật TP.HCM (HCMUTE)",
  "major": "Kỹ thuật Cơ điện tử",
  "student_year": 4,
  "skills": ["Sự kiện", "Âm thanh ánh sáng", "Vận hành thiết bị"],
  "preferred_districts": ["TP. Thủ Đức", "Quận 1", "Quận Bình Thạnh"],
  "summary": {"total_earnings": 4200000, "shifts_completed": 18, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 6, "earnings": 1400000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 7, "earnings": 1600000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 5, "earnings": 1200000, "no_show_count": 0, "cancelled_count": 0}
  ]
}'));

INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (5, JSON('{
  "university": "ĐH Kinh tế - Luật (UEL)",
  "major": "Luật Thương mại Quốc tế",
  "student_year": 3,
  "skills": ["Fine Dining", "Rót rượu vang", "Tiếng Pháp giao tiếp"],
  "preferred_districts": ["Quận 1", "Quận 2"],
  "summary": {"total_earnings": 3100000, "shifts_completed": 14, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 4, "earnings": 900000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 5, "earnings": 1100000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 5, "earnings": 1100000, "no_show_count": 0, "cancelled_count": 0}
  ]
}'));

INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (6, JSON('{
  "university": "ĐH Bách Khoa TP.HCM (HCMUT)",
  "major": "Kỹ thuật Hóa học",
  "student_year": 4,
  "skills": ["Phụ bếp", "An toàn vệ sinh thực phẩm", "Sắp xếp kho"],
  "preferred_districts": ["Quận 10", "Quận 11", "Quận 5"],
  "summary": {"total_earnings": 1900000, "shifts_completed": 9, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 3, "earnings": 600000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 3, "earnings": 650000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 3, "earnings": 650000, "no_show_count": 0, "cancelled_count": 0}
  ]
}'));

INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (7, JSON('{
  "university": "ĐH Công nghệ TP.HCM (HUTECH)",
  "major": "Quản trị Khách sạn",
  "student_year": 2,
  "skills": ["Phục vụ bàn trà sữa", "Thu ngân", "Vệ sinh bàn ghế"],
  "preferred_districts": ["Quận Bình Thạnh", "Quận 1", "Quận 10"],
  "summary": {"total_earnings": 2400000, "shifts_completed": 11, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 3, "earnings": 650000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 4, "earnings": 900000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 4, "earnings": 850000, "no_show_count": 0, "cancelled_count": 0}
  ]
}'));

INSERT INTO WORKER_METADATA (WORKER_ID, METADATA) VALUES (8, JSON('{
  "university": "Đại học Văn Lang",
  "major": "Quan hệ Công chúng (PR)",
  "student_year": 3,
  "skills": ["Tiếp tân sự kiện", "MC hoạt náo", "Check-in khách mời"],
  "preferred_districts": ["Quận Gò Vấp", "Quận 1", "Quận 3"],
  "summary": {"total_earnings": 2100000, "shifts_completed": 8, "no_show_total": 0},
  "monthly_history": [
    {"month": "2026-09", "shifts_count": 2, "earnings": 500000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-10", "shifts_count": 3, "earnings": 800000, "no_show_count": 0, "cancelled_count": 0},
    {"month": "2026-11", "shifts_count": 3, "earnings": 800000, "no_show_count": 0, "cancelled_count": 0}
  ]
}'));

-- ============================================================================
-- PHẦN 5: SEED 10 CA LÀM VIỆC THỜI VỤ F&B & SỰ KIỆN (JOB_SHIFTS)
-- Tích hợp Vector 384 chiều, Vector 512 chiều sinh tự động qua helper
-- ============================================================================

-- Ca 1: The Coffee House - Barista ca sáng
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (2, 'Barista pha chế ca sáng cuối tuần', 'F&B_CAFE', 
TRUNC(SYSDATE) + 1 + 7/24, TRUNC(SYSDATE) + 1 + 12/24, 2, 38000, 380000, 'OPEN',
'Tuyển Barista pha chế cafe máy và trà trái cây ca sáng từ 07:00 đến 12:00. Yêu cầu có kinh nghiệm pha chế cơ bản, tác phong nhanh nhẹn, quán bao đồng phục tạp dề.',
FUNC_GENERATE_DUMMY_VECTOR(384, 201), FUNC_GENERATE_DUMMY_VECTOR(512, 201));

-- Ca 2: The Coffee House - Phục vụ ca tối
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (2, 'Nhân viên chạy bàn & dọn quầy ca tối', 'F&B_CAFE', 
TRUNC(SYSDATE) + 1 + 18/24, TRUNC(SYSDATE) + 1 + 22.5/24, 2, 35000, 315000, 'OPEN',
'Cần 2 bạn sinh viên bưng bê nước, dọn bàn và hỗ trợ order máy POS ca tối 18:00 - 22:30. Không gian quán trẻ trung năng động, hỗ trợ nước uống miễn phí.',
FUNC_GENERATE_DUMMY_VECTOR(384, 202), FUNC_GENERATE_DUMMY_VECTOR(512, 202));

-- Ca 3: Pizza 4P's - Phục vụ bàn chuẩn Nhật
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (3, 'Phục vụ bàn Dining phong cách Omotenashi', 'F&B_RESTAURANT', 
TRUNC(SYSDATE) + 1 + 11/24, TRUNC(SYSDATE) + 1 + 15/24, 2, 48000, 384000, 'OPEN',
'Phục vụ bàn tại Pizza 4Ps Lê Thánh Tôn. Yêu cầu tác phong chỉn chu, niềm nở với khách hàng, tiếng Anh giao tiếp là lợi thế. Có tip chia theo ca.',
FUNC_GENERATE_DUMMY_VECTOR(384, 203), FUNC_GENERATE_DUMMY_VECTOR(512, 203));

-- Ca 4: Pizza 4P's - Phụ bếp làm bánh Pizza
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (3, 'Phụ bếp nhào bột & chuẩn bị topping pizza', 'F&B_KITCHEN', 
TRUNC(SYSDATE) + 1 + 17/24, TRUNC(SYSDATE) + 1 + 22/24, 1, 45000, 225000, 'OPEN',
'Hỗ trợ sơ chế nguyên liệu phô mai, rau củ và phụ nướng bánh lò củi. Môi trường bếp chuyên nghiệp, vệ sinh chuẩn Nhật Bản.',
FUNC_GENERATE_DUMMY_VECTOR(384, 204), FUNC_GENERATE_DUMMY_VECTOR(512, 204));

-- Ca 5: Phở 24 - Thu ngân & order ca trưa
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (4, 'Thu ngân thu tiền và điều phối món ca trưa', 'F&B_FAST_FOOD', 
TRUNC(SYSDATE) + 1 + 10.5/24, TRUNC(SYSDATE) + 1 + 14.5/24, 1, 36000, 144000, 'OPEN',
'Đứng quầy thu ngân nhận order khách văn phòng giờ cao điểm, in hóa đơn và bàn giao món cho khách. Bao ăn trưa 1 phần phở đặc biệt.',
FUNC_GENERATE_DUMMY_VECTOR(384, 205), FUNC_GENERATE_DUMMY_VECTOR(512, 205));

-- Ca 6: Phở 24 - Phục vụ bưng bê ca tối
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (4, 'Chạy bàn & tiếp thực ca tối', 'F&B_FAST_FOOD', 
TRUNC(SYSDATE) + 2 + 17.5/24, TRUNC(SYSDATE) + 2 + 21.5/24, 2, 34000, 272000, 'OPEN',
'Tiếp thực, bưng tô phở nóng và dọn dẹp bàn ăn nhanh nhẹn. Yêu cầu cẩn thận, sạch sẽ, lễ phép.',
FUNC_GENERATE_DUMMY_VECTOR(384, 206), FUNC_GENERATE_DUMMY_VECTOR(512, 206));

-- Ca 7: Phúc Long - Pha chế trà sữa ca chiều
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (5, 'Pha chế trà đào & trà sữa Phúc Long', 'F&B_CAFE', 
TRUNC(SYSDATE) + 1 + 13/24, TRUNC(SYSDATE) + 1 + 18/24, 2, 37000, 370000, 'OPEN',
'Pha chế các dòng trà ô long, trà sen và đóng gói ly mang đi cho khách đặt qua Grab/ShopeeFood. Yêu cầu nhanh nhẹn, nhớ công thức nhanh.',
FUNC_GENERATE_DUMMY_VECTOR(384, 207), FUNC_GENERATE_DUMMY_VECTOR(512, 207));

-- Ca 8: Phúc Long - Phục vụ quầy ca tối
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (5, 'Nhân viên quầy & phát loa nhận món ca tối', 'F&B_CAFE', 
TRUNC(SYSDATE) + 2 + 18/24, TRUNC(SYSDATE) + 2 + 22.5/24, 2, 36000, 324000, 'OPEN',
'Phát thẻ rung, mời khách nhận món, kiểm tra vệ sinh sàn nhà và khu vực lấy ống hút khăn giấy. Quán đông khách, không khí sôi động.',
FUNC_GENERATE_DUMMY_VECTOR(384, 208), FUNC_GENERATE_DUMMY_VECTOR(512, 208));

-- Ca 9: The Coffee House - Ca gãy hỗ trợ hội thảo
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (2, 'Setup bàn tiệc teabreak sự kiện Mini Talk', 'EVENT', 
TRUNC(SYSDATE) + 2 + 8/24, TRUNC(SYSDATE) + 2 + 12/24, 2, 42000, 336000, 'OPEN',
'Sắp xếp bàn ghế, bày biện bánh ngọt và bình cà phê phục vụ buổi giao lưu khởi nghiệp tầng 2. Cần các bạn giao tiếp tốt, vui vẻ.',
FUNC_GENERATE_DUMMY_VECTOR(384, 209), FUNC_GENERATE_DUMMY_VECTOR(512, 209));

-- Ca 10: Pizza 4P's - Tiếp đón khách cuối tuần
INSERT INTO JOB_SHIFTS (CLIENT_ID, TITLE, CATEGORY, START_TIME, END_TIME, SLOTS_REQUIRED, HOURLY_RATE, TOTAL_ESCROW_AMOUNT, STATUS, DESCRIPTION_TEXT, DESC_VECTOR, IMG_VECTOR)
VALUES (3, 'Hostess tiếp đón và hướng dẫn khách vào bàn', 'F&B_RESTAURANT', 
TRUNC(SYSDATE) + 2 + 17/24, TRUNC(SYSDATE) + 2 + 21/24, 1, 55000, 220000, 'OPEN',
'Đón khách tại cửa, kiểm tra danh sách đặt bàn trên iPad và dẫn khách vào bàn ăn. Yêu cầu tiếng Anh tốt, ngoại hình ưa nhìn.',
FUNC_GENERATE_DUMMY_VECTOR(384, 210), FUNC_GENERATE_DUMMY_VECTOR(512, 210));

-- ============================================================================
-- PHẦN 6: SEED MỘT SỐ ĐƠN NHẬN CA VÀ ĐÁNH GIÁ MẪU
-- (Tạo dữ liệu phong phú để các View và phân tích Window Functions hiển thị đẹp)
-- ============================================================================

-- Lê Thị Mai (Worker 2) nhận và hoàn thành Ca 1
INSERT INTO SHIFT_APPLICATIONS (SHIFT_ID, WORKER_ID, STATUS, CHECK_IN_TIME, CHECK_OUT_TIME, ACTUAL_HOURS, PAYOUT_AMOUNT, PLATFORM_FEE, NOTES)
VALUES (1, 2, 'COMPLETED', TRUNC(SYSDATE) - 2 + 7/24, TRUNC(SYSDATE) - 2 + 12/24, 5.0, 171000, 19000, 'Làm việc rất chăm chỉ, pha chế đúng định lượng');

-- Trần Minh Khôi (Worker 3) nhận và hoàn thành Ca 3
INSERT INTO SHIFT_APPLICATIONS (SHIFT_ID, WORKER_ID, STATUS, CHECK_IN_TIME, CHECK_OUT_TIME, ACTUAL_HOURS, PAYOUT_AMOUNT, PLATFORM_FEE, NOTES)
VALUES (3, 3, 'COMPLETED', TRUNC(SYSDATE) - 1 + 11/24, TRUNC(SYSDATE) - 1 + 15/24, 4.0, 172800, 19200, 'Tác phong Omotenashi xuất sắc');

-- Vũ Hoàng Yến (Worker 5) nhận Ca 10
INSERT INTO SHIFT_APPLICATIONS (SHIFT_ID, WORKER_ID, STATUS, NOTES)
VALUES (10, 5, 'ACCEPTED', 'Đã xác nhận ca làm');

-- Giao dịch ví tương ứng
INSERT INTO ESCROW_TRANSACTIONS (SHIFT_ID, WORKER_ID, TARGET_TYPE, TXN_TYPE, AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION)
VALUES (1, 2, 'WORKER', 'PAYOUT', 171000, 509000, 680000, 'Giải ngân lương hoàn thành ca #1');

INSERT INTO ESCROW_TRANSACTIONS (SHIFT_ID, TARGET_TYPE, TXN_TYPE, AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION)
VALUES (1, 'PLATFORM', 'FEE', 19000, 0, 0, 'Phí sàn 10% ca #1');

INSERT INTO ESCROW_TRANSACTIONS (SHIFT_ID, WORKER_ID, TARGET_TYPE, TXN_TYPE, AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION)
VALUES (3, 3, 'WORKER', 'PAYOUT', 172800, 277200, 450000, 'Giải ngân lương hoàn thành ca #3');

INSERT INTO ESCROW_TRANSACTIONS (SHIFT_ID, TARGET_TYPE, TXN_TYPE, AMOUNT, BALANCE_BEFORE, BALANCE_AFTER, DESCRIPTION)
VALUES (3, 'PLATFORM', 'FEE', 19200, 0, 0, 'Phí sàn 10% ca #3');

-- Đánh giá 2 chiều
INSERT INTO REVIEWS (SHIFT_ID, CLIENT_ID, WORKER_ID, REVIEW_DIRECTION, RATING, COMMENT_TEXT)
VALUES (1, 2, 2, 'CLIENT_TO_WORKER', 5, 'Bạn Mai rất lễ phép, pha chế nhanh và chủ động dọn quầy sạch sẽ.');

INSERT INTO REVIEWS (SHIFT_ID, CLIENT_ID, WORKER_ID, REVIEW_DIRECTION, RATING, COMMENT_TEXT)
VALUES (1, 2, 2, 'WORKER_TO_CLIENT', 5, 'Anh quản lý thân thiện, hướng dẫn chu đáo, thanh toán đúng giờ.');

INSERT INTO REVIEWS (SHIFT_ID, CLIENT_ID, WORKER_ID, REVIEW_DIRECTION, RATING, COMMENT_TEXT)
VALUES (3, 3, 3, 'CLIENT_TO_WORKER', 5, 'Khôi giao tiếp tiếng Anh tốt, phục vụ khách nước ngoài rất tự tin.');

COMMIT;
/
