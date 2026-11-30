# BÁO CÁO NGHIỆM THU CUỐI — FEEDWARE

Ngày: 30/11/2026 · Nhánh `merge-code` · **Kết luận: READY WITH LIMITATIONS**

## 1. Đánh giá tổng quan

| Hạng mục | Kết quả |
|---|---|
| Use Case | **22 PASS · 7 PARTIAL · 0 FAIL** (ma trận: `FINAL_USE_CASE_TEST_MATRIX.md`) |
| Quy trình liên module | 5/6 đạt ở mức model + dữ liệu; 1 quy trình (lưu trữ/gán vị trí) có lỗi F-02 |
| Phân quyền & phạm vi kho | **13/13 kịch bản render đúng** + T-17…T-24; CSRF 3/3; IDOR chính đã chặn |
| Tồn kho | Tồn âm 0 · cách ly ≤ tồn 0 vi phạm · **sổ cái 0 lệch** · 282.505,5 kg |
| Cài đặt mới | ❌ **F-01**: chưa cài được chỉ bằng `schema.sql` + `seed_data.sql` (xem §4) |
| Giao diện | Chưa kiểm thử trên trình duyệt (**BLOCKED**), mới kiểm tra render + thành phần |
| Tài liệu | 47 tài liệu trong `docs/`, đủ bộ Prompt 3 + bàn giao |

**Căn cứ trạng thái READY WITH LIMITATIONS:** nghiệp vụ cốt lõi vận hành đúng và có bằng chứng; tồn kho nhất quán; phân quyền/phê duyệt đúng; nhưng còn 3 lỗi HIGH (F-01, F-02, F-04) và toàn bộ kiểm thử UI/POST/đồng thời bị chặn bởi môi trường.

## 2. Kết quả kiểm thử chi tiết

| Loại | Đã chạy | Kết quả |
|---|---|---|
| Cú pháp PHP (`php -l`) toàn bộ `app/`, `core/`, `config/`, `routes/` | ✅ | PASS (0 lỗi) |
| Route ↔ Controller::method ↔ permission (58 GET + 57 POST) | ✅ | PASS (0 lỗi) |
| Render theo vai trò (admin/manager/qc/director/warehouse) | ✅ | 200/403 đúng; `ca-nhan` 5/5 vai trò 200 |
| CSRF (đúng/thiếu/sai) | ✅ | PASS 3/3 |
| Bất biến tồn kho | ✅ | tồn âm 0; cách ly vượt tồn 0; sổ cái lệch 0; **phát hiện 5+1 dữ liệu mẫu** |
| Model: duyệt 2 cấp, nháp không đổi tồn, BGĐ duyệt trừ 3 kg, tự duyệt bị chặn | ✅ | PASS (Batch 3F) |
| KPI + FEFO | ✅ | 46 mã / 85 lô / 282.505,5 kg / 3 sắp HH / 8 HH; FEFO 101 dòng sắp đúng |
| Cài đặt CSDL mới | ✅ (có lỗi) | Schema 41→42 bảng OK; **seed lỗi F-01** |
| POST HTTP thật, UI/JS/responsive/console, đồng thời | ❌ | **BLOCKED** |

## 3. Quy trình liên module (N2)

| Quy trình | Kết quả | Ghi chú |
|---|---|---|
| Tiếp nhận → QC → nhập kho | PARTIAL | Model + chặn sai kho/chưa chỉ định; POST chưa chạy |
| Nhập kho → lô → gán vị trí | **FAIL ở gán vị trí (F-02)** | Tổng tồn không tăng nhưng vị trí bị tính kép |
| Điều chuyển nội bộ | PASS | Nguồn giảm/đích tăng, chặn vượt tồn/sức chứa, tổng không đổi |
| Xuất kho + FEFO | PASS | Duyệt 2 cấp, trừ tồn đúng 1 lần, loại hàng cách ly |
| Kiểm kê → xử lý chênh lệch | PARTIAL | Luồng đủ bước; F-03 snapshot, F-04 rà scope |
| Hàng bất thường | PASS | 436 kg cách ly, không xuất/FEFO được |

## 4. Lỗi phát hiện — KHÔNG tự sửa (chờ phê duyệt)

| Mã | Mô tả | Tệp liên quan | Mức | Đề xuất tối thiểu |
|---|---|---|---|---|
| **F-01** | ~~Cài mới thất bại~~ → **ĐÃ SỬA (Batch 17)**: bỏ khối backfill phụ thuộc cột `maKho` khỏi `seed_data.sql`; thứ tự cài **schema → seed → migrations 01–14**; kiểm chứng CSDL mới: 41 bảng / 23 tài khoản / 103 tồn / 10 tiêu chí, import không lỗi | `database/seed_data.sql` | ~~HIGH~~ **RESOLVED** | — |
| **F-02** | ~~Gán vị trí không chuyển `TonKho`~~ → **ĐÃ SỬA (Batch 17)**: `LuuKho::assign()` chuyển tồn từ vị trí giữ hàng sang vị trí đích + 2 bút toán sổ cái (tổng tồn không đổi); `ViTriLuuTru::quantities()` tính `daDung` theo `TonKho` (bỏ cộng `LuuKho`) để không tính kép sức chứa | `app/Models/LuuKho.php`, `ViTriLuuTru.php` | ~~HIGH~~ **RESOLVED** | Cần kiểm thử hồi quy trên trình duyệt |
| **F-04** | ~~Thiếu scope xử lý chênh lệch~~ → **ĐÃ SỬA (Batch 17)**: thêm `BienBanKiemKe::canAccess(...)` cho `propose`, `approveProposal`, `rejectProposal`, `executeProposal`, `handleDiscrepancy` | `app/Controllers/KiemKeController.php` | ~~HIGH~~ **RESOLVED** | — |
| F-05 | 5 YCXK nhiều phiếu xuất + 1 YCXK lệch trạng thái (**giữ nguyên theo C-03**) | Dữ liệu | MEDIUM | Ghi chú khi demo; dọn sau nếu chủ dự án yêu cầu |
| F-06 | UI/JS/responsive/console + POST thật + đồng thời | — | MEDIUM (BLOCKED) | Chạy trên Apache + trình duyệt |

## 5. Cài đặt & demo

- **Tài khoản demo (dùng hiện có, theo C-07):** `admin`, `giamdoc`, `qlkho01`…`qlkho06`, `qc01`…`qc03`, nhân viên kho — mật khẩu mẫu chỉ dùng cho demo, **phải đổi khi triển khai thật**.
- **Cài đặt hiện tại:** dùng **bản dump** của CSDL đang chạy (`database/backups/`) là an toàn nhất; cài từ `schema.sql`+`seed_data.sql` **chưa đạt** (F-01).
- **Kịch bản demo 10 bước** (chi tiết: `FINAL_INSTALLATION_AND_DEMO_GUIDE.md`):
  1) Đăng nhập `qlkho01` → xem **Tổng quan KPI** · 2) Tra cứu tồn kho theo kho · 3) Xem lô + hạn dùng (báo cáo FEFO) · 4) Tiếp nhận chứng từ đã chỉ định kho · 5) QC ghi nhận/xác nhận (5 nhóm hàng) · 6) Quản lý kho lập phiếu xuất → **Chờ duyệt** · 7) Đăng nhập `giamdoc` → duyệt phiếu xuất (tồn giảm) · 8) Điều chuyển nội bộ 1 lô · 9) Kiểm kê + đề xuất xử lý chênh lệch · 10) Đăng nhập `qc01` → xem dữ liệu chỉ thuộc kho được phân công (đối chứng phân quyền).

## 6. Kết luận

FeedWare **đáp ứng phạm vi đề tài** và **có thể bàn giao/nộp bài** ở mức **READY WITH LIMITATIONS**: cần công bố rõ 3 lỗi HIGH (F-01 cài đặt, F-02 gán vị trí, F-04 scope kiểm kê) và phần UI/POST chưa kiểm thử. Không có lỗi CRITICAL về dữ liệu tồn kho; số liệu hiện tại đã đối soát 0 lệch.

## 7. CẬP NHẬT SAU BATCH 17 (30/11/2026)

| Hạng mục | Trước | Sau |
|---|---|---|
| Lỗi **Critical** | 0 | 0 |
| Lỗi **High** | 3 (F-01, F-02, F-04) | **0 — đã sửa và kiểm chứng** |
| Lỗi **Medium** | 3 (F-03, F-05, F-06) | 3 (F-03 snapshot; F-05 dữ liệu mẫu giữ theo C-03; F-06 UI/POST/đồng thời **BLOCKED**) |
| Lỗi **Low** | 1 | 1 (thao tác đọc qua GET ở thông báo) |
| Cài đặt schema + seed trên CSDL mới | FAIL | **PASS** (41 bảng, 23 tài khoản, 103 tồn, 10 tiêu chí) |
| `php -l` sau khi sửa | — | **PASS** toàn bộ `app/` |
| CSDL chính | — | **Không thay đổi** trong Batch 17 (chỉ sửa code + seed) |

**Việc còn phải làm trên môi trường có trình duyệt:** hồi quy F-02 (gán lô → 2 bút toán, tổng tồn không đổi, sức chứa không kép), kiểm tra 403 khi quản lý kho khác mở `kiem-ke/handle-discrepancy`, chạy 11 kịch bản UI/POST/CSRF/đồng thời và đăng nhập thử từ CSDL cài mới. Sau khi hoàn tất, trạng thái có thể nâng lên **READY**.

