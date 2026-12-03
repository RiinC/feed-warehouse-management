# DEPLOYMENT & ENVIRONMENT
## Yêu cầu
PHP ≥ 8.0 (đã kiểm 8.2.12; mã dùng `str_starts_with`) với `mysqli`, `mbstring`, `json`, `session`; MariaDB 10.4+/MySQL 8.0.16+; Apache/XAMPP (mod_rewrite). Lưu ý máy phát triển hiện chạy Apache cổng 88/443, không phải 80. Không dùng Composer/framework ngoài.
## Cấu hình
`config/database.php` (host/port/database/user/password/charset). `config/app.php`: `debug` mặc định **false**, bật bằng `FW_DEBUG=1`. Document root trỏ `public/`.
## Cài đặt — thứ tự bắt buộc
**V0.0:** import DUY NHẤT `database/FEEDWARE_V0.0_INSTALL.sql` (tự tạo CSDL `feed_wms`; gồm schema → seed → thong-bao → 14 migration). Chi tiết: `docs/QUICK_START_V0.0.md`.
File này và `00_TAT_CA_MIGRATIONS.sql` **sinh tự động** bằng `php database/build_install.php` (kiểm tra: `--check`) — không sửa tay.
Mở `http://localhost/feedware/` và đăng nhập (mật khẩu demo `123456`).
> Đã kiểm chứng 01/12/2026 trên CSDL độc lập `feed_wms_install_check` (import đúng 1 file, 0 lỗi): 43 bảng / 356 cột / 100 FK / 193 CHECK / 229 chỉ mục — khớp CSDL đang chạy; 23 tài khoản; 103 dòng tồn, tổng 282.505,5 kg; crawl 9 vai trò không lỗi.
## Sự cố thường gặp
- Trang "Lỗi hệ thống" (HTTP 500): xem `C:
mpp\apache\logsrror.log`, tìm `[FeedWare]` (lỗi luôn được ghi log); bật `FW_DEBUG=1` để xem chi tiết khi phát triển.
- 403 ở trang hợp lệ: kiểm `config/permissions.php`, `NhanVien.maKho`, `PhanCongKho`.
- Danh sách rỗng: tài khoản chưa phân công kho (fail-closed) hoặc thiếu dữ liệu liên kết.
- Lỗi import seed: phải chạy **sau** schema và **trước** migrations.