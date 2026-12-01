# FeedWare V0.0 — Hướng dẫn cài đặt nhanh

Phiên bản: **0.0 — First Stable Release**. Mất khoảng 5 phút. Chỉ cần **một** file SQL: `database/FEEDWARE_V0.0_INSTALL.sql`.

## Yêu cầu

| Thành phần | Yêu cầu |
|---|---|
| Hệ điều hành | Windows 10/11 |
| Gói chạy | XAMPP có **PHP ≥ 8.0** (đã kiểm thử PHP 8.2.12) và **MariaDB 10.4+** (đã kiểm thử 10.4.32) |
| Module Apache | `mod_rewrite` (XAMPP bật sẵn) |
| Tiện ích PHP | `mysqli`, `mbstring` (XAMPP bật sẵn) |
| Trình duyệt | Chrome / Edge / Firefox bản hiện hành |

Không cần Composer, Node.js hay thư viện bên ngoài. Giao diện không tải tài nguyên từ Internet.

## Các bước

**Bước 1 — Cài XAMPP** (https://www.apachefriends.org), cài mặc định vào `C:\xampp`.

**Bước 2 — Đặt mã nguồn.** Giải nén `FeedWare_V0.0.zip`, đổi tên thư mục `FeedWare_V0.0` thành `feedware` và đặt vào `C:
mpphtdocs` sao cho có:

```
C:\xampp\htdocs\feedware\
    app\  config\  core\  database\  docs\  public\  routes\  .htaccess  VERSION
```

**Bước 3 — Khởi động dịch vụ.** Mở *XAMPP Control Panel*, bấm **Start** cho **Apache** và **MySQL**.

**Bước 4 — Tạo cơ sở dữ liệu.** Mở http://localhost/phpmyadmin → tab **Cơ sở dữ liệu** (Databases):
- Tên: `feed_wms`
- Đối chiếu (Collation): `utf8mb4_unicode_ci`
- Bấm **Tạo** (Create).

**Bước 5 — Nhập dữ liệu.** Chọn CSDL `feed_wms` → tab **Nhập** (Import) → chọn file
`C:\xampp\htdocs\feedware\database\FEEDWARE_V0.0_INSTALL.sql` → bấm **Nhập** (Import).
Thành công khi phpMyAdmin báo đã thực hiện các câu lệnh mà không có lỗi (màn hình có thể hiển thị vài bảng kết quả đối soát — bình thường).

Cách khác (dòng lệnh, nhanh hơn) — chạy trong *Command Prompt*:

```bat
cd /d C:\xampp\htdocs\feedware
C:\xampp\mysql\bin\mysql.exe -u root --default-character-set=utf8mb4 < database\FEEDWARE_V0.0_INSTALL.sql
```

hoặc bấm đúp `database\import_install.bat`. File SQL tự tạo CSDL `feed_wms` nếu chưa có.

> Chỉ import file này **một lần, trên CSDL trống**. Không import thêm `schema.sql`, `seed_data.sql` hay các file migration — chúng đã nằm trong file cài đặt.

**Bước 6 — Kiểm tra cấu hình** `config/database.php`. Mặc định XAMPP (không cần sửa):

```php
'host' => '127.0.0.1', 'port' => 3306, 'database' => 'feed_wms',
'user' => 'root', 'password' => '', 'charset' => 'utf8mb4',
```

Chỉ sửa khi MySQL của bạn dùng cổng/mật khẩu khác.

**Bước 7 — Mở hệ thống:** http://localhost/feedware/
(Nếu Apache của bạn chạy cổng khác 80, ví dụ 8080, dùng http://localhost:8080/feedware/.)

**Bước 8 — Đăng nhập** bằng tài khoản demo bên dưới.

**Bước 9 — Kiểm tra nhanh:** vào *Tổng quan*, *Tồn kho* (tổng tồn toàn hệ thống **282.505,5 kg**), *Báo cáo → Hạn sử dụng (FEFO)*.

## Tài khoản demo (mật khẩu chung: `123456`)

| Vai trò | Tên đăng nhập | Phạm vi |
|---|---|---|
| Quản trị viên | `admin` | Quản trị tài khoản/phân quyền; xem dữ liệu, **không** thao tác nghiệp vụ kho |
| Ban giám đốc | `giamdoc`, `qlvanhanh` | Toàn hệ thống: xem báo cáo, duyệt yêu cầu/phiếu xuất, duyệt phương án xử lý |
| Quản lý kho | `qlkho01` … `qlkho06` | Mỗi người một kho (K010001 … K060001) |
| Nhân viên kho | `kho01_nv01`, `kho01_nv02`, … `kho06_nv02` | Kho tương ứng (kho01 = K010001, …) |
| Nhân viên QC | `qc01`, `qc02`, `qc03` | Theo phân công kho |

> Mật khẩu `123456` **chỉ dùng để trình diễn**. Khi triển khai thật: đăng nhập `admin` → *Tài khoản* → đặt lại mật khẩu cho mọi tài khoản.

Kịch bản demo 10 bước: `docs/FINAL_INSTALLATION_AND_DEMO_GUIDE.md` (mục 4). Dữ liệu cần tránh khi demo: `docs/claude_handover/TEST_DATA_AND_DEMO_GUIDE.md`.

## Khắc phục sự cố

| Triệu chứng | Cách xử lý |
|---|---|
| "Không kết nối được cơ sở dữ liệu" | Bật MySQL trong XAMPP; kiểm tra `config/database.php`; đã import file cài đặt chưa |
| Trang trắng / lỗi "Đã xảy ra lỗi hệ thống" | Xem `C:\xampp\apache\logs\error.log` (tìm dòng `[FeedWare]`) |
| Tiếng Việt bị lỗi font sau khi import bằng dòng lệnh | Thêm `--default-character-set=utf8mb4` khi gọi `mysql.exe` |
| Mọi đường dẫn trả 404 | Bật `mod_rewrite` trong `httpd.conf`; thư mục `htdocs` cần `AllowOverride All` (mặc định XAMPP đã có) |
| Import báo lỗi "table already exists / duplicate" | CSDL không trống. Xoá CSDL `feed_wms` (nếu không có dữ liệu cần giữ) rồi tạo lại và import lại |
| Import phpMyAdmin báo quá lớn / hết thời gian | Dùng cách dòng lệnh ở Bước 5 |
| Muốn xem chi tiết lỗi khi phát triển | Đặt biến môi trường `FW_DEBUG=1` (mặc định tắt; không bật khi chạy thật) |

## Cập nhật CSDL cũ

File cài đặt chỉ dành cho **cài mới**. Nâng cấp CSDL đang có dữ liệu: sao lưu bằng `mysqldump`, rồi chạy các migration còn thiếu trong `database/migrations/` (xem `database/migrations/README.md`).

## Dành cho người bảo trì

`database/FEEDWARE_V0.0_INSTALL.sql` và `database/migrations/00_TAT_CA_MIGRATIONS.sql` được **sinh tự động** — không sửa tay. Sau khi thêm migration hoặc đổi `schema.sql`/`seed_data.sql`:

```bat
C:\xampp\php\php.exe database\build_install.php          REM ghi lại 2 file
C:\xampp\php\php.exe database\build_install.php --check  REM kiểm tra khớp nguồn (mã thoát 1 nếu lệch)
```

> Ghi chu 01/12/2026: da bo file `database/import_install.bat` va file `VERSION` khoi goi phat hanh (moi truong XAMPP/host chi can import SQL). Cach import: phpMyAdmin -> Import -> chon `database/FEEDWARE_V0.0_INSTALL.sql`.
