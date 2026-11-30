# BỘ SƠ ĐỒ BÁO CÁO ĐỒ ÁN — HỆ THỐNG QUẢN LÝ THUÊ XE TỰ LÁI VELORA

## Cách xuất ảnh sơ đồ đẹp, nét chuẩn in A4 (mất ~2 phút)
1. **Cách nhanh & đẹp nhất (`mermaid.live`):**
   - Mở https://mermaid.live → dán từng đoạn code `mermaid` bên dưới vào khung trái.
   - Bấm **Actions → Export PNG (Scale 3x hoặc 4x, nền trắng)** hoặc **SVG** để ảnh siêu nét khi in giấy A4.
   - Chèn ảnh vào đúng vị trí khung `[CHÈN HÌNH X.Y]` trong file Word `NhomXX_HeThongQuanLyThueXeTuLai_VELORA.docx`.
2. **Cách chỉnh sửa kéo-thả thêm màu sắc (`draw.io` / `app.diagrams.net`):**
   - Mở https://app.diagrams.net → chọn **Arrange → Insert → Advanced → Mermaid...** → dán code vào → bấm **Insert**. Bạn có thể kéo thả lại vị trí, đổi màu thương hiệu xanh navy `#1E3A5F` rồi **File → Export as → PNG (Zoom 300%, Transparent/White)**.
3. **Cách vẽ ERD CSDL trực tiếp từ Supabase:**
   - Vào **Supabase Dashboard → Database → Schema Visualizer** → chụp ảnh toàn bộ 21 bảng và các khóa ngoại thực tế làm **Hình 4.2** (đây là điểm cộng cực lớn cho tiêu chí **1 điểm CSDL** vì giảng viên thấy ngay CSDL thật trên cloud!).

---

## Hình 1.1: Sơ đồ Cơ cấu tổ chức & Phân quyền hệ thống VELORA (Mục 1.1.1)

```mermaid
flowchart TD
    ADMIN["BAN QUẢN TRỊ HỆ THỐNG (ADMIN)<br/>Toàn quyền cấu hình, tham số động, phân quyền & tài khoản nội bộ"]
    MANAGER["PHÒNG QUẢN LÝ VẬN HÀNH & TÀI CHÍNH (MANAGER)<br/>Duyệt KYC, Cấu hình Bảng giá/Điều kiện, Hoàn cọc 2 đợt, Phân xử tranh chấp, Dashboard"]
    STAFF_OPS["BỘ PHẬN ĐIỀU PHỐI & GIAO NHẬN (STAFF)<br/>Duyệt đơn thuê, Lập biên bản giao/nhận 2D, Xử lý gia hạn & Cứu hộ RESCUE_TOW"]
    STAFF_FLEET["BỘ PHẬN QUẢN LÝ ĐỘI XE & BẢO DƯỠNG (STAFF)<br/>Cập nhật tình trạng xe, Lịch bảo dưỡng định kỳ, Hồ sơ bảo hiểm"]
    CUSTOMER["KHÁCH HÀNG THUÊ XE (CUSTOMER - Web & Mobile Flutter)<br/>Tìm kiếm xe, Đặt xe 3 chế độ, Nộp KYC, Ký HĐ số, Gia hạn, Báo sự cố, Theo dõi hoàn cọc"]

    ADMIN --> MANAGER
    MANAGER --> STAFF_OPS
    MANAGER --> STAFF_FLEET
    STAFF_OPS <--> CUSTOMER
```

---

## Hình 1.2: Sơ đồ Quy trình nghiệp vụ tổng thể 10 bước khép kín VELORA (Mục 1.1.3)

```mermaid
flowchart LR
    B1["1. Tạo yêu cầu đặt xe<br/>(Tiêu chuẩn / VietQR -5% / Fast Hold 500k)"]
    B2["2. Nộp cọc giữ chỗ 500k<br/>& Bổ sung CCCD/GPLX (4h)"]
    B3["3. Thẩm định KYC<br/>& Phê duyệt đơn"]
    B4["4. Ký HĐ điện tử<br/>(SignaturePad) & Nộp cọc"]
    B5["5. Xuất bãi trung chuyển<br/>(Dispatch ODO - nếu giao tận nơi)"]
    B6["6. Bàn giao xe & Ký kép<br/>(Handover ODO + Sơ đồ 2D)"]
    B7["7. Đang lưu hành (ACTIVE)<br/>Nhánh: Gia hạn / Sự cố RESCUE_TOW"]
    B8["8. Hoàn trả xe (Return In)<br/>Đối chiếu ODO, Xăng/Pin 3%, 2D 3 tầng"]
    B9["9. Quyết toán 2 đợt Escrow<br/>Đợt 1 hoàn dư / Thu bù âm cọc"]
    B10["10. Hậu kiểm phạt nguội<br/>Hoàn 2tr sau 15–30 ngày → COMPLETED"]

    B1 -->|Fast Hold| B2
    B1 -->|Tiêu chuẩn / VietQR| B3
    B2 -->|Đủ 500k + Giấy tờ| B3
    B2 -.->|Quá 4h tự hủy| CANCEL["CANCELLED (Car → READY)"]
    B3 -->|APPROVED| B4
    B3 -.->|REJECTED| CANCEL
    B4 -->|Giao tận nơi| B5
    B4 -->|Nhận tại bãi| B6
    B5 --> B6
    B6 --> B7
    B7 --> B8
    B8 --> B9
    B9 -->|Đủ điều kiện| B10
    B9 -.->|Khiếu nại| DISPUTE["DISPUTED → Manager phân xử"]
    DISPUTE --> B10
```

---

## Hình 1.3: Sơ đồ Use Case mức tổng quát (Mục 1.5.1)

```mermaid
flowchart LR
    KH(["Khách hàng<br/>(Web & Mobile)"])
    NV(["Nhân viên<br/>(STAFF)"])
    QL(["Quản lý<br/>(MANAGER)"])
    AD(["Quản trị viên<br/>(ADMIN)"])

    subgraph VELORA ["Hệ thống Quản lý Thuê xe Tự lái VELORA"]
        P1["Package 1:<br/>Tìm kiếm, Đặt xe, KYC & Thanh toán"]
        P2["Package 2:<br/>Vận hành Bàn giao 2D, Gia hạn & Sự cố"]
        P3["Package 3:<br/>Hoàn trả, Quyết toán 2 đợt & Hậu kiểm"]
        P4["Package 4:<br/>Quản trị Đội xe, Chính sách & Thống kê"]
        P5["Package 5:<br/>Cài đặt Hệ thống & Hạng thành viên động"]
    end

    KH --> P1
    KH --> P2
    KH --> P3
    NV --> P1
    NV --> P2
    NV --> P3
    NV --> P4
    QL --> P1
    QL --> P3
    QL --> P4
    AD --> P4
    AD --> P5
```

---

## Hình 1.4: Use Case chi tiết — Package Đặt xe, KYC & Thanh toán (Mục 1.5.2)

```mermaid
flowchart LR
    KH(["Khách hàng"])
    NV(["Nhân viên / Quản lý"])
    PAY(["Cổng VietQR Napas 247"])

    subgraph PKG1 ["Package 1: Đặt xe, KYC & Thanh toán"]
        UC1(("Tìm kiếm xe & Lọc trống lịch"))
        UC2(("Xem chi tiết xe, Giá & Điều kiện 2 lớp"))
        UC3(("Tạo yêu cầu thuê xe<br/>(Tiêu chuẩn / VietQR / Fast Hold)"))
        UC4(("Nộp hồ sơ KYC & Tài xế phụ"))
        UC5(("Thẩm định & Duyệt KYC"))
        UC6(("Duyệt / Từ chối đơn thuê"))
        UC7(("Ký Hợp đồng điện tử"))
        UC8(("Thanh toán cọc / tiền thuê VietQR"))
    end

    KH --> UC1
    KH --> UC2
    KH --> UC3
    KH --> UC4
    KH --> UC7
    KH --> UC8
    NV --> UC5
    NV --> UC6
    UC8 <--> PAY
    UC3 -.->|include| UC2
    UC6 -.->|include| UC5
```

---

## Hình 1.5: Use Case chi tiết — Package Vận hành Bàn giao, Gia hạn & Sự cố (Mục 1.5.3)

```mermaid
flowchart LR
    KH(["Khách hàng"])
    NV(["Nhân viên Vận hành"])

    subgraph PKG2 ["Package 2: Vận hành Bàn giao, Gia hạn & Sự cố"]
        UC9(("Xuất bãi trung chuyển<br/>(Dispatch ODO)"))
        UC10(("Lập biên bản bàn giao 2D"))
        UC11(("Ký xác nhận bàn giao kép"))
        UC12(("Gửi yêu cầu gia hạn thuê"))
        UC13(("Kiểm tra lịch & Duyệt gia hạn"))
        UC14(("Báo cáo sự cố khẩn cấp 24/7"))
        UC15(("Điều phối cứu hộ RESCUE_TOW<br/>& Phân bổ chi phí bảo hiểm"))
    end

    NV --> UC9
    NV --> UC10
    NV --> UC11
    KH --> UC11
    KH --> UC12
    NV --> UC13
    KH --> UC14
    NV --> UC15
    UC10 -.->|extend| UC9
```

---

## Hình 1.6: Use Case chi tiết — Package Hoàn trả, Quyết toán 2 đợt & Quản trị (Mục 1.5.4)

```mermaid
flowchart LR
    KH(["Khách hàng"])
    NV(["Nhân viên"])
    QL(["Quản lý / Admin"])

    subgraph PKG3 ["Package 3 & 4: Hoàn trả, Quyết toán & Quản trị"]
        UC16(("Lập biên bản hoàn trả<br/>(Return In & 2D 3 tầng)"))
        UC17(("Tính phụ phí & Lập quyết toán"))
        UC18(("Hoàn cọc Đợt 1 / Thu bù âm cọc"))
        UC19(("Khiếu nại quyết toán"))
        UC20(("Phân xử tranh chấp"))
        UC21(("Đối soát phạt nguội & Hoàn Đợt 2"))
        UC22(("Quản lý Xe, Giá, Bảo dưỡng & Bảo hiểm"))
        UC23(("Cấu hình Hạng VIP & Dashboard"))
    end

    NV --> UC16
    NV --> UC17
    QL --> UC18
    KH --> UC19
    QL --> UC20
    QL --> UC21
    NV --> UC22
    QL --> UC22
    QL --> UC23
```

---

## Hình 2.1: Biểu đồ Gantt lộ trình thực hiện dự án VELORA (Mục 2.3)

```mermaid
gantt
    title Lộ trình thực hiện dự án VELORA (03/09/2026 – 23/11/2026 • 2 tuần / Sprint)
    dateFormat  YYYY-MM-DD
    axisFormat  %d/%m

    section Khởi tạo (1 tuần)
    Khảo sát nghiệp vụ, ERD 21 bảng & Setup kiến trúc :done, p0, 2026-09-03, 2026-09-09

    section Sprint 1 (2 tuần • 19 pts)
    Quản lý xe, Bảng giá, Điều kiện 2 lớp & HĐ mẫu   :done, s1, 2026-09-10, 2026-09-23

    section Sprint 2 (2 tuần • 15 pts)
    Tìm kiếm trống lịch, Đặt xe 3 chế độ & KYC       :done, s2, 2026-09-24, 2026-10-07

    section Sprint 3 (2 tuần • 18 pts)
    Duyệt đơn, VietQR HMAC, Fast Hold 4h & Ký HĐ số  :done, s3, 2026-10-08, 2026-10-21

    section Sprint 4 (2 tuần • 21 pts)
    Bàn giao 2D, Gia hạn, Cứu hộ RESCUE_TOW & Bảo dưỡng :done, s4, 2026-10-22, 2026-11-04

    section Sprint 5 (2 tuần • 17 pts)
    Hoàn trả, Quyết toán 2 đợt Escrow, Hạng VIP & Mobile :done, s5, 2026-11-05, 2026-11-19

    section Kiểm thử & Báo cáo
    Kiểm thử tích hợp Web/Mobile/API & Viết báo cáo  :done, p6, 2026-11-20, 2026-11-23
```

---

## Hình 4.1: Sơ đồ Kiến trúc hệ thống Client–Server đa nền tảng VELORA (Mục 4.1)

```mermaid
flowchart TB
    subgraph CLIENTS ["Tầng Ứng dụng Người dùng (Clients)"]
        WEB["CarRental.Web<br/>React 19 + Vite + Tailwind CSS<br/>(Khách hàng + Backoffice Admin/Manager/Staff)"]
        MOB["CarRental.Mobile<br/>Flutter / Dart (Android / iOS)<br/>(Ứng dụng Khách hàng — 10 bước + Hạng VIP)"]
    end

    subgraph API ["Tầng Nghiệp vụ Trung tâm (CarRental.API — .NET 10)"]
        GW["RESTful API Controllers + JWT Auth + RBAC (3 Roles)"]
        SVC["Services Layer<br/>(Pricing, RentalRequest, Handover, Return, Settlement, Membership)"]
        CACHE["HybridCache<br/>(Cấu hình động & Bảng giá)"]
        BG["Background Workers<br/>(FastHoldExpirationWorker 5p & DailyOperationalAlertsWorker 08:00)"]
    end

    subgraph DATA ["Tầng Lưu trữ & Tích hợp ngoài"]
        DB[("Supabase PostgreSQL 16<br/>21 bảng + Exclusion Constraint")]
        ST[("Supabase Storage<br/>sensitive-docs (Signed URL 15p)")]
        VQR["Cổng VietQR Napas 247<br/>(Webhook HMAC-SHA256)"]
    end

    WEB <-->|HTTPS / JSON + JWT| GW
    MOB <-->|HTTPS / JSON + JWT Refresh| GW
    GW --> SVC
    SVC <--> CACHE
    SVC <--> DB
    SVC <--> ST
    SVC <--> VQR
    BG --> DB
```
