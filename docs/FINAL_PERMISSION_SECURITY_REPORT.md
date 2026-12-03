# BÁO CÁO PHÂN QUYỀN, PHẠM VI KHO & BẢO MẬT (N3)

Ngày: 30/11/2026 · Phương pháp: render thật theo vai trò (mỗi request một tiến trình), gọi hàm CSRF, truy vấn CSDL, đọc code Route/Permission/Model.

## 1. Ma trận nghiệm thu vai trò × phạm vi

| Vai trò | Phạm vi kho | Chức năng được phép (đã kiểm) | Kết quả |
|---|---|---|---|
| Quản trị viên | Xem toàn bộ; **không** giao dịch kho | `dashboard`, `tiep-nhan` (xem), `tai-khoan/*`, `nhanvien`, `phanquyen` 200; `xuat-kho/phieu-xuat/approve` **403**; `kiem-ke/create` **403** | **PASS** |
| Quản lý kho (K01) | `NhanVien.maKho = K010001` | `tiep-nhan`, `xuat-kho/phieu-xuat`, `kiem-ke`, `tai-khoan/nhanvien` (chỉ xem) 200; `xuat-kho/phieu-xuat/approve` **403** | **PASS** |
| Nhân viên kho | Kho của mình | Render + model chặn vị trí/lô ngoài kho | **PASS** |
| Nhân viên QC | `PhanCongKho` (nhiều kho, chọn trong phiên) | `ton-kho`, `chat-luong`, `ca-nhan` 200; `tai-khoan/nhanvien` **403** | **PASS** |
| Ban giám đốc | Toàn bộ (theo ma trận) | `xuat-kho/phieu-xuat/approve` 200; `kiem-ke` **403**; `tai-khoan/phancong` **403** | **PASS** |
| Người chưa phân công kho | `''` → fail-closed | Danh sách rỗng, thao tác bị từ chối (KPI/FEFO = 0; `search(scope='-1')` = 0) | **PASS** |
| Tài khoản bị khóa | `TaiKhoan.trangThai='Đã khóa'` | Đăng nhập bị từ chối (kiểm trong luồng login) | **PASS** (code) |

Tổng: **13/13 kịch bản render đúng** (chi tiết ở `SYSTEM_TEST_REPORT.md` §3) + T-17…T-24 (tài khoản/nhân sự/phân quyền).

## 2. Kiểm tra truy cập trái phép (IDOR)

| Tình huống | Kết quả |
|---|---|
| Đổi `id` YCXK sang kho khác | `find(id, scope)` → **null** (đã test) |
| Gửi POST sang route chỉ BGĐ dùng | Router chặn theo permission → **403** |
| Admin gọi action nghiệp vụ (không được cấp) | **403** |
| Thông báo / chi tiết biên bản ngoài phạm vi | Có kiểm tra người nhận/`canAccess` |
| **Xử lý chênh lệch kiểm kê (5 action)** | **Cần rà lại scope — F-04 (HIGH)** |

## 3. Bảo mật kỹ thuật

| Hạng mục | Kết quả |
|---|---|
| SQL Injection | Prepared statement 100% ở Model; không nối chuỗi SQL |
| XSS | Escape output bằng `e()`; view không dùng `$_GET/$_POST` |
| CSRF | Thực thi: token đúng → qua; **thiếu** → chặn; **sai** → chặn (3/3 PASS) |
| Mật khẩu | `password_hash`/`password_verify`; đổi mật khẩu yêu cầu mật khẩu hiện tại |
| Lộ thông tin lỗi | `debug=false` mặc định; trang 403 có nội dung, không stack trace |
| Thao tác đổi dữ liệu qua GET | `thong-bao/open` (đánh dấu đã đọc) — mức LOW, đã ghi nhận |
| Phân quyền chỉ ở giao diện | Không: mọi route kiểm ở Router + Model |

## 4. Kết luận
Phân quyền và phạm vi kho **đạt** ở các module đã kiểm; hai điểm cần xử lý trước khi triển khai thật: **F-04** (scope xử lý chênh lệch) và **F-02** (gán vị trí ảnh hưởng số liệu vị trí).
