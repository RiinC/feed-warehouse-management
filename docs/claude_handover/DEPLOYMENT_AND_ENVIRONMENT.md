# DEPLOYMENT & ENVIRONMENT
## Yêu cầu
PHP ≥ 7.4 (khuyến nghị 8.1+; đã kiểm 8.2.12) với `mysqli`, `mbstring`, `json`, `session`; MariaDB 10.4+/MySQL 5.7+; Apache/XAMPP. Không dùng Composer/framework ngoài.
## Cấu hình
`config/database.php` (host/port/database/user/password/charset). `config/app.php`: `debug` mặc định **false**, bật bằng `FW_DEBUG=1`. Document root trỏ `public/`.
## Cài đặt — thứ tự bắt buộc
1. `CREATE DATABASE feed_wms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`
2. Import `database/schema.sql`
3. Import `database/seed_data.sql`
4. Chạy **một lần** `database/migrations/00_TAT_CA_MIGRATIONS.sql` (gộp 14 migration, đúng thứ tự); các file `20261130_01…_14.sql` chỉ giữ để truy vết — **không chạy lại** sau file gộp.
5. Mở `http://localhost/feedware/public/` và đăng nhập.
> Đã kiểm chứng bước 2–3 trên CSDL mới `feed_wms_install_check`: 41 bảng / 23 tài khoản / 103 dòng tồn — không lỗi (F-01 đã sửa).
## Sự cố thường gặp
- Trắng trang: bật `FW_DEBUG=1` để xem lỗi.
- 403 ở trang hợp lệ: kiểm `config/permissions.php`, `NhanVien.maKho`, `PhanCongKho`.
- Danh sách rỗng: tài khoản chưa phân công kho (fail-closed) hoặc thiếu dữ liệu liên kết.
- Lỗi import seed: phải chạy **sau** schema và **trước** migrations.