# BÁO CÁO KIỂM THỬ & ĐÁNH GIÁ CHẤT LƯỢNG WEBSITE TUYỂN DỤNG JOBNOW

- **Dự án kiểm thử:** JobNow — Website Tuyển dụng Việc làm & Đào tạo ([`JobNow.csproj`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/JobNow.csproj))
- **Tài liệu Test cập nhật:** [`Test Scenario (2) (1).xlsx`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/Test%20Scenario%20(2)%20(1).xlsx) (Phiên bản `2.0 — QA Audit & Full Coverage`)
- **Môi trường thực nghiệm:** `http://localhost:5081` (ASP.NET Core `.NET 10.0` + Supabase Live DB/Auth `fhmyjvmmffbqdecodiml.supabase.co`)
- **Ngày thực hiện:** `11/11/2026`
- **Đối tượng đọc:** Sinh viên CNTT năm 3 (trình bày giải thích rõ thuật ngữ QA, nguyên nhân gốc rễ trong code C#/Razor và cách sửa dễ hiểu)

---

## 1. Mục tiêu & Phương pháp kiểm thử thực hiện

Trong đợt rà soát (QA Audit) lần này, chúng ta không chỉ đọc lại file Excel [`Test Scenario (2) (1).xlsx`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/Test%20Scenario%20(2)%20(1).xlsx) trên giấy mà thực hiện kiểm chứng chéo bằng **3 lớp bằng chứng**:

1. **Biên dịch & Chạy ứng dụng thực tế (`http://localhost:5081`):**
   - Chạy `dotnet build` (`0` lỗi, `4` cảnh báo `NU1902` ở package `Microsoft.IdentityModel.JsonWebTokens` / `System.IdentityModel.Tokens.Jwt` `7.0.3`).
   - Khởi động server trực tiếp và gửi các HTTP request thực tế (GET các route, POST form `Login`, `Register`, `VerifyOtp`, `ForgotPassword`, `Logout`, `ToggleSaveJob`, kiểm tra Response Headers, HTML links).
   - **Phát hiện ngay lúc khởi động:** Lần chạy đầu tiên (`Run 1`) ứng dụng bị sập ngay lập tức trước khi mở cổng HTTP do `RealtimeException` / `SocketException (10054)` tại [`Program.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Program.cs#L40) vì bật `AutoConnectRealtime = true`. Lần chạy thứ 2 khởi động thành công và phục vụ HTTP ở `http://localhost:5081`.
2. **Kiểm tra dữ liệu thật trên Supabase (chỉ đọc, không sửa đổi DB):**
   - Kiểm tra cài đặt `/auth/v1/settings` (xác nhận `google: false`, `facebook: false`, `email: true`) và đối chiếu cấu trúc dữ liệu thật trong các bảng (`jn_profiles`, `jn_employers`, `jn_jobs`, `jn_courses`, `jn_applications`, `jn_token_settings`, `jn_notifications`...).
3. **Đọc mã nguồn trắng (White-box Code Review):**
   - Đối chiếu toàn bộ 9 Controllers, ViewModels, Models và các Razor Views để kiểm tra các nhánh lỗi, validation, phân quyền (`[Authorize]`), Anti-CSRF (`[ValidateAntiForgeryToken]`) và các nút/liên kết UI tĩnh (link chết).

> **Nguyên tắc trung thực khi ghi nhận kết quả Test Case:**
> - **Pass / Fail:** Chỉ đánh dấu khi đã kiểm chứng chắc chắn bằng HTTP request thực tế trên server đang chạy hoặc bằng bằng chứng logic rõ ràng trong mã nguồn/CSDL thật.
> - **Not Run (`31` ca):** Dành cho các kịch bản mới cần đăng nhập phiên trình duyệt tương tác hoặc cần gửi email OTP thật (tránh làm biến đổi dữ liệu đang dùng chung trên Supabase và tuyệt đối không bịa kết quả).

---

## 2. Tổng hợp số liệu: Trước Audit (File gốc) vs Sau Audit (Bản 2.0)

| Chỉ số kiểm thử | File gốc (v1.0) | Bản mới (v2.0) | Thay đổi & Ý nghĩa |
| :--- | :---: | :---: | :--- |
| **Tổng Test Scenarios** | `34` | **`62`** | Khôi phục `TS_EMP_005` bị thiếu + bổ sung `27` Scenario mới (tổng `+28`), tách rõ `TS_AUTH_002`/`003` |
| **Tổng Test Cases** | `179` | **`263`** | Khôi phục `TC_EMP_006` bị thiếu, tách trùng `TC_AUTH_028`, thêm `+84` Test Case mới |
| **Test Case Pass** | `156` (`87.2%`) | **`119`** (`51.3%` trên 232 ca đã kiểm chứng) | Loại bỏ **`41` ca "Pass ảo" (False Pass)** phát hiện bị sai so với thực tế |
| **Test Case Fail** | `23` (`12.8%`) | **`113`** (`48.7%` trên 232 ca đã kiểm chứng) | Gồm `23` Fail cũ + **`41` Pass cũ sửa lại thành Fail** + **`49` Fail mới** |
| **Test Case Not Run** | `0` | **`31`** | Phân tách trung thực các ca chưa chạy phiên đăng nhập tương tác / email OTP thật |
| **Số Defect ID riêng biệt** | `1` (`BUG-JNT-05`) | **`73`** (`5` Critical, `14` High, `38` Medium, `16` Low) | Ghi rõ nguyên nhân từng lỗi trong sheet **`Defect & Summary`** của Excel |
| **Truy vết Role & Traceability** | Trống toàn bộ cột `Role` | **Đầy đủ 100%** | Toàn bộ `263` TC đều có `Role`, `Module`, `Defect ID` và liên kết 2 chiều với Scenario |

### Phân bổ Test Case theo 10 Phân hệ (Bản 2.0)

- **`Employer`:** `50` TC | **`Job`:** `49` TC | **`Auth`:** `45` TC | **`Profile`:** `38` TC | **`Admin`:** `27` TC
- **`Course`:** `19` TC | **`Chat`:** `16` TC | **`Home`:** `10` TC | **`Notification`:** `5` TC | **`Security`:** `4` TC

---

## 3. Vì sao nhiều ca "Đáng lẽ Fail nhưng file cũ lại ghi Pass"? (Phân tích 41 ca False Pass + ca ghi sai thực tế)

Nếu bạn là sinh viên năm 3 mới làm kiểm thử, đây là phần quan trọng nhất cần đọc kỹ. Hiện tượng **"False Pass"** xảy ra khi người test chỉ nhìn bằng mắt trên "đường đi đẹp" (happy path), hoặc tin vào mô tả kỳ vọng mà không kiểm tra thực tế server xử lý thế nào, không nhìn URL/Database, hoặc copy-paste kết quả từ dòng trên xuống.

Dưới đây là toàn bộ các nhóm ca sai lệch điển hình đã được chỉnh sửa trong [`Test Scenario (2) (1).xlsx`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/Test%20Scenario%20(2)%20(1).xlsx):

### 3.1. Nhóm Phân quyền Admin & Employer (`TC_ADM_020`, `021`, `022`, `023`) — Nguy hiểm nhất!
- **File cũ ghi:** Cả 4 ca đều đánh dấu **`Pass`** ("Ứng viên/Employer truy cập trang Admin bị chặn 401/403", "Ứng viên vào `/Employer` bị chặn").
- **Thực tế trong code:**
  - Trong [`AdminController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AdminController.cs#L22-L26), hàm `IsAdmin()` bị lập trình viên comment phần kiểm tra quyền và viết tạm:
    ```csharp
    // TODO: Restore admin authorization check after the demo
    return true;
    ```
    Vì `AdminController` chỉ gắn `[Authorize]` (nghĩa là chỉ cần **có đăng nhập**, không phân biệt vai trò), nên **bất kỳ Ứng viên hoặc Nhà tuyển dụng nào cũng mở được `/Admin`, tự duyệt lệnh mua Token của chính mình và xóa bài tuyển dụng!**
  - Tương tự, [`EmployerController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/EmployerController.cs#L560-L586) không chặn `Role == "candidate"`, mà hàm `GetCurrentEmployerAsync()` còn **tự động `INSERT` một hồ sơ Nhà tuyển dụng mới vào bảng `jn_employers`** cho bất kỳ Ứng viên nào ghé URL `/Employer`!
- **Kết quả đúng:** Cả 4 ca (`TC_ADM_020..023`) phải là **`Fail`** (`BUG-ADM-001`, `BUG-EMP-001`).

### 3.2. Nhóm Auth: Đăng ký, OTP, Quên mật khẩu & Đăng xuất (`TC_AUTH_*`)
- **`TC_AUTH_007`, `009`, `010`, `011`, `012`, `013`, `021`, `022`, `023` (False Pass):**
  - File cũ kỳ vọng các câu thông báo tiếng Việt chuẩn như `"Email phải đúng định dạng"`, `"Password phải có 8-20 ký tự..."` nhưng vẫn cho **`Pass`** dù màn hình thực tế hoặc chỉ hiện tooltip tiếng Anh của trình duyệt (`Please fill out this field.`), hoặc in thẳng chuỗi JSON lỗi kỹ thuật tiếng Anh từ Supabase!
  - Kết quả chạy HTTP POST trực tiếp lên `http://localhost:5081/Auth/Register`:
    - Bỏ trống `Name` (`TC_AUTH_007`): Server **không kiểm tra `ModelState.IsValid`** và trả về `302 Redirect` sang `/Auth/VerifyOtp` thay vì báo lỗi!
    - Nhập email sai `test1@` (`TC_AUTH_009`): Server in ra JSON thô `{"code":400,"error_code":"validation_failed","msg":"Unable to validate email address: invalid format"}`.
    - Mật khẩu 7 ký tự `Abc@124` (`TC_AUTH_013`): In JSON thô `{"code":422,"error_code":"weak_password",...}`.
- **`TC_AUTH_019` & `TC_AUTH_020` (Ghi sai hoàn toàn Actual Result):**
  - File cũ mô tả thực tế là `"Hiển thị thông báo Đăng ký thành công / Gửi 2 email"`.
  - Khi chạy HTTP POST thực tế với `abc@1234` (thiếu chữ hoa) và `ABC@1235` (thiếu chữ thường), **Supabase thực chất CÓ chặn** và trả về `weak_password` (với `reasons: ["characters"]`). Ca này vẫn tính `Fail` ở mặt giao diện (`BUG-AUTH-003`) vì hiển thị JSON thô tiếng Anh thay vì thông báo tiếng Việt, nhưng phải đính chính lại `Actual Result` cho đúng sự thật!
- **`TC_AUTH_024` (Tạo ngẫu nhiên Password — False Pass):** Giao diện [`Register.cshtml`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Auth/Register.cshtml) hoàn toàn **không có nút "Tạo ngẫu nhiên Password"**, vậy mà file cũ vẫn ghi chạy `Pass`!
- **`TC_AUTH_025` (Không chọn vai trò — False Pass):** Giao diện `<select name="Role">` luôn chọn sẵn `candidate`, nhưng nếu gửi HTTP POST với `Role=""`, [`AuthController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AuthController.cs#L78) không gán mặc định `"candidate"` mà truyền chuỗi rỗng sang `VerifyOtp`.
- **`TC_AUTH_027` (Copy-paste nhầm kết quả):** Đang test chọn vai trò `"Nhà tuyển dụng"` nhưng `Actual Result` viết thành `"với vai trò là Người ứng tuyển"` và vẫn đánh dấu `Pass`! Đáng chú ý hơn, ở [`AuthController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AuthController.cs#L110-L135), vì không gọi `TempData.Keep()`, nếu bạn nhập sai OTP `1` lần rồi nhập lại đúng thì `TempData["RegRole"]` bị xóa mất (`null`), khiến tài khoản Nhà tuyển dụng bị giáng xuống thành `candidate` (`TC_AUTH_035` - `BUG-AUTH-001`)!
- **`TC_AUTH_029` (Quên mật khẩu — False Pass):** File cũ ghi `Pass` ("Nhận email rồi nhập mật khẩu mới"). Nhưng ở [`AuthController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AuthController.cs#L125-L130), nhánh `type == "recovery"` trong `VerifyOtp` còn dang dở với dòng comment `// ... (Cậu có thể code thêm view Đổi pass tại đây)` rồi **`RedirectToAction("Login")`** thẳng về trang Đăng nhập, khiến người dùng không thể hoàn tất đổi mật khẩu!
- **`TC_AUTH_031` (Đăng xuất — False Pass):** File cũ ghi `Pass` ("Thông báo đăng xuất và trở về trang chủ"). Chạy thật `GET /Auth/Logout` trả về **`302 Redirect` sang `/Auth/Login`** (không về trang chủ `/`) và **không có bất kỳ thông báo nào** (`alerts = []`).
- **Lỗi cấu trúc khác ở nhóm Auth:** `TC_AUTH_005` và `TC_AUTH_006` bị đảo số `50`/`51` ký tự giữa mô tả và các bước thực hiện; nhiều ca ghi `"Gửi 2 email"` do copy-paste nhầm; `TC_AUTH_028` bị gán chung cho cả `TS_AUTH_002` (Google) và `TS_AUTH_003` (OTP) khiến kịch bản OTP không hề có Test Case thực sự.

### 3.3. Nhóm Tìm kiếm & Ứng tuyển Việc làm (`TC_JOB_*`)
- **`TC_JOB_004`, `006`, `007`, `010` (Không khớp dữ liệu thật / nhãn UI):**
  - `TC_JOB_004`: File cũ lọc `location = 'TP. Hồ Chí Minh'` và báo `Pass`, trong khi dữ liệu thật trên DB `jn_jobs` lại lưu là `'Hồ Chí Minh'`, `'Hồ Chí Minh, VN'`, `'12 Nguyễn Huệ, Q1, TP.HCM'`. Chuỗi `'TP. Hồ Chí Minh'` dùng `.Contains()` trả về **`0` kết quả** (`BUG-JOB-008`).
  - `TC_JOB_006`, `007`, `010`: Dùng dữ liệu `'1 năm'`, `'2-3 năm'`, `'Full-time'` vốn không có trong DB thật hay UI (UI dùng `'Toàn thời gian'` và `'1 - 3 năm'` có dấu cách, còn form `CreateJob` lại lưu `'1-3 năm'` không dấu cách nên lọc từ trang tìm việc bị sót tin vừa đăng!).
- **`TC_JOB_005` (Từ khóa có khoảng trắng & `<script>`):** [`JobController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/JobController.cs#L48-L54) không gọi `.Trim()` và không lọc thẻ `<script>`, nên tìm chuỗi `'  ReactJS <script>alert(1)</script>  '` ra **`0` việc làm** (`Fail` - `BUG-JOB-001`).
- **`TC_JOB_008` & `TC_JOB_015` (Lỗi đơn vị tiền tệ USD vs VNĐ khi lọc và sắp xếp lương):** [`JobController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/JobController.cs#L80-L98) dùng Regex lấy con số đầu tiên sau khi xóa dấu `,` và `.`. Hệ quả: mức lương `'$4,000 - $6,500'` (~100-162 triệu VNĐ) bị hiểu thành số **`4000` VNĐ**, rớt xuống dưới cả tin `'200000 - 3000000'` (`200.000` VNĐ) khi chọn **"Lương cao nhất"**!
- **`TC_JOB_013` (`page = -5`):** Bản thân `Actual Result` cũ cũng viết *"gây lệch dữ liệu hoặc trả về rỗng"* nhưng vẫn đánh `Pass`! Thực tế [`JobController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/JobController.cs#L129-L133) không đưa `page < 1` về `1`, gán `ViewBag.CurrentPage = -5` và `Skip(-30)` (`Fail` - `BUG-JOB-002`).
- **`TC_JOB_022` (Guest bấm Lưu tin):** Thực nghiệm `POST /Job/ToggleSaveJob?jobId=1` trả về **`302 Redirect` sang `/Auth/Login`** vì `[Authorize]` chặn ở cấp class ([`JobController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/JobController.cs#L14)), không hề trả JSON `"Vui lòng đăng nhập để lưu công việc."` như file cũ ghi (`Fail` - `BUG-JOB-003`).
- **`TC_JOB_027` (Nộp đơn không chọn CV):** [`Apply.cshtml`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Job/Apply.cshtml#L54) có hẳn option `<option value="">-- Không gửi kèm CV (Chỉ gửi Thư giới thiệu) --</option>` và `ApplyPost` nhận `int? cvId` không kiểm tra bắt buộc. Bảng `jn_applications` trên DB thật hiện có dòng `id = 24` với `cv_id = null` -> chứng minh hệ thống cho phép nộp đơn **không cần CV** (`Fail` - `BUG-JOB-004`).
- **`TC_JOB_033` (Ứng tuyển tin đã hết hạn):** [`JobController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/JobController.cs#L193-L268) không kiểm tra `ExpiredAt` hay `Status == "Published"` ở cả `Apply` lẫn `ApplyPost`. Người dùng vẫn mở được `/Job/Apply/33` (tin `ShopeeFood` hết hạn từ `10/09/2026`) và nộp đơn bình thường (`Fail` - `BUG-JOB-005`).
- **`TC_JOB_036` (Header form Apply):** [`Apply.cshtml`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Job/Apply.cshtml#L37-L43) chỉ hiện Logo, Tiêu đề và Tên công ty — không có Mức lương như kỳ vọng (`Fail` - `BUG-JOB-006`). Đồng thời `TC_JOB_034` mô tả UI là Radio Button nhưng thực tế dùng `<select>` Dropdown.

### 3.4. Nhóm Khóa học, Chat, Hồ sơ ứng viên & Nhà tuyển dụng
- **`TC_CRS_003` (Lọc học phí khóa học):** 15/16 khóa trong DB `jn_courses` lưu giá USD (`'200'..'800'`), chỉ khóa `#16` lưu `'5000000'`. Hàm `int.TryParse(c.Price)` trong [`CourseController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/CourseController.cs#L45-L57) không lọc được chuỗi giá có dấu phân cách/đơn vị tiền và bỏ sót toàn bộ các khóa USD (`Fail` - `BUG-CRS-001`).
- **`TC_CHAT_012` (Chuông thông báo & Đánh dấu đã đọc):** File cũ đánh `Pass`, nhưng [`_HeaderCandidate.cshtml`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Shared/_HeaderCandidate.cshtml#L54) đặt icon `<i class="bi bi-bell">` tĩnh không bấm được, còn [`NotificationController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/NotificationController.cs#L21-L42) chỉ có duy nhất `Index()`, **không có Action `MarkAsRead`** nào để chuyển `IsRead = true` (`Fail` - `BUG-CHAT-001`).
- **`TC_CANDIDATE_001, 002, 003` (Upload CV):**
  - `TC_CANDIDATE_001`: File cũ mô tả có *"thanh tiến trình 100%, tự động parse text và xem preview trực tiếp"* (`Pass`) — thực tế dùng form upload thông thường không có progress bar, không preview inline và không tự parse CV (`Fail` - `BUG-PROF-001`).
  - `TC_CANDIDATE_002`: Test gửi file `.png` kỳ vọng bị chặn sai định dạng (`Pass`), nhưng thực tế [`ProfileController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/ProfileController.cs#L380) cho phép cả `{ ".pdf", ".doc", ".docx", ".jpg", ".jpeg", ".png" }` dù UI chỉ ghi `.pdf, .doc, .docx` (`Fail` - `BUG-PROF-002`).
  - `TC_CANDIDATE_003`: Code kiểm tra `> 10MB` (tức đúng `10MB` vẫn cho qua, không phải `>= 10MB` như kỳ vọng), câu báo lỗi khác tài liệu và file >~28.6MB bị Kestrel chặn trước (`Fail` - `BUG-PROF-003`).
- **`TC_CANDIDATE_004` & `023` (Hồ sơ & Trạng thái tìm việc):** `TC_CANDIDATE_004` chỉ kiểm tra HTML5 ở trình duyệt, server `UpdateProfile` không kiểm tra Họ tên bắt buộc (`Fail` - `BUG-PROF-004`). Còn `TC_CANDIDATE_023` (lỗi chính tả Priority `"Hight"`) viết *"bật ON/OFF, báo Đã bật tìm việc, NTD search thấy trên ngân hàng ứng viên"* (`Pass`), trong khi thực tế UI dùng dropdown 4 lựa chọn `WorkStatus` (`Cập nhật hồ sơ cá nhân thành công!`) và **hệ thống hoàn toàn không có tính năng Ngân hàng ứng viên phía Employer** (`Fail` - `BUG-PROF-009`).
- **`TC_EMP_004` (CompanyProfile):** Khi `Email = 'hr.abctech.vn'`, code trả về `"Email không hợp lệ."` chứ không phải `"The Email liên hệ field is required."` như file cũ ghi nhầm. Đồng thời do bật `<Nullable>enable</Nullable>` ([`JobNow.csproj`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/JobNow.csproj#L5)), các trường tùy chọn `Website`/`Phone`/`LogoUrl` thiếu dấu `?` bị ASP.NET Core tự bắt buộc nhập (`Fail` - `BUG-EMP-002`).
- **`TC_EMP_018` (Khớp phí đăng tin với cấu hình DB):** File cũ đánh `Pass`, nhưng [`CreateJob.cshtml`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Employer/CreateJob.cshtml#L337) viết cứng trong JavaScript `const postCost = 1;`! Nếu Admin đổi phí trong DB thành `3`, form vẫn hiển thị `1 Token` trong khi backend ([`EmployerController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/EmployerController.cs#L145)) trừ đúng `3 Token` (`Fail` - `BUG-EMP-004`).
- **`TC_EMP_019` (Nút Lưu nháp):** File cũ đánh `Pass` ("Lưu Draft, không trừ Token"). Thực tế [`EmployerController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/EmployerController.cs#L171-L248) **vẫn trừ Token và ép cứng `Status = "Pending"`** dù bấm nút `"Lưu nháp"` (`Fail` - `BUG-EMP-005`).
- **`TC_EMP_022` (Gia hạn Hạn nộp):** [`EmployerController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/EmployerController.cs#L356-L362) chỉ cập nhật `Deadline`, bỏ sót `ExpiredAt`, nên khi `ExpiredAt` cũ qua đi thì tin vẫn bị ẩn khỏi ứng viên (`Fail` - `BUG-EMP-006`).
- **`TC_EMP_025` (Xóa tin đã có ứng viên):** [`EmployerController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/EmployerController.cs#L378-L393) bắt lỗi khóa ngoại bằng `ViewBag.ErrorMessage` rồi gọi `RedirectToAction("MyJobs")` — vì **`ViewBag` tự mất sau khi Redirect** nên trang `MyJobs` không hiện thông báo lỗi nào (`Fail` - `BUG-EMP-007`).

---

## 4. Các phân hệ & kịch bản kiểm thử mới được bổ sung (`+28` Scenarios, `+84` Test Cases)

File gốc bỏ sót nhiều trang và luồng nghiệp vụ quan trọng của website. Bản `2.0` đã bổ sung toàn diện:

1. **Trang chủ, Layout & Hệ thống (`TS_HOME_001..003`, `TC_HOME_001..010`):**
   - Kiểm chứng thực nghiệm Hero Search không có thẻ `<form>` (`BUG-HOME-001`), `14` liên kết chết `href="#"` trên Trang chủ & Footer (`BUG-HOME-002`), lỗi `404` ở `/Home/Privacy` & `/Home/Error` (`BUG-HOME-003`), crash lúc khởi động khi Realtime Socket lỗi (`BUG-SYS-001`), và thiếu thư mục `wwwroot/images` gây 404 cho `/images/default-avatar.png` (`BUG-UI-001`).
2. **Xác thực mở rộng (`TS_AUTH_003`, `006`, `007`, `TC_AUTH_032..045`):**
   - Đăng nhập Facebook (`BUG-AUTH-008`), luồng OTP (mất `TempData` khi nhập sai 1 lần, không lưu `Email` vào `jn_profiles` dẫn tới 7/8 dòng bị `email: null`, nút Gửi lại OTP đăng ký không hỗ trợ `BUG-AUTH-009`), Login sai/rỗng/theo Role/`ReturnUrl` (`BUG-AUTH-012`), trang `/Auth/AccessDenied` trả 404 (`BUG-AUTH-013`), và **leo thang đặc quyền truyền `Role=admin` lúc đăng ký (`BUG-SEC-001`)**.
3. **Việc làm & Khóa học mở rộng (`TS_JOB_010..012`, `TS_CRS_004..005`):**
   - Guest bị chặn `[Authorize]` khi xem Job & Course (`BUG-JOB-009`, `BUG-CRS-002`), các nút chết trên `Job/Details` & `Course/Detail`, bộ lọc Thời lượng/Hình thức/Sort tĩnh không hoạt động (`BUG-CRS-003`), `Course/Detail` viết cứng `"1,204 lượt xem"` (`BUG-CRS-005`), và 2 lỗi route **404 kinh điển**: `/Job/Detail/{id}` từ [`Profile/Index.cshtml`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Profile/Index.cshtml#L825) (`BUG-JOB-011`) và `/Course/Details/{id}` từ [`Employer/MyCourses.cshtml`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Employer/MyCourses.cshtml#L75) (`BUG-CRS-006`).
4. **Thông báo & Chat nâng cao (`TS_CHAT_004`, `TS_NOTI_001`):**
   - Kiểm tra `/Notification/Index` (thông báo toàn cục `profile_id = null`, thiếu MarkAsRead, dropdown lọc tĩnh `BUG-NOTI-001`, hiển thị chuỗi ISO UTC thô `BUG-NOTI-002`), polling 5s & trạng thái `is_read` trong `jn_messages`.
5. **Hồ sơ ứng viên nâng cao & Gemini AI (`TS_CANDIDATE_005..009`):**
   - Hiển thị dữ liệu mẫu giả cứng (`Figma`, `TechNova Solutions`) khi hồ sơ trống (`BUG-PROF-010`), Upload Avatar không kiểm tra định dạng/kích thước cho phép `.svg`/`.exe` (`BUG-PROF-011`), `AnalyzeCVWithAI` luôn trả lời mẫu tĩnh do thiếu cấu hình `Gemini:ApiKey` (`BUG-PROF-012`), và **lỗ hổng Mass Assignment qua `<input hidden asp-for="Profile.Role">` (`BUG-PROF-008`)**.
6. **Nhà tuyển dụng & Admin đầy đủ (`TS_EMP_005` khôi phục + `TS_EMP_008..011`, `TS_ADM_005..006`):**
   - Luồng quản lý ứng viên (`UpdateApplicationStatus` đi tiến và chặn lùi bước), Dashboard `/Employer/Index` viết cứng HTML dữ liệu giả ở 2 bảng Recent (`BUG-EMP-013`), `BuyToken` mua lén gói `is_active = false` (`BUG-EMP-008`), CRUD Khóa học, trang `/Employer/Settings` toàn công tắc giả (`BUG-EMP-014`), trang `/Admin/Courses`.
7. **Bảo mật & Kiến trúc hệ thống (`TS_SEC_001..004`, `TC_SEC_001..004`):**
   - `Singleton` `Supabase.Client` dùng chung trạng thái Auth giữa nhiều user (`BUG-SEC-002`), thiếu HTTP Security Headers (`BUG-SEC-003`), thiếu `[ValidateAntiForgeryToken]` trên 10+ POST endpoints (`BUG-SEC-004`).

---

## 5. Top Lỗi Nghiêm Trọng Nhất & Hướng Dẫn Sửa Code Cho Nhóm Dev

Bảng đầy đủ toàn bộ **`73` Defect IDs** được lưu trong sheet **`Defect & Summary`** của file Excel [`Test Scenario (2) (1).xlsx`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/Test%20Scenario%20(2)%20(1).xlsx). Dưới đây là `5` lỗi mức **Critical** (bắt buộc sửa trước khi nộp đồ án / demo) cùng một số lỗi **High** trọng tâm:

| Defect ID | Mức độ | Mô tả ngắn gọn & Vị trí code | Cách khắc phục đề xuất |
| :--- | :--- | :--- | :--- |
| **`BUG-ADM-001`** | **Critical** | [`AdminController.cs:22-26`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AdminController.cs#L22-L26) — `IsAdmin()` luôn `return true;` khiến User/Employer thường vào Admin tự duyệt Token & xóa Job. | Khôi phục kiểm tra `profile.Role == "admin"` và gắn `[Authorize(Roles = "admin")]` trên `AdminController`. |
| **`BUG-SEC-001`** | **Critical** | [`AuthController.cs:78,118`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AuthController.cs#L78) — Cho phép gửi `Role="admin"` qua POST `/Auth/Register`. | Chặn ngay ở Controller: chỉ chấp nhận `"candidate"` hoặc `"employer"`, giá trị khác ép về `"candidate"`. |
| **`BUG-PROF-008`** | **Critical** | [`Profile/Index.cshtml:999`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Profile/Index.cshtml#L999) + [`ProfileController.cs:286`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/ProfileController.cs#L286) — Sửa hidden input `Profile.Role="admin"` lúc UpdateProfile để tự nâng quyền thành Admin. | Xóa input ẩn `Profile.Role` khỏi View; khi `UpdateProfile` chỉ cập nhật các cột cho phép, giữ nguyên `Role` hiện có từ DB. |
| **`BUG-EMP-001`** | **Critical** | [`EmployerController.cs:560-586`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/EmployerController.cs#L560-L586) — Candidate vào `/Employer` tự được tạo dòng mới trong `jn_employers` và nhận Token miễn phí. | Gắn `[Authorize(Roles = "employer")]` trên `EmployerController` và bỏ logic tự tạo `Employer` cho vai trò khác. |
| **`BUG-SYS-001`** | **Critical** | [`Program.cs:34-40`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Program.cs#L34-L40) — Server sập ngay khi startup nếu `AutoConnectRealtime` gặp lỗi kết nối WebSocket (`Run 1 crash`). | Đổi `AutoConnectRealtime = false` (dự án dùng REST + polling) hoặc bọc `InitializeAsync()` trong `try/catch`. |
| **`BUG-SEC-002`** | **High** | [`Program.cs:43`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Program.cs#L43) — Đăng ký `Supabase.Client` dạng `Singleton` gây nguy cơ đè session Auth giữa nhiều người dùng đồng thời. | Chuyển sang `AddScoped` hoặc tách client riêng cho Auth theo từng HTTP Request. |
| **`BUG-EMP-005`** | **High** | [`EmployerController.cs:171-248`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/EmployerController.cs#L171-L248) — Bấm `"Lưu nháp"` vẫn bị trừ Token và đổi thành `"Pending"`. | Kiểm tra `if (model.Status == "Draft")`: lưu thẳng `Draft` và bỏ qua bước trừ Token. |
| **`BUG-AUTH-006`** | **High** | [`AuthController.cs:125-130`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AuthController.cs#L125-L130) — Luồng Quên mật khẩu xác thực OTP xong đẩy về `Login` thay vì `ResetPassword`. | Chuyển hướng sang `ResetPassword` kèm session/token hợp lệ và bảo vệ GET `ResetPassword`. |

---

## 6. Năm bài học thực chiến dành cho sinh viên CNTT năm 3

1. **Không đánh giá `Pass` khi chỉ test bằng mắt trên UI (Client-side != Server-side):** Thuộc tính HTML `required` hoặc `accept=".pdf,.doc,.docx"` ở trình duyệt chỉ là "lớp bảo vệ trang điểm". Kẻ xấu hoặc API tool có thể gửi trực tiếp `POST` bỏ qua mọi kiểm tra HTML — bắt buộc phải validate lại bằng C# ở Backend (`TC_AUTH_007`, `TC_CANDIDATE_002`, `TC_CANDIDATE_004`, `TC_EMP_045`).
2. **Hiểu bẫy `<Nullable>enable</Nullable>` trong ASP.NET Core:** Khi file `.csproj` bật `<Nullable>enable</Nullable>`, mọi thuộc tính `public string X { get; set; }` **không có dấu `?`** trong ViewModel sẽ tự động bị MVC xem như `[Required]`. Đây chính là lý do bỏ trống Mức lương (`CreateJob`) hoặc Website (`CompanyProfile`) lại báo lỗi bắt buộc nhập ngoài ý muốn!
3. **Phân biệt `ViewBag` và `TempData` khi dùng `RedirectToAction`:** `ViewBag` chỉ sống trong **1 request hiện tại**. Nếu gán `ViewBag.ErrorMessage` rồi `RedirectToAction` như trong `DeleteJob`, thông báo lỗi biến mất hoàn toàn. Sau Redirect bắt buộc phải dùng `TempData` (và nhớ `TempData.Keep()` nếu cần giữ qua nhiều lần nhập sai như bước OTP!).
4. **Cẩn thận lỗi "Link chết" và sai số ít/số nhiều ở Route:** Chỉ một chữ `'s'` thừa/thiếu giữa `/Job/Detail` vs `/Job/Details` hoặc `/Course/Details` vs `/Course/Detail` cũng làm tính năng trả về lỗi `404` ngay khi demo.
5. **Trung thực với trạng thái `Not Run` trong báo cáo QA:** Một Tester chuyên nghiệp không bao giờ tự điền `"Pass"` cho các ca mình chưa chạy hoặc chỉ đoán theo lý thuyết. Phân biệt rõ `Pass`, `Fail` (có bằng chứng) và `Not Run` (chưa có điều kiện chạy) là tiêu chuẩn quan trọng nhất giúp báo cáo kiểm thử đáng tin cậy.

---

## 7. Cẩm nang vấn đáp bỏ túi: Từ điển thuật ngữ bình dân & Bộ câu hỏi giảng viên hay hỏi

Dành riêng cho bạn mang vào phòng vấn đáp để tự tin trả lời rành rọt, đúng bản chất mà không bị nói là "học vẹt".

### 7.1. Bảng dịch thuật ngữ "Hàn lâm" sang "Bình dân dễ hiểu"

| Thuật ngữ chuyên ngành | Giải thích bình dân (Ví von thực tế) | Ví dụ cụ thể trong đồ án JobNow |
| :--- | :--- | :--- |
| **False Pass** *(Pass ảo / Đánh dấu Pass nhầm)* | Giống như kiểm tra xe máy: nhìn bên ngoài sơn còn mới thì chấm "Xe tốt", nhưng khi nổ máy đạp ga thì xe không chạy hoặc mất phanh. Tức là nhìn bề ngoài tưởng đúng nhưng bên trong code/database bị lỗi. | `TC_ADM_020`: Sinh viên cũ thấy bấm vào trang Admin vẫn hiện giao diện nên chấm `Pass`, nhưng thực chất đây là lỗ hổng nghiêm trọng vì ai cũng vào được. |
| **Mass Assignment** *(Gán dữ liệu hàng loạt)* | Giống như shipper giao thùng hàng, chủ nhà nhắm mắt nhận hết mọi thứ bên trong mà không kiểm tra xem có đồ lậu bị nhét trộm vào không. | [`Profile/Index.cshtml:999`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Views/Profile/Index.cshtml#L999) có thẻ ẩn `<input hidden asp-for="Profile.Role">`. Kẻ xấu bấm F12 đổi thành `"admin"`, Controller nhận về lưu luôn vào DB. |
| **Privilege Escalation** *(Leo thang đặc quyền)* | Giống như khách mua vé xem phim hạng thường nhưng tự ý đi vào phòng VIP ngồi mà bảo vệ không thèm chặn. | Khi đăng ký tài khoản, gửi thêm tham số `Role="admin"`, backend [`AuthController.cs:78`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AuthController.cs#L78) chấp nhận luôn và cấp quyền quản trị. |
| **CSRF & AntiForgeryToken** | Giống như con dấu đỏ chống làm giả giấy tờ. Mỗi form gửi lên phải có một "tem chống giả". Nếu thiếu tem này, hacker có thể lừa bạn bấm vào một link lạ để xóa mất tin tuyển dụng của bạn. | Trong [`AuthController.cs`](file:///d:/E_Data/Huflit%20Study/Kiem_dinh_chat_luong_phan_mem/JobNow/JobNow/Controllers/AuthController.cs), cả 5 hàm POST đều quên gắn thẻ `[ValidateAntiForgeryToken]`. |
| **Happy Path vs Edge Cases** | **Happy Path:** Khách hàng ngoan ngoãn làm đúng từng bước (nhập đúng email, đúng pass). **Edge Case:** Người dùng tinh quái nhập số âm, ký tự lạ, bỏ trống dữ liệu, bấm nút liên tục. | File cũ chỉ test Happy Path (nhập đúng). Bản mới test thêm Edge Cases: nhập `page = -5`, gõ tên dài 500 ký tự, nhập lương có dấu phẩy... |
| **Client-side vs Server-side Validation** | **Client-side:** Kiểm tra bằng HTML ở trình duyệt (như bảo vệ nhắc nhở bằng miệng). **Server-side:** Kiểm tra bằng C# ở máy chủ (cửa khóa vân tay). Bảo vệ nhắc mà cửa không khóa thì trộm vẫn vào được. | Form đăng ký HTML ghi `required`, nhưng khi dùng tool Postman gửi request rỗng lên thẳng server thì server vẫn nhận và xử lý. |
| **Traceability** *(Tính truy vết 2 chiều)* | Giống như sơ đồ gia phả: Mỗi Test Case phải biết rõ "cha" nó là Test Scenario nào, dành cho ai (Role gì), và nếu bị lỗi thì ứng với "bệnh án" nào (Defect ID). | Bản cũ để trống toàn bộ cột Role; bản mới có đủ 100% Role, liên kết chặt chẽ sang sheet `Defect & Summary`. |
| **Nullable Enable** | Tính năng của C# bắt buộc lập trình viên phải khai báo rõ: Biến này có được phép để trống (`null`) hay không. | Lập trình viên quên thêm dấu `?` vào `public string? Website`, làm hệ thống tưởng Website là bắt buộc nhập, người dùng không điền là bị chặn. |
| **TempData vs ViewBag** | `ViewBag` chỉ sống ở trang hiện tại, sang trang khác là "mất trí nhớ". `TempData` như tờ giấy nhớ, chuyển sang trang khác (`Redirect`) nó vẫn còn giữ được thông tin. | Lập trình viên dùng `ViewBag` rồi gọi `RedirectToAction`, khiến thông báo lỗi biến mất sạch sẽ, người dùng không hiểu chuyện gì xảy ra. |

---

### 7.2. Bộ 6 câu hỏi Giảng viên hay "vấn đáp" nhất & Cách trả lời đạt điểm tối đa

#### Câu 1: "Tại sao nhóm em lại sửa đến 41 Test Case từ Pass thành Fail? Có bằng chứng gì không?"
- **Cách trả lời tự tin:**
  > *"Thưa Thầy/Cô, file kiểm thử cũ đa số chỉ kiểm tra 'bằng mắt' trên luồng chuẩn (Happy Path) hoặc chỉ nhìn thông báo của trình duyệt mà không kiểm tra thực tế dưới máy chủ và Cơ sở dữ liệu. Nhóm em đã bật ứng dụng lên chạy trên `localhost:5081`, gửi HTTP Request thực tế và đối chiếu trực tiếp với mã nguồn C# cùng database Supabase thật. Bọn em phát hiện 41 ca đó thực chất hệ thống xử lý sai hoàn toàn (ví dụ: người thường vào được trang Admin, nộp đơn không cần nộp CV, bấm Lưu nháp nhưng vẫn bị trừ Token). Nhóm em đã liệt kê chi tiết từng dòng code gây lỗi và mã Defect tương ứng trong sheet `Defect & Summary` ạ."*

#### Câu 2: "Trong hệ thống này, lỗi nào là nguy hiểm nhất (Critical)?"
- **Cách trả lời chuẩn xác:**
  > *"Thưa Thầy/Cô, có 2 nhóm lỗi nguy hiểm nhất ở mức Critical:
  > 1. **Lỗi phân quyền:** Tại file `AdminController.cs` dòng 22-26, hàm kiểm tra quyền Admin bị lập trình viên comment lại và viết cứng `return true;`. Hệ quả là bất kỳ Ứng viên hay Nhà tuyển dụng nào gõ URL `/Admin` cũng vào được trang quản trị để tự duyệt tiền mua Token của mình và xóa bài tuyển dụng của người khác.
  > 2. **Lỗi leo thang đặc quyền (Mass Assignment):** Tại trang Hồ sơ ứng viên, form cập nhật có một thẻ ẩn chứa quyền `Profile.Role`. Bất kỳ ai dùng F12 sửa giá trị này thành `admin` rồi bấm Lưu thì máy chủ sẽ cập nhật ngay quyền Admin vào database cho tài khoản đó."*

#### Câu 3: "Tại sao trong bảng kết quả lại có 31 ca 'Not Run'? Sao nhóm không chạy nốt cho Pass hết?"
- **Cách trả lời thể hiện tư duy QA chuyên nghiệp:**
  > *"Thưa Thầy/Cô, trong kiểm định phần mềm chuyên nghiệp, **tính trung thực của dữ liệu là quan trọng nhất**. 31 ca 'Not Run' này là các kịch bản kiểm thử mới mà nhóm em bổ sung cho luồng gửi email OTP thật từ hệ thống Supabase và các luồng giao dịch mua Token trực tuyến. Do cơ sở dữ liệu Supabase đang được chia sẻ cho cả nhóm dùng chung, nếu nhóm cố tình kích hoạt hàng loạt email OTP hoặc giả lập thanh toán khi chưa chuẩn bị kịch bản dọn dẹp (cleanup), dữ liệu demo của đồ án sẽ bị sai lệch. Vì vậy, nhóm đánh dấu rõ ràng là 'Not Run' để bảo toàn tính toàn vẹn dữ liệu, tuyệt đối không được 'đoán mò' rồi tự ý điền Pass ạ."*

#### Câu 4: "Test Scenario và Test Case khác nhau như thế nào? Trong bài của em thể hiện ra sao?"
- **Cách trả lời ngắn gọn, chuẩn lý thuyết:**
  > *"Thưa Thầy/Cô:
  > - **Test Scenario (Kịch bản kiểm thử):** Trả lời câu hỏi **'Cần kiểm tra CÁI GÌ?'** (Mức tổng quát). Ví dụ: 'Kiểm tra chức năng Đăng nhập'. Một Scenario bao quát một luồng nghiệp vụ.
  > - **Test Case (Trường hợp kiểm thử):** Trả lời câu hỏi **'Kiểm tra NHƯ THẾ NÀO?'** với dữ liệu đầu vào cụ thể, các bước thực hiện chi tiết và kết quả mong đợi rõ ràng. Ví dụ: 'Đăng nhập với email đúng nhưng mật khẩu sai', 'Đăng nhập để trống cả 2 ô'.
  > - Trong bài của nhóm em, **1 Test Scenario bao gồm nhiều Test Case con**. Tổng cộng có **62 Scenarios** và được cụ thể hóa thành **263 Test Cases** ạ."*

#### Câu 5: "Làm sao nhóm em biết backend bị lỗi nếu trên giao diện web nhìn vẫn bình thường?"
- **Cách trả lời thể hiện kỹ năng thực tế:**
  > *"Thưa Thầy/Cô, bọn em kết hợp 3 kỹ thuật:
  > 1. **Mở tab Network trong F12:** Xem mã trạng thái HTTP (200, 302, 404, 500) và dữ liệu JSON thực sự trả về từ server thay vì chỉ nhìn giao diện.
  > 2. **Kiểm tra trực tiếp Database:** Sau khi bấm một nút (ví dụ nộp đơn hoặc đăng tin), bọn em vào bảng dữ liệu tương ứng trên database kiểm tra xem dòng mới có được tạo đúng không, các cột có bị `null` hoặc sai giá trị không.
  > 3. **Đọc mã nguồn C# (White-box testing):** Đọc trực tiếp Controller và Model để xem hàm đó có khối `try/catch` nuốt lỗi hay không, có validate dữ liệu đầu vào trước khi lưu hay không."*

#### Câu 6: "Mức độ nghiêm trọng của lỗi (Defect Severity) được nhóm phân chia dựa trên tiêu chí nào?"
- **Cách trả lời mạch lạc:**
  > *"Thưa Thầy/Cô, nhóm em phân thành 4 cấp độ rõ ràng:
  > - **Critical (Nghiêm trọng nhất - 5 lỗi):** Làm sập ứng dụng (Crash), hoặc thủng bảo hiểm phân quyền (Ai cũng vào được Admin, tự nâng quyền mình thành Admin).
  > - **High (Cao - 14 lỗi):** Tính năng chính bị hỏng không thể hoàn thành luồng nghiệp vụ (Ví dụ: Bấm Lưu nháp vẫn bị trừ tiền, Quên mật khẩu xác thực xong không cho đổi pass).
  > - **Medium (Trung bình - 38 lỗi):** Tính năng vẫn chạy nhưng dữ liệu bị sai lệch, thiếu validate hoặc giao diện hiện lỗi kỹ thuật tiếng Anh khó hiểu cho người dùng.
  > - **Low (Thấp - 16 lỗi):** Lỗi chính tả, link chết không ảnh hưởng luồng chính, căn chỉnh giao diện hoặc thiếu nhãn đơn vị tiền tệ."*

