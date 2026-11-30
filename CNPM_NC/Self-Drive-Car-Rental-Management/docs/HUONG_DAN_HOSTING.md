# HƯỚNG DẪN HOSTING VELORA MIỄN PHÍ TRONG 15 PHÚT (RENDER + VERCEL + SUPABASE)

Database và Storage của bạn đã nằm sẵn trên **Supabase Cloud**, nên chỉ cần deploy 2 dịch vụ: **Backend (`CarRental.API`)** lên Render và **Web (`CarRental.Web`)** lên Vercel.

---

## Bước 1: Push code lên GitHub
```bash
git push origin refactor/velora-clean-workflow
```
*(Nếu bạn muốn deploy từ nhánh `main`, nhớ merge sang `main` hoặc chọn trực tiếp nhánh `refactor/velora-clean-workflow` trên Render & Vercel.)*

---

## Bước 2: Deploy Backend `CarRental.API` lên Render.com (~10 phút)
1. Vào https://dashboard.render.com → bấm **New +** → chọn **Web Service** (hoặc **Blueprint** để đọc tự động từ `render.yaml`).
2. Kết nối repo GitHub `Self-Drive-Car-Rental-Management`, chọn:
   - **Branch:** `refactor/velora-clean-workflow`
   - **Root Directory:** `CarRental.API`
   - **Runtime:** `Docker` (tự động nhận `CarRental.API/Dockerfile`)
   - **Instance Type:** `Free`
   - **Health Check Path:** `/health`
3. Thêm các **Environment Variables** (copy giá trị từ `CarRental.API/appsettings.json` trên máy bạn):
   - `ASPNETCORE_ENVIRONMENT` = `Production`
   - `EnableSwagger` = `true`
   - `ConnectionStrings__DefaultConnection` = `<chuỗi kết nối Supabase PostgreSQL của bạn>`
   - `Jwt__Key` = `<khóa Jwt:Key trong appsettings.json>`
   - `Jwt__Issuer` = `CarRental.API`
   - `Jwt__Audience` = `CarRental.Web`
   - `Supabase__Url` = `<URL Supabase của bạn>`
   - `Supabase__ServiceRoleKey` = `<ServiceRoleKey Supabase của bạn>`
   - `VietQR__WebhookSecret` = `<WebhookSecret nếu có>`
4. Bấm **Create Web Service** → đợi ~4–6 phút build Docker → nhận link dạng:
   `https://velora-car-rental-api.onrender.com`
5. Kiểm tra `https://velora-car-rental-api.onrender.com/health` trả về `{"status":"ok"}` là thành công!

---

## Bước 3: Deploy Web Frontend `CarRental.Web` lên Vercel (~3 phút)
1. Vào https://vercel.com/new → chọn repo `Self-Drive-Car-Rental-Management`.
2. Cấu hình:
   - **Framework Preset:** `Vite`
   - **Root Directory:** `CarRental.Web` *(bấm Edit để chọn)*
   - **Build Command:** `npm run build`
   - **Output Directory:** `dist`
3. Thêm **Environment Variable**:
   - **Name:** `VITE_API_BASE_URL`
   - **Value:** `https://velora-car-rental-api.onrender.com/api` *(nhớ có `/api` ở cuối!)*
4. Bấm **Deploy** → nhận link Web HTTPS dạng `https://velora-web.vercel.app` (file `vercel.json` đã cấu hình sẵn chống lỗi 404 khi bấm F5!).

---

## Bước 4: Build Mobile Flutter APK trỏ sang Backend Cloud (tùy chọn, ~3 phút)
```powershell
cd CarRental.Mobile
flutter build apk --release --dart-define=API_BASE_URL=https://velora-car-rental-api.onrender.com
```
File APK xuất ra tại `CarRental.Mobile\build\app\outputs\flutter-apk\app-release.apk` — gửi qua Zalo/Drive cài lên mọi điện thoại Android dùng thật 24/7!

---

## Mẹo giữ Render Free không bị ngủ (1 phút)
- Vào https://uptimerobot.com (miễn phí) → tạo 1 **HTTP(s) Monitor** ping `https://velora-car-rental-api.onrender.com/health` mỗi **10 phút** → server luôn thức, mở web là chạy ngay không cần chờ 30 giây!
