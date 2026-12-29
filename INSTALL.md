# Cài đặt Health Monitoring

Django có thể chạy trực tiếp trên máy hoặc qua Docker Compose. Flutter chạy trực tiếp trên máy.

## 1. PostgreSQL

Tại thư mục gốc, sao chép mẫu nếu bạn chưa có `.env`.

```powershell
Copy-Item .env.example .env
```

Điền `POSTGRES_USER`, `POSTGRES_PASSWORD` và `DJANGO_SECRET_KEY` trong `.env`. Compose và Django dùng chung thông tin kết nối từ file này. Git bỏ qua `.env` và theo dõi `.env.example` làm mẫu.

Nếu đã có PostgreSQL trên `localhost:5432`, tạo database theo `POSTGRES_DB` trên dịch vụ đó và tiếp tục ở phần Django. Nếu dùng Docker Compose, chọn một cổng còn trống cho `POSTGRES_PORT` rồi chạy các lệnh sau.

```powershell
docker compose config --quiet
docker compose up -d --wait db
docker compose ps
```

Django kết nối PostgreSQL qua `localhost` trên cổng `POSTGRES_PORT`. Docker chỉ mở cổng PostgreSQL trên `127.0.0.1`. Volume `postgres_data` lưu dữ liệu qua các lần khởi động lại. Khi volume được tạo lần đầu, PostgreSQL tạo database trống theo `POSTGRES_DB`. Backend cần schema PostgreSQL của dự án đã được nạp riêng trước khi dùng các API.

## 2. Django

Cài Python 3.12 trở lên. Từ thư mục gốc, chạy các lệnh sau.

```powershell
cd backend
python -m venv .venv
.venv\Scripts\python -m pip install -r requirements.txt
.venv\Scripts\python manage.py runserver 0.0.0.0:8000
```

Để chạy Django bằng Docker Desktop với PostgreSQL đã chạy trên Windows, dùng lệnh sau từ thư mục gốc.

```powershell
docker compose up --build
```

Backend chạy tại `http://localhost:8000`. Container dùng `host.docker.internal` để kết nối tới PostgreSQL theo cổng trong `.env` và lưu media, bản sao lưu vào các thư mục tương ứng trong `backend`. Dịch vụ `db` trong Compose chỉ chạy khi được chọn riêng hoặc khi bật profile `database`.

## 3. Flutter

Cài Flutter SDK 3.44 trở lên. Từ thư mục gốc, mở terminal mới và chạy các lệnh sau.

```powershell
cd health_monitoring_app
flutter pub get
flutter run
```

Đặt địa chỉ Django trong `health_monitoring_app/lib/utils/api_service.dart`. Dùng `http://10.0.2.2:8000` cho Android Emulator hoặc IP LAN của máy chạy Django nếu dùng điện thoại thật.

## 4. Kiểm tra commit trên GitHub

[Workflow CI](.github/workflows/ci.yml) chạy sau mỗi lần push lên bất kỳ nhánh nào và khi mở, mở lại hoặc cập nhật pull request. Nếu push nhiều commit cùng lúc, CI kiểm tra trạng thái cuối của lần push. Xem kết quả hoặc chạy lại trong **Actions → CI**.

- **Django** kiểm tra cấu hình và chạy test bằng `SimpleTestCase`. CI không khởi động PostgreSQL, không chạy migration và không tạo bảng. Khi thêm test, dùng dữ liệu giả cho các phần cần truy vấn database.
- **Flutter** cài thư viện theo `pubspec.lock`, phân tích mã và chạy test. Lỗi phân tích hoặc test thất bại sẽ làm CI thất bại. Cảnh báo và gợi ý vẫn hiện trong log.

CI dùng biến môi trường riêng, không cần tải `.env` lên GitHub. Workflow này chỉ kiểm tra mã và không triển khai ứng dụng.

## 5. Bảo vệ nhánh main và khóa bí mật

Tạo nhánh riêng bằng `git switch -c ten-nhanh`, commit rồi chạy `git push -u origin HEAD`. Mở pull request vào `main` và nhờ chủ repo `@hoaian1377` duyệt. Khi nội dung thay đổi, cần duyệt lại.

GitHub không cho phép tác giả tự duyệt pull request. Riêng `@hoaian1377` có thể bỏ qua bước duyệt khi merge qua pull request. Nên kiểm tra kết quả Django và Flutter trước khi merge.

GitHub Push Protection chặn các dạng khóa được hỗ trợ. Để kiểm tra thêm trên mỗi máy mới, cài Gitleaks 8.30.1 vào PATH và chạy các lệnh sau tại thư mục gốc trong PowerShell. Nếu đã có hook `pre-push`, hãy tích hợp với hook hiện có thay vì ghi đè.

```powershell
gitleaks version
Copy-Item .githooks/pre-push .git/hooks/pre-push -ErrorAction Stop -Confirm
```

Hook chặn push trực tiếp lên `main` và kiểm tra từng commit sắp gửi, gồm cả file `.env`, khóa riêng, backup, media và cache Python. Chỉ dùng giá trị trống cho khóa và mật khẩu trong `.env.example`. Nếu hook chặn, hãy sửa cả commit đã thêm khóa. Xóa khóa trong một commit sau vẫn để lại giá trị trong lịch sử.
