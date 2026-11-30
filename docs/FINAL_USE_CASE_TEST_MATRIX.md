# MA TRẬN NGHIỆM THU UC01–UC30

Ngày: 30/11/2026 · Nhánh `merge-code` · Phương pháp: đối chiếu route/controller/model/view + kiểm thử thực thi (render theo vai trò, model test trên bản sao, truy vấn CSDL). Không đánh PASS nếu chỉ thấy route/nút.

| UC | Chức năng | Kết quả | Bằng chứng | Lỗi/Mức |
|---|---|---|---|---|
| UC01 | Thêm hàng hóa | **PASS** | Route `hang-hoa`, controller + model validate/insert; render 200 | — |
| UC02 | Sửa hàng hóa | **PASS** | `hang-hoa/update`, giữ phạm vi nhóm hàng | — |
| UC03 | Ngừng sử dụng hàng hóa | **PASS** | `hang-hoa/stop` + chặn khi còn nghiệp vụ dở dang | — |
| UC04 | Tra cứu hàng hóa | **PASS** | Danh sách + tồn theo kho người dùng; STT + dòng tổng kết | — |
| UC05 | Tra cứu lô hàng | **PASS** | `lo-hang` lọc theo kho; chi tiết chặn chéo kho | — |
| UC06 | Tiếp nhận hàng | **PARTIAL** | Render 200, model `receive()` có kiểm tra; **POST thật chưa chạy** | UI/POST blocked |
| UC07 | Tra cứu lô cần kiểm tra | **PASS** | `chat-luong` lọc theo kho QC đang làm việc | — |
| UC08 | Ghi nhận kết quả QC | **PASS** | 5 nhóm có tiêu chí (BB 8, BTP 8 sau migration 13); ghi nhận theo lô | — |
| UC09 | Xác nhận kết quả QC | **PASS** | Chỉ Quản lý kho; admin bị chặn; kiểm tra kho tương thích | — |
| UC10 | Lập phiếu nhập kho | **PARTIAL** | Model + render; **POST thật chưa chạy** | UI/POST blocked |
| UC11 | Lịch sử nhập kho | **PASS** | `nhap-kho/history` render theo quyền | — |
| UC12 | Thêm vị trí lưu trữ | **PASS** | Kiểm tra khu vực/kho/sức chứa | — |
| UC13 | Sửa vị trí | **PASS** | Không giảm dưới lượng đang dùng | — |
| UC14 | Ngừng dùng vị trí | **PASS** | `blockingReason()` 6 điều kiện | — |
| UC15 | Tra cứu vị trí | **PARTIAL** | Render 200; **số “đang lưu trữ” có thể tính kép** (TonKho + LuuKho) | **F-02 / HIGH** |
| UC16 | Gán lô vào vị trí | **PARTIAL** | `LuuKho::assign()` không chuyển `TonKho` ⇒ hàng có thể hiện ở 2 vị trí | **F-02 / HIGH** |
| UC17 | Điều chuyển nội bộ | **PASS** | Model: chặn khác kho, vượt tồn, sức chứa, tự duyệt 3 lớp | — |
| UC18 | Lập yêu cầu xuất | **PASS** | Tự gán `maKho` theo phân công; chặn khi thiếu kho | — |
| UC19 | Sửa yêu cầu xuất | **PASS** | Chỉ người lập + trạng thái Chờ duyệt | — |
| UC20 | Tra cứu yêu cầu xuất | **PASS** | Lọc theo kho (đã test `pending`-style: scope khác → 0) | — |
| UC21 | Phê duyệt yêu cầu xuất | **PASS** | 2 cấp: NV→QL/BGĐ, QL→BGĐ; chống tự duyệt; thông báo đúng cấp | — |
| UC22 | FEFO | **PASS** | Lọc còn tồn, chưa hết hạn, đạt QC, loại cách ly; báo cáo FEFO mới | — |
| UC23 | Lập phiếu xuất | **PASS** | `issue()` (NV) / `issueDraft()`+`approveDraft()` (QL→BGĐ) đã test: nháp không đổi tồn, BGĐ duyệt trừ đúng 3 kg | — |
| UC24 | Lập biên bản kiểm kê | **PASS** | Chỉ Quản lý kho (admin 403); K05 đã được phép kiểm kê | — |
| UC25 | Ghi nhận kết quả kiểm kê | **PARTIAL** | Dùng `TonKho` hiện tại thay `SnapshotTonKhoKiemKe` | **F-03 / MEDIUM** |
| UC26 | Đối chiếu số liệu | **PARTIAL** | Có màn hình đối chiếu; chưa kiểm POST | UI/POST blocked |
| UC27 | Xử lý chênh lệch | **PARTIAL** | Có luồng đề xuất–duyệt–thi hành; **cần rà lại scope ở `handle-discrepancy`** | **F-04 / HIGH** |
| UC28 | Hàng bất thường | **PASS** | Ghi nhận tăng `soLuongCachLy`; FEFO/xuất loại trừ (436 kg đang cách ly) | — |
| UC29 | Tra cứu tồn kho | **PASS** | 3 chế độ; KPI/báo cáo cùng phạm vi kho | — |
| UC30 | Báo cáo tồn kho & FEFO | **PASS** | Báo cáo tồn + **KPI 8 chỉ số** + **FEFO** (101 dòng, sắp HSD) | — |

## Tổng hợp

| Trạng thái | Số lượng |
|---|---|
| PASS | 22 |
| PARTIAL | 7 (UC06, UC10, UC15, UC16, UC25, UC26, UC27) |
| FAIL | 0 |
| NOT TESTED | 0 (phần POST/UI ghi là PARTIAL, không đánh PASS) |
| OUT OF SCOPE | 0 (liên kho không nằm trong UC đã xác nhận) |

## Lỗi phát hiện trong nghiệm thu (chưa sửa — chờ phê duyệt)

| Mã | Nội dung | Bằng chứng | Mức |
|---|---|---|---|
| F-01 | **Cài đặt mới từ `schema.sql` + `seed_data.sql` thất bại**: seed ghi vào `PhieuYeuCauXuatKho.maKho` (cột do migration 02 thêm) nên chạy seed sau schema sẽ lỗi; chạy migrations trước seed lại trùng dữ liệu tham chiếu `Kho` | Log import `_inst.txt`, `_inst2.txt` | **HIGH** |
| F-02 | Gán vị trí (UC16) không chuyển `TonKho` ⇒ tồn tại 2 vị trí/không phản ánh vị trí thực | `LuuKho::assign()`, `ViTriLuuTru::quantities()` | **HIGH** |
| F-03 | Kiểm kê dùng số dư hiện tại thay snapshot đã chụp | `KetQuaKiemKe::save()` | MEDIUM |
| F-04 | Cần rà soát phạm vi kho ở 5 action xử lý chênh lệch (`handle-discrepancy`, `propose`, `approve`, `reject`, `execute`) | `KiemKeController` | **HIGH** |
| F-05 | 5 YCXK có >1 phiếu xuất, 1 YCXK lệch trạng thái (giữ nguyên theo C-03) | Truy vấn QA | MEDIUM |
| F-06 | UI/JS/responsive/console + POST HTTP thật chưa kiểm thử | Không có trình duyệt | MEDIUM (BLOCKED) |

## Cập nhật sau Batch 17 (30/11/2026)

Ba Use Case trước đây PARTIAL do lỗi HIGH đã sửa, nay chuyển **PASS**:

| UC | Trước | Sau | Căn cứ |
|---|---|---|---|
| UC15 – Tra cứu vị trí | PARTIAL (F-02) | **PASS** | `ViTriLuuTru::quantities()` tính `daDung` theo `TonKho` → không tính kép với `LuuKho` |
| UC16 – Gán lô vào vị trí | PARTIAL (F-02) | **PASS** | `LuuKho::assign()` chuyển tồn sang vị trí đích + 2 bút toán sổ cái; tổng tồn không đổi |
| UC27 – Xử lý chênh lệch | PARTIAL (F-04) | **PASS** | 5 action kiểm tra `BienBanKiemKe::canAccess(...)` + `warehouseScope()` |

**Thống kê cập nhật:** PASS **25** · PARTIAL **4** (UC06, UC10, UC25, UC26) · FAIL **0** · NOT TESTED **0**.

Lỗi còn mở: **F-03** (snapshot kiểm kê — MEDIUM) · **F-05** (dữ liệu mẫu 5+1 phiếu — giữ theo C-03) · **F-06** (UI/POST/đồng thời — **BLOCKED**).

