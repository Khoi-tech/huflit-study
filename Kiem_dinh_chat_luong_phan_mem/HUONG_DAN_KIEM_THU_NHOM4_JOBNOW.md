# HƯỚNG DẪN THỰC HIỆN KIỂM THỬ PHẦN MỀM (JOBNOW)
**Môn học:** Kiểm định chất lượng phần mềm - HUFLIT  
**Mục đích:** Hướng dẫn phân công, quy chuẩn viết Test Scenarios & Test Cases cho nhóm 3 người.

---

## I. QUY ĐỊNH CHUNG & LÀM RÕ YÊU CẦU CỦA GIẢNG VIÊN

### 1. Chỉ tiêu số lượng
* Mỗi thành viên viết tối thiểu: **50 Test Cases** (Toàn nhóm 3 người đạt tối thiểu **150 Test Cases**).
* **50 Test Cases KHÔNG PHẢI là 50 Test Scenarios!**
  * Quan hệ giữa Kịch bản (Scenario) và Trường hợp kiểm thử (Test Case) là **1 - Nhiều (1 to N)**.
  * **Test Scenario (Kịch bản):** Trả lời câu hỏi *"Kiểm tra cái gì?"* (Mục tiêu tổng quát/Luồng nghiệp vụ lớn).
  * **Test Case (Trường hợp kiểm thử):** Trả lời câu hỏi *"Kiểm tra chi tiết ra sao?"* (Bao gồm các bước Steps, Test Data, Expected Result chi tiết).
* **Tỷ lệ phân bổ chuẩn:**  
  Thông thường 1 Scenario sẽ sinh ra từ **3 đến 5 Test Cases** (gồm: trường hợp hợp lệ / Positive, các trường hợp lỗi / Negative, kiểm tra ràng buộc / Validation, giá trị biên / Boundary).  
  👉 Vì vậy, mỗi bạn chỉ cần thiết kế **10 đến 12 Scenarios** là đã dư sức đạt **50 Test Cases** chất lượng theo đúng file mẫu của cô.

---

## II. PHÂN CÔNG PHẠM VI CÔNG VIỆC TRONG NHÓM (3 THÀNH VIÊN)

Để tránh dẫm chân nhau, các chức năng được phân chia độc lập theo từng Controller trong source code dự án JobNow:

| Thành viên | Phân hệ / Controller | Phạm vi chức năng cụ thể | Tiền tố mã định danh (Prefix) |
| :--- | :--- | :--- | :--- |
| **Bạn 1**<br>*(Candidate & Auth)* | `AuthController.cs`<br>`ProfileController.cs` | • Đăng ký tài khoản, Xác thực Email OTP, Gửi lại OTP.<br>• Đăng nhập, Đăng xuất, Quên mật khẩu, Đặt lại mật khẩu.<br>• Cập nhật thông tin cá nhân, Thay đổi ảnh đại diện (Avatar).<br>• Quản lý tệp CV xin việc (Tải lên file PDF/Word, xóa CV, chọn CV chính).<br>• Cập nhật Kỹ năng, Kinh nghiệm làm việc, Học vấn.<br>• Xem lịch sử ứng tuyển (My Applications). | `TS_AUTH_xxx` / `TC_AUTH_xxx`<br>`TS_PROF_xxx` / `TC_PROF_xxx` |
| **Bạn 2**<br>*(Jobs, Courses & Chat)* | `JobController.cs`<br>`CourseController.cs`<br>`ChatController.cs` | • Tìm kiếm việc làm theo từ khóa, ngành nghề, địa điểm.<br>• Bộ lọc nâng cao (Mức lương, hình thức Fulltime/Parttime, kinh nghiệm).<br>• Phân trang và xem chi tiết việc làm (Job Details).<br>• Lưu tin việc làm yêu thích (Saved Jobs).<br>• Nộp đơn ứng tuyển (Apply Job + đính kèm CV, Cover Letter).<br>• Tìm kiếm & Đăng ký khóa học đào tạo (Course).<br>• Nhắn tin tương tác giữa ứng viên và công ty (Chat). | `TS_JOB_xxx` / `TC_JOB_xxx`<br>`TS_CRS_xxx` / `TC_CRS_xxx`<br>`TS_CHAT_xxx` / `TC_CHAT_xxx` |
| **Bạn 3**<br>*(Employer & Admin)* | `EmployerController.cs`<br>`AdminController.cs` | • Cập nhật hồ sơ công ty (Tên, logo, website, quy mô, địa chỉ).<br>• Đăng bài tuyển dụng mới (CreateJob), Sửa/Xóa tin tuyển dụng.<br>• Quản lý ứng viên nộp hồ sơ (Applicants), xem CV ứng viên.<br>• Phê duyệt trạng thái ứng viên (Đã xem, Phù hợp, Từ chối).<br>• Ví Token nhà tuyển dụng (Wallet, Điểm danh nhận Token mỗi ngày, Mua Token).<br>• Quản trị Admin: Duyệt/Từ chối tin tuyển dụng, Quản lý tài khoản User/Employer, Duyệt lệnh nạp Token. | `TS_EMP_xxx` / `TC_EMP_xxx`<br>`TS_ADM_xxx` / `TC_ADM_xxx` |

---

## III. CHI TIẾT 10 SCENARIOS GỢI Ý CHO TỪNG BẠN (MỖI BẠN ~50 TEST CASES)

### 👤 Bạn 1: Phân hệ Xác thực & Hồ sơ cá nhân (Candidate & Auth)
1. **`TS_AUTH_001` - Đăng ký tài khoản ứng viên (5 TCs):**
   * Nhập đầy đủ thông tin hợp lệ -> Đăng ký thành công, chuyển sang bước nhập OTP.
   * Đăng ký với Email đã tồn tại trong hệ thống -> Báo lỗi email đã được sử dụng.
   * Đăng ký với Mật khẩu yếu (< 6 ký tự hoặc không có chữ/số) -> Báo lỗi độ phức tạp mật khẩu.
   * Nhập Mật khẩu xác nhận không khớp với Mật khẩu -> Báo lỗi xác nhận mật khẩu.
   * Để trống các trường bắt buộc (Họ tên, Email, Mật khẩu) -> Hiển thị validation báo lỗi dưới từng ô.
2. **`TS_AUTH_002` - Xác thực mã OTP qua Email (`VerifyOtp`, `ResendOtp`) (4 TCs):**
   * Nhập đúng mã OTP còn hạn -> Kích hoạt tài khoản thành công, chuyển hướng trang Login.
   * Nhập sai mã OTP -> Báo lỗi mã OTP không chính xác.
   * Nhập mã OTP đã hết hạn -> Báo lỗi mã OTP đã hết hiệu lực.
   * Bấm nút "Gửi lại mã OTP" -> Hệ thống tạo OTP mới và hiển thị thông báo đã gửi lại.
3. **`TS_AUTH_003` - Đăng nhập hệ thống (5 TCs):**
   * Đăng nhập thành công với Email & Password hợp lệ.
   * Đăng nhập thất bại khi sai Mật khẩu.
   * Đăng nhập thất bại khi Email chưa từng đăng ký.
   * Đăng nhập thất bại khi tài khoản chưa kích hoạt OTP.
   * Phân quyền chuyển hướng: Ứng viên đăng nhập về trang chủ, Admin đăng nhập về trang quản trị `/Admin`.
4. **`TS_AUTH_004` - Quên mật khẩu & Đặt lại mật khẩu (`ForgotPassword`, `ResetPassword`) (4 TCs):**
   * Gửi yêu cầu quên mật khẩu với email tồn tại -> Gửi email reset link/OTP thành công.
   * Gửi yêu cầu với email không tồn tại -> Báo lỗi email không có trong hệ thống.
   * Đặt lại mật khẩu mới hợp lệ -> Đổi thành công, dùng mật khẩu mới đăng nhập được.
   * Đặt lại mật khẩu với xác nhận mật khẩu không trùng khớp -> Báo lỗi không khớp.
5. **`TS_AUTH_005` - Đăng xuất & Bảo mật phiên (3 TCs):**
   * Bấm nút Đăng xuất -> Hủy session, chuyển về trang chủ/login.
   * Bấm nút Back trên trình duyệt sau khi đã logout -> Không được phép thao tác các trang yêu cầu đăng nhập.
   * Hết hạn phiên đăng nhập (Session Timeout) -> Tự động redirect về trang login khi thực hiện thao tác mới.
6. **`TS_PROF_001` - Cập nhật thông tin cá nhân (6 TCs):**
   * Cập nhật thông tin thành công với đầy đủ dữ liệu hợp lệ.
   * Bỏ trống trường bắt buộc (Họ và tên).
   * Nhập Số điện thoại sai định dạng (chứa chữ cái, < 10 số hoặc > 11 số).
   * Kiểm tra trường Email ở chế độ chỉ đọc (Readonly), không cho người dùng sửa trực tiếp.
   * Chọn ngày sinh trong tương lai -> Báo lỗi ngày sinh không hợp lệ.
   * Nhập trường Họ tên có chứa ký tự đặc biệt hoặc mã HTML/Script (XSS check).
7. **`TS_PROF_002` - Thay đổi ảnh đại diện Avatar (5 TCs):**
   * Tải ảnh đại diện hợp lệ định dạng JPG/PNG dung lượng < 2MB -> Cập nhật thành công, đổi ảnh trên Header.
   * Tải file không phải hình ảnh (.pdf, .docx, .exe) -> Báo lỗi định dạng file không hỗ trợ.
   * Tải ảnh vượt quá dung lượng tối đa (> 5MB) -> Báo lỗi file quá dung lượng.
   * Xem trước (Preview) ảnh trước khi lưu.
   * Xóa ảnh đại diện -> Hệ thống quay về avatar mặc định.
8. **`TS_PROF_003` - Quản lý tệp CV xin việc (7 TCs):**
   * Tải lên file CV mới định dạng `.pdf` hợp lệ (< 5MB) -> Tải lên thành công, xuất hiện trong danh sách CV.
   * Tải lên file CV mới định dạng `.docx` hợp lệ -> Tải lên thành công.
   * Tải lên file có dung lượng vượt quá 5MB -> Báo lỗi kích thước file vượt quá giới hạn.
   * Tải lên file sai phần mở rộng (.zip, .rar, .exe) -> Báo lỗi định dạng không hợp lệ.
   * Đặt 1 CV làm "CV chính" (Default CV) -> Hệ thống đánh dấu đúng CV chính.
   * Xóa một file CV trong danh sách -> Xác nhận xóa thành công, biến mất khỏi danh sách.
   * Tải xuống (Download) file CV đã tải lên -> File tải về nguyên vẹn, mở đọc bình thường.
9. **`TS_PROF_004` - Quản lý Kỹ năng, Học vấn & Kinh nghiệm làm việc (6 TCs):**
   * Thêm mới một kỹ năng từ danh sách gợi ý.
   * Xóa một kỹ năng đã thêm.
   * Thêm một mục Kinh nghiệm làm việc với đầy đủ Công ty, Vị trí, Thời gian bắt đầu - kết thúc.
   * Báo lỗi khi Ngày bắt đầu lớn hơn Ngày kết thúc trong phần kinh nghiệm.
   * Bỏ trống trường Tên công ty hoặc Vị trí đảm nhiệm.
   * Thêm/Sửa thông tin Học vấn (Trường đại học, Chuyên ngành, Năm tốt nghiệp).
10. **`TS_PROF_005` - Xem lịch sử công việc đã ứng tuyển (`MyApplications`) (5 TCs):**
    * Hiển thị đầy đủ danh sách các bài tuyển dụng mà tài khoản đã bấm nộp hồ sơ.
    * Kiểm tra thông tin hiển thị trên mỗi dòng: Tên công việc, Tên công ty, Ngày nộp, Trạng thái (Đang chờ / Đã xem / Phù hợp / Từ chối).
    * Bấm vào tên công việc -> Chuyển hướng đúng đến trang chi tiết bài đăng đó.
    * Xem lại CV đã dùng để nộp vào bài tuyển dụng đó.
    * Kiểm tra giao diện khi tài khoản mới chưa ứng tuyển công việc nào -> Hiển thị thông báo "Bạn chưa ứng tuyển công việc nào".

---

### 👤 Bạn 2: Phân hệ Việc làm, Khóa học & Nhắn tin (Jobs, Courses & Chat)
1. **`TS_JOB_001` - Tìm kiếm việc làm cơ bản (5 TCs):**
   * Tìm kiếm với từ khóa tồn tại (VD: ".NET", "Tester") -> Trả về danh sách công việc phù hợp.
   * Tìm kiếm với từ khóa không tồn tại -> Hiển thị thông báo "Không tìm thấy công việc phù hợp".
   * Tìm kiếm theo Địa điểm (Chọn TPHCM, Hà Nội) -> Lọc đúng công việc tại khu vực đó.
   * Tìm kiếm với từ khóa có khoảng trắng đầu/cuối hoặc ký tự đặc biệt -> Hệ thống tự chuẩn hóa không bị lỗi.
   * Để trống ô tìm kiếm và bấm Search -> Trả về toàn bộ danh sách công việc hiện có.
2. **`TS_JOB_002` - Bộ lọc việc làm nâng cao (5 TCs):**
   * Lọc việc làm theo khoảng Mức lương (Dưới 10 triệu, 10 - 20 triệu, Thỏa thuận).
   * Lọc theo Ngành nghề (CNTT, Kinh doanh, Marketing).
   * Lọc theo Hình thức làm việc (Toàn thời gian, Bán thời gian, Remote).
   * Lọc theo Yêu cầu kinh nghiệm (Không yêu cầu, 1 năm, 2-3 năm).
   * Kết hợp đồng thời nhiều bộ lọc (Ngành CNTT + TPHCM + Lương > 15 triệu).
3. **`TS_JOB_003` - Phân trang & Sắp xếp danh sách việc làm (4 TCs):**
   * Bấm chuyển trang 2, 3 -> Tải đúng danh sách của trang tiếp theo mà không mất bộ lọc.
   * Bấm nút Next / Previous trên thanh phân trang.
   * Sắp xếp theo "Mới nhất" -> Các tin tuyển dụng vừa đăng hiển thị lên đầu.
   * Sắp xếp theo "Mức lương cao nhất" -> Các tin có lương cao nhất hiển thị lên đầu.
4. **`TS_JOB_004` - Xem chi tiết bài tuyển dụng (`Job/Details`) (4 TCs):**
   * Xem bài tuyển dụng đang mở -> Hiển thị đầy đủ Tiêu đề, Công ty, Lương, Hạn nộp, Mô tả, Yêu cầu, Nút ứng tuyển.
   * Xem bài tuyển dụng đã hết hạn nộp -> Nút ứng tuyển bị vô hiệu hóa hoặc đổi thành "Hết hạn nộp".
   * Bấm vào tên công ty trên bài đăng -> Chuyển sang trang xem hồ sơ công ty.
   * Kiểm tra bài đăng có tồn tại trong CSDL hay không (Nhập URL với ID không tồn tại `/Job/Details/999999` -> Hiển thị 404).
5. **`TS_JOB_005` - Lưu việc làm yêu thích (`SavedJobs`) (5 TCs):**
   * Bấm vào biểu tượng Tim/Lưu bài viết khi đã đăng nhập -> Lưu thành công, biểu tượng đổi màu.
   * Bấm lần 2 vào biểu tượng Tim -> Hủy lưu thành công.
   * Truy cập trang "Công việc đã lưu" (`/Job/SavedJobs`) -> Hiển thị đúng danh sách việc làm đã bấm lưu.
   * Bỏ lưu trực tiếp từ trang danh sách việc làm đã lưu.
   * Chưa đăng nhập bấm nút Lưu -> Chuyển hướng người dùng về trang đăng nhập.
6. **`TS_JOB_006` - Nộp đơn ứng tuyển công việc (`ApplyJob`) (8 TCs):**
   * Nộp đơn thành công khi chọn CV có sẵn trong hồ sơ và nhập Thư giới thiệu (Cover Letter).
   * Nộp đơn thành công bằng cách tải lên file CV trực tiếp từ máy tính.
   * Nộp đơn không kèm Thư giới thiệu (nếu trường này không bắt buộc) -> Vẫn thành công.
   * Báo lỗi khi không chọn CV có sẵn và cũng không tải file CV lên.
   * Báo lỗi khi tải file CV đính kèm vượt quá 5MB hoặc sai định dạng file.
   * Chặn nộp trùng lặp: Đã ứng tuyển bài này rồi, bấm ứng tuyển lại -> Hiển thị thông báo "Bạn đã ứng tuyển công việc này rồi".
   * Chưa đăng nhập bấm nút "Ứng tuyển ngay" -> Bắt chuyển hướng về trang Login, sau khi login quay lại trang job.
   * Nộp đơn vào bài viết đã quá hạn nộp hồ sơ -> Hệ thống chặn và báo bài tuyển dụng đã đóng.
7. **`TS_CRS_001` - Tìm kiếm và lọc khóa học (`Course/Index`) (5 TCs):**
   * Tìm khóa học theo tên hoặc từ khóa liên quan.
   * Lọc khóa học theo hình thức đào tạo (Online, Offline).
   * Lọc khóa học theo mức học phí (Miễn phí / Có phí).
   * Xem chi tiết thông tin khóa học (Giảng viên, Nội dung học, Học phí, Lịch học).
   * Tìm kiếm với từ khóa không có khóa học nào -> Hiển thị thông báo không có kết quả.
8. **`TS_CRS_002` - Đăng ký khóa học (`Course/Register`) (4 TCs):**
   * Đăng ký khóa học thành công với thông tin học viên hợp lệ.
   * Đăng ký khóa học khi chưa đăng nhập -> Chuyển hướng yêu cầu đăng nhập.
   * Đăng ký trùng lặp: Đã đăng ký khóa này rồi bấm đăng ký lại -> Báo đã đăng ký trước đó.
   * Kiểm tra chuyển hướng hoặc xác nhận thanh toán/liên hệ từ trung tâm đào tạo.
9. **`TS_CHAT_001` - Khởi tạo cuộc trò chuyện với nhà tuyển dụng (4 TCs):**
   * Bấm nút "Nhắn tin" từ trang bài đăng tuyển dụng -> Mở giao diện chat với đúng nhà tuyển dụng đó.
   * Mở lại cuộc trò chuyện cũ -> Hiển thị toàn bộ lịch sử tin nhắn trước đó.
   * Hiển thị danh sách các cuộc hội thoại ở thanh bên trái (tên công ty, tin nhắn gần nhất, thời gian).
   * Đánh dấu tin nhắn chưa đọc / đã đọc khi bấm vào hội thoại.
10. **`TS_CHAT_002` - Gửi và nhận tin nhắn trò chuyện (6 TCs):**
    * Gửi tin nhắn văn bản ngắn bình thường -> Tin nhắn xuất hiện ngay trong khung chat.
    * Gửi tin nhắn dài nhiều đoạn văn.
    * Báo lỗi / Vô hiệu hóa nút gửi khi khung nhập tin nhắn để trống hoặc chỉ có phím Space.
    * Gửi tin nhắn chứa đường dẫn liên kết (URL) -> Đường dẫn hiển thị dạng link click được.
    * Kiểm tra hiển thị timestamp (giờ:phút) của từng tin nhắn.
    * Cuộn tự động xuống tin nhắn mới nhất khi có tin nhắn mới đến.

---

### 👤 Bạn 3: Phân hệ Nhà tuyển dụng & Quản trị Admin (Employer & Admin)
1. **`TS_EMP_001` - Quản lý hồ sơ doanh nghiệp (6 TCs):**
   * Cập nhật thông tin công ty thành công (Tên, Mã số thuế, Website, Quy mô nhân sự, Địa chỉ, Giới thiệu).
   * Tải lên Logo công ty hợp lệ (PNG/JPG < 2MB).
   * Tải Logo sai định dạng hoặc dung lượng vượt mức quy định.
   * Bỏ trống các trường bắt buộc (Tên công ty, Địa chỉ trụ sở).
   * Nhập URL website công ty sai định dạng (thiếu `http://` hoặc tên miền không hợp lệ).
   * Kiểm tra thông tin công ty sau khi lưu được cập nhật chính xác trên trang chi tiết công ty công khai.
2. **`TS_EMP_002` - Đăng tin tuyển dụng mới (`Employer/CreateJob`) (7 TCs):**
   * Đăng tin tuyển dụng thành công với đầy đủ thông tin hợp lệ -> Trừ Token đăng tin theo quy định, tin vào trạng thái Chờ duyệt.
   * Để trống các trường bắt buộc (Tiêu đề, Ngành nghề, Địa điểm làm việc, Hạn nộp).
   * Chọn Hạn nộp hồ sơ ở quá khứ hoặc trước ngày hiện tại -> Báo lỗi ngày hết hạn không hợp lệ.
   * Nhập Mức lương tối thiểu lớn hơn Mức lương tối đa -> Báo lỗi khoảng lương không hợp lệ.
   * Nhập Số lượng tuyển dụng là số âm hoặc bằng 0 -> Báo lỗi số lượng phải lớn hơn 0.
   * Đăng tin khi số dư Token trong ví không đủ -> Chặn đăng tin và hiển thị thông báo "Bạn không đủ Token, vui lòng nạp thêm".
   * Kiểm tra định dạng trường nhập mô tả công việc (Text Editor) hỗ trợ gạch đầu dòng, in đậm.
3. **`TS_EMP_003` - Chỉnh sửa và Xóa tin tuyển dụng (5 TCs):**
   * Chỉnh sửa nội dung tin tuyển dụng đã đăng -> Lưu thành công và thông tin được cập nhật.
   * Gia hạn ngày hết hạn của bài tuyển dụng.
   * Đóng/Ẩn tin tuyển dụng (Chuyển trạng thái sang Tạm dừng nhận hồ sơ).
   * Xóa một tin tuyển dụng -> Hiển thị popup xác nhận xóa, sau khi xóa không còn hiển thị ngoài trang tìm việc.
   * Kiểm tra bảo mật: Nhà tuyển dụng A không thể sửa/xóa tin tuyển dụng của Nhà tuyển dụng B (đổi ID trên URL).
4. **`TS_EMP_004` - Quản lý danh sách ứng viên nộp hồ sơ (`Applicants`) (5 TCs):**
   * Xem danh sách tất cả ứng viên đã nộp hồ sơ vào từng tin tuyển dụng.
   * Tải xuống và mở xem tệp CV của ứng viên.
   * Lọc danh sách ứng viên theo trạng thái (Tất cả / Chờ duyệt / Phù hợp / Bị loại).
   * Tìm kiếm ứng viên theo tên hoặc email trong danh sách nộp đơn.
   * Kiểm tra khi bài đăng chưa có ứng viên nào nộp -> Hiển thị "Chưa có ứng viên nào ứng tuyển".
5. **`TS_EMP_005` - Phê duyệt trạng thái ứng viên (5 TCs):**
   * Chuyển trạng thái ứng viên từ "Chờ xử lý" sang "Đã xem".
   * Chuyển trạng thái ứng viên sang "Phù hợp / Mời phỏng vấn".
   * Chuyển trạng thái ứng viên sang "Từ chối / Không phù hợp".
   * Kiểm tra phía ứng viên: Ứng viên xem lại trong `MyApplications` thấy trạng thái được cập nhật tương ứng.
   * Gửi phản hồi / ghi chú đánh giá ứng viên.
6. **`TS_EMP_006` - Quản lý Ví Token và Điểm danh hàng ngày (`Wallet`) (5 TCs):**
   * Xem số dư Token hiện có trong tài khoản nhà tuyển dụng.
   * Bấm "Điểm danh hàng ngày" (`ClaimDailyToken`) -> Được cộng Token thưởng, thông báo thành công.
   * Bấm điểm danh lần thứ 2 trong cùng một ngày -> Báo lỗi "Bạn đã nhận thưởng điểm danh hôm nay rồi".
   * Kiểm tra bảng lịch sử giao dịch Token: Ghi nhận chính xác các lần cộng/trừ token (Đăng tin, Điểm danh, Nạp tiền).
   * Phân trang lịch sử giao dịch ví.
7. **`TS_EMP_007` - Mua gói Token (`BuyToken`) (4 TCs):**
   * Chọn gói nạp Token (Gói 100 token, 500 token, 1000 token) -> Tạo yêu cầu nạp thành công.
   * Kiểm tra giao dịch vừa tạo ở trạng thái "Chờ duyệt" (Pending).
   * Hủy yêu cầu nạp token đang chờ duyệt.
   * Kiểm tra hiển thị thông tin chuyển khoản / quét mã QR thanh toán.
8. **`TS_ADM_001` - Quản trị tài khoản người dùng & Doanh nghiệp (`Admin`) (5 TCs):**
   * Xem danh sách toàn bộ tài khoản ứng viên (`Admin/Users`) và tài khoản nhà tuyển dụng (`Admin/Employers`).
   * Khóa tài khoản người dùng vi phạm quy định -> Tài khoản bị khóa không đăng nhập được nữa.
   * Mở khóa tài khoản đã bị khóa -> Đăng nhập lại bình thường.
   * Tìm kiếm tài khoản theo Email hoặc Họ tên.
   * Xem chi tiết thông tin hồ sơ của một doanh nghiệp trong trang quản trị.
9. **`TS_ADM_002` - Duyệt bài đăng tuyển dụng (`Admin/Jobs`) (5 TCs):**
   * Xem danh sách các bài tuyển dụng đang ở trạng thái Chờ duyệt.
   * Admin bấm "Duyệt" bài đăng (`ApproveJob`) -> Bài chuyển sang trạng thái "Đã duyệt", xuất hiện ngoài trang chủ tìm kiếm việc làm.
   * Admin bấm "Từ chối" bài đăng (`RejectJob`) kèm nhập lý do -> Bài chuyển sang "Bị từ chối", gửi thông báo lý do về cho Employer.
   * Admin xóa bài tuyển dụng vi phạm quy chế.
   * Lọc danh sách bài đăng theo trạng thái: Tất cả / Chờ duyệt / Đã duyệt / Bị từ chối.
10. **`TS_ADM_003` - Phê duyệt giao dịch nạp Token (`Admin/TokenTransactions`) (4 TCs):**
    * Xem danh sách các giao dịch nạp token đang chờ xử lý (`Pending`).
    * Admin bấm "Duyệt giao dịch" (`ApproveTransaction`) -> Hệ thống tự động cộng Token vào ví của Employer tương ứng, trạng thái chuyển "Thành công".
    * Admin bấm "Từ chối giao dịch" (`RejectTransaction`) -> Không cộng token, trạng thái chuyển "Thất bại".
    * Lọc các giao dịch nạp theo trạng thái (Pending, Approved, Rejected).

---

## IV. BỘ KHUNG 5 GÓC NHÌN ĐỂ VIẾT TEST CASE KHÔNG BỊ BÍ Ý TƯỞNG

Mỗi khi gặp một màn hình form hoặc nút bấm, các bạn chỉ cần lần lượt đi qua 5 góc nhìn này là sẽ có ngay 4 đến 6 Test Cases:

1. **Happy Path (Trường hợp đúng):**
   * Nhập đầy đủ, chuẩn xác dữ liệu -> Kết quả thành công, chuyển hướng trang, báo màu xanh.
2. **Required Field (Bỏ trống trường bắt buộc):**
   * Bỏ trống ô này ô kia và bấm Submit -> Hệ thống chặn lại, hiển thị thông báo validation màu đỏ dưới ô tương ứng.
3. **Format Validation (Sai định dạng dữ liệu):**
   * Email thiếu ký tự `@`, SĐT gõ chữ cái, Mật khẩu quá ngắn, Ngày kết thúc nhỏ hơn ngày bắt đầu.
4. **Boundary & File (Giá trị biên & Tệp đính kèm):**
   * Ký tự cực đại (gõ 500 ký tự vào ô họ tên), tải file vượt quá 5MB, tải file sai đuôi (.exe, .zip thay vì .pdf, .docx, .png).
5. **Business Logic & Permission (Quy tắc nghiệp vụ & Phân quyền):**
   * Nộp đơn 2 lần vào cùng 1 việc làm, chưa login bấm nộp đơn, Employer xem hồ sơ của công ty khác, điểm danh nhận token 2 lần trong ngày.

---

## V. QUY ƯỚC ĐIỀN BẢNG EXCEL MẪU CỦA CÔ

### Sheet 1: `Test Scenarios`
* **Scenario ID:** `TS_[MODULE]_[STT]` (VD: `TS_AUTH_001`, `TS_JOB_001`, `TS_EMP_001`).
* **Module / Feature:** Ghi rõ tên phân hệ (Authentication, Candidate Profile, Job Search, Employer, Admin...).
* **Test Scenario Description:** Mục tiêu kiểm tra tổng quát (VD: *"Kiểm tra luồng đăng ký tài khoản ứng viên mới"*).
* **Test Type:** Điền một trong các loại: `Positive / Functional`, `Negative / Functional`, `Security / Functional`, `UI / Usability`, `Boundary Value`.
* **Priority:** `High`, `Medium`, `Low`.
* **Expected Outcome:** Kết quả mong đợi tổng quát của kịch bản.
* **Associated Test Cases:** Ghi danh sách mã TC thuộc về Scenario này, ngăn cách bởi dấu phẩy (VD: `"TC_AUTH_001, TC_AUTH_002, TC_AUTH_003, TC_AUTH_004, TC_AUTH_005"`).

### Sheet 2: `Test Cases`
* **TC ID:** `TC_[MODULE]_[STT]` (VD: `TC_AUTH_001`, `TC_JOB_001`, `TC_EMP_001`).
* **Scenario ID:** Điền đúng mã Scenario cha tương ứng ở Sheet 1.
* **Module:** Tên Module viết gọn (Auth, Profile, Job, Employer, Admin).
* **Test Description:** Mô tả cụ thể trường hợp test (VD: *"Đăng ký thất bại khi nhập mật khẩu xác nhận không khớp"*).
* **Pre-conditions:** Tiền điều kiện trước khi thực hiện bước 1 (VD: *"1. Đang ở màn hình đăng ký (/Auth/Register). 2. Chưa đăng nhập tài khoản nào."*).
* **Test Steps:** Các bước cụ thể:
  ```text
  1. Nhập Họ và tên: "Nguyen Van A".
  2. Nhập Email: "test@gmail.com".
  3. Nhập Mật khẩu: "123456@Abc".
  4. Nhập Xác nhận mật khẩu: "WrongPass123".
  5. Bấm nút "Đăng ký".
  ```
* **Test Data:** Tóm tắt dữ liệu kiểm thử (VD: `Email: test@gmail.com, Password: 123456@Abc, Confirm: WrongPass123`).
* **Expected Result:** Kết quả mong đợi chi tiết (VD: *"Hệ thống không gửi request đăng ký, hiển thị thông báo lỗi dưới ô Xác nhận mật khẩu: 'Mật khẩu xác nhận không trùng khớp'."*).
* **Actual Result:** Kết quả chạy thực tế trên máy tính (VD: *"Hiển thị đúng câu báo lỗi như mong đợi."*).
* **Status:** `Pass` (Đạt), `Fail` (Lỗi), `Blocked` (Bị chặn chưa test được), hoặc `Not Run`.
* **Defect ID:** Nếu Status là `Fail` thì đặt mã lỗi (VD: `BUG-001`, `BUG-002`). Nếu `Pass` thì điền dấu `-`.

---

## VI. CHECKLIST CẦN RÀ SOÁT TRƯỚC KHI NỘP CHO GIẢNG VIÊN

- [ ] Cả 3 thành viên đã hoàn thành đủ tối thiểu 50 Test Cases (Tổng cộng cả nhóm $\ge$ 150 Test Cases).
- [ ] Tất cả các `Scenario ID` được liên kết chính xác giữa Sheet 1 (`Test Scenarios`) và Sheet 2 (`Test Cases`).
- [ ] Mỗi Test Case đều có đầy đủ dữ liệu Test Data và các bước Test Steps cụ thể, không viết chung chung.
- [ ] Điền đầy đủ cột `Tác giả`, `Người thiết kế`, `Tester/Executor` theo họ tên thật của từng thành viên.
- [ ] File được lưu đúng định dạng `.xlsx` theo quy định đặt tên file của giáo viên.
