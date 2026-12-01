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

## Cập nhật 01/12/2026 — V0.0 (chi tiết: `FINAL_PRODUCT_REVIEW_REPORT.md`)

| Mã | Trạng thái |
|---|---|
| F-06 | **ĐÃ KIỂM THỬ** bằng Edge headless + curl: 465 lượt tải 0 lỗi JS; POST thật & đồng thời đã chạy (xem báo cáo) |
| V-01…V-10 | **ĐÃ SỬA** (POST 500 ở Tài khoản/Cá nhân/Tiếp nhận; FEFO 500; phạm vi kho kiểm kê; mảng đầu vào; log lỗi; UI nhỏ) |
| F-05 | **Ghi nhận, không sửa** — 5 YCXK 2 phiếu hợp lệ; 3 YCXK bất thường (2611169901, 2611080008, 2611090006) không dùng khi demo |
| F4b, F3, F10 | **ĐÃ SỬA 01/12/2026** theo quy trình chủ dự án chốt: BGĐ duyệt phương án kiểm kê; phân bổ lô → nhập kho chính thức; QL kho lập phiếu xuất (xem `APPROVAL_WORKFLOW.md`) |
| F6, F1, F8 | **MỞ (Medium)** · F2, F7, F9: Low |

## Cap nhat 01/12/2026 - xu ly 6 nhom ton dong
- R-06 (F6): KetQuaKiemKe::save chan (lo, vi tri) ngoai pham vi bien ban qua BienBanKiemKe::positionInScope(); so so sach chi lay tu SnapshotTonKhoKiemKe; bo fallback TonKho. DA SUA + kiem chung (trong pham vi=true, ngoai=false).
- R-02 (F2): DieuChuyen tinh kha dung = ton - daGiu - cachLy (3 cho). DA SUA.
- R-07 (F7): form_token kiem ke chi danh dau sau khi luu thanh cong. DA SUA.
- R-09 (F9): ma phieu nhap + ma bien dong dung MaChungTu::next. DA SUA.
- R-10: migration 20261201_15 (truong doan dung kho, huy PNK2611060001, tao BBKK2612010001 co snapshot 50 dong); 00_TAT_CA_MIGRATIONS.sql da regenerate (15 file). DA CHAY + kiem chung: 106 dong, 282505.5 kg, cach ly 436, 0 vi pham.
- CON MO: R-01 (YCXK kha dung theo kho + huy YCXK Da duyet), R-08 (hang bat thuong tu choi thay vi kep), R-11 (CSS: kiem-ke dung he cukcuk-* rieng; xuat-kho thieu filter-row/table-wrap nhu cac trang khac).

### Cap nhat tiep 01/12/2026
- R-01: DA SUA phan du lieu: checkAvailableInTransaction(lines, maKho) + validate() tinh kha dung theo kho va tru soLuongDaGiu; them ViTriLuuTru::belongsToKho(); helper currentStaffKho()/availableKgForKho(). Kiem chung: HH05000001 toan he thong 27457 kg nhung kho K010001 = 0 kg (truoc day van lap YCXK duoc).
- R-01b: CHUA LAM - he thong CHUA co ham huy YCXK nao (chi co approve/reject). Can: PhieuYeuCauXuatKho::cancel() + XuatKhoController::cancelRequest() + route POST + nut Huy o trang chi tiet, giai phong soLuongDaGiu va DeXuatLoHang.
- R-08: DA SUA - insertManualItem tu choi khi soLuong > (ton - cachLy); giu quy tac chan trung theo (lo, vi tri, loai) vi cachLy da cong don nen khong the vuot ton.
- R-11: CHUA LAM - da do nguyen nhan: kiem-ke dung he class cukcuk-* (create 50, index 31, edit 18 lan; module khac 0); xuat-kho thieu table-wrap/filter-row so voi nhap-kho/ton-kho.

- R-01b: DA SUA - bo sung chuc nang huy YCXK: PhieuYeuCauXuatKho::cancel(), XuatKhoController::cancelRequest(), route POST xuat-kho/yeu-cau/cancel, quyen xuat-kho.cancel (manager, warehouse), nut Huy o trang chi tiet. Chan khi da co phieu xuat; giai phong giu cho FEFO (DeXuatLoHang -> Da huy, TonKho.soLuongDaGiu giam). Con lai: R-11 (CSS).
- Don goi phat hanh: da xoa database/import_install.bat va VERSION. Giu FEEDWARE_V0.0_INSTALL.sql + build_install.php (cong cu sinh file cai dat).

- R-11: DA XU LY (01/12/2026) - (1) outbound.css: them khoi override dong bo header/o padding/border bang theo components.css (design system chung) va @media print an sidebar/header/nut khi in phieu xuat; (2) inventory.css: them cau CSS cho 22 class cukcuk-* dung trong kiem-ke (cukcuk-card, cukcuk-create-top-grid, cukcuk-clean-tab-bar, cukcuk-tab-item, cukcuk-input-control, cukcuk-pagination-footer, cukcuk-static-*, cukcuk-field-label); KHONG dong vao cukcuk-modal-* vi da co style cuc bo va JS dieu khien. Kiem chung: outbound.css 142/142 braces, inventory.css 92/92 braces - khong vo cu phap. Con lai: can xem truc quan tren trinh duyet (F-06).
