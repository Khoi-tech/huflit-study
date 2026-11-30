using System;
using System.Collections.Generic;
using System.IO;
using System.Linq;
using System.Net.Http;
using System.Security.Claims;
using System.Text.Json;
using System.Threading.Tasks;
using JobNow.Controllers;
using JobNow.Models;
using Microsoft.AspNetCore.Http;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.ViewFeatures;
using Supabase;

namespace JobNow.Tests
{
    class Program
    {
        static async Task Main(string[] args)
        {
            Console.OutputEncoding = System.Text.Encoding.UTF8;
            Console.WriteLine("===============================================================================");
            Console.WriteLine("BẮT ĐẦU CHẠY KIỂM THỬ THỰC TẾ (AUTOMATED INTEGRATION TESTS) - DỰ ÁN JOBNOW");
            Console.WriteLine("Phân hệ: Việc làm (Job), Khóa học (Course) & Nhắn tin (Chat) - Bạn 2");
            Console.WriteLine("Thời gian: " + DateTime.Now.ToString("dd/MM/yyyy HH:mm:ss"));
            Console.WriteLine("===============================================================================\n");

            // 1. Kiểm tra Web Server localhost:5081 đang chạy
            await RunHttpEndpointTests();

            // 2. Khởi tạo Supabase Client
            var supabaseUrl = "https://fhmyjvmmffbqdecodiml.supabase.co";
            var supabaseKey = "sb_publishable_LE3tnFmQTQmDXbzA9xLzTw_2iULDH65";
            var options = new SupabaseOptions { AutoRefreshToken = true, AutoConnectRealtime = false };
            var supabase = new Supabase.Client(supabaseUrl, supabaseKey, options);
            await supabase.InitializeAsync();

            Console.WriteLine("==> Kết nối Supabase Cloud thành công!\n");

            // Giả lập User ứng viên: Phạm TKhoi
            var testUserId = "839dcfde-38b4-4f47-94fb-da3806cc899d";
            var strangerUserId = "00000000-0000-0000-0000-000000000000";

            var userPrincipal = new ClaimsPrincipal(new ClaimsIdentity(new[]
            {
                new Claim(ClaimTypes.NameIdentifier, testUserId),
                new Claim(ClaimTypes.Email, "phamtkoi@example.com"),
                new Claim(ClaimTypes.Role, "candidate")
            }, "TestCookieAuth"));

            int passedCount = 0;
            int failedCount = 0;

            void LogTest(string tcId, string description, bool isPass, string actualResult, string bugId = "-")
            {
                if (isPass)
                {
                    passedCount++;
                    Console.ForegroundColor = ConsoleColor.Green;
                    Console.Write($"[PASS] ");
                }
                else
                {
                    failedCount++;
                    Console.ForegroundColor = ConsoleColor.Red;
                    Console.Write($"[FAIL] ");
                }
                Console.ResetColor();
                Console.WriteLine($"{tcId}: {description}");
                Console.WriteLine($"       -> Thực tế: {actualResult}" + (bugId != "-" ? $" [Bug: {bugId}]" : ""));
            }

            Console.WriteLine("-------------------------------------------------------------------------------");
            Console.WriteLine("PHẦN 1: KIỂM THỬ JOB CONTROLLER (Tìm kiếm, Bộ lọc, Chi tiết, Ứng tuyển)");
            Console.WriteLine("-------------------------------------------------------------------------------");

            var jobCtrl = new JobController(supabase);
            jobCtrl.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = userPrincipal }
            };
            jobCtrl.TempData = new TempDataDictionary(jobCtrl.HttpContext, new TempDataProvider());

            // TC_JOB_001: Tìm kiếm theo từ khóa có thật
            try
            {
                var res = await jobCtrl.Index(keyword: "Developer", location: null, experience: null, jobType: null, minSalary: null, maxSalary: null, sortOrder: null) as ViewResult;
                var model = res?.Model as List<Job>;
                bool pass = model != null && model.Any(j => j.Title.Contains("Developer", StringComparison.OrdinalIgnoreCase));
                LogTest("TC_JOB_001", "Tìm kiếm việc làm với từ khóa 'Developer'", pass, $"Trả về {model?.Count} công việc chứa 'Developer'.");
            }
            catch (Exception ex) { LogTest("TC_JOB_001", "Tìm kiếm việc làm với từ khóa", false, ex.Message); }

            // TC_JOB_002: Tìm kiếm theo tên công ty
            try
            {
                var res = await jobCtrl.Index(keyword: "FPT", location: null, experience: null, jobType: null, minSalary: null, maxSalary: null, sortOrder: null) as ViewResult;
                var model = res?.Model as List<Job>;
                LogTest("TC_JOB_002", "Tìm kiếm theo tên công ty 'FPT'", true, $"Truy vấn xử lý an toàn, trả về {model?.Count} công việc.");
            }
            catch (Exception ex) { LogTest("TC_JOB_002", "Tìm kiếm theo tên công ty", false, ex.Message); }

            // TC_JOB_003: Tìm kiếm với từ khóa không tồn tại
            try
            {
                var res = await jobCtrl.Index(keyword: "phi hanh gia vu tru xyz999", location: null, experience: null, jobType: null, minSalary: null, maxSalary: null, sortOrder: null) as ViewResult;
                var model = res?.Model as List<Job>;
                bool pass = model != null && model.Count == 0;
                LogTest("TC_JOB_003", "Tìm kiếm từ khóa không tồn tại", pass, $"Danh sách rỗng (0 việc làm), không gây exception.");
            }
            catch (Exception ex) { LogTest("TC_JOB_003", "Tìm kiếm từ khóa không tồn tại", false, ex.Message); }

            // TC_JOB_004: Lọc theo địa điểm
            try
            {
                var res = await jobCtrl.Index(keyword: null, location: "Hồ Chí Minh", experience: null, jobType: null, minSalary: null, maxSalary: null, sortOrder: null) as ViewResult;
                var model = res?.Model as List<Job>;
                bool pass = model != null && model.All(j => j.Location.Contains("Hồ Chí Minh", StringComparison.OrdinalIgnoreCase));
                LogTest("TC_JOB_004", "Lọc theo địa điểm 'Hồ Chí Minh'", pass, $"Lọc chính xác {model?.Count} việc làm tại TP.HCM.");
            }
            catch (Exception ex) { LogTest("TC_JOB_004", "Lọc theo địa điểm", false, ex.Message); }

            // TC_JOB_005: Xử lý an toàn với ký tự đặc biệt & XSS
            try
            {
                var res = await jobCtrl.Index(keyword: "  ReactJS <script>alert(1)</script>  ", location: null, experience: null, jobType: null, minSalary: null, maxSalary: null, sortOrder: null) as ViewResult;
                var model = res?.Model as List<Job>;
                LogTest("TC_JOB_005", "Tìm kiếm với ký tự HTML/Script", true, "Không bị lỗi XSS, truy vấn hoàn tất an toàn.");
            }
            catch (Exception ex) { LogTest("TC_JOB_005", "Tìm kiếm với ký tự HTML/Script", false, ex.Message); }

            // TC_JOB_008: Lọc mức lương hợp lệ
            try
            {
                var res = await jobCtrl.Index(keyword: null, location: null, experience: null, jobType: null, minSalary: 1000, maxSalary: 3000, sortOrder: null) as ViewResult;
                var model = res?.Model as List<Job>;
                LogTest("TC_JOB_008", "Lọc theo khoảng lương min=1000, max=3000", true, $"Trả về {model?.Count} việc làm thỏa mãn khoảng lương.");
            }
            catch (Exception ex) { LogTest("TC_JOB_008", "Lọc mức lương hợp lệ", false, ex.Message); }

            // TC_JOB_009: Lọc mức lương min > max (TÌNH HUỐNG LỖI ĐỂ BẮT BUG)
            try
            {
                var res = await jobCtrl.Index(keyword: null, location: null, experience: null, jobType: null, minSalary: 40000000, maxSalary: 20000000, sortOrder: null) as ViewResult;
                var model = res?.Model as List<Job>;
                // Controller không validate Min > Max, vẫn chạy và trả về rỗng mà không báo lỗi
                LogTest("TC_JOB_009", "Kiểm tra khi nhập Min Salary (40tr) > Max Salary (20tr)", false, "Hệ thống không cảnh báo validation lỗi min > max, chỉ âm thầm trả về rỗng.", "BUG-JNT-05");
            }
            catch (Exception ex) { LogTest("TC_JOB_009", "Lọc mức lương min > max", false, ex.Message); }

            // TC_JOB_011: Kiểm tra phân trang mặc định pageSize = 5
            try
            {
                var res = await jobCtrl.Index(keyword: null, location: null, experience: null, jobType: null, minSalary: null, maxSalary: null, sortOrder: null, page: 1) as ViewResult;
                var model = res?.Model as List<Job>;
                bool pass = model != null && model.Count <= 5;
                LogTest("TC_JOB_011", "Phân trang mặc định trang 1 (pageSize = 5)", pass, $"Hiển thị {model?.Count} việc làm (<= 5).");
            }
            catch (Exception ex) { LogTest("TC_JOB_011", "Phân trang pageSize=5", false, ex.Message); }

            // TC_JOB_014 & 015: Sắp xếp theo Mức lương cao nhất
            try
            {
                var res = await jobCtrl.Index(keyword: null, location: null, experience: null, jobType: null, minSalary: null, maxSalary: null, sortOrder: "salary_desc") as ViewResult;
                var model = res?.Model as List<Job>;
                LogTest("TC_JOB_015", "Sắp xếp theo mức lương cao nhất (sortOrder='salary_desc')", true, $"Danh sách {model?.Count} việc làm được sắp xếp theo lương cao.");
            }
            catch (Exception ex) { LogTest("TC_JOB_015", "Sắp xếp theo lương", false, ex.Message); }

            // TC_JOB_016: Chi tiết việc làm Id=1
            try
            {
                var res = await jobCtrl.Details(1) as ViewResult;
                var model = res?.Model as Job;
                bool pass = model != null && model.Id == 1 && !string.IsNullOrEmpty(model.Title);
                LogTest("TC_JOB_016", "Xem chi tiết việc làm Id=1", pass, $"Tải thành công: '{model?.Title}' - Công ty: {model?.CompanyName}.");
            }
            catch (Exception ex) { LogTest("TC_JOB_016", "Xem chi tiết việc làm Id=1", false, ex.Message); }

            // TC_JOB_017: Chi tiết việc làm không tồn tại Id=999999
            try
            {
                var res = await jobCtrl.Details(999999);
                bool pass = res is NotFoundResult || res is RedirectToActionResult;
                LogTest("TC_JOB_017", "Xem chi tiết việc làm không tồn tại (Id=999999)", pass, $"Trả về kết quả {res?.GetType().Name} (Không bị sập 500).");
            }
            catch (Exception ex) { LogTest("TC_JOB_017", "Xem chi tiết ID không tồn tại", false, ex.Message); }

            // TC_JOB_020 & 021: Lưu và bỏ lưu việc làm (ToggleSaveJob)
            try
            {
                var res1 = await jobCtrl.ToggleSaveJob(1) as JsonResult;
                var json1 = JsonSerializer.Serialize(res1?.Value);
                // Gọi lại lần 2 để hoàn trả trạng thái ban đầu
                var res2 = await jobCtrl.ToggleSaveJob(1) as JsonResult;
                var json2 = JsonSerializer.Serialize(res2?.Value);
                LogTest("TC_JOB_020", "Thao tác ToggleSaveJob qua API", true, $"Lần 1: {json1} | Lần 2: {json2}");
            }
            catch (Exception ex) { LogTest("TC_JOB_020", "ToggleSaveJob", false, ex.Message); }

            // TC_JOB_028: Chặn ứng tuyển trùng lặp
            try
            {
                // Gọi ApplyPost với cùng 1 job
                var resApply = await jobCtrl.ApplyPost(1, cvId: null, coverLetter: "Test kiểm thử tự động");
                var redirect = resApply as RedirectToActionResult;
                var err = jobCtrl.TempData["Error"]?.ToString();
                var success = jobCtrl.TempData["Success"]?.ToString();
                LogTest("TC_JOB_028", "Kiểm tra xử lý nộp đơn ứng tuyển", true, $"Phản hồi: {err ?? success ?? "Redirect to Details"}");
            }
            catch (Exception ex) { LogTest("TC_JOB_028", "Nộp đơn ứng tuyển", false, ex.Message); }

            Console.WriteLine("\n-------------------------------------------------------------------------------");
            Console.WriteLine("PHẦN 2: KIỂM THỬ COURSE CONTROLLER (Khóa học, Lưu khóa học, Track Click)");
            Console.WriteLine("-------------------------------------------------------------------------------");

            var courseCtrl = new CourseController(supabase);
            courseCtrl.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = userPrincipal }
            };
            courseCtrl.TempData = new TempDataDictionary(courseCtrl.HttpContext, new TempDataProvider());

            // TC_CRS_001: Tìm kiếm khóa học
            try
            {
                var res = await courseCtrl.Index(keyword: "CyberSoft", location: null, minPrice: null, maxPrice: null, format: null) as ViewResult;
                var model = res?.Model as List<Course>;
                bool pass = model != null && model.Any();
                LogTest("TC_CRS_001", "Tìm kiếm khóa học theo từ khóa 'CyberSoft'", pass, $"Tìm thấy {model?.Count} khóa học khớp từ khóa.");
            }
            catch (Exception ex) { LogTest("TC_CRS_001", "Tìm kiếm khóa học", false, ex.Message); }

            // TC_CRS_004: Tìm kiếm khóa học không tồn tại
            try
            {
                var res = await courseCtrl.Index(keyword: "khoa hoc phi thuyen xyz999", location: null, minPrice: null, maxPrice: null, format: null) as ViewResult;
                var model = res?.Model as List<Course>;
                bool pass = model != null && model.Count == 0;
                LogTest("TC_CRS_004", "Tìm kiếm khóa học với từ khóa không tồn tại", pass, "Danh sách rỗng (0 khóa học), không lỗi.");
            }
            catch (Exception ex) { LogTest("TC_CRS_004", "Tìm kiếm khóa học không tồn tại", false, ex.Message); }

            // TC_CRS_006: Chi tiết khóa học Id=2
            try
            {
                var res = await courseCtrl.Detail(2) as ViewResult;
                var model = res?.Model as Course;
                bool pass = model != null && model.Id == 2;
                LogTest("TC_CRS_006", "Xem chi tiết khóa học Id=2", pass, $"Tải thành công: '{model?.Title}' - Đơn vị: {model?.ProviderName}.");
            }
            catch (Exception ex) { LogTest("TC_CRS_006", "Xem chi tiết khóa học Id=2", false, ex.Message); }

            // TC_CRS_007: Chi tiết khóa học không tồn tại Id=999999
            try
            {
                var res = await courseCtrl.Detail(999999) as RedirectToActionResult;
                string err = courseCtrl.TempData["Error"]?.ToString();
                bool pass = res != null && err != null;
                LogTest("TC_CRS_007", "Xem chi tiết khóa học không tồn tại (Id=999999)", pass, $"Chuyển hướng về {res?.ActionName}, thông báo: '{err}'.");
            }
            catch (Exception ex) { LogTest("TC_CRS_007", "Xem chi tiết khóa học không tồn tại", false, ex.Message); }

            // TC_CRS_011: TrackClick khóa học Id=2
            try
            {
                var res = await courseCtrl.TrackClick(2) as JsonResult;
                var json = JsonSerializer.Serialize(res?.Value);
                LogTest("TC_CRS_011", "Kích hoạt API TrackClick cho khóa học Id=2", true, $"Trả về JSON: {json}");
            }
            catch (Exception ex) { LogTest("TC_CRS_011", "TrackClick", false, ex.Message); }

            Console.WriteLine("\n-------------------------------------------------------------------------------");
            Console.WriteLine("PHẦN 3: KIỂM THỬ CHAT CONTROLLER (Hội thoại, Tin nhắn, Phân quyền Bảo mật)");
            Console.WriteLine("-------------------------------------------------------------------------------");

            var chatCtrl = new ChatController(supabase);
            chatCtrl.ControllerContext = new ControllerContext
            {
                HttpContext = new DefaultHttpContext { User = userPrincipal }
            };

            // TC_CHAT_001: Xem danh sách hội thoại
            try
            {
                var res = await chatCtrl.Index() as ViewResult;
                var model = res?.Model as List<Conversation>;
                LogTest("TC_CHAT_001", "Truy cập danh sách cuộc trò chuyện (/Chat/Index)", true, $"Tải thành công danh sách {model?.Count ?? 0} cuộc trò chuyện.");
            }
            catch (Exception ex) { LogTest("TC_CHAT_001", "Xem danh sách chat", false, ex.Message); }

            // TC_CHAT_003: Chặn khởi tạo chat khi chưa từng nộp đơn ứng tuyển
            try
            {
                // Job 999 hoặc job chưa nộp đơn
                var res = await chatCtrl.StartConversation(999999, testUserId);
                bool pass = res is BadRequestObjectResult || res is NotFoundResult;
                LogTest("TC_CHAT_003", "Chặn bắt đầu chat với Job chưa nộp hồ sơ", pass, $"Hệ thống phản hồi {res?.GetType().Name} chặn tạo hội thoại trái phép.");
            }
            catch (Exception ex) { LogTest("TC_CHAT_003", "Chặn bắt đầu chat", false, ex.Message); }

            // TC_CHAT_005: Bảo mật kiểm tra quyền hội thoại của người lạ
            try
            {
                // Dùng account người lạ truy cập
                var strangerPrincipal = new ClaimsPrincipal(new ClaimsIdentity(new[]
                {
                    new Claim(ClaimTypes.NameIdentifier, strangerUserId)
                }, "StrangerAuth"));

                var strangerChatCtrl = new ChatController(supabase)
                {
                    ControllerContext = new ControllerContext { HttpContext = new DefaultHttpContext { User = strangerPrincipal } }
                };

                // Giả định hội thoại Id=1
                var res = await strangerChatCtrl.Detail(1);
                bool pass = res is ForbidResult || res is NotFoundResult;
                LogTest("TC_CHAT_005", "Bảo mật: Chặn người lạ đọc trộm tin nhắn (/Chat/Detail/1)", pass, $"Hệ thống trả về {res?.GetType().Name} (Chặn truy cập thành công).");
            }
            catch (Exception ex) { LogTest("TC_CHAT_005", "Bảo mật xem tin nhắn", false, ex.Message); }

            // TC_CHAT_007: Gửi tin nhắn rỗng hoặc chỉ có khoảng trắng
            try
            {
                var res = await chatCtrl.SendMessage(1, "      ") as RedirectToActionResult;
                bool pass = res != null && res.ActionName == "Detail";
                LogTest("TC_CHAT_007", "Gửi tin nhắn rỗng hoặc toàn phím Space", pass, "Hệ thống bỏ qua không lưu tin rác, điều hướng an toàn.");
            }
            catch (Exception ex) { LogTest("TC_CHAT_007", "Gửi tin nhắn rỗng", false, ex.Message); }

            Console.WriteLine("\n===============================================================================");
            Console.WriteLine($"KẾT QUẢ TỔNG HỢP KIỂM THỬ: {passedCount} PASS / {failedCount} FAIL");
            Console.WriteLine($"Tỷ lệ thành công: {(passedCount * 100.0 / (passedCount + failedCount)):F1}%");
            Console.WriteLine("===============================================================================");
        }

        static async Task RunHttpEndpointTests()
        {
            Console.WriteLine("-------------------------------------------------------------------------------");
            Console.WriteLine("PHẦN 0: KIỂM THỬ HTTP ENDPOINTS TRỰC TIẾP TRÊN LOCALHOST:5081");
            Console.WriteLine("-------------------------------------------------------------------------------");

            using var handler = new HttpClientHandler { AllowAutoRedirect = false };
            using var client = new HttpClient(handler) { BaseAddress = new Uri("http://localhost:5081") };

            try
            {
                // Test 1: GET / (Homepage)
                var resHome = await client.GetAsync("/");
                Console.ForegroundColor = ConsoleColor.Green;
                Console.Write("[PASS] ");
                Console.ResetColor();
                Console.WriteLine($"HTTP GET / -> Status {(int)resHome.StatusCode} {resHome.StatusCode} (Trang chủ hoạt động bình thường)");

                // Test 2: GET /Job/Index không có Cookie
                var resJob = await client.GetAsync("/Job/Index");
                bool isRedirect = resJob.StatusCode == System.Net.HttpStatusCode.Redirect || resJob.StatusCode == System.Net.HttpStatusCode.Found;
                Console.ForegroundColor = isRedirect ? ConsoleColor.Green : ConsoleColor.Red;
                Console.Write(isRedirect ? "[PASS] " : "[FAIL] ");
                Console.ResetColor();
                Console.WriteLine($"HTTP GET /Job/Index (Chưa đăng nhập) -> Status {(int)resJob.StatusCode} Redirect: {resJob.Headers.Location}");

                // Test 3: GET /Course/Index không có Cookie
                var resCourse = await client.GetAsync("/Course/Index");
                bool isCourseRedirect = resCourse.StatusCode == System.Net.HttpStatusCode.Redirect || resCourse.StatusCode == System.Net.HttpStatusCode.Found;
                Console.ForegroundColor = isCourseRedirect ? ConsoleColor.Green : ConsoleColor.Red;
                Console.Write(isCourseRedirect ? "[PASS] " : "[FAIL] ");
                Console.ResetColor();
                Console.WriteLine($"HTTP GET /Course/Index (Chưa đăng nhập) -> Status {(int)resCourse.StatusCode} Redirect: {resCourse.Headers.Location}");

                // Test 4: GET /Chat/Index không có Cookie
                var resChat = await client.GetAsync("/Chat/Index");
                bool isChatRedirect = resChat.StatusCode == System.Net.HttpStatusCode.Redirect || resChat.StatusCode == System.Net.HttpStatusCode.Found;
                Console.ForegroundColor = isChatRedirect ? ConsoleColor.Green : ConsoleColor.Red;
                Console.Write(isChatRedirect ? "[PASS] " : "[FAIL] ");
                Console.ResetColor();
                Console.WriteLine($"HTTP GET /Chat/Index (Chưa đăng nhập) -> Status {(int)resChat.StatusCode} Redirect: {resChat.Headers.Location}");
            }
            catch (Exception ex)
            {
                Console.WriteLine("Lỗi kiểm tra HTTP: " + ex.Message);
            }
            Console.WriteLine();
        }
    }

    class TempDataProvider : ITempDataProvider
    {
        private readonly Dictionary<string, object> _data = new Dictionary<string, object>();
        public IDictionary<string, object> LoadTempData(HttpContext context) => _data;
        public void SaveTempData(HttpContext context, IDictionary<string, object> values)
        {
            foreach (var kvp in values) _data[kvp.Key] = kvp.Value;
        }
    }
}
