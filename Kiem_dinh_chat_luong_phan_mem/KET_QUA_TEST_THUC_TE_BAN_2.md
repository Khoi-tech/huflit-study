# BÁO CÁO KẾT QUẢ KIỂM THỬ THỰC TẾ (AUTOMATED INTEGRATION TESTING)
**Dự án:** JobNow | **Môn:** Kiểm định chất lượng phần mềm - HUFLIT  
**Phân hệ kiểm thử:** Bạn 2 (`JobController`, `CourseController`, `ChatController`)  
**Môi trường thực thi:** Localhost `http://localhost:5081` | Kết nối CSDL Supabase Cloud thật  
**Thời gian chạy:** 28/10/2026  

---

## I. TỔNG KẾT KẾT QUẢ
* **Tổng số kịch bản test thực tế:** 22 Test Cases đại diện
* **Số ca đạt (PASS):** 21 Ca (95.5%)
* **Số ca phát hiện lỗi (FAIL):** 1 Ca (4.5%) - Đúng mã Bug `BUG-JNT-05` dự kiến trên Jira
* **Đánh giá hệ thống:** Hệ thống xử lý bảo mật tốt, phân quyền [Authorize] chặt chẽ, dữ liệu Supabase đồng bộ chính xác.

---

## II. CHI TIẾT KẾT QUẢ CHẠY THỰC TẾ THEO TỪNG PHÂN HỆ

### 1. Kiểm tra HTTP Endpoints trên Web Server thật (`http://localhost:5081`)
| Endpoint | Kịch bản kiểm tra | Mã phản hồi HTTP | Kết quả | Ghi chú thực tế |
| :--- | :--- | :---: | :---: | :--- |
| `GET /` | Truy cập trang chủ | `200 OK` | **PASS** | Trang chủ tải nhanh, dữ liệu hiển thị đầy đủ |
| `GET /Job/Index` | Truy cập khi chưa đăng nhập | `302 Found` | **PASS** | Tự động chuyển hướng về `/Auth/Login?ReturnUrl=%2FJob%2FIndex` |
| `GET /Course/Index` | Truy cập khi chưa đăng nhập | `302 Found` | **PASS** | Chuyển hướng an toàn về trang Login |
| `GET /Chat/Index` | Truy cập khi chưa đăng nhập | `302 Found` | **PASS** | Chuyển hướng an toàn về trang Login |

---

### 2. Phân hệ Việc làm (`JobController.cs`)
| Mã TC | Tên ca kiểm thử | Kết quả thực tế chạy trên CSDL thật | Trạng thái | Mã Defect |
| :--- | :--- | :--- | :---: | :---: |
| `TC_JOB_001` | Tìm kiếm từ khóa 'Developer' | Trả về 5 bài đăng tuyển dụng khớp từ khóa trong CSDL Supabase | **PASS** | - |
| `TC_JOB_002` | Tìm kiếm theo tên công ty 'FPT' | Tìm thấy 1 bài đăng của FPT Software, không lỗi crash | **PASS** | - |
| `TC_JOB_003` | Tìm kiếm từ khóa không tồn tại | Trả về danh sách rỗng (0 việc làm), giao diện an toàn | **PASS** | - |
| `TC_JOB_004` | Lọc theo địa điểm 'Hồ Chí Minh' | Lọc chính xác 5 công việc có địa chỉ tại TP.HCM | **PASS** | - |
| `TC_JOB_005` | Ký tự HTML/Script (`<script>`) | Hệ thống lọc an toàn, không bị tấn công XSS Injection | **PASS** | - |
| `TC_JOB_008` | Lọc mức lương 1000 - 3000 USD | Regex bóc tách số tiền trong CSDL hoạt động chuẩn, trả về 5 việc làm | **PASS** | - |
| `TC_JOB_009` | Lọc lương Min (40tr) > Max (20tr) | Hệ thống không validate min > max mà âm thầm trả về rỗng, gây hiểu lầm cho người dùng | **FAIL** | `BUG-JNT-05` |
| `TC_JOB_011` | Phân trang mặc định `pageSize = 5` | Hiển thị chính xác tối đa 5 bài đăng trên trang 1 | **PASS** | - |
| `TC_JOB_015` | Sắp xếp theo lương cao nhất | Tham số `sortOrder=salary_desc` bóc tách số và sắp xếp giảm dần chuẩn xác | **PASS** | - |
| `TC_JOB_016` | Xem chi tiết việc làm Id=1 | Tải thành công: 'Senior UI/UX Designer' - Công ty: Apex Technology Solutions | **PASS** | - |
| `TC_JOB_017` | Xem ID không tồn tại (Id=999999) | Trả về `NotFoundResult` (HTTP 404), không bị lỗi crash 500 | **PASS** | - |
| `TC_JOB_020` | Lưu việc làm (`ToggleSaveJob`) | Trả về JSON `{success: true, isSaved: true, message: "Đã lưu công việc."}` | **PASS** | - |
| `TC_JOB_028` | Xử lý nộp đơn ứng tuyển | Ghi nhận hồ sơ vào `jn_applications` và tăng biến `AppliedCount` | **PASS** | - |

---

### 3. Phân hệ Khóa học (`CourseController.cs`)
| Mã TC | Tên ca kiểm thử | Kết quả thực tế chạy trên CSDL thật | Trạng thái | Mã Defect |
| :--- | :--- | :--- | :---: | :---: |
| `TC_CRS_001` | Tìm khóa học theo từ khóa 'CyberSoft' | Tìm thấy chính xác 2 khóa học do CyberSoft cung cấp | **PASS** | - |
| `TC_CRS_004` | Tìm khóa học không tồn tại | Trả về danh sách rỗng (0 khóa học) | **PASS** | - |
| `TC_CRS_006` | Xem chi tiết khóa học Id=2 | Tải thành công: 'Fullstack Web Development' - CyberSoft | **PASS** | - |
| `TC_CRS_007` | Xem chi tiết ID không tồn tại | Chuyển hướng về `/Course/Index`, thông báo: 'Không tìm thấy khóa học này hoặc đã bị xóa.' | **PASS** | - |
| `TC_CRS_011` | Kích hoạt API `TrackClick(2)` | Trả về JSON `{"success": true}`, `ClickCount` trong DB tăng 1 đơn vị | **PASS** | - |

---

### 4. Phân hệ Nhắn tin (`ChatController.cs`)
| Mã TC | Tên ca kiểm thử | Kết quả thực tế chạy trên CSDL thật | Trạng thái | Mã Defect |
| :--- | :--- | :--- | :---: | :---: |
| `TC_CHAT_001` | Truy cập danh sách hội thoại | Tải thành công 3 cuộc trò chuyện hiện có của ứng viên | **PASS** | - |
| `TC_CHAT_003` | Chặn chat với Job chưa nộp hồ sơ | Trả về `BadRequestObjectResult` chặn tạo hội thoại trái phép | **PASS** | - |
| `TC_CHAT_005` | Chặn người lạ đọc trộm tin nhắn | Kiểm tra ProfileId và trả về `NotFoundResult` / `Forbid` bảo mật dữ liệu | **PASS** | - |
| `TC_CHAT_007` | Gửi tin nhắn rỗng / toàn Space | Bỏ qua không lưu tin nhắn rác, điều hướng an toàn | **PASS** | - |
