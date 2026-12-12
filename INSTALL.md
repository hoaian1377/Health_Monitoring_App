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
