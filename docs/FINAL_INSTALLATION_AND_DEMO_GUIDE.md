# HƯỚNG DẪN CÀI ĐẶT & KỊCH BẢN DEMO (BÀN GIAO)

Ngày: 30/11/2026

## 1. Yêu cầu môi trường
PHP ≥ 7.4 (đã kiểm 8.2.12) với `mysqli`, `mbstring`, `json`, `session`; MariaDB 10.4+/MySQL 5.7+; Apache XAMPP. Document root trỏ `public/`.

## 2. Cài đặt

### 2.1. Cách khuyến nghị (đã kiểm chứng): phục hồi từ dump
```bat
c:\xampp\mysql\bin\mysql.exe -u root -e "CREATE DATABASE feed_wms CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci"
c:\xampp\mysql\bin\mysql.exe -u root feed_wms < database\backups\feed_wms_before_m14_20261130.sql
```
Sau đó cấu hình `config/database.php` (host/user/password/database) và mở `http://localhost/feedware/public/`.

### 2.2. Cài từ schema + seed — **ĐÃ ĐẠT từ V0.0 (F-01 đã sửa; dùng file cài đặt duy nhất `database/FEEDWARE_V0.0_INSTALL.sql`, xem `QUICK_START_V0.0.md`)** — nội dung dưới đây chỉ là lịch sử lỗi
Đã thử trên CSDL riêng `feed_wms_install_check`:
- `schema.sql` import **OK** (41 bảng).
- `seed_data.sql` **lỗi** `Unknown column 'y.maKho'` vì seed ghi cột do **migration 02** thêm.
- Nếu chạy 14 migration trước rồi mới seed → lỗi `Duplicate entry 'K010001'` (dữ liệu tham chiếu `Kho` đã có).
⇒ **Cần bổ sung một trong hai (chờ phê duyệt)**: (a) cập nhật `schema.sql` chứa đủ cột/bảng của migrations; (b) tách seed thành `seed_danhmuc.sql` (idempotent) + `seed_nghiepvu.sql`. Chi tiết F-01 trong `FINAL_ACCEPTANCE_REPORT.md`.

## 3. Tài khoản demo (dùng bộ hiện có — theo C-07)

| Vai trò | Tài khoản | Ghi chú |
|---|---|---|
| Quản trị viên | `admin` | Chỉ xem dữ liệu nghiệp vụ + quản trị |
| Ban giám đốc | `giamdoc` | Duyệt YCXK/phiếu xuất do QL kho lập |
| Quản lý kho | `qlkho01`…`qlkho06` | Mỗi người một kho K01–K06 |
| Nhân viên kho | tài khoản NV kho | Theo kho được phân công |
| Nhân viên QC | `qc01`…`qc03` | Kho theo `PhanCongKho` (chọn kho ở thanh tiêu đề nếu nhiều kho) |

Mật khẩu là mật khẩu mẫu của dữ liệu demo — **chỉ dùng để trình diễn**, đổi ngay khi triển khai thật.

## 4. Kịch bản demo 10 bước (≈7–10 phút)

1. **Đăng nhập `qlkho01`** → mở **Tổng quan KPI**: 46 mã hàng, 85 lô, 282.505,5 kg, số lô sắp/đã hết hạn.
2. **Tra cứu tồn kho** → lọc theo kho K010001; chỉ ra tồn khả dụng = tồn − cách ly.
3. **Báo cáo hạn sử dụng (FEFO)** → lọc “Sắp hết hạn”, chỉ ra sắp xếp theo HSD tăng dần.
4. **Tiếp nhận hàng**: danh sách chứng từ hiển thị cột **Kho nhận**; mở một chứng từ đã chỉ định kho K01.
5. **Chất lượng**: đăng nhập `qc01` → ghi nhận kết quả cho lô (chỉ tiêu chí của nhóm hàng + tiêu chí chung).
6. **Quản lý kho xác nhận QC** (chỉ lô đạt mới nhập kho được).
7. **Xuất kho**: `qlkho01` lập phiếu xuất → phiếu ở **Chờ duyệt** (tồn chưa đổi) → đăng nhập `giamdoc` → **duyệt** → tồn giảm đúng số lượng, sổ cái có bút toán.
8. **Điều chuyển nội bộ**: chọn lô + vị trí nguồn/đích trong cùng kho → gửi → duyệt → thực hiện (nêu: tổng tồn kho không đổi).
9. **Kiểm kê**: lập biên bản → ghi nhận thực tế → đối chiếu → đề xuất xử lý chênh lệch → BGĐ duyệt.
10. **Đối chứng phân quyền**: đăng nhập `qc01` chỉ thấy dữ liệu kho được phân công; thử mở `tai-khoan/nhanvien` → **403**.

## 5. Lưu ý khi trình diễn
- Nêu rõ dữ liệu mẫu còn **5 YCXK nhiều phiếu xuất / 1 YCXK lệch trạng thái** (giữ nguyên theo C-03) — không dùng các phiếu này để demo.
- Phần **UI/responsive** chưa được kiểm thử tự động; trình diễn trực tiếp trên trình duyệt để thể hiện.
