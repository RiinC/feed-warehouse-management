# BÁO CÁO KIỂM THỬ G-03 — UI / POST / CSRF / ĐỒNG THỜI

Ngày: 30/11/2026 · Branch `merge-code` · Môi trường: XAMPP, PHP 8.2.12, MariaDB 10.4.32, CSDL `feed_wms`

> Nguyên tắc: chỉ ghi PASS cho nội dung **đã thực thi**. Không mô phỏng kết quả trình duyệt.

## 1. Tổng hợp trạng thái

| Nhóm kiểm thử | Trạng thái | Ghi chú |
|---|---|---|
| Kiểm thử CSRF (mức hàm, thực thi) | ✅ **PASS 3/3** | Xem §2 |
| Bất biến tồn kho (truy vấn CSDL thật) | ✅ **PASS 3/4** | Phát hiện 2 vấn đề dữ liệu, xem §3 |
| Phân quyền truy cập (render thật theo vai trò) | ✅ **PASS** | 13/13 kịch bản ở `SYSTEM_TEST_REPORT.md` §3 + T-17…T-24 |
| Chống tự duyệt / duyệt trùng (mức model) | ✅ **PASS** | `approveDraft()` chặn tự duyệt; CAS `WHERE trangThai = …` chặn duyệt lần 2 (Batch 3F test) |
| **Kiểm thử UI trên trình duyệt** (bố cục, JS, modal, responsive) | 🚫 **BLOCKED** | Không có trình duyệt trong môi trường CLI |
| **POST qua HTTP thật** (submit form, redirect, flash) | 🚫 **BLOCKED** | Không có web server/phiên đăng nhập thật |
| **Đồng thời thực sự** (2 phiên song song) | 🚫 **BLOCKED** | Cần 2 phiên + công cụ tải; mới chứng minh bằng CAS tuần tự |

## 2. CSRF — thực thi trực tiếp trên hàm `csrf_verify()`

| Mã | Kịch bản | Kết quả thực tế | Đánh giá |
|---|---|---|---|
| CSRF-01 | Token trong session = token gửi lên | `true` | **PASS** |
| CSRF-02 | Không gửi token | `false` (chặn) | **PASS** |
| CSRF-03 | Gửi token sai | `false` (chặn) | **PASS** |

Ghi chú: Router kiểm CSRF cho **mọi** POST trước khi gọi Controller; thiếu/sai → flash lỗi + redirect (không thực thi nghiệp vụ).

## 3. Bất biến dữ liệu tồn kho (truy vấn CSDL chính)

| Mã | Kiểm tra | Kết quả | Đánh giá |
|---|---|---|---|
| INV-01 | Số dòng `soLuongTon < 0` | **0** | **PASS** |
| INV-02 | Số dòng `soLuongCachLy > soLuongTon` | **0** | **PASS** |
| INV-03 | Sổ cái vs số dư `TonKho` lệch | **0** | **PASS** |
| INV-04 | YCXK có **> 1 phiếu xuất** | **5** | **FAIL (dữ liệu)** |
| INV-05 | YCXK trạng thái “Đã duyệt” nhưng **đã có** phiếu xuất | **1** | **FAIL (dữ liệu)** |

### Nguyên nhân & đề xuất cho INV-04 / INV-05

- Code hiện tại **chặn** tạo phiếu xuất thứ hai (`SELECT … FOR UPDATE` trên `PhieuXuatKho` theo `maYeuCauXuat` → “Yêu cầu này đã có phiếu xuất kho”).
- 5 trường hợp trùng và 1 trạng thái lệch là **dữ liệu mẫu cũ** phát sinh trước khi có kiểm tra này (giai đoạn dữ liệu demo chưa được làm sạch).
- **Không tự xoá/sửa** dữ liệu. Đề xuất: (a) đối chiếu từng yêu cầu với các phiếu xuất tương ứng, (b) giữ phiếu hợp lệ, huỷ phiếu dư bằng chứng từ có lý do, (c) đồng bộ `trangThai` YCXK theo phiếu còn hiệu lực. Cần chủ dự án xác nhận trước khi chạy.

## 4. Các kịch bản 11 bước (theo kế hoạch) — trạng thái thực tế

| # | Kịch bản | Trạng thái |
|---|---|---|
| 1 | Đăng nhập 5 vai trò, kiểm tra menu/sidebar | ⚠️ PARTIAL — đã kiểm qua render + `canRoute()`, **chưa kiểm bằng trình duyệt** |
| 2 | Tiếp nhận → QC → nhập kho → tồn tăng | 🚫 BLOCKED (POST/HTTP) |
| 3 | Gán lô vào vị trí, tổng tồn không đổi | 🚫 BLOCKED |
| 4 | Điều chuyển nội bộ (duyệt/thực hiện, vượt tồn) | 🚫 BLOCKED (đã kiểm logic model ở Batch 3) |
| 5 | YCXK: NV lập → QL duyệt → FEFO → phiếu xuất | 🚫 BLOCKED (logic đã kiểm) |
| 6 | YCXK: QL lập → BGĐ duyệt → phiếu xuất chờ duyệt → BGĐ duyệt | ✅ PASS ở mức model (Batch 3F: nháp không đổi tồn, BGĐ duyệt trừ đúng 3 kg) |
| 7 | Tự duyệt / IDOR / POST thiếu CSRF | ✅ PASS (chặn tự duyệt; `find(id, scope khác)` trả null; CSRF 3/3) |
| 8 | Kiểm kê → đối chiếu → duyệt → thi hành | 🚫 BLOCKED (POST) |
| 9 | Hàng bất thường → loại khỏi FEFO → xử lý | ✅ PASS mức model (436 kg cách ly không xuất được) |
| 10 | QC nhiều kho đổi “Kho làm việc” | ✅ PASS (KPI/FEFO lọc đúng kho; `pending_K999999 = 0`) |
| 11 | Responsive 1920/1366/768/390 | 🚫 BLOCKED (trình duyệt) |

## 5. Kết luận

- **Phần chạy được đều PASS** (CSRF 3/3, tồn âm 0, cách ly ≤ tồn, sổ cái 0 lệch, chống tự duyệt, chặn duyệt trùng).
- **Phát hiện 2 vấn đề dữ liệu mẫu** (INV-04: 5 yêu cầu có nhiều phiếu xuất; INV-05: 1 trạng thái lệch) — cần quyết định dọn dữ liệu.
- **Toàn bộ kiểm thử UI/POST/đồng thời thực sự: BLOCKED** do thiếu môi trường trình duyệt/web server. Cần chạy lại trên môi trường có trình duyệt trước khi ký nghiệm thu.
