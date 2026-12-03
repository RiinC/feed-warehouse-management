# CLAUDE REVIEW REPORT — GIAI ĐOẠN 2 (INDEPENDENT AUDIT)

Ngày: 30/11/2026 · Nhánh `merge-code` · Người review: Agent độc lập · **Không sửa mã nguồn trong bước này**

## 1. Phạm vi & phương pháp (có bằng chứng)

| Kiểm tra | Cách thực hiện | Kết quả |
|---|---|---|
| Cú pháp PHP toàn bộ `app/`, `core/`, `config/`, `routes/` | `php -l` từng file | **PASS** (0 lỗi) |
| Route ↔ Controller::method ↔ permission | Script đọc `Router::$routes` + reflection | **PASS** — 66 GET + 66 POST, 0 lỗi |
| `route('tên')` trong **mọi View** có tồn tại | Quét regex toàn bộ `app/Views/**` đối chiếu bảng route | **PASS — 0 route thiếu** (không có liên kết điều hướng chết) |
| `render()/partial()` trỏ View có tồn tại | Quét `app/Controllers` + `app/Views` | **1 cảnh báo giả** (`xuat-kho/yeu-cau/` + chuỗi nối động) |
| View mồ côi (không tham chiếu literal) | Đối chiếu danh sách file View với tham chiếu | **0** (theo mẫu phổ biến) |
| Bất biến tồn kho | Truy vấn CSDL | tồn âm 0 · `cachLy ≤ ton` 0 vi phạm · **sổ cái 0 lệch** |
| Render theo vai trò (13 kịch bản + T-17…T-24) | Mỗi request một tiến trình | **PASS** (200/403 đúng) |
| CSRF | Gọi `csrf_verify()` | **PASS 3/3** |
| Cài đặt mới | `schema → seed → 00_TAT_CA_MIGRATIONS.sql` trên DB riêng | **PASS** (0 lỗi; 18 tiêu chí QC; YCXK thiếu kho 0) |
| UI/JS/responsive/console, POST HTTP, đồng thời | Không có trình duyệt | **BLOCKED** |

## 2. Phân loại vấn đề theo nhóm A–E

| Nhóm | Nội dung | Kết quả |
|---|---|---|
| **A — Thiếu dữ liệu kiểm thử** | Kho/khu vực/vị trí/hàng hóa/lô/tồn/YCXK/phiếu xuất/kiểm kê | **Đủ** (6 kho, 99 vị trí, 120 hàng hóa, 96 lô, 105 tồn, 48 YCXK, 39 phiếu xuất, 32 BBKK) |
| **B — Thiếu dữ liệu liên kết** | 1 phiếu giao NCC và 1 YCNK **chưa có kho nhận** (không có chi tiết để suy kho) | **2 dòng** — cần chỉ định tay trước khi demo luồng nhập |
| **C — Thiếu chức năng** | Quét route/nút: không phát hiện nút không có endpoint; không có route trỏ Controller thiếu method | **0** |
| **D — Lỗi logic** | F-01/F-02/F-04 đã sửa (Batch 17) và có kiểm chứng; F-03 (snapshot kiểm kê) còn mở | **1 mở (MEDIUM)** |
| **E — Lỗi điều hướng/hiển thị** | 0 route thiếu trong View; 0 View thiếu; empty state có ở phần lớn danh sách | **0 lỗi chặn** |

## 3. Vấn đề còn mở (không sửa trong bước audit)

| Mã | Nội dung | Mức | Đề xuất |
|---|---|---|---|
| F-03 | Kiểm kê dùng `TonKho` hiện tại thay `SnapshotTonKhoKiemKe` | MEDIUM | Dùng số liệu snapshot khi đã chụp (Model `KetQuaKiemKe`) |
| F-05 | 5 YCXK nhiều phiếu xuất + 1 YCXK lệch trạng thái | MEDIUM | Giữ theo C-03; không dùng khi demo |
| F-06 | UI/JS/responsive/console, POST thật, đồng thời | MEDIUM | Chạy trên Apache + trình duyệt |
| B-01 | 2 chứng từ nhập chưa có kho nhận | LOW | Chỉ định kho trên giao diện trước demo hoặc bổ sung chi tiết |
| U-01 | Một số trang danh sách còn hiện bộ lọc/cột “Kho”, “Nhóm hàng” dư thừa với người cố định kho (`ton-kho`, `vi-tri-luu-tru`, `kiem-ke`, `xuat-kho`) | LOW | Áp dụng cùng quy tắc đã làm cho `lo-hang`, `hang-hoa` |

## 4. Đánh giá chất lượng theo tiêu chí

| Tiêu chí | Đánh giá |
|---|---|
| Architecture | Tốt — MVC nhất quán, Router tập trung auth/permission/CSRF |
| Code Quality | Tốt — Model chịu SQL, Controller mỏng, helper dùng chung |
| Functionality | 25/30 UC PASS, 4 PARTIAL (POST/UI chưa chạy, F-03), 0 FAIL |
| Business Logic | Đúng quy tắc đã chốt; chống tự duyệt; FEFO; tồn kho 0 lệch |
| Database | Nhất quán; 43 bảng; 14 migration + file gộp đã test |
| Navigation | **0 liên kết chết** (mọi `route()` trong View đều tồn tại) |
| Permissions | Backend kiểm quyền + phạm vi kho; QC fail-closed; admin view-only |
| Test Data | Đủ cho demo (trừ 2 chứng từ thiếu kho) |
| UI/UX | Thành phần dùng chung thống nhất; STT + dòng tổng kết; UI thật chưa kiểm thử |
| Deployment | Cài mới PASS theo `schema → seed → 00_TAT_CA_MIGRATIONS.sql` |
| Documentation | 21 tài liệu `docs/` + 13 tài liệu `docs/claude_handover/` |

## 5. Kết luận audit

- **Không phát hiện lỗi điều hướng/route/view** ở mức tĩnh; không có nút dẫn trang không tồn tại.
- Chỉ còn **1 lỗi logic mức MEDIUM** (F-03) và các hạn chế đã công bố (F-05 dữ liệu demo, F-06 kiểm thử trình duyệt).
- **Trạng thái: READY WITH LIMITATIONS** — có thể demo/nộp; nên sửa F-03 và chạy hồi quy trình duyệt để nâng lên **READY**.

## 6. Cần chủ dự án phê duyệt để tiếp tục (Giai đoạn 3–4)

| # | Việc | Ảnh hưởng |
|---|---|---|
| R-01 | Sửa **F-03**: dùng `SnapshotTonKhoKiemKe` khi ghi nhận kết quả kiểm kê | Logic kiểm kê (Model) — sửa tối thiểu, cần hồi quy UC25/UC26 |
| R-02 | Chỉ định kho cho **2 chứng từ** còn thiếu (B-01) | Dữ liệu demo (có migration/backfill tương tự đã làm) |
| R-03 | Đồng bộ UX **U-01** ở 4 trang còn lại | Chỉ hiển thị (View), không đổi dữ liệu |
| R-04 | Chạy bộ kiểm thử **UI/POST/CSRF/đồng thời** (F-06) | Cần môi trường trình duyệt |
