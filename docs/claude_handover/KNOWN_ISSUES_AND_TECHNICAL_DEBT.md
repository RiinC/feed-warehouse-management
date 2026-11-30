# KNOWN ISSUES & TECHNICAL DEBT
| Mã | Nội dung | Mức | Trạng thái |
|---|---|---|---|
| F-03 | Kiểm kê dùng số dư `TonKho` hiện tại thay `SnapshotTonKhoKiemKe` → “số sách” có thể sai nếu phát sinh trong lúc kiểm | MEDIUM | **Mở** |
| F-05 | Dữ liệu demo: 5 YCXK có >1 phiếu xuất; 1 YCXK “Đã duyệt” đã có phiếu | MEDIUM | **Giữ** theo C-03; không dùng khi demo |
| F-06 | UI/JS/responsive/console, POST HTTP thật, kiểm thử đồng thời chưa chạy (không có trình duyệt). CSRF đã kiểm mức hàm 3/3 PASS | MEDIUM | **BLOCKED** |
| T-01 | `thong-bao/open` đổi trạng thái đã đọc bằng GET | LOW | Mở |
| T-02 | Chưa có nhật ký hoạt động hệ thống | LOW | Theo C-08: chưa cần |
| T-03 | Chưa có trang cài đặt hệ thống / hướng dẫn backup | LOW | Theo C-08: chưa cần |
| T-04 | 1 phiếu giao NCC + 1 YCNK chưa xác định kho nhận | LOW | Chỉ định tay khi demo |

**Đã sửa (Batch 17):** F-01 cài đặt schema+seed · F-02 gán vị trí chuyển tồn + 2 bút toán · F-04 scope 5 action xử lý chênh lệch kiểm kê.

## Cập nhật 30/11/2026 — sau Giai đoạn 2 & sửa lỗi R-01/R-02

| Mã | Trạng thái | Ghi chú |
|---|---|---|
| F-03 | **ĐÃ SỬA** | Kiểm kê dùng `SnapshotTonKhoKiemKe`: `BienBanKiemKe::captureSnapshot()` chụp ảnh tồn khi lập/sửa phạm vi biên bản; `KetQuaKiemKe::save()` lấy `soLuongSoSach` từ ảnh chụp (fallback `TonKho` cho lô ngoài sổ). |
| F-07 | **ĐÃ SỬA** | 3 biên bản ở trạng thái `Đang kiểm kê` bị bỏ sót: bổ sung vào `openOptions()`, `statusCounts()` và thứ tự sắp xếp danh sách. |
| B-01 | **ĐÃ SỬA** | 1 phiếu giao NCC + 1 YCNK thiếu kho nhận đã gán `K010001` (kho nguyên liệu); tổng tồn không đổi 282.505,5 kg. |
| F-08 | **MỞ (MEDIUM)** | Dữ liệu seed dùng `Đã hoàn thành`/`Đang kiểm kê` trong khi hằng số code dùng `Hoàn tất`/`Đang xử lý`; CHECK cho phép cả hai nên 28 biên bản `Đã hoàn thành` không lọt bộ lọc "Hoàn tất" (`statusCounts.hoanThanh = 0`). Cần chốt: chuẩn hoá dữ liệu về giá trị code, hoặc chấp nhận cả hai ở mọi truy vấn lọc. |
| R-03 | **CHƯA LÀM** | Đồng bộ UX 4 trang (`ton-kho`, `vi-tri-luu-tru`, `kiem-ke`, `xuat-kho`) — cần review từng View. |

| F-08 | **ĐÃ SỬA (hướng 1 — chuẩn hoá dữ liệu)** | `BienBanKiemKe`: 28 dòng `Đã hoàn thành → Hoàn tất`, 3 dòng `Đang kiểm kê → Đang xử lý`; `seed_data.sql` sửa 31 dòng trong đúng khối `BienBanKiemKe`. `KeHoachSanXuat` **giữ nguyên** `Đã hoàn thành` (bộ trạng thái riêng). Sao lưu: `database/backups/f08_status_backup_20261130.sql`. Kiểm chứng: `statusCounts.hoanThanh = 28`, `dangKiem = 3`, lọc "Hoàn tất" trả 28 biên bản, tồn kho 282.505,5 kg không đổi. |


## Đính chính 30/11/2026 — R-03 đã đạt (kiểm chứng bằng mã nguồn)

Kiểm tra lại 4 trang nêu ở U-01: **tất cả đã ẩn bộ lọc "Kho" khi người dùng bị cố định kho**, không cần sửa thêm:

| Trang | Bằng chứng |
|---|---|
| `ton-kho/index.php` | dòng 214–224: `<select name="maKho">` nằm trong `<?php if ($scope === null): ?> … <?php endif; ?>` |
| `kiem-ke/index.php` | dòng 344–354: nhánh `else` mới hiện "Kho kiểm kê"; có phạm vi thì chỉ hiện "Khu vực" |
| `vi-tri-luu-tru/index.php` | dòng 9: `if ($scope !== null) { unset($fields['maKho']); }` |
| `lo-hang/index.php`, `xuat-kho/yeu-cau/index.php` | không còn control `maKho` (đã tinh giản ở Batch 16) |

⇒ U-01/R-03: **RESOLVED (verified)**.
