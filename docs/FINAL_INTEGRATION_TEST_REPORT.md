# BÁO CÁO KIỂM THỬ LIÊN MODULE (N2)

Ngày: 30/11/2026 · Phương pháp: đọc code luồng + gọi Model trên bản sao `feed_wms_test_b2` + đối chứng số liệu CSDL. POST/HTTP thật: **BLOCKED**.

| Quy trình | Kết quả | Bằng chứng thực thi | Lỗi |
|---|---|---|---|
| 1. Tiếp nhận → QC → nhập kho | **PARTIAL** | Render 200 cho `tiep-nhan`, `chat-luong`, `nhap-kho`; `TiepNhan::receive()` chặn chứng từ chưa/sai kho nhận; QC chỉ cho lô `Chờ kiểm tra`; nhập kho kiểm tra kho tương thích nhóm hàng | POST chưa chạy |
| 2. Nhập kho → lô → gán vị trí | **FAIL (F-02)** | `NhapKho` tăng `TonKho` + sổ cái; nhưng `LuuKho::assign()` không chuyển `TonKho` ⇒ hàng tính ở 2 vị trí, “đang lưu trữ” tại vị trí tạm vẫn còn | **F-02 HIGH** |
| 3. Điều chuyển nội bộ | **PASS** | Model chặn khác kho, vượt tồn khả dụng, vượt sức chứa; ghi 2 bút toán; tổng tồn kho không đổi; chống tự duyệt 3 lớp | — |
| 4. YCXK → duyệt → FEFO → phiếu xuất | **PASS** | Test trên bản sao: nháp **không đổi tồn** (282.505,5 → 282.505,5); tự duyệt bị chặn; BGĐ duyệt trừ đúng **3 kg**; YCXK → “Đã xuất kho”; 1 bút toán | — |
| 5. Kiểm kê → đối chiếu → xử lý chênh lệch | **PARTIAL** | Luồng đủ bước; `BienBanKiemKe::canAccess`; thi hành sinh `PhieuDieuChinhTonKho` + bút toán; chặn thi hành khi số sách đã thay đổi | F-03 (snapshot), F-04 (scope) |
| 6. Hàng bất thường | **PASS** | Ghi nhận tăng `soLuongCachLy`; 436 kg đang cách ly không xuất/không vào FEFO; hạ cấp chất lượng giải phóng cách ly | — |

## Kiểm tra nhất quán dữ liệu giữa module

| Chỉ tiêu | Kết quả |
|---|---|
| `TonKho` vs sổ cái (toàn hệ thống) | **0 lệch** |
| Tồn âm | 0 |
| `soLuongCachLy > soLuongTon` | 0 |
| YCXK có >1 phiếu xuất (dữ liệu mẫu) | **5** (F-05, giữ theo C-03) |
| YCXK “Đã duyệt” đã có phiếu xuất | **1** (F-05) |
| YCXK thiếu `maKho` | **0** sau migration 14 (trước: 12) |
| Chứng từ nhập thiếu kho nhận | PG 1, YCNK 1 (không có chi tiết để suy kho) |

## Giới hạn
- Không kiểm thử được: submit form thật, redirect/flash, hai người thao tác đồng thời trên cùng bản ghi (chỉ chứng minh bằng CAS tuần tự), khóa dòng khi 2 transaction song song.
