# FINAL PRODUCT REVIEW REPORT — FeedWare V0.0

Ngày: 01/12/2026 · Nhánh `merge-code` · Chưa commit/push. Nhãn: `[VERIFIED]` đã chạy thật · `[STATIC]` chỉ đọc mã · `[BLOCKED]` chưa kiểm thử được.

## 1. Kết luận

**`READY WITH LIMITATIONS`** — không còn lỗi Critical/High đã biết. Giới hạn: chưa rà thẩm mỹ từng trang, chưa thử đầy đủ in/xuất dữ liệu, còn lỗi Medium/Low (§6).

Chủ dự án đã chốt 3 quy trình (01/12/2026), đã triển khai và kiểm chứng (§3b):
1. Kiểm kê: NV kho/QL kho đề xuất → **Ban giám đốc** duyệt → QL kho thi hành.
2. Nhập kho: QC đạt → **phân bổ lô vào vị trí** (chưa đổi tồn) → **nhập kho chính thức** (tồn tăng tại các vị trí đã phân bổ).
3. Xuất kho: NV kho lập YCXK → QL duyệt → **QL kho lập phiếu xuất** → BGĐ duyệt.

## 2. Phương pháp kiểm thử (môi trường có Edge + Node + curl) `[VERIFIED]`

| Phương pháp | Kết quả |
|---|---|
| Baseline CSDL đang chạy | 43 bảng · TonKho 106 dòng · 282.505,5 kg · tồn âm 0 · cachLy>tồn 0 · 23 tài khoản — **không đổi** sau toàn bộ đợt |
| `php -l` 162 file; quét lời gọi method không tồn tại | 0 lỗi |
| Crawl HTTP đăng nhập thật theo vai trò (admin, giamdoc, qlkho, qc, nhân viên kho…) | ~1.000 trang, 0 lỗi 5xx/PHP warning |
| Fuzz đầu vào bất thường × mọi route GET+POST × 5 vai trò + CSRF thiếu | 2.900+ request, 0 lỗi 500 |
| Edge headless: 5 vai trò × 31 trang × 3 kích thước | 465 lượt, 0 lỗi JS/console, 0 tràn ngang trang (chỉ 403 đúng thiết kế) |
| Tương tác trình duyệt | tìm kiếm, lọc, empty state, phân trang, validate form, menu mobile — đạt |
| Cài sạch (import đúng 1 file vào CSDL độc lập) | 0 lỗi; 43 bảng/356 cột/100 FK/193 CHECK/229 chỉ mục khớp CSDL đang chạy |
| Quét liên kết/form lạc đường dẫn | 0 sau sửa |
| E2E nghiệp vụ qua HTTP (subagent QA + script riêng), gồm gửi lặp/song song | xem §3b, §5 |
| Mắt người (thẩm mỹ từng trang), in/xuất dữ liệu | `[STATIC]`/chưa kiểm thử đầy đủ — độ tin cậy thấp |

## 3. Lỗi đã sửa

| Mã | Mức | Lỗi → sửa |
|---|---|---|
| V-01 | High | Mọi POST của Tài khoản/Nhân viên/Phân công/Cá nhân/Tiếp nhận → 500 (`postString()` không tồn tại) → thêm vào `core/Controller.php`; 14/14 kiểm thử chức năng đạt |
| V-02 | High | Báo cáo Hạn sử dụng (FEFO) luôn 500 (`getString()` thiếu) → sửa; bố cục bảng gọn lại, "Quá hạn N ngày" |
| V-03 | High | Kiểm kê: ghép tham số chéo kho vẫn lập/duyệt/thi hành phương án, lưu đối chiếu → `guardDiscrepancyScope()` (biên bản thuộc phạm vi **và** chênh lệch/phương án thuộc biên bản) |
| V-11 | High | 10 view (bao-cao, chat-luong, nhap-kho) hardcode `/feed-warehouse-management/public` ⇒ form/liên kết trỏ sai khi cài ở `/feedware` → dùng `base_url()` |
| V-04 | Medium | `?trangThai[]=x` → 500 → `Request::clean()`; `search-form` chịu mảng |
| V-05 | Medium | Nút "Xem hồ sơ" hàng bất thường dẫn tới 403 → ẩn theo quy tắc sở hữu |
| V-06 | Medium | Lỗi hệ thống không ghi log → `error_log` + trang "Lỗi hệ thống" thân thiện |
| V-07/08/09 | Low | Dòng "Hiển thị…" lặp ở Tồn kho; FEFO bố cục; dọn code chết/route comment cũ |
| V-10 | Medium (tài liệu) | README/INSTALLATION_GUIDE thiếu migration; PHP ≥ 8.0 → một file cài đặt + QUICK_START |
| F-05 | — | Không sửa (đã truy vấn): 5 YCXK 2 phiếu hợp lệ; YCXK2611169901, 2611080008, 2611090006 là dữ liệu demo bất thường — không dùng khi demo |

## 3b. Triển khai 3 quy trình đã chốt `[VERIFIED]` (CSDL cài sạch, HTTP thật)

| Quy trình | Thay đổi | Bằng chứng |
|---|---|---|
| Kiểm kê | `permissions.php`: `propose` = QL+NV kho; `approve` = BGĐ; `discrepancy`; BGĐ có `view`; thông báo; nút "Xử lý chênh lệch" | 12/12: NV kho đề xuất; QL/NV kho duyệt → 403; BGĐ duyệt; BGĐ thi hành → 403; QL kho thi hành đúng 1 lần (3 lần song song), tồn đổi đúng, 1 bút toán |
| Nhập kho | `LuuKho::assignPending/cancelPending`; `NhapKho` nhập tại từng vị trí đã phân bổ, bắt buộc tổng phân bổ = số lượng nhập; view/menu cập nhật; `ViTriLuuTru::quantities` cộng phân bổ chờ nhập | 25 kiểm thử: chưa phân bổ → chặn; vị trí tạm/kho khác/vượt lượng/0/âm/chữ → chặn; phân bổ không đổi tồn; hủy được; nhập 480 kg = 300+180 đúng 2 vị trí, 2 bút toán, 3 xác nhận song song chỉ 1 phiếu; bất biến đạt |
| Xuất kho | `fefo`/`issue` chỉ QL kho; phiếu luôn chờ BGĐ | 13/13: NV kho fefo/phiếu → 403; QL lập đúng 1 phiếu (song song), tồn chưa trừ; QL không tự duyệt; BGĐ duyệt → tồn −7 kg |

## 4. Đóng gói V0.0 `[VERIFIED]`

`database/build_install.php` → `database/FEEDWARE_V0.0_INSTALL.sql` (schema → seed → thong-bao → 14 migration) + `00_TAT_CA_MIGRATIONS.sql` (`--check` khớp). `docs/QUICK_START_V0.0.md`, `import_install.bat`, `VERSION`. ZIP: `C:\xampp\FeedWare_Release\FeedWare_V0.0.zip`. Mật khẩu demo `123456` (23 tài khoản). Apache máy dev chạy cổng 88/443.

## 5. Luồng nghiệp vụ

Xuất kho, điều chuyển, nhập kho, gán/phân bổ lô, kiểm kê, hàng bất thường, phạm vi kho: PASS (chi tiết §3b và báo cáo QA: tồn âm 0, sổ cái không lệch, chống gửi lặp/song song).

## 6. Còn tồn tại (chưa sửa)

| Mã | Mức | Mô tả |
|---|---|---|
| F6 | Medium | `kiem-ke/save-result` nhận (lô, vị trí) bất kỳ, không đối chiếu snapshot (`KetQuaKiemKe.php`) |
| F1 | Medium | Lập YCXK tính tồn khả dụng toàn hệ thống thay vì theo kho; YCXK kẹt "Đã duyệt" không hủy được (`PhieuYeuCauXuatKho.php`) |
| F8 | Medium | Hàng bất thường: chỉ chặn trùng theo (lô,vị trí,loại); cho ghi nhận vượt (tồn − cách ly) |
| F2/F7/F9 | Low | Wizard điều chuyển bỏ cách ly ở bước 4; `form_token` kiểm kê tiêu thụ sớm; mã phiếu nhập dùng `random_int` |
| Dữ liệu demo | Low | Biên bản kiểm kê mẫu có trưởng đoàn là Ban giám đốc và snapshot lệch tồn hiện tại ⇒ thi hành phương án bị chặn đúng ("cần kiểm kê lại"); lô demo `LO2611060001` còn phiếu "Đang xếp kệ" theo luồng cũ |
| Giao diện | — | Rà thẩm mỹ từng trang, in/xuất dữ liệu chưa kiểm thử đầy đủ |

## 7. Khả năng demo

Kịch bản 10 bước chạy được. Tránh 3 YCXK bất thường (F-05). Demo luồng nhập kho mới cần lô đã đạt QC và có yêu cầu nhập kho khớp (lô trong seed hiện chỉ `LO2611060001` đạt QC — luồng cũ); tự tạo qua UI Tiếp nhận → QC trước.
