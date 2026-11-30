# BÁO CÁO KIỂM THỬ HỆ THỐNG — FEEDWARE

Ngày tổng hợp: 30/11/2026 · Branch `merge-code` · Môi trường: XAMPP, PHP 8.2.12, MariaDB 10.4.32

## 1. Phạm vi & giới hạn

| Hạng mục | Trạng thái |
|---|---|
| Kiểm tra cú pháp PHP toàn bộ `app/`, `core/`, `config/`, `routes/` | **Đã chạy — Pass** |
| Đối chiếu route → Controller::method → permission (58 GET + 57 POST) | **Đã chạy — Pass** (1 cảnh báo giả: route trang chủ dùng closure) |
| Kiểm thử logic Model trên **bản sao CSDL** (`feed_wms_test_b2`) | **Đã chạy — Pass** (các mục có ghi chú) |
| Kiểm thử phân quyền truy cập theo vai trò (router + permission + render) | **Đã chạy — Pass 13/13** (xem mục 3) |
| Kiểm thử HTTP/form/CSRF trên trình duyệt (bấm nút, submit form) | **CHƯA CHẠY** — không có trình duyệt trong môi trường |
| Kiểm thử UI (bố cục, responsive, thông báo, JS) | **CHƯA CHẠY** |
| Kiểm thử đồng thời (2 người cùng duyệt/xuất) | **CHƯA CHẠY** |

> Mọi kết quả “Pass” dưới đây đều kèm bằng chứng thực thi. Không có mục nào được đánh Pass khi chưa chạy.

## 2. Kiểm thử nghiệp vụ đã thực hiện (trên bản sao)

| Mã | Kịch bản | Kết quả | Bằng chứng |
|---|---|---|---|
| T-01 | Admin/QL kho không duyệt được YCXK do Quản lý kho lập | Pass | Thông báo “phải do Ban giám đốc phê duyệt” |
| T-02 | Lập phiếu xuất nháp (QL kho) không làm thay đổi tồn | Pass | Tồn 282.505,5 → 282.505,5 |
| T-03 | Người lập tự duyệt phiếu xuất | Pass (bị chặn) | “Bạn không được tự duyệt phiếu xuất do chính mình lập.” |
| T-04 | BGĐ duyệt phiếu xuất → trừ tồn đúng số lượng | Pass | 282.505,5 → 282.502,5 (3 kg), 1 bút toán sổ cái |
| T-05 | YCXK chuyển “Đã xuất kho” sau khi duyệt phiếu | Pass | `trangThai = Đã xuất kho` |
| T-06 | YCXK ngoài phạm vi kho → không truy cập được | Pass | `find(id,'K999999') = null` |
| T-07 | Tài khoản không được phân công kho → 0 dòng dữ liệu | Pass | `search(scope='-1') = 0` |
| T-08 | Phân công QC–kho và phạm vi làm việc | Pass | NV000018 → K010001 (có K01,K05)… |
| T-09 | Chỉ định kho nhận chứng từ | Pass | PG/YCNK nhận `maKhoNhan`, hiển thị tên kho |
| T-10 | Đổi kho đã chỉ định / chỉ định chéo kho | Pass (bị chặn) | 2 thông báo tương ứng |
| T-11 | Lọc chứng từ theo kho nhận | Pass | `pending_K010001=2`, `pending_K999999=0` |
| T-12 | Dòng tổng kết danh sách (trang 1/2/3, rỗng) | Pass | “1–10/125”, “11–20/125”, “21–25/25”, “Không có bản ghi phù hợp” |
| T-13 | STT liên tục giữa các trang | Pass | Trang 3 (10 dòng/trang) → STT 21, 22 |
| T-14 | Migration chạy trên bản sao trước CSDL chính | Pass | 07/08/09/10/11 đều chạy bản sao trước, có backup |
| T-15 | Đối soát `TonKho` ↔ sổ cái sau migration 12 | Pass | 0 dòng lệch; tổng tồn 282.505,5 kg không đổi |
| T-16 | Trigger sổ cái còn hiệu lực sau đối soát | Pass | `trg_LSBD_no_update`, `trg_LSBD_no_delete` tồn tại |
| T-17 | Quản trị tài khoản: admin xem/cấp/sửa | Pass | `tai-khoan`, `tai-khoan/create`, `tai-khoan/edit?id=TK000001` → 200 |
| T-18 | Quản trị tài khoản: manager/QC bị chặn | Pass | manager `tai-khoan` → 200 (chỉ xem), `tai-khoan/create` → 403; QC `tai-khoan` → 403 |
| T-19 | Khóa/mở khóa + đặt lại mật khẩu (Model, trên bản sao) | Pass | Trạng thái đổi đúng; `password_verify` mật khẩu mới = true; khôi phục mật khẩu mẫu |
| T-20 | Trang tiếp nhận sau khi sửa lỗi `DanhMuc::kho()` | Pass | admin `tiep-nhan` → 200 (trước đó 500) |
| T-21 | Lọc danh sách tài khoản theo vai trò/kho | Pass | vaiTro QC: 23 → **3**; QL kho: 6; maKho K010001: 3 |
| T-22 | Tên kho hiển thị ở danh sách tài khoản & nhân sự | Pass | “K010001 — Kho nguyên liệu”, “Kho bao bì” |
| T-23 | Quản lý nhân sự: admin xem/thêm/sửa, manager chỉ xem, QC bị chặn | Pass | admin `nhanvien` & `nhanvien/edit` → 200; manager → 200 (không có nút); QC → 403 |
| T-24 | Trang phân quyền (ma trận) | Pass | admin & manager → 200 (65.417 B) |

## 3. Kiểm thử dữ liệu (sau các migration)

| Chỉ tiêu | Giá trị |
|---|---|
| Tổng tồn (`SUM(soLuongTon)`) | 282.505,5 kg |
| Hàng cách ly (`SUM(soLuongCachLy)`) | 436 kg (19 dòng) |
| Giữ chỗ (`SUM(soLuongDaGiu)`) | 0 (đã giải phóng theo Q5) |
| Phân công QC–kho | 6 dòng / 3 nhân viên QC |
| Chứng từ nhập chưa chỉ định kho | PG: 1/43 · YCNK: 5/57 |
| YCXK chưa xác định kho | 7/48 (giữ “chờ xác nhận”, bị chặn duyệt/FEFO/xuất) |
| Sổ cái vs số dư `TonKho` | **0 dòng lệch** (đã đối soát ở Batch 8: bổ sung tồn đích PDC2611070002, hạ tồn nguồn về 2.878 kg). Tổng tồn không đổi 282.505,5 kg |

## 3. Kiểm thử truy cập theo vai trò (render thật, mỗi request một tiến trình)

Thực hiện bằng cách nạp `core/bootstrap.php` + `routes/web.php`, gán `$_SESSION['user']` theo tài khoản thật trong CSDL rồi gọi `Router::dispatch()` với `REQUEST_URI` tương ứng — nghĩa là **đi qua đúng Router, Permission, Controller, Model và render View** (không chỉ đọc code).

| Vai trò | Đường dẫn | Kỳ vọng | Kết quả |
|---|---|---|---|
| admin (NV000001) | `dashboard` | 200 | **200** (24.579 bytes) |
| admin | `xuat-kho/phieu-xuat/approve` | 403 (admin không duyệt phiếu) | **403** |
| admin | `tai-khoan/phancong` | 200 | **200** |
| admin | `tiep-nhan` | 200 (chỉ xem) | **200** |
| manager (NV000004, K01) | `tiep-nhan` | 200 | **200** |
| manager | `xuat-kho/phieu-xuat/approve` | 403 (chỉ BGĐ) | **403** |
| manager | `xuat-kho/phieu-xuat` | 200 | **200** |
| qc (NV000018) | `ton-kho` | 200 (đã lọc kho được phân công) | **200** (69.975 bytes) |
| qc | `chat-luong` | 200 | **200** |
| qc | `tai-khoan/phancong` | 403 | **403** |
| director (NV000002) | `xuat-kho/phieu-xuat/approve` | 200 | **200** |
| director | `kiem-ke` | 403 (không thuộc quyền) | **403** |
| director | `tai-khoan/phancong` | 403 | **403** |

Kết luận: **13/13 kỳ vọng đúng** — phân quyền route hiển thị đúng theo vai trò, trang 403 hiển thị thay vì lỗi 500.

## 4. Kịch bản cần chạy trước nghiệm thu (chưa thực hiện)

1. Đăng nhập lần lượt 5 vai trò; kiểm tra menu/sidebar đúng quyền.
2. Tiếp nhận → QC ghi nhận → QL xác nhận → Nhập kho → Tồn kho tăng đúng.
3. Gán lô vào vị trí → kiểm tra sức chứa, tổng tồn không đổi.
4. Điều chuyển nội bộ: gửi → duyệt → thực hiện; thử vượt tồn nguồn.
5. YCXK: NV lập → QL duyệt → FEFO → phiếu xuất (NV) trừ tồn.
6. YCXK: QL lập → BGĐ duyệt → phiếu xuất “Chờ duyệt” → BGĐ duyệt trừ tồn.
7. Thử tự duyệt, truy cập ID ngoài phạm vi kho, POST thiếu CSRF.
8. Kiểm kê: lập → ghi → đối chiếu → duyệt → thi hành; kiểm tra tồn chỉ đổi sau thi hành.
9. Hàng bất thường: ghi nhận → kiểm tra FEFO/xuất bị loại → xử lý trả NCC/tiêu hủy.
10. QC nhiều kho: đổi “Kho làm việc” và kiểm tra dữ liệu đổi theo.
11. Responsive: 1920 / 1366 / 768 / 390 px.

## 5. Rủi ro còn mở

| Mã | Nội dung | Mức |
|---|---|---|
| R-01 | ~~4 dòng lệch sổ cái ↔ `TonKho`~~ → **Đã xử lý (Batch 8)**: 0 dòng lệch, tổng tồn không đổi | RESOLVED |
| R-02 | 7 YCXK + 6 chứng từ mẫu chưa xác định kho | MEDIUM |
| R-03 | Chưa kiểm thử **form POST/CSRF trên trình duyệt** và **đồng thời** (phân quyền truy cập đã test 13/13) | MEDIUM |
| R-04 | ~~`config/app.php` còn `debug = true`~~ → **Đã xử lý**: debug lấy từ biến môi trường `FW_DEBUG`, mặc định **false** | RESOLVED |
| R-05 | ~~Chưa có màn hình quản lý tài khoản/mật khẩu~~ → **Đã xử lý (Batch 10)**: danh sách + cấp tài khoản + đổi tên đăng nhập + đặt lại mật khẩu + khóa/mở khóa, có chặn khóa admin cuối cùng | RESOLVED |
