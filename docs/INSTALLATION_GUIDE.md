# HƯỚNG DẪN CÀI ĐẶT — FEEDWARE

Phiên bản: 30/11/2026 · PHP thuần MVC · MySQL/MariaDB (XAMPP)

## 1. Yêu cầu môi trường

| Thành phần | Yêu cầu |
|---|---|
| PHP | ≥ 7.4 (khuyến nghị 8.1+; đã kiểm thử 8.2.12) |
| Extensions | `mysqli`, `mbstring`, `json`, `session` |
| CSDL | MySQL 5.7+ / MariaDB 10.4+ (đã kiểm thử MariaDB 10.4.32) |
| Web server | Apache (XAMPP) hoặc `php -S` cho môi trường dev |
| PHP CLI | `c:\xampp\php\php.exe` (dùng cho kiểm tra cú pháp & script bảo trì) |

## 2. Cài đặt từ đầu (môi trường mới)

```bat
cd /d c:\xampp\htdocs\feedware
c:\xampp\mysql\bin\mysql.exe -u root -e "CREATE DATABASE feed_wms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4 feed_wms < database\schema.sql
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4 feed_wms < database\seed_data.sql
```

- Cấu hình kết nối: `config/database.php` (`host`, `port`, `database`, `user`, `password`, `charset`).
- Cấu hình ứng dụng: `config/app.php` (`name`, `tagline`, `per_page`, `debug`).
- Mở: `http://localhost/feedware/public/` (document root trỏ vào `public/`).

## 3. Cập nhật CSDL đang chạy (migration)

**Cài đặt mới (khuyến nghị):** `schema.sql` → `seed_data.sql` → **`00_TAT_CA_MIGRATIONS.sql`** (file gộp 14 migration, chạy **một lần**).

**CSDL đang chạy:** sao lưu trước, sau đó chạy migration còn thiếu theo thứ tự (hoặc dùng file gộp nếu chưa áp dụng migration nào):

Chạy **đúng thứ tự** trong `database/migrations/` (xem `database/migrations/README.md`):

```bat
c:\xampp\mysql\bin\mysqldump.exe -u root --default-character-set=utf8mb4 --databases feed_wms --routines --triggers > database\backups\backup_truoc_migration.sql
c:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8 feed_wms < database\migrations\20261130_0X_....sql
```

Quy tắc bắt buộc:

1. **Sao lưu trước** khi chạy trên CSDL chính.
2. Chạy thử trên **bản sao** trước (`mysqldump` → database `feed_wms_test`).
3. Script backfill chỉ điền dữ liệu thiếu, **không** xoá/sửa dữ liệu nghiệp vụ.
4. Không chạy migration mới khi còn lỗi CRITICAL chưa xử lý.

## 4. Tài khoản mặc định (dữ liệu mẫu)

| Vai trò | Ghi chú |
|---|---|
| Quản trị viên | Chỉ giám sát/quản trị, không thực hiện giao dịch kho |
| Quản lý kho | 6 tài khoản, mỗi người một kho (K01–K06) |
| Nhân viên kho | 11 tài khoản theo kho |
| Nhân viên QC | 3 tài khoản, kho phân công trong bảng `PhanCongKho` |
| Ban giám đốc | 2 tài khoản, duyệt YCXK/phiếu xuất |

Mật khẩu mẫu dùng cho demo — **phải đổi** trước khi dùng thật.

## 5. Kiểm tra sau cài đặt

```bat
for /r app %f in (*.php) do @c:\xampp\php\php.exe -l "%f"
```

- Đăng nhập từng vai trò: menu hiển thị đúng quyền; QC chỉ thấy kho được phân công.
- Mở `tiep-nhan` (Tiếp nhận hàng): chứng từ chưa chỉ định kho hiển thị “Chưa chỉ định”.

## 6. Ghi chú triển khai

- `config/app.php`: đặt `debug => false` khi chạy thật.
- Không commit thư mục `database/backups/` (chứa dữ liệu thật).
- Runner test thủ công: xem `docs/SYSTEM_TEST_REPORT.md` (danh sách kịch bản + trạng thái).
