--Tạo NHAN_VIEN_NOI_BO
CREATE TABLE NHAN_VIEN_NOI_BO (
    MA_NV NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    HO_TEN VARCHAR2(100) NOT NULL,

    EMAIL VARCHAR2(100) UNIQUE NOT NULL,

    SO_DIEN_THOAI VARCHAR2(15) UNIQUE NOT NULL,

    VAI_TRO VARCHAR2(30) DEFAULT 'OPERATOR' NOT NULL,

    TRANG_THAI VARCHAR2(20) DEFAULT 'ACTIVE' NOT NULL,

    NGAY_TAO DATE DEFAULT SYSDATE NOT NULL,

    CONSTRAINT CHK_NV_VAITRO
        CHECK (VAI_TRO IN (
            'ADMIN',
            'OPERATOR',
            'DISPUTE_OFFICER',
            'ACCOUNTANT'
        )),

    CONSTRAINT CHK_NV_TRANGTHAI
        CHECK (TRANG_THAI IN ('ACTIVE', 'INACTIVE'))
);

--Tạo DOANH_NGHIEP
CREATE TABLE DOANH_NGHIEP (
    MA_DN NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    TEN_DOANH_NGHIEP VARCHAR2(150) NOT NULL,

    NGUOI_DAI_DIEN VARCHAR2(100) NOT NULL,

    SO_DIEN_THOAI VARCHAR2(15) UNIQUE NOT NULL,

    EMAIL VARCHAR2(100) UNIQUE NOT NULL,

    DIA_CHI VARCHAR2(255) NOT NULL,

    VI_DO NUMBER(10, 6) NOT NULL,

    KINH_DO NUMBER(10, 6) NOT NULL,

    SO_DU_VI NUMBER(15, 2) DEFAULT 0 NOT NULL,

    DIEM_TIN_NHIEM NUMBER(3, 1) DEFAULT 5.0 NOT NULL,

    TRANG_THAI_XAC_THUC VARCHAR2(20)
        DEFAULT 'PENDING' NOT NULL,

    NGAY_TAO DATE DEFAULT SYSDATE NOT NULL,

    CONSTRAINT CHK_DN_SODU
        CHECK (SO_DU_VI >= 0),

    CONSTRAINT CHK_DN_DIEMTINNHIEM
        CHECK (DIEM_TIN_NHIEM BETWEEN 0 AND 5.0),

    CONSTRAINT CHK_DN_TRANGTHAI
        CHECK (TRANG_THAI_XAC_THUC IN (
            'PENDING',
            'VERIFIED',
            'BANNED'
        ))
);

SELECT TABLE_NAME
FROM USER_TABLES
WHERE TABLE_NAME IN ('NHAN_VIEN_NOI_BO', 'DOANH_NGHIEP')
ORDER BY TABLE_NAME;

--Tạo bảng UNG_VIEN
CREATE TABLE UNG_VIEN (
    MA_UV NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    HO_TEN VARCHAR2(100) NOT NULL,

    SO_CCCD VARCHAR2(20) UNIQUE NOT NULL,

    SO_DIEN_THOAI VARCHAR2(15) UNIQUE NOT NULL,

    EMAIL VARCHAR2(100) UNIQUE NOT NULL,

    NGAY_SINH DATE NOT NULL,

    SO_DU_VI NUMBER(15, 2) DEFAULT 0 NOT NULL,

    DIEM_TIN_NHIEM NUMBER(3, 1) DEFAULT 5.0 NOT NULL,

    SO_LAN_NO_SHOW NUMBER(3) DEFAULT 0 NOT NULL,

    TRANG_THAI_KYC VARCHAR2(20)
        DEFAULT 'PENDING' NOT NULL,

    NGAY_TAO DATE DEFAULT SYSDATE NOT NULL,

    CONSTRAINT CHK_UV_SODU
        CHECK (SO_DU_VI >= 0),

    CONSTRAINT CHK_UV_DIEMTINNHIEM
        CHECK (DIEM_TIN_NHIEM BETWEEN 0 AND 5.0),

    CONSTRAINT CHK_UV_KYC
        CHECK (TRANG_THAI_KYC IN (
            'PENDING',
            'VERIFIED',
            'REJECTED',
            'SUSPENDED'
        ))
);
--Tạo bảng KY_NANG
CREATE TABLE KY_NANG (
    MA_KN NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    TEN_KY_NANG VARCHAR2(50) UNIQUE NOT NULL,

    MO_TA VARCHAR2(255)
);

--Tạo UNG_VIEN_KY_NANG
CREATE TABLE UNG_VIEN_KY_NANG (
    MA_UV NUMBER NOT NULL,

    MA_KN NUMBER NOT NULL,

    DA_KIEM_DINH CHAR(1) DEFAULT 'N' NOT NULL,

    PRIMARY KEY (MA_UV, MA_KN),

    CONSTRAINT FK_UVKN_UV
        FOREIGN KEY (MA_UV)
        REFERENCES UNG_VIEN(MA_UV)
        ON DELETE CASCADE,

    CONSTRAINT FK_UVKN_KN
        FOREIGN KEY (MA_KN)
        REFERENCES KY_NANG(MA_KN)
        ON DELETE CASCADE,

    CONSTRAINT CHK_UVKN_KIEMDINH
        CHECK (DA_KIEM_DINH IN ('Y', 'N'))
);

SELECT TABLE_NAME
FROM USER_TABLES
WHERE TABLE_NAME IN (
    'NHAN_VIEN_NOI_BO',
    'DOANH_NGHIEP',
    'UNG_VIEN',
    'KY_NANG',
    'UNG_VIEN_KY_NANG'
)
ORDER BY TABLE_NAME;

--Tạo CA_LAM_VIEC
CREATE TABLE CA_LAM_VIEC (
    MA_CA NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,

    MA_DN NUMBER NOT NULL,

    TIEU_DE VARCHAR2(200) NOT NULL,

    NGANH_NGHE VARCHAR2(50) NOT NULL,

    THOI_GIAN_BAT_DAU DATE NOT NULL,

    THOI_GIAN_KET_THUC DATE NOT NULL,

    SO_LUONG_CAN_TUYEN NUMBER(3) DEFAULT 1 NOT NULL,

    MUC_LUONG_GIO NUMBER(12, 2) NOT NULL,

    TONG_TIEN_COC NUMBER(15, 2) NOT NULL,

    TRANG_THAI_CA VARCHAR2(20)
        DEFAULT 'OPEN' NOT NULL,

    NGAY_DANG DATE DEFAULT SYSDATE NOT NULL,

    CONSTRAINT FK_CALAM_DN
        FOREIGN KEY (MA_DN)
        REFERENCES DOANH_NGHIEP(MA_DN),

    CONSTRAINT CHK_CALAM_TIME
        CHECK (THOI_GIAN_KET_THUC > THOI_GIAN_BAT_DAU),

    CONSTRAINT CHK_CALAM_LUONG
        CHECK (MUC_LUONG_GIO > 0),

    CONSTRAINT CHK_CALAM_SL
        CHECK (SO_LUONG_CAN_TUYEN > 0),

    CONSTRAINT CHK_CALAM_TRANGTHAI
        CHECK (TRANG_THAI_CA IN (
            'OPEN',
            'MATCHED',
            'IN_PROGRESS',
            'COMPLETED',
            'CANCELLED'
        ))
);

SELECT TABLE_NAME
FROM USER_TABLES
WHERE TABLE_NAME = 'CA_LAM_VIEC';

--tạo bảng DANG_KY_CA
CREATE TABLE DANG_KY_CA (
    MA_DANG_KY NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    MA_CA NUMBER NOT NULL,
    MA_UV NUMBER NOT NULL,
    THOI_GIAN_DANG_KY DATE DEFAULT SYSDATE NOT NULL,
    TRANG_THAI VARCHAR2(25) DEFAULT 'ACCEPTED' NOT NULL,
    THOI_GIAN_CHECK_IN DATE,
    THOI_GIAN_CHECK_OUT DATE,
    TIEN_CONG_THUC_NHAN NUMBER(15, 2) DEFAULT 0 NOT NULL,
    PHI_SAN_KHAU_TRU NUMBER(15, 2) DEFAULT 0 NOT NULL,
    GHI_CHU VARCHAR2(255),

    CONSTRAINT FK_DK_CA
        FOREIGN KEY (MA_CA)
        REFERENCES CA_LAM_VIEC(MA_CA),

    CONSTRAINT FK_DK_UV
        FOREIGN KEY (MA_UV)
        REFERENCES UNG_VIEN(MA_UV),

    CONSTRAINT UQ_CA_UV
        UNIQUE (MA_CA, MA_UV),

    CONSTRAINT CHK_DK_TRANGTHAI
        CHECK (TRANG_THAI IN (
            'ACCEPTED',
            'CHECKED_IN',
            'COMPLETED',
            'NO_SHOW',
            'CANCELLED'
        ))
);

--CREATE TABLE DANG_KY_CA (
    MA_DANG_KY NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    MA_CA NUMBER NOT NULL,
    MA_UV NUMBER NOT NULL,
    THOI_GIAN_DANG_KY DATE DEFAULT SYSDATE NOT NULL,
    TRANG_THAI VARCHAR2(25) DEFAULT 'ACCEPTED' NOT NULL,
    THOI_GIAN_CHECK_IN DATE,
    THOI_GIAN_CHECK_OUT DATE,
    TIEN_CONG_THUC_NHAN NUMBER(15, 2) DEFAULT 0 NOT NULL,
    PHI_SAN_KHAU_TRU NUMBER(15, 2) DEFAULT 0 NOT NULL,
    GHI_CHU VARCHAR2(255),

    CONSTRAINT FK_DK_CA
        FOREIGN KEY (MA_CA)
        REFERENCES CA_LAM_VIEC(MA_CA),

    CONSTRAINT FK_DK_UV
        FOREIGN KEY (MA_UV)
        REFERENCES UNG_VIEN(MA_UV),

    CONSTRAINT UQ_CA_UV
        UNIQUE (MA_CA, MA_UV),

    CONSTRAINT CHK_DK_TRANGTHAI
        CHECK (TRANG_THAI IN (
            'ACCEPTED',
            'CHECKED_IN',
            'COMPLETED',
            'NO_SHOW',
            'CANCELLED'
        ))
);
--Tạo GIAO_DICH_VI 
CREATE TABLE GIAO_DICH_VI (
    MA_GIAO_DICH NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    MA_CA NUMBER,
    LOAI_CHU_VI VARCHAR2(10) NOT NULL,
    MA_CHU_VI NUMBER NOT NULL,
    LOAI_GIAO_DICH VARCHAR2(30) NOT NULL,
    SO_TIEN NUMBER(15, 2) NOT NULL,
    SO_DU_TRUOC NUMBER(15, 2) NOT NULL,
    SO_DU_SAU NUMBER(15, 2) NOT NULL,
    NOI_DUNG VARCHAR2(255) NOT NULL,
    THOI_GIAN_GIAO_DICH DATE DEFAULT SYSDATE NOT NULL,

    CONSTRAINT FK_GD_CA
        FOREIGN KEY (MA_CA)
        REFERENCES CA_LAM_VIEC(MA_CA),

    CONSTRAINT CHK_GD_CHUVI
        CHECK (LOAI_CHU_VI IN ('DN','UV','SAN'))
);

SELECT TABLE_NAME
FROM USER_TABLES
WHERE TABLE_NAME = 'GIAO_DICH_VI';

--SELECT TABLE_NAME
FROM USER_TABLES
WHERE TABLE_NAME = 'GIAO_DICH_VI';
--SELECT TABLE_NAME
FROM USER_TABLES
WHERE TABLE_NAME = 'GIAO_DICH_VI';

--Tạo bảng DANH_GIA
CREATE TABLE DANH_GIA (
    MA_DANH_GIA NUMBER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    MA_CA NUMBER NOT NULL,
    NGUOI_DANH_GIA VARCHAR2(10) NOT NULL,
    MA_NGUOI_GUI NUMBER NOT NULL,
    MA_NGUOI_NHAN NUMBER NOT NULL,
    SO_SAO NUMBER(1) NOT NULL,
    NHAN_XET VARCHAR2(500),
    NGAY_DANH_GIA DATE DEFAULT SYSDATE NOT NULL,

    CONSTRAINT FK_DG_CA
        FOREIGN KEY (MA_CA)
        REFERENCES CA_LAM_VIEC(MA_CA),

    CONSTRAINT CHK_DG_LOAI
        CHECK (NGUOI_DANH_GIA IN ('DN_CHAM_UV','UV_CHAM_DN')),

    CONSTRAINT CHK_DG_SAO
        CHECK (SO_SAO BETWEEN 1 AND 5)
);


SELECT TABLE_NAME
FROM USER_TABLES
ORDER BY TABLE_NAME;

SELECT TABLE_NAME, COLUMN_NAME, DATA_TYPE
FROM USER_TAB_COLUMNS
ORDER BY TABLE_NAME, COLUMN_ID;


--Tạo package 1, PKG_NHAN_SU_HE_THONG
CREATE OR REPLACE PACKAGE PKG_NHAN_SU_HE_THONG AS

    -- 1. Thêm mới nhân viên nội bộ hệ thống
    PROCEDURE SP_THEM_NHAN_VIEN_NOI_BO (
        p_ho_ten IN VARCHAR2,
        p_email IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_vai_tro IN VARCHAR2,
        p_ma_nv OUT NUMBER
    );

    -- 2. Đăng ký hồ sơ ứng viên tìm việc
    PROCEDURE SP_DANG_KY_UNG_VIEN (
        p_ho_ten IN VARCHAR2,
        p_cccd IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_email IN VARCHAR2,
        p_ngay_sinh IN DATE,
        p_ma_uv OUT NUMBER
    );

    -- 3. Đăng ký thông tin doanh nghiệp / cửa hàng tuyển dụng
    PROCEDURE SP_DANG_KY_DOANH_NGHIEP (
        p_ten_dn IN VARCHAR2,
        p_nguoi_dd IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_email IN VARCHAR2,
        p_dia_chi IN VARCHAR2,
        p_vi_do IN NUMBER,
        p_kinh_do IN NUMBER,
        p_ma_dn OUT NUMBER
    );

    -- 4. Phê duyệt định danh (KYC) cho ứng viên hoặc doanh nghiệp
    PROCEDURE SP_PHE_DUYET_KYC (
        p_loai_doi_tuong IN VARCHAR2,
        p_id IN NUMBER,
        p_trang_thai IN VARCHAR2,
        p_nguoi_duyet IN NUMBER
    );

    -- 5. Gán kỹ năng cho ứng viên
    PROCEDURE SP_GAN_KY_NANG_UNG_VIEN (
        p_ma_uv IN NUMBER,
        p_ma_kn IN NUMBER,
        p_da_kiem_dinh IN CHAR DEFAULT 'Y'
    );

END PKG_NHAN_SU_HE_THONG;
/

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PKG_NHAN_SU_HE_THONG';

--Tạo package body PKG_NHAN_SU_HE_THONG

CREATE OR REPLACE PACKAGE BODY PKG_NHAN_SU_HE_THONG AS

    -- 1. Thêm nhân viên nội bộ
    PROCEDURE SP_THEM_NHAN_VIEN_NOI_BO (
        p_ho_ten IN VARCHAR2,
        p_email IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_vai_tro IN VARCHAR2,
        p_ma_nv OUT NUMBER
    ) IS
    BEGIN

        INSERT INTO NHAN_VIEN_NOI_BO (
            HO_TEN,
            EMAIL,
            SO_DIEN_THOAI,
            VAI_TRO
        )
        VALUES (
            p_ho_ten,
            p_email,
            p_sdt,
            p_vai_tro
        )
        RETURNING MA_NV INTO p_ma_nv;

        COMMIT;

    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(
                -20001,
                'Lỗi tạo nhân viên nội bộ: ' || SQLERRM
            );
    END SP_THEM_NHAN_VIEN_NOI_BO;


    -- 2. Đăng ký ứng viên
    PROCEDURE SP_DANG_KY_UNG_VIEN (
        p_ho_ten IN VARCHAR2,
        p_cccd IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_email IN VARCHAR2,
        p_ngay_sinh IN DATE,
        p_ma_uv OUT NUMBER
    ) IS
    BEGIN

        INSERT INTO UNG_VIEN (
            HO_TEN,
            SO_CCCD,
            SO_DIEN_THOAI,
            EMAIL,
            NGAY_SINH
        )
        VALUES (
            p_ho_ten,
            p_cccd,
            p_sdt,
            p_email,
            p_ngay_sinh
        )
        RETURNING MA_UV INTO p_ma_uv;

        COMMIT;

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(
                -20002,
                'CCCD, SĐT hoặc Email của ứng viên đã tồn tại!'
            );

        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(
                -20003,
                'Lỗi đăng ký ứng viên: ' || SQLERRM
            );
    END SP_DANG_KY_UNG_VIEN;


    -- 3. Đăng ký doanh nghiệp
    PROCEDURE SP_DANG_KY_DOANH_NGHIEP (
        p_ten_dn IN VARCHAR2,
        p_nguoi_dd IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_email IN VARCHAR2,
        p_dia_chi IN VARCHAR2,
        p_vi_do IN NUMBER,
        p_kinh_do IN NUMBER,
        p_ma_dn OUT NUMBER
    ) IS
    BEGIN

        INSERT INTO DOANH_NGHIEP (
            TEN_DOANH_NGHIEP,
            NGUOI_DAI_DIEN,
            SO_DIEN_THOAI,
            EMAIL,
            DIA_CHI,
            VI_DO,
            KINH_DO
        )
        VALUES (
            p_ten_dn,
            p_nguoi_dd,
            p_sdt,
            p_email,
            p_dia_chi,
            p_vi_do,
            p_kinh_do
        )
        RETURNING MA_DN INTO p_ma_dn;

        COMMIT;

    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(
                -20004,
                'SĐT hoặc Email doanh nghiệp đã tồn tại!'
            );

        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(
                -20005,
                'Lỗi đăng ký doanh nghiệp: ' || SQLERRM
            );
    END SP_DANG_KY_DOANH_NGHIEP;


    -- 4. Phê duyệt KYC
    PROCEDURE SP_PHE_DUYET_KYC (
        p_loai_doi_tuong IN VARCHAR2,
        p_id IN NUMBER,
        p_trang_thai IN VARCHAR2,
        p_nguoi_duyet IN NUMBER
    ) IS
        v_role VARCHAR2(30);
    BEGIN

        -- Kiểm tra quyền của người duyệt
        SELECT VAI_TRO
        INTO v_role
        FROM NHAN_VIEN_NOI_BO
        WHERE MA_NV = p_nguoi_duyet;

        IF v_role NOT IN ('ADMIN', 'OPERATOR') THEN
            RAISE_APPLICATION_ERROR(
                -20006,
                'Nhân viên không có quyền phê duyệt hồ sơ KYC!'
            );
        END IF;


        -- Phê duyệt ứng viên
        IF p_loai_doi_tuong = 'UV' THEN

            UPDATE UNG_VIEN
            SET TRANG_THAI_KYC = p_trang_thai
            WHERE MA_UV = p_id;


        -- Phê duyệt doanh nghiệp
        ELSIF p_loai_doi_tuong = 'DN' THEN

            UPDATE DOANH_NGHIEP
            SET TRANG_THAI_XAC_THUC = p_trang_thai
            WHERE MA_DN = p_id;


        ELSE

            RAISE_APPLICATION_ERROR(
                -20007,
                'Loại đối tượng không hợp lệ (Chỉ nhận UV hoặc DN)'
            );

        END IF;

        COMMIT;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(
                -20008,
                'Không tìm thấy thông tin nhân viên hoặc hồ sơ!'
            );

        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(
                -20009,
                'Lỗi phê duyệt: ' || SQLERRM
            );
    END SP_PHE_DUYET_KYC;


    -- 5. Gán kỹ năng cho ứng viên
    PROCEDURE SP_GAN_KY_NANG_UNG_VIEN (
        p_ma_uv IN NUMBER,
        p_ma_kn IN NUMBER,
        p_da_kiem_dinh IN CHAR DEFAULT 'Y'
    ) IS
    BEGIN

        MERGE INTO UNG_VIEN_KY_NANG tgt

        USING (
            SELECT
                p_ma_uv AS uv,
                p_ma_kn AS kn
            FROM DUAL
        ) src

        ON (
            tgt.MA_UV = src.uv
            AND tgt.MA_KN = src.kn
        )

        WHEN MATCHED THEN
            UPDATE SET
                tgt.DA_KIEM_DINH = p_da_kiem_dinh

        WHEN NOT MATCHED THEN
            INSERT (
                MA_UV,
                MA_KN,
                DA_KIEM_DINH
            )
            VALUES (
                p_ma_uv,
                p_ma_kn,
                p_da_kiem_dinh
            );

        COMMIT;

    END SP_GAN_KY_NANG_UNG_VIEN;

END PKG_NHAN_SU_HE_THONG;
/

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PKG_NHAN_SU_HE_THONG';

--Tạo PACKAGE PKG_HOAT_DONG_KINH_DOANH
CREATE OR REPLACE PACKAGE PKG_HOAT_DONG_KINH_DOANH AS

    -- 1. Nạp tiền vào ví điện tử
    PROCEDURE SP_NAP_TIEN_VI (
        p_loai_chu_vi IN VARCHAR2,
        p_ma_chu_vi IN NUMBER,
        p_so_tien IN NUMBER
    );

    -- 2. Doanh nghiệp đăng ca và ký quỹ tiền lương
    PROCEDURE SP_DANG_CA_LAM_VIEC (
        p_ma_dn IN NUMBER,
        p_tieu_de IN VARCHAR2,
        p_nganh_nghe IN VARCHAR2,
        p_bat_dau IN DATE,
        p_ket_thuc IN DATE,
        p_so_luong IN NUMBER,
        p_luong_gio IN NUMBER,
        p_ma_ca OUT NUMBER
    );

    -- 3. Kiểm tra ứng viên có bị trùng lịch
    FUNCTION FN_KIEM_TRA_TRUNG_LICH (
        p_ma_uv IN NUMBER,
        p_bat_dau IN DATE,
        p_ket_thuc IN DATE
    ) RETURN NUMBER;

    -- 4. Ứng tuyển ca
    PROCEDURE SP_UNG_TUYEN_CA (
        p_ma_ca IN NUMBER,
        p_ma_uv IN NUMBER,
        p_ma_dang_ky OUT NUMBER
    );

    -- 5. Check-in GPS
    PROCEDURE SP_CHECK_IN (
        p_ma_dang_ky IN NUMBER,
        p_vi_do_thuc_te IN NUMBER,
        p_kinh_do_thuc_te IN NUMBER
    );

    -- 6. Xác nhận hoàn thành ca và thanh toán
    PROCEDURE SP_XAC_NHAN_HOAN_THANH_CA (
        p_ma_dang_ky IN NUMBER,
        p_phan_tram_phi_san IN NUMBER DEFAULT 10
    );

    -- 7. Xử lý ứng viên không đến nhận ca
    PROCEDURE SP_XU_LY_SU_CO_BUNG_CA (
        p_ma_dang_ky IN NUMBER
    );

END PKG_HOAT_DONG_KINH_DOANH;
/

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PKG_HOAT_DONG_KINH_DOANH';

CREATE OR REPLACE PACKAGE BODY PKG_NHAN_SU_HE_THONG AS
    PROCEDURE SP_THEM_NHAN_VIEN_NOI_BO (
        p_ho_ten IN VARCHAR2,
        p_email IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_vai_tro IN VARCHAR2,
        p_ma_nv OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO NHAN_VIEN_NOI_BO (HO_TEN, EMAIL, SO_DIEN_THOAI, VAI_TRO)
        VALUES (p_ho_ten, p_email, p_sdt, p_vai_tro)
        RETURNING MA_NV INTO p_ma_nv;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20001, 'Lỗi tạo nhân viên nội bộ: ' || SQLERRM);
    END SP_THEM_NHAN_VIEN_NOI_BO;
    PROCEDURE SP_DANG_KY_UNG_VIEN (
        p_ho_ten IN VARCHAR2,
        p_cccd IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_email IN VARCHAR2,
        p_ngay_sinh IN DATE,
        p_ma_uv OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO UNG_VIEN (HO_TEN, SO_CCCD, SO_DIEN_THOAI, EMAIL, NGAY_SINH)
        VALUES (p_ho_ten, p_cccd, p_sdt, p_email, p_ngay_sinh)
        RETURNING MA_UV INTO p_ma_uv;
        COMMIT;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20002, 'CCCD, SĐT hoặc Email của ứng viên đã tồn tại!');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20003, 'Lỗi đăng ký ứng viên: ' || SQLERRM);
    END SP_DANG_KY_UNG_VIEN;
    PROCEDURE SP_DANG_KY_DOANH_NGHIEP (
        p_ten_dn IN VARCHAR2,
        p_nguoi_dd IN VARCHAR2,
        p_sdt IN VARCHAR2,
        p_email IN VARCHAR2,
        p_dia_chi IN VARCHAR2,
        p_vi_do IN NUMBER,
        p_kinh_do IN NUMBER,
        p_ma_dn OUT NUMBER
    ) IS
    BEGIN
        INSERT INTO DOANH_NGHIEP (TEN_DOANH_NGHIEP, NGUOI_DAI_DIEN, SO_DIEN_THOAI, EMAIL, DIA_CHI, VI_DO, KINH_DO)
        VALUES (p_ten_dn, p_nguoi_dd, p_sdt, p_email, p_dia_chi, p_vi_do, p_kinh_do)
        RETURNING MA_DN INTO p_ma_dn;
        COMMIT;
    EXCEPTION
        WHEN DUP_VAL_ON_INDEX THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20004, 'SĐT hoặc Email doanh nghiệp đã tồn tại!');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20005, 'Lỗi đăng ký doanh nghiệp: ' || SQLERRM);
    END SP_DANG_KY_DOANH_NGHIEP;
    PROCEDURE SP_PHE_DUYET_KYC (
        p_loai_doi_tuong IN VARCHAR2,
        p_id IN NUMBER,
        p_trang_thai IN VARCHAR2,
        p_nguoi_duyet IN NUMBER
    ) IS
        v_role VARCHAR2(30);
    BEGIN
        -- Kiểm tra quyền của người duyệt
        SELECT VAI_TRO INTO v_role FROM NHAN_VIEN_NOI_BO WHERE MA_NV = p_nguoi_duyet;
        IF v_role NOT IN ('ADMIN', 'OPERATOR') THEN
            RAISE_APPLICATION_ERROR(-20006, 'Nhân viên không có quyền phê duyệt hồ sơ KYC!');
        END IF;
        IF p_loai_doi_tuong = 'UV' THEN
            UPDATE UNG_VIEN 
            SET TRANG_THAI_KYC = p_trang_thai 
            WHERE MA_UV = p_id;
        ELSIF p_loai_doi_tuong = 'DN' THEN
            UPDATE DOANH_NGHIEP 
            SET TRANG_THAI_XAC_THUC = p_trang_thai 
            WHERE MA_DN = p_id;
        ELSE
            RAISE_APPLICATION_ERROR(-20007, 'Loại đối tượng không hợp lệ (Chỉ nhận UV hoặc DN)');
        END IF;
        COMMIT;
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            RAISE_APPLICATION_ERROR(-20008, 'Không tìm thấy thông tin nhân viên hoặc hồ sơ!');
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20009, 'Lỗi phê duyệt: ' || SQLERRM);
    END SP_PHE_DUYET_KYC;
    PROCEDURE SP_GAN_KY_NANG_UNG_VIEN (
        p_ma_uv IN NUMBER,
        p_ma_kn IN NUMBER,
        p_da_kiem_dinh IN CHAR DEFAULT 'Y'
    ) IS
    BEGIN
        MERGE INTO UNG_VIEN_KY_NANG tgt
        USING (SELECT p_ma_uv AS uv, p_ma_kn AS kn FROM DUAL) src
        ON (tgt.MA_UV = src.uv AND tgt.MA_KN = src.kn)
        WHEN MATCHED THEN
            UPDATE SET tgt.DA_KIEM_DINH = p_da_kiem_dinh
        WHEN NOT MATCHED THEN
            INSERT (MA_UV, MA_KN, DA_KIEM_DINH)
            VALUES (p_ma_uv, p_ma_kn, p_da_kiem_dinh);
        COMMIT;
    END SP_GAN_KY_NANG_UNG_VIEN;
END PKG_NHAN_SU_HE_THONG;
/

--Package 2
CREATE OR REPLACE PACKAGE PKG_HOAT_DONG_KINH_DOANH AS
    -- Nạp tiền vào ví điện tử
    PROCEDURE SP_NAP_TIEN_VI (
        p_loai_chu_vi IN VARCHAR2, -- 'DN' hoặc 'UV'
        p_ma_chu_vi IN NUMBER,
        p_so_tien IN NUMBER
    );
    -- Doanh nghiệp đăng ca làm việc và tự động ký quỹ tạm giữ tiền lương (Escrow Lock)
    PROCEDURE SP_DANG_CA_LAM_VIEC (
        p_ma_dn IN NUMBER,
        p_tieu_de IN VARCHAR2,
        p_nganh_nghe IN VARCHAR2,
        p_bat_dau IN DATE,
        p_ket_thuc IN DATE,
        p_so_luong IN NUMBER,
        p_luong_gio IN NUMBER,
        p_ma_ca OUT NUMBER
    );
    -- Hàm kiểm tra trùng lịch (Overlap Check) của ứng viên
    FUNCTION FN_KIEM_TRA_TRUNG_LICH (
        p_ma_uv IN NUMBER,
        p_bat_dau IN DATE,
        p_ket_thuc IN DATE
    ) RETURN BOOLEAN;
    -- Ứng viên đăng ký nhận ca (Ứng tuyển & Tự động duyệt nếu hợp lệ)
    PROCEDURE SP_UNG_TUYEN_CA (
        p_ma_ca IN NUMBER,
        p_ma_uv IN NUMBER,
        p_ma_dang_ky OUT NUMBER
    );
    -- Điểm danh Check-in GPS thực địa
    PROCEDURE SP_CHECK_IN (
        p_ma_dang_ky IN NUMBER,
        p_vi_do_thuc_te IN NUMBER,
        p_kinh_do_thuc_te IN NUMBER
    );
    -- Hoàn thành ca làm việc, giải ngân tức thì từ Escrow và trích hoa hồng sàn
    PROCEDURE SP_XAC_NHAN_HOAN_THANH_CA (
        p_ma_dang_ky IN NUMBER,
        p_phan_tram_phi_san IN NUMBER DEFAULT 10 -- Mặc định sàn thu 10% phí kết nối
    );
    -- Xử lý sự cố bùng ca (No-show)
    PROCEDURE SP_XU_LY_SU_CO_BUNG_CA (
        p_ma_dang_ky IN NUMBER,
        p_tien_phat IN NUMBER DEFAULT 100000 -- Phạt 100.000 VND
    );
END PKG_HOAT_DONG_KINH_DOANH;
/

CREATE OR REPLACE PACKAGE BODY PKG_HOAT_DONG_KINH_DOANH AS
    PROCEDURE SP_NAP_TIEN_VI (
        p_loai_chu_vi IN VARCHAR2,
        p_ma_chu_vi IN NUMBER,
        p_so_tien IN NUMBER
    ) IS
        v_so_du_truoc NUMBER(15, 2);
        v_so_du_sau NUMBER(15, 2);
    BEGIN
        IF p_so_tien <= 0 THEN
            RAISE_APPLICATION_ERROR(-20010, 'Số tiền nạp phải lớn hơn 0!');
        END IF;
        IF p_loai_chu_vi = 'DN' THEN
            SELECT SO_DU_VI INTO v_so_du_truoc FROM DOANH_NGHIEP WHERE MA_DN = p_ma_chu_vi FOR UPDATE;
            v_so_du_sau := v_so_du_truoc + p_so_tien;
            UPDATE DOANH_NGHIEP SET SO_DU_VI = v_so_du_sau WHERE MA_DN = p_ma_chu_vi;
        ELSIF p_loai_chu_vi = 'UV' THEN
            SELECT SO_DU_VI INTO v_so_du_truoc FROM UNG_VIEN WHERE MA_UV = p_ma_chu_vi FOR UPDATE;
            v_so_du_sau := v_so_du_truoc + p_so_tien;
            UPDATE UNG_VIEN SET SO_DU_VI = v_so_du_sau WHERE MA_UV = p_ma_chu_vi;
        ELSE
            RAISE_APPLICATION_ERROR(-20011, 'Loại ví không hợp lệ!');
        END IF;
        INSERT INTO GIAO_DICH_VI (MA_CA, LOAI_CHU_VI, MA_CHU_VI, LOAI_GIAO_DICH, SO_TIEN, SO_DU_TRUOC, SO_DU_SAU, NOI_DUNG)
        VALUES (NULL, p_loai_chu_vi, p_ma_chu_vi, 'NAP_TIEN', p_so_tien, v_so_du_truoc, v_so_du_sau, 'Nạp tiền vào tài khoản ví');
        
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20012, 'Lỗi nạp tiền: ' || SQLERRM);
    END SP_NAP_TIEN_VI;
    PROCEDURE SP_DANG_CA_LAM_VIEC (
        p_ma_dn IN NUMBER,
        p_tieu_de IN VARCHAR2,
        p_nganh_nghe IN VARCHAR2,
        p_bat_dau IN DATE,
        p_ket_thuc IN DATE,
        p_so_luong IN NUMBER,
        p_luong_gio IN NUMBER,
        p_ma_ca OUT NUMBER
    ) IS
        v_so_gio NUMBER(5, 2);
        v_tong_tien_coc NUMBER(15, 2);
        v_so_du_hien_tai NUMBER(15, 2);
        v_trang_thai_kyc VARCHAR2(20);
    BEGIN
        -- 1. Kiểm tra trạng thái doanh nghiệp
        SELECT SO_DU_VI, TRANG_THAI_XAC_THUC 
        INTO v_so_du_hien_tai, v_trang_thai_kyc 
        FROM DOANH_NGHIEP 
        WHERE MA_DN = p_ma_dn FOR UPDATE;
        IF v_trang_thai_kyc != 'VERIFIED' THEN
            RAISE_APPLICATION_ERROR(-20013, 'Doanh nghiệp chưa được xác thực (KYC), không thể đăng ca!');
        END IF;
        IF p_bat_dau <= SYSDATE THEN
            RAISE_APPLICATION_ERROR(-20014, 'Thời gian bắt đầu ca phải ở tương lai!');
        END IF;
        -- 2. Tính toán tiền ký quỹ = Số giờ * Mức lương * Số người
        v_so_gio := (p_ket_thuc - p_bat_dau) * 24;
        v_tong_tien_coc := ROUND(v_so_gio * p_luong_gio * p_so_luong, 2);
        IF v_so_du_hien_tai < v_tong_tien_coc THEN
            RAISE_APPLICATION_ERROR(-20015, 'Số dư ví (' || v_so_du_hien_tai || ' VND) không đủ để ký quỹ ca làm (' || v_tong_tien_coc || ' VND)! Vui lòng nạp thêm.');
        END IF;
        -- 3. Trừ tiền ví để tạm giữ (Escrow Deposit)
        UPDATE DOANH_NGHIEP 
        SET SO_DU_VI = SO_DU_VI - v_tong_tien_coc 
        WHERE MA_DN = p_ma_dn;
        -- 4. Tạo ca làm việc
        INSERT INTO CA_LAM_VIEC (MA_DN, TIEU_DE, NGANH_NGHE, THOI_GIAN_BAT_DAU, THOI_GIAN_KET_THUC, SO_LUONG_CAN_TUYEN, MUC_LUONG_GIO, TONG_TIEN_COC)
        VALUES (p_ma_dn, p_tieu_de, p_nganh_nghe, p_bat_dau, p_ket_thuc, p_so_luong, p_luong_gio, v_tong_tien_coc)
        RETURNING MA_CA INTO p_ma_ca;
        -- 5. Ghi nhật ký giao dịch
        INSERT INTO GIAO_DICH_VI (MA_CA, LOAI_CHU_VI, MA_CHU_VI, LOAI_GIAO_DICH, SO_TIEN, SO_DU_TRUOC, SO_DU_SAU, NOI_DUNG)
        VALUES (p_ma_ca, 'DN', p_ma_dn, 'KY_QUY_CA', v_tong_tien_coc, v_so_du_hien_tai, v_so_du_hien_tai - v_tong_tien_coc, 'Ký quỹ Escrow mở ca #' || p_ma_ca);
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20016, 'Lỗi đăng ca làm việc: ' || SQLERRM);
    END SP_DANG_CA_LAM_VIEC;
    FUNCTION FN_KIEM_TRA_TRUNG_LICH (
        p_ma_uv IN NUMBER,
        p_bat_dau IN DATE,
        p_ket_thuc IN DATE
    ) RETURN BOOLEAN IS
        v_count NUMBER;
    BEGIN
        -- Đếm số ca mà ứng viên đã được nhận mà thời gian giao nhau: (StartA < EndB) AND (EndA > StartB)
        SELECT COUNT(*)
        INTO v_count
        FROM DANG_KY_CA dk
        JOIN CA_LAM_VIEC c ON dk.MA_CA = c.MA_CA
        WHERE dk.MA_UV = p_ma_uv
          AND dk.TRANG_THAI IN ('ACCEPTED', 'CHECKED_IN')
          AND (c.THOI_GIAN_BAT_DAU < p_ket_thuc AND c.THOI_GIAN_KET_THUC > p_bat_dau);
        RETURN (v_count > 0);
    END FN_KIEM_TRA_TRUNG_LICH;
    PROCEDURE SP_UNG_TUYEN_CA (
        p_ma_ca IN NUMBER,
        p_ma_uv IN NUMBER,
        p_ma_dang_ky OUT NUMBER
    ) IS
        v_bat_dau DATE;
        v_ket_thuc DATE;
        v_sl_can NUMBER;
        v_sl_da_nhan NUMBER;
        v_trang_thai_ca VARCHAR2(20);
        v_trang_thai_kyc VARCHAR2(20);
        v_diem_tin_nhiem NUMBER(3, 1);
    BEGIN
        -- 1. Kiểm tra điều kiện ứng viên
        SELECT TRANG_THAI_KYC, DIEM_TIN_NHIEM 
        INTO v_trang_thai_kyc, v_diem_tin_nhiem 
        FROM UNG_VIEN 
        WHERE MA_UV = p_ma_uv;
        IF v_trang_thai_kyc != 'VERIFIED' THEN
            RAISE_APPLICATION_ERROR(-20017, 'Ứng viên chưa hoàn tất định danh KYC!');
        END IF;
        IF v_diem_tin_nhiem < 3.0 THEN
            RAISE_APPLICATION_ERROR(-20018, 'Điểm tín nhiệm quá thấp (< 3.0), tài khoản bị hạn chế nhận ca!');
        END IF;
        -- 2. Kiểm tra tình trạng ca
        SELECT THOI_GIAN_BAT_DAU, THOI_GIAN_KET_THUC, SO_LUONG_CAN_TUYEN, TRANG_THAI_CA
        INTO v_bat_dau, v_ket_thuc, v_sl_can, v_trang_thai_ca
        FROM CA_LAM_VIEC
        WHERE MA_CA = p_ma_ca FOR UPDATE;
        IF v_trang_thai_ca != 'OPEN' THEN
            RAISE_APPLICATION_ERROR(-20019, 'Ca làm việc đã đủ người hoặc không còn mở!');
        END IF;
        -- 3. Kiểm tra trùng lịch (Overlap Check)
        IF FN_KIEM_TRA_TRUNG_LICH(p_ma_uv, v_bat_dau, v_ket_thuc) THEN
            RAISE_APPLICATION_ERROR(-20020, 'Xung đột lịch trình! Bạn đã có một ca làm việc khác trong khung giờ này.');
        END IF;
        -- 4. Ghi nhận đăng ký ca
        INSERT INTO DANG_KY_CA (MA_CA, MA_UV, TRANG_THAI)
        VALUES (p_ma_ca, p_ma_uv, 'ACCEPTED')
        RETURNING MA_DANG_KY INTO p_ma_dang_ky;
        -- 5. Cập nhật trạng thái ca nếu đã tuyển đủ số lượng
        SELECT COUNT(*) INTO v_sl_da_nhan 
        FROM DANG_KY_CA 
        WHERE MA_CA = p_ma_ca AND TRANG_THAI = 'ACCEPTED';
        IF v_sl_da_nhan >= v_sl_can THEN
            UPDATE CA_LAM_VIEC SET TRANG_THAI_CA = 'MATCHED' WHERE MA_CA = p_ma_ca;
        END IF;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20021, 'Lỗi ứng tuyển ca: ' || SQLERRM);
    END SP_UNG_TUYEN_CA;
    PROCEDURE SP_CHECK_IN (
        p_ma_dang_ky IN NUMBER,
        p_vi_do_thuc_te IN NUMBER,
        p_kinh_do_thuc_te IN NUMBER
    ) IS
        v_vi_do_chuan NUMBER(10, 6);
        v_kinh_do_chuan NUMBER(10, 6);
        v_sai_so NUMBER;
        v_trang_thai VARCHAR2(25);
    BEGIN
        SELECT dk.TRANG_THAI, dn.VI_DO, dn.KINH_DO
        INTO v_trang_thai, v_vi_do_chuan, v_kinh_do_chuan
        FROM DANG_KY_CA dk
        JOIN CA_LAM_VIEC c ON dk.MA_CA = c.MA_CA
        JOIN DOANH_NGHIEP dn ON c.MA_DN = dn.MA_DN
        WHERE dk.MA_DANG_KY = p_ma_dang_ky FOR UPDATE;
        IF v_trang_thai != 'ACCEPTED' THEN
            RAISE_APPLICATION_ERROR(-20022, 'Trạng thái ca không hợp lệ để Check-in!');
        END IF;
        -- Giả lập tính khoảng cách Euclid (đối với tọa độ độ kinh/vĩ ~ 0.001 độ tương đương khoảng 100m)
        v_sai_so := SQRT(POWER(p_vi_do_thuc_te - v_vi_do_chuan, 2) + POWER(p_kinh_do_thuc_te - v_kinh_do_chuan, 2));
        IF v_sai_so > 0.002 THEN -- Vượt quá bán kính ~ 200m
            RAISE_APPLICATION_ERROR(-20023, 'Check-in thất bại! Tọa độ GPS của bạn cách quá xa địa điểm làm việc.');
        END IF;
        UPDATE DANG_KY_CA
        SET TRANG_THAI = 'CHECKED_IN',
            THOI_GIAN_CHECK_IN = SYSDATE
        WHERE MA_DANG_KY = p_ma_dang_ky;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20024, 'Lỗi điểm danh Check-in: ' || SQLERRM);
    END SP_CHECK_IN;
    PROCEDURE SP_XAC_NHAN_HOAN_THANH_CA (
        p_ma_dang_ky IN NUMBER,
        p_phan_tram_phi_san IN NUMBER DEFAULT 10
    ) IS
        v_ma_ca NUMBER;
        v_ma_uv NUMBER;
        v_luong_gio NUMBER(12, 2);
        v_gio_bat_dau DATE;
        v_gio_ket_thuc DATE;
        v_so_gio NUMBER(5, 2);
        v_tong_tien_luong NUMBER(15, 2);
        v_phi_san NUMBER(15, 2);
        v_tien_thuc_nhan NUMBER(15, 2);
        v_so_du_uv NUMBER(15, 2);
    BEGIN
        SELECT dk.MA_CA, dk.MA_UV, c.MUC_LUONG_GIO, c.THOI_GIAN_BAT_DAU, c.THOI_GIAN_KET_THUC
        INTO v_ma_ca, v_ma_uv, v_luong_gio, v_gio_bat_dau, v_gio_ket_thuc
        FROM DANG_KY_CA dk
        JOIN CA_LAM_VIEC c ON dk.MA_CA = c.MA_CA
        WHERE dk.MA_DANG_KY = p_ma_dang_ky FOR UPDATE;
        -- Tính số giờ làm thực tế theo hợp đồng ca
        v_so_gio := (v_gio_ket_thuc - v_gio_bat_dau) * 24;
        v_tong_tien_luong := ROUND(v_so_gio * v_luong_gio, 2);
        v_phi_san := ROUND(v_tong_tien_luong * (p_phan_tram_phi_san / 100), 2);
        v_tien_thuc_nhan := v_tong_tien_luong - v_phi_san;
        -- 1. Cập nhật đăng ký ca
        UPDATE DANG_KY_CA
        SET TRANG_THAI = 'COMPLETED',
            THOI_GIAN_CHECK_OUT = SYSDATE,
            TIEN_CONG_THUC_NHAN = v_tien_thuc_nhan,
            PHI_SAN_KHAU_TRU = v_phi_san
        WHERE MA_DANG_KY = p_ma_dang_ky;
        -- 2. Cộng tiền vào ví Ứng viên (Instant Payout)
        SELECT SO_DU_VI INTO v_so_du_uv FROM UNG_VIEN WHERE MA_UV = v_ma_uv FOR UPDATE;
        UPDATE UNG_VIEN 
        SET SO_DU_VI = SO_DU_VI + v_tien_thuc_nhan,
            DIEM_TIN_NHIEM = LEAST(5.0, DIEM_TIN_NHIEM + 0.1) -- Tăng nhẹ điểm uy tín
        WHERE MA_UV = v_ma_uv;
        -- 3. Ghi log giải ngân lương cho Ứng viên
        INSERT INTO GIAO_DICH_VI (MA_CA, LOAI_CHU_VI, MA_CHU_VI, LOAI_GIAO_DICH, SO_TIEN, SO_DU_TRUOC, SO_DU_SAU, NOI_DUNG)
        VALUES (v_ma_ca, 'UV', v_ma_uv, 'NHAN_LUONG', v_tien_thuc_nhan, v_so_du_uv, v_so_du_uv + v_tien_thuc_nhan, 'Nhận lương hoàn thành ca #' || v_ma_ca);
        -- 4. Ghi log doanh thu phí dịch vụ sàn thu được
        INSERT INTO GIAO_DICH_VI (MA_CA, LOAI_CHU_VI, MA_CHU_VI, LOAI_GIAO_DICH, SO_TIEN, SO_DU_TRUOC, SO_DU_SAU, NOI_DUNG)
        VALUES (v_ma_ca, 'SAN', 0, 'PHI_DICH_VU_SAN', v_phi_san, 0, v_phi_san, 'Thu ' || p_phan_tram_phi_san || '% phí kết nối ca #' || v_ma_ca);
        -- 5. Cập nhật trạng thái ca tổng thể
        UPDATE CA_LAM_VIEC SET TRANG_THAI_CA = 'COMPLETED' WHERE MA_CA = v_ma_ca;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20025, 'Lỗi quyết toán ca làm: ' || SQLERRM);
    END SP_XAC_NHAN_HOAN_THANH_CA;
    PROCEDURE SP_XU_LY_SU_CO_BUNG_CA (
        p_ma_dang_ky IN NUMBER,
        p_tien_phat IN NUMBER DEFAULT 100000
    ) IS
        v_ma_ca NUMBER;
        v_ma_uv NUMBER;
        v_ma_dn NUMBER;
        v_so_du_uv NUMBER(15, 2);
        v_so_du_dn NUMBER(15, 2);
    BEGIN
        SELECT dk.MA_CA, dk.MA_UV, c.MA_DN
        INTO v_ma_ca, v_ma_uv, v_ma_dn
        FROM DANG_KY_CA dk
        JOIN CA_LAM_VIEC c ON dk.MA_CA = c.MA_CA
        WHERE dk.MA_DANG_KY = p_ma_dang_ky FOR UPDATE;
        -- 1. Đánh dấu bùng ca
        UPDATE DANG_KY_CA
        SET TRANG_THAI = 'NO_SHOW',
            GHI_CHU = 'Ứng viên không đến nhận ca (No-show)'
        WHERE MA_DANG_KY = p_ma_dang_ky;
        -- 2. Phạt điểm tín nhiệm và tăng đếm No-show của ứng viên
        UPDATE UNG_VIEN
        SET DIEM_TIN_NHIEM = GREATEST(1.0, DIEM_TIN_NHIEM - 1.5), -- Trừ nặng 1.5 điểm
            SO_LAN_NO_SHOW = SO_LAN_NO_SHOW + 1
        WHERE MA_UV = v_ma_uv;
        -- 3. Xử phạt ví ứng viên và đền bù cho doanh nghiệp bị bùng ca
        SELECT SO_DU_VI INTO v_so_du_uv FROM UNG_VIEN WHERE MA_UV = v_ma_uv FOR UPDATE;
        IF v_so_du_uv >= p_tien_phat THEN
            UPDATE UNG_VIEN SET SO_DU_VI = SO_DU_VI - p_tien_phat WHERE MA_UV = v_ma_uv;
            
            -- Đền bù cho Doanh nghiệp
            SELECT SO_DU_VI INTO v_so_du_dn FROM DOANH_NGHIEP WHERE MA_DN = v_ma_dn FOR UPDATE;
            UPDATE DOANH_NGHIEP SET SO_DU_VI = SO_DU_VI + p_tien_phat WHERE MA_DN = v_ma_dn;
            -- Ghi nhận lịch sử phạt
            INSERT INTO GIAO_DICH_VI (MA_CA, LOAI_CHU_VI, MA_CHU_VI, LOAI_GIAO_DICH, SO_TIEN, SO_DU_TRUOC, SO_DU_SAU, NOI_DUNG)
            VALUES (v_ma_ca, 'UV', v_ma_uv, 'PHAT_BUNG_CA', p_tien_phat, v_so_du_uv, v_so_du_uv - p_tien_phat, 'Phạt bùng ca #' || v_ma_ca);
            INSERT INTO GIAO_DICH_VI (MA_CA, LOAI_CHU_VI, MA_CHU_VI, LOAI_GIAO_DICH, SO_TIEN, SO_DU_TRUOC, SO_DU_SAU, NOI_DUNG)
            VALUES (v_ma_ca, 'DN', v_ma_dn, 'BOI_THUONG', p_tien_phat, v_so_du_dn, v_so_du_dn + p_tien_phat, 'Nhận bồi thường ứng viên bùng ca #' || v_ma_ca);
        END IF;
        COMMIT;
    EXCEPTION
        WHEN OTHERS THEN
            ROLLBACK;
            RAISE_APPLICATION_ERROR(-20026, 'Lỗi xử lý sự cố bùng ca: ' || SQLERRM);
    END SP_XU_LY_SU_CO_BUNG_CA;
END PKG_HOAT_DONG_KINH_DOANH;
/
--Package 3
CREATE OR REPLACE PACKAGE PKG_THONG_KE_KINH_DOANH AS
    -- Tính tổng doanh thu phí dịch vụ sàn (Take-rate Revenue) trong khoảng thời gian
    FUNCTION FN_DOANH_THU_HOA_HONG (
        p_tu_ngay IN DATE,
        p_den_ngay IN DATE
    ) RETURN NUMBER;
    -- Tính tỷ lệ lấp đầy ca (Fill Rate %)
    FUNCTION FN_TY_LE_LAP_DAY_CA (
        p_tu_ngay IN DATE,
        p_den_ngay IN DATE
    ) RETURN NUMBER;
    -- Thống kê danh sách ứng viên có nguy cơ bùng ca cao (Cảnh báo rủi ro)
    PROCEDURE SP_DANH_SACH_CANH_BAO_UNG_VIEN (
        p_cursor OUT SYS_REFCURSOR
    );
    -- Báo cáo nhu cầu tuyển dụng theo từng ngành nghề (F&B, Retail, Event,...)
    PROCEDURE SP_BAO_CAO_NHU_CAU_NGANH (
        p_cursor OUT SYS_REFCURSOR
    );
END PKG_THONG_KE_KINH_DOANH;
/


CREATE OR REPLACE PACKAGE BODY PKG_THONG_KE_KINH_DOANH AS
    FUNCTION FN_DOANH_THU_HOA_HONG (
        p_tu_ngay IN DATE,
        p_den_ngay IN DATE
    ) RETURN NUMBER IS
        v_tong_doanh_thu NUMBER(15, 2) := 0;
    BEGIN
        SELECT NVL(SUM(SO_TIEN), 0)
        INTO v_tong_doanh_thu
        FROM GIAO_DICH_VI
        WHERE LOAI_CHU_VI = 'SAN'
          AND LOAI_GIAO_DICH = 'PHI_DICH_VU_SAN'
          AND THOI_GIAN_GIAO_DICH BETWEEN p_tu_ngay AND p_den_ngay;
        RETURN v_tong_doanh_thu;
    END FN_DOANH_THU_HOA_HONG;
    FUNCTION FN_TY_LE_LAP_DAY_CA (
        p_tu_ngay IN DATE,
        p_den_ngay IN DATE
    ) RETURN NUMBER IS
        v_tong_ca NUMBER := 0;
        v_ca_thanh_cong NUMBER := 0;
    BEGIN
        SELECT COUNT(*)
        INTO v_tong_ca
        FROM CA_LAM_VIEC
        WHERE NGAY_DANG BETWEEN p_tu_ngay AND p_den_ngay;
        IF v_tong_ca = 0 THEN
            RETURN 0;
        END IF;
        SELECT COUNT(*)
        INTO v_ca_thanh_cong
        FROM CA_LAM_VIEC
        WHERE TRANG_THAI_CA IN ('MATCHED', 'IN_PROGRESS', 'COMPLETED')
          AND NGAY_DANG BETWEEN p_tu_ngay AND p_den_ngay;
        RETURN ROUND((v_ca_thanh_cong / v_tong_ca) * 100, 2);
    END FN_TY_LE_LAP_DAY_CA;
    PROCEDURE SP_DANH_SACH_CANH_BAO_UNG_VIEN (
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT MA_UV, HO_TEN, SO_DIEN_THOAI, DIEM_TIN_NHIEM, SO_LAN_NO_SHOW
            FROM UNG_VIEN
            WHERE DIEM_TIN_NHIEM < 3.5 OR SO_LAN_NO_SHOW >= 1
            ORDER BY SO_LAN_NO_SHOW DESC, DIEM_TIN_NHIEM ASC;
    END SP_DANH_SACH_CANH_BAO_UNG_VIEN;
    PROCEDURE SP_BAO_CAO_NHU_CAU_NGANH (
        p_cursor OUT SYS_REFCURSOR
    ) IS
    BEGIN
        OPEN p_cursor FOR
            SELECT NGANH_NGHE,
                   COUNT(MA_CA) AS TONG_SO_CA,
                   SUM(SO_LUONG_CAN_TUYEN) AS TONG_SO_CHO_LAM,
                   ROUND(AVG(MUC_LUONG_GIO), 0) AS LUONG_GIO_TRUNG_BINH,
                   SUM(TONG_TIEN_COC) AS TONG_GIA_TRI_THI_TRUONG
            FROM CA_LAM_VIEC
            GROUP BY NGANH_NGHE
            ORDER BY TONG_SO_CA DESC;
    END SP_BAO_CAO_NHU_CAU_NGANH;
END PKG_THONG_KE_KINH_DOANH;
/

SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME IN (
    'PKG_NHAN_SU_HE_THONG',
    'PKG_HOAT_DONG_KINH_DOANH',
    'PKG_THONG_KE_KINH_DOANH'
)
ORDER BY OBJECT_NAME, OBJECT_TYPE;

SELECT NAME, TYPE, LINE, POSITION, TEXT
FROM USER_ERRORS
WHERE NAME IN (
    'PKG_NHAN_SU_HE_THONG',
    'PKG_HOAT_DONG_KINH_DOANH',
    'PKG_THONG_KE_KINH_DOANH'
)
ORDER BY NAME, TYPE, SEQUENCE;



SELECT OBJECT_NAME, OBJECT_TYPE, STATUS
FROM USER_OBJECTS
WHERE OBJECT_NAME = 'PKG_THONG_KE_KINH_DOANH';

DECLARE
    v_ma_nv_an   NUMBER;
    v_ma_dn_aroma NUMBER;
    v_ma_uv_binh NUMBER;
BEGIN

    -- 1. Tạo nhân viên nội bộ An
    PKG_NHAN_SU_HE_THONG.SP_THEM_NHAN_VIEN_NOI_BO(
        p_ho_ten => 'Nguyễn Văn An',
        p_email => 'an.nguyen@gigplatform.vn',
        p_sdt => '0901112223',
        p_vai_tro => 'OPERATOR',
        p_ma_nv => v_ma_nv_an
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Tạo nhân viên An thành công: MA_NV = ' || v_ma_nv_an
    );

    -- 2. Đăng ký doanh nghiệp Aroma Coffee
    PKG_NHAN_SU_HE_THONG.SP_DANG_KY_DOANH_NGHIEP(
        p_ten_dn => 'Aroma Coffee Roastery',
        p_nguoi_dd => 'Trần Thị Chi',
        p_sdt => '0912345678',
        p_email => 'contact@aromacoffee.vn',
        p_dia_chi => '12 Lê Duẩn, Bến Nghé, Quận 1, TPHCM',
        p_vi_do => 10.776900,
        p_kinh_do => 106.700900,
        p_ma_dn => v_ma_dn_aroma
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Đăng ký Aroma Coffee thành công: MA_DN = ' || v_ma_dn_aroma
    );

    -- 3. Đăng ký ứng viên Bình
    PKG_NHAN_SU_HE_THONG.SP_DANG_KY_UNG_VIEN(
        p_ho_ten => 'Lê Văn Bình',
        p_cccd => '079202008899',
        p_sdt => '0988776655',
        p_email => 'binh.le@student.edu.vn',
        p_ngay_sinh => TO_DATE('2004-05-15', 'YYYY-MM-DD'),
        p_ma_uv => v_ma_uv_binh
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Đăng ký Bình thành công: MA_UV = ' || v_ma_uv_binh
    );

    -- 4. An duyệt KYC cho Aroma
    PKG_NHAN_SU_HE_THONG.SP_PHE_DUYET_KYC(
        'DN',
        v_ma_dn_aroma,
        'VERIFIED',
        v_ma_nv_an
    );

    -- 5. An duyệt KYC cho Bình
    PKG_NHAN_SU_HE_THONG.SP_PHE_DUYET_KYC(
        'UV',
        v_ma_uv_binh,
        'VERIFIED',
        v_ma_nv_an
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] An đã duyệt KYC thành công cho Aroma Coffee và Bình!'
    );

END;
/


SELECT MA_NV, HO_TEN, EMAIL, VAI_TRO, TRANG_THAI
FROM NHAN_VIEN_NOI_BO;

SELECT MA_DN, TEN_DOANH_NGHIEP, NGUOI_DAI_DIEN,
       TRANG_THAI_XAC_THUC
FROM DOANH_NGHIEP;

SELECT MA_UV, HO_TEN, SO_CCCD, EMAIL,
       TRANG_THAI_KYC
FROM UNG_VIEN;


DECLARE
    v_ma_ca NUMBER;
BEGIN

    -- Aroma Coffee nạp 500.000 VND
    PKG_HOAT_DONG_KINH_DOANH.SP_NAP_TIEN_VI(
        p_loai_chu_vi => 'DN',
        p_ma_chu_vi => 1,
        p_so_tien => 500000
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Aroma Coffee đã nạp 500.000 VND vào ví.'
    );

    -- Đăng ca: 4 tiếng, 35.000 VND/giờ, cần 1 người
   PKG_HOAT_DONG_KINH_DOANH.SP_DANG_CA_LAM_VIEC(
    p_ma_dn => 1,
    p_tieu_de => 'Phục vụ bàn ca tối giờ cao điểm',
    p_nganh_nghe => 'F' || CHR(38) || 'B',
    p_bat_dau => SYSDATE + 2/24,
    p_ket_thuc => SYSDATE + 6/24,
    p_so_luong => 1,
    p_luong_gio => 35000,
    p_ma_ca => v_ma_ca
);

    DBMS_OUTPUT.PUT_LINE(
        '[+] Đăng ca thành công: MA_CA = ' || v_ma_ca
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Hệ thống đã tự động ký quỹ 140.000 VND.'
    );

END;
/

SELECT MA_DN,
       TIEU_DE,
       THOI_GIAN_BAT_DAU,
       THOI_GIAN_KET_THUC,
       SO_LUONG_CAN_TUYEN,
       MUC_LUONG_GIO,
       TONG_TIEN_COC,
       TRANG_THAI_CA
FROM CA_LAM_VIEC
ORDER BY MA_CA DESC;

SELECT MA_GIAO_DICH,
       LOAI_CHU_VI,
       MA_CHU_VI,
       LOAI_GIAO_DICH,
       SO_TIEN,
       SO_DU_TRUOC,
       SO_DU_SAU,
       NOI_DUNG
FROM GIAO_DICH_VI
ORDER BY MA_GIAO_DICH DESC;


DECLARE
    v_ma_dang_ky NUMBER;
BEGIN

    PKG_HOAT_DONG_KINH_DOANH.SP_UNG_TUYEN_CA(
        p_ma_ca => 1,
        p_ma_uv => 1,
        p_ma_dang_ky => v_ma_dang_ky
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Bình ứng tuyển thành công!'
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] MA_DANG_KY = ' || v_ma_dang_ky
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Hệ thống đã kiểm tra trùng lịch và khớp ca.'
    );

END;
/

SELECT
    MA_DANG_KY,
    MA_CA,
    MA_UV,
    TRANG_THAI,
    THOI_GIAN_DANG_KY
FROM DANG_KY_CA
ORDER BY MA_DANG_KY DESC;


SELECT
    MA_CA,
    TIEU_DE,
    SO_LUONG_CAN_TUYEN,
    TRANG_THAI_CA
FROM CA_LAM_VIEC
ORDER BY MA_CA DESC;


BEGIN

    PKG_HOAT_DONG_KINH_DOANH.SP_CHECK_IN(
        p_ma_dang_ky => 1,
        p_vi_do_thuc_te => 10.776910,
        p_kinh_do_thuc_te => 106.700910
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Check-in GPS Geofencing hợp lệ!'
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Bình bắt đầu ca làm việc.'
    );

END;
/

SELECT
    MA_DANG_KY,
    MA_CA,
    MA_UV,
    TRANG_THAI,
    THOI_GIAN_CHECK_IN
FROM DANG_KY_CA
WHERE MA_DANG_KY = 1;


BEGIN

    PKG_HOAT_DONG_KINH_DOANH.SP_XAC_NHAN_HOAN_THANH_CA(
        p_ma_dang_ky => 1,
        p_phan_tram_phi_san => 10
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Ca làm hoàn tất!'
    );

    DBMS_OUTPUT.PUT_LINE(
        '[+] Đã thanh toán lương và phí sàn.'
    );

END;
/


SELECT
    MA_DANG_KY,
    MA_CA,
    MA_UV,
    TRANG_THAI,
    THOI_GIAN_CHECK_IN,
    THOI_GIAN_CHECK_OUT,
    TIEN_CONG_THUC_NHAN,
    PHI_SAN_KHAU_TRU
FROM DANG_KY_CA
WHERE MA_DANG_KY = 1;


SELECT
    MA_CA,
    TIEU_DE,
    TRANG_THAI_CA
FROM CA_LAM_VIEC
WHERE MA_CA = 1;


SELECT
    MA_GIAO_DICH,
    LOAI_CHU_VI,
    MA_CHU_VI,
    LOAI_GIAO_DICH,
    SO_TIEN,
    SO_DU_TRUOC,
    SO_DU_SAU,
    NOI_DUNG
FROM GIAO_DICH_VI
WHERE MA_CA = 1
ORDER BY MA_GIAO_DICH;

SELECT
    MA_UV,
    HO_TEN,
    SO_DU_VI,
    DIEM_TIN_NHIEM,
    SO_LAN_NO_SHOW
FROM UNG_VIEN
WHERE MA_UV = 1;