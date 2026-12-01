# CHANGELOG — FEEDWARE

Ghi nhận thay đổi mã nguồn/CSDL/tài liệu theo từng batch. Không ghi đè lịch sử; mỗi batch một mục.
## [V0.0] — 01/12/2026 — First Stable Release (review sản phẩm + đóng gói)

### Sửa lỗi (phát hiện khi kiểm thử HTTP thật bằng curl + Edge headless)
- **HIGH** `core/Controller.php`: thêm `getString()/postString()` — trước đó mọi POST của Tài khoản/Nhân viên/Phân công, Trang cá nhân, Tiếp nhận (chỉ định kho) trả HTTP 500.
- **HIGH** `ThongKeController`: `bao-cao/han-su-dung` (FEFO) luôn 500.
- **HIGH** `KiemKeController`: chặn ghép tham số chéo kho khi đề xuất/duyệt/thi hành/đối chiếu.
- **HIGH** 10 view (bao-cao, chat-luong, nhap-kho) hardcode `/feed-warehouse-management/public` → dùng `base_url()`.
- **MEDIUM** `Request` bỏ qua mảng khi cần chuỗi; ẩn nút dẫn tới 403; log lỗi `[FeedWare]` + trang "Lỗi hệ thống"; `search-form` chịu mảng.
- **LOW** dọn code chết (`BaoCaoController::expiryFefo`, placeholder), comment route cũ; UI Tồn kho/FEFO.

### Quy trình chốt 01/12/2026 (thay đổi nghiệp vụ có chủ ý)
- Kiểm kê UC27: đề xuất (QL/NV kho) → **BGĐ duyệt** → QL kho thi hành; thông báo.
- Nhập kho: QC → **phân bổ vị trí trước** (`LuuKho` chờ nhập, `gan-lo-hang/cancel`) → nhập kho chính thức tại các vị trí đã phân bổ.
- Xuất kho: `fefo`/`issue` chỉ Quản lý kho; phiếu xuất luôn chờ BGĐ duyệt.

### Đóng gói V0.0
- `database/build_install.php` → `database/FEEDWARE_V0.0_INSTALL.sql` (một file cài đặt) và `00_TAT_CA_MIGRATIONS.sql`; `docs/QUICK_START_V0.0.md`, `import_install.bat`, `VERSION`.
- Yêu cầu PHP ≥ 8.0, MariaDB 10.4+/MySQL 8.0.16+. Không đổi lược đồ CSDL, không đổi dữ liệu CSDL đang chạy.

## [Batch 3D] — 30/11/2026 — Phê duyệt 2 cấp & phạm vi kho YCXK
## [Batch 17] — 30/11/2026 — Sửa 3 lỗi HIGH sau nghiệm thu (F-01, F-02, F-04)

### F-02 — Gán vị trí chuyển tồn kho (HIGH)
- `app/Models/LuuKho.php`: trong `assign()`, sau khi kiểm tra sức chứa, hệ thống **chuyển tồn thực tế** từ vị trí đang giữ hàng (ưu tiên khu “Tiếp nhận tạm”) sang vị trí đích: giảm `TonKho` nguồn, tăng/tạo `TonKho` đích, ghi **2 bút toán sổ cái** (`Điều chuyển đi` / `Điều chuyển đến`). Tổng tồn của kho **không đổi**.
- `app/Models/ViTriLuuTru.php`: `quantities()` tính `daDung = TonKho.soLuongTon` (không cộng `LuuKho` nữa) để tránh **tính kép sức chứa** sau khi chuyển tồn; `phanBo` vẫn trả về để hiển thị lịch sử.

### F-04 — Phạm vi kho khi xử lý chênh lệch kiểm kê (HIGH)
- `app/Controllers/KiemKeController.php`: thêm kiểm tra `BienBanKiemKe::canAccess($ma, staffId, role, warehouseScope())` cho `propose`, `approveProposal`, `rejectProposal`, `executeProposal` và `handleDiscrepancy`; manager/nhân viên kho ngoài phạm vi bị chặn (BGĐ có scope `null` nên vẫn duyệt được theo ma trận).

### F-01 — Cài đặt mới từ schema + seed (HIGH)
- `database/seed_data.sql`: bỏ khối backfill `[39/38]` (tham chiếu cột `maKho` do migration 02 thêm) → `schema.sql + seed_data.sql` chạy được trở lại.
- Thứ tự cài đặt chuẩn: **schema → seed → migrations 01–14**.
- Kiểm chứng trên CSDL mới `feed_wms_install_check`: **41 bảng, 23 tài khoản, 103 dòng `TonKho`, 10 tiêu chí QC** — import **không lỗi**.

### Kiểm thử
- `php -l` các tệp sửa: Pass. Không đổi CSDL chính trong bước này.


## [Batch 16] — 30/11/2026 — Tinh giản tra cứu theo phạm vi kho & lối vào Trang cá nhân

### Mã nguồn

- `app/Views/lo-hang/index.php`: người dùng làm việc **cố định một kho** (quản lý/nhân viên kho) → **bỏ ô lọc Kho** và **bỏ cột Kho** (dữ liệu đã giới hạn theo kho); admin/BGĐ vẫn giữ đủ.
- `app/Views/hang-hoa/index.php`: người dùng có **nhóm hàng cố định theo kho** → **bỏ ô lọc Nhóm hàng** và **bỏ cột Nhóm hàng**.
- `config/menu-layout.php`: thêm mục **“Trang cá nhân”** cho **cả 5 vai trò** (trước đây chỉ có link ở thanh tiêu đề) + trong nhóm “Hệ thống” của admin.

### Kiểm chứng (render thật theo vai trò)

| Vai trò | Trang | Cột Kho | Cột Nhóm hàng | Link Trang cá nhân |
|---|---|---|---|---|
| manager (K01) | `lo-hang` | **ẩn** | — | có |
| manager (K01) | `hang-hoa` | — | **ẩn** | có |
| admin | `lo-hang` | **hiện** (đúng) | — | có |

`php -l` 3 tệp: Pass.


## [Batch 15] — 30/11/2026 — G-02: Nhập kho & QC cho 5 nhóm hàng (DONE)

### CSDL

- `database/migrations/20261130_13_tieuchi_5nhom.sql`: mở `ck_TieuChiKiemTra_3` cho `'Bao bì'`, `'Bán thành phẩm'`; thêm **8 tiêu chí** QC (TC900101–TC900104 cho Bao bì; TC900201–TC900204 cho Bán thành phẩm). Chạy bản sao → CSDL chính; backup `database/backups/feed_wms_before_g02_20261130.sql`.

### Mã nguồn

- `app/Models/HangHoa.php`: thêm `khoTuongThich()` — `Bán thành phẩm` → kho `Nguyên liệu` (và `Tổng hợp`); các nhóm khác → kho cùng loại + `Tổng hợp`.
- `app/Models/LoHang.php`: mở rộng 7 truy vấn từ `IN ('Nguyên liệu','Thành phẩm')` → đủ 5 nhóm.
- `app/Models/NhapKho.php`: mở rộng nhóm hàng được nhập + dùng `khoTuongThich()` để kiểm tra kho nhận (BTP nhập vào kho nguyên liệu).
- `app/Models/ChatLuong.php`: mở rộng 2 điều kiện nhóm hàng + kiểm tra kho tương thích khi xác nhận QC.

### Kiểm chứng

- Tiêu chí QC: Bao bì **8** (4 chung + 4 riêng), Bán thành phẩm **8**.
- Ánh xạ kho: NL→NL/Tổng hợp; **BTP→Nguyên liệu/Tổng hợp**; BB→Bao bì/Tổng hợp; PG→Phụ gia/Tổng hợp; TP→Thành phẩm/Tổng hợp.
- `php -l` 4 model: Pass. Báo cáo tồn kho giữ `loaiHangHoa` nên vẫn phân biệt BTP với NL.


## [Batch 13] — 30/11/2026 — G-01: 5 tài liệu bàn giao (DONE)

### Tài liệu (chỉ tạo tài liệu, không đổi mã nguồn/CSDL)

- `docs/SYSTEM_ARCHITECTURE.md`: kiến trúc MVC, luồng request (Mermaid), cấu trúc thư mục, hiện trạng route/bảng, toàn vẹn tồn kho, bảo mật, giới hạn.
- `docs/DESIGN_SYSTEM.md`: nguyên tắc UI, cấu trúc CSS, bảng thành phần chuẩn, quy chuẩn danh sách/form/phản hồi, responsive.
- `docs/DATABASE_DOCUMENTATION.md`: nhóm bảng, trường chính của bảng cốt lõi, ERD, danh sách 12 migration đã chạy, bất biến dữ liệu.
- `docs/WAREHOUSE_DATA_SCOPE.md`: hai lớp kiểm soát, giá trị phạm vi (`null/K.../''`), cơ chế QC nhiều kho, áp dụng theo module, chống IDOR.
- `docs/APPROVAL_WORKFLOW.md`: nguyên tắc, ma trận thẩm quyền 8 luồng, sơ đồ trạng thái YCXK/phiếu xuất, luồng kiểm kê & điều chuyển, thông báo.

### Trạng thái gap

| Gap | Trạng thái |
|---|---|
| G-01 | **DONE** |
| G-02 (nhập kho/QC 5 nhóm) | **PENDING** — cần migration mở CHECK + bổ sung tiêu chí + luồng nhập |
| G-03 (kiểm thử trình duyệt) | **BLOCKED** — môi trường không có trình duyệt |
| G-04 (FEFO report + KPI) | **PENDING** |


## [Batch 12] — 30/11/2026 — Trang cá nhân (thông tin + đổi mật khẩu) & rà soát yêu cầu

### Mã nguồn

- `app/Controllers/CaNhanController.php` (mới): `index` (xem), `update` (họ tên/SĐT/email), `changePassword` (đổi mật khẩu).
- `app/Models/TaiKhoan.php`: `findByStaff()`, `changeOwnPassword()` (kiểm tra mật khẩu hiện tại, chặn trùng mật khẩu cũ), `updateOwnContact()` (validate + chống trùng SĐT/email).
- `app/Views/ca-nhan/index.php` (mới): thông tin tài khoản (đọc) + form cập nhật + form đổi mật khẩu.
- `routes/web.php`: `ca-nhan`, `ca-nhan/cap-nhat`, `ca-nhan/doi-mat-khau`.
- `config/permissions.php`: module `ca-nhan` cho **cả 5 vai trò**.
- `config/menu.php` + `app/Views/layouts/main.php`: mục “Trang cá nhân” và tên người dùng trên thanh tiêu đề trở thành liên kết.

### Kiểm thử

- 5 vai trò (admin/manager/qc/director/warehouse) mở `ca-nhan` → **200**.
- Model trên bản sao: sai mật khẩu hiện tại → **bị chặn**; đổi đúng → `password_verify` OK; khôi phục mật khẩu mẫu OK; SĐT trùng nhân viên khác → **bị chặn**; cập nhật hợp lệ OK.
- `php -l`: Pass.

### Tài liệu

- `docs/PROMPT_COMPLIANCE_AUDIT.md` (mới): đối chiếu PROMPT 1/2/3 + ACT, liệt kê 13 khoảng trống còn lại (G-01…G-13).
- `docs/USER_GUIDE.md`: bổ sung mục Trang cá nhân.


## [Batch 11] — 30/11/2026 — Lọc tài khoản, quản lý nhân sự & trang phân quyền

### Sửa lỗi

- **Lọc vai trò không hoạt động**: bộ lọc lấy từ `ROLE_LABELS` (QC là “Nhân viên kiểm kê / QC”) trong khi CSDL lưu “Nhân viên QC” → chọn QC trả 0 dòng, nhãn CSDL bị bỏ qua lọc (trả cả 23). Nay lấy danh mục **từ CSDL** (`NhanVien::roleOptions`) và kiểm tra bằng `NhanVien::ROLES`.
- **Không thấy tên kho**: `TaiKhoan::search()` JOIN `Kho` → hiển thị “K010001 — Kho nguyên liệu”; thêm **lọc theo kho**.

### Chức năng mới

- **Quản lý nhân sự** (`Hệ thống → Nhân sự`): danh sách + lọc (từ khóa/vai trò/kho/trạng thái); thêm nhân viên với kiểm tra CHECK (QL/NV kho bắt buộc kho; Admin/BGĐ/QC không gán kho; SĐT & email không trùng; mã `NV######`); **cấp tài khoản ngay khi thêm**; sửa vai trò/kho/trạng thái với chặn tự đổi vai trò và chặn hạ quyền admin cuối.
- **Trang phân quyền** (`Hệ thống → Phân quyền`): ma trận module × hành động × 5 vai trò, ánh xạ vai trò CSDL ↔ khóa nội bộ, liên kết sang đổi vai trò và phân công QC.

### Kiểm thử

- `TaiKhoan::search`: vaiTro QC 23 → **3**; QL kho **6**; maKho K010001 **3**; `NhanVien::search` trả kèm tên kho.
- Render thật: admin 200 ở 5 trang; manager 200 (chỉ xem) ở nhân sự/phân quyền; QC `tai-khoan/nhanvien` → **403**.
- `php -l`: Pass.


## [Batch 10] — 30/11/2026 — Đồng bộ UI & hoàn thiện quản trị tài khoản

### Giao diện

- `public/assets/css/components.css`: thêm `.inline-form`, `.text-muted`, `.result-summary`, `.cell-actions` ở tầng dùng chung (trước đây `.inline-form` chỉ có trong CSS của 2 trang).
- `app/Views/xuat-kho/phieu-xuat-approve.php`: chuẩn hóa khối thông tin sang `dl.detail-grid` (đúng quy ước trang chi tiết).

### Sửa lỗi

- `/tiep-nhan` lỗi 500 do xử lý sai kiểu dữ liệu của `DanhMuc::kho()` (map thay vì mảng dòng) — đã sửa trong `TiepNhanController`.
- `core/Permission.php`: admin vẫn chỉ xem dữ liệu nghiệp vụ nhưng được các action ma trận cấp riêng cho `ROLE_ADMIN` (quản lý tài khoản, chỉ định kho nhận).
- `DanhMuc::khoKiemKe()`: bỏ hard-code loại trừ K05, chỉ loại kho Hàng lỗi (Q6/Q17).

### Quản trị tài khoản (R-05)

- `app/Models/TaiKhoan.php`: `search`, `find`, `staffWithoutAccount`, `usernameExists`, `activeAdminCount`, `createFor` (mã `TK######`), `updateUsername`, `resetPassword` (password_hash), `setStatus`.
- `TaiKhoanController`: `index/create/store/edit/update/resetPassword/toggleStatus` + chặn khóa chính mình, chặn khóa Quản trị viên cuối cùng, validate tên đăng nhập/mật khẩu.
- Views: `tai-khoan/index.php` (bảng + lọc + STT + tổng kết), `tai-khoan/form.php` (cấp tài khoản / sửa / đặt lại mật khẩu).
- Routes/quyền: `tai-khoan/create|store` (`create`), `edit|update|reset-password` (`edit`), `toggle-status` (`lock`) — **chỉ ROLE_ADMIN**.

### Kiểm thử

- Admin: `tai-khoan`, `tai-khoan/create`, `tai-khoan/edit?id=TK000001` → **200**; `kiem-ke/create` → **403** (đúng G-6).
- Manager: `tai-khoan` → 200 (chỉ xem), `tai-khoan/create` → **403**; QC: `tai-khoan` → **403**.
- Model (bản sao): khóa/mở khóa, đặt lại mật khẩu + `password_verify` đúng, `activeAdminCount()=1`.
- `php -l`: Pass.


## [Batch 9] — 30/11/2026 — Cấu hình triển khai & kiểm thử phân quyền truy cập

### Cấu hình

- `config/app.php`: `debug` lấy từ biến môi trường `FW_DEBUG`, **mặc định false** (an toàn khi chạy thật).

### Kiểm thử

- 13/13 kỳ vọng đúng khi render thật theo vai trò (admin / manager K01 / QC / BGĐ) trên 13 đường dẫn: các trang ngoài quyền trả **403**, còn lại **200**, không có lỗi 500.
- QC `ton-kho` render 69.975 bytes (dữ liệu đã lọc theo kho được phân công).

### Chưa thực hiện

- Submit form/CSRF trên trình duyệt, kiểm thử đồng thời, kiểm thử responsive.


## [Batch 8] — 30/11/2026 — Đối soát sổ cái & dọn cấu hình

### Dữ liệu

- `database/migrations/20261130_12_doi_soat_dieu_chuyen_thieu_dich.sql`: bổ sung tồn kho tại vị trí đích cho phiếu điều chuyển “Đã hoàn tất” (`PDC2611070002`, 300 kg) và hạ tồn nguồn về số dư sổ cái.
- Kết quả: tổng tồn **282.505,5 kg (không đổi)**; **0** phiếu thiếu tồn đích; **0** dòng lệch sổ cái.
- Backup: `database/backups/feed_wms_before_b8_20261130.sql`.

### Cấu hình

- `config/menu.php`: bỏ mục `bao-cao/inventory` (route không tồn tại), sửa `bao-cao/expiry-fefo` → `bao-cao`.

### Ghi chú

- Bản nháp migration đầu tiên ghi trùng bút toán đích trên **bản sao** đã được dọn (gỡ tạm 2 trigger, xoá đúng dòng `ghiChu LIKE 'Đối soát%'`, tạo lại trigger). Migration cuối đã sửa để không tái diễn.

## [Batch 6] — 30/11/2026 — Chuẩn UX danh sách & chọn kho làm việc

### Mã nguồn

- `app/Helpers/pagination.php`: thêm `render_result_summary()`; `render_pagination()` luôn in dòng tổng kết.
- `app/Helpers/data-table.php`: `stt_start` tự tính theo `?page=` → STT liên tục toàn hệ thống.
- `app/Controllers/Controller.php`: `sharedData()` cấp `khoLamViecOptions`/`khoLamViec` cho QC.
- `app/Views/layouts/main.php`: ô chọn “Kho làm việc” trên thanh tiêu đề (QC nhiều kho).
- `public/assets/css/layout.css`: `.topbar-kho`, `.result-summary`.

### Kiểm thử

- `php -l` Pass; dòng tổng kết đúng cho trang 1/2/3 và trường hợp rỗng; STT trang 3 = 21, 22; trang 1 = 1.
- UI thực tế: **Not run**.


## [Batch 5] — 30/11/2026 — Kho nhận chứng từ (D-22)

### Mã nguồn

- `app/Models/TiepNhan.php`: `pending()` lọc theo kho nhận + trả `maKhoNhan/tenKhoNhan`; `chungTu()` trả kho nhận; `receive()` chặn chứng từ chưa chỉ định hoặc sai kho; thêm `designateKho()`.
- `app/Controllers/TiepNhanController.php`: truyền phạm vi kho, `designate()` (POST), `assignmentScope()`.
- `app/Views/tiep-nhan/_list.php`: cột “Kho nhận” + form chỉ định kho ngay trên dòng.
- `routes/web.php`: `POST tiep-nhan/chi-dinh-kho`; `config/permissions.php`: `tiep-nhan/assign` (ADMIN, MANAGER).

### CSDL

- `database/migrations/20261130_11_backfill_khonhan_chungtu.sql`: PG 43→1 chưa chỉ định; YCNK 57→5 chưa chỉ định (theo bằng chứng). Đã chạy bản sao + chính, có backup.

### Kiểm thử

- `php -l` Pass; lọc theo kho Pass (`pending_K999999=0`); chỉ định kho Pass; đổi kho bị chặn; quản lý chỉ định chéo kho bị chặn.
- HTTP/UI: **Not run**.


## [Batch 4] — 30/11/2026 — Phân công QC theo kho (D-19)

### Mã nguồn

- `app/Models/PhanCongKho.php` (mới): phân công nhiều kho, thời hạn, kết thúc giữ lịch sử, kho làm việc trong phiên.
- `app/Models/PhamViKho.php`: QC (`ROLE_INVENTORY`) vào nhóm vai trò bị giới hạn kho; `maKho()` lấy từ `PhanCongKho`.
- `app/Controllers/Controller.php`: `warehouseScope()` dùng chung `PhamViKho` (Admin/BGĐ = không giới hạn).
- `app/Controllers/TaiKhoanController.php`: trang phân công + lưu/kết thúc/chọn kho làm việc.
- `app/Views/tai-khoan/phancong.php`, `routes/web.php`, `config/permissions.php`, `config/menu.php`.

### CSDL

- `database/migrations/20261130_10_backfill_phancong_qc.sql`: 6 phân công QC–kho theo bằng chứng kiểm định (NV000018: K01,K05; NV000019: K02; NV000020: K03,K04,K05). Đã chạy bản sao + chính, có backup.

### Kiểm thử

- `php -l` Pass; 58 GET + 57 POST route khớp class/method/quyền (0 lỗi); phạm vi QC trả đúng kho.
- HTTP/UI: **Not run**.


## [Batch 3F] — 30/11/2026 — Phiếu xuất kho do Quản lý lập → Ban giám đốc duyệt

### Mã nguồn

- `app/Models/PhieuXuatKho.php`: `STATUS_PENDING`, `STATUS_CANCELLED`, `issueDraft()`, `approveDraft()`, `rejectDraft()`, `pendingDrafts()`, `findDraft()`, `draftDetails()`, `buildNote()`.
- `app/Controllers/XuatKhoController.php`: `storeIssue()` rẽ nhánh theo vai trò; thêm `approveIssue()`, `saveIssueApproval()`.
- `app/Views/xuat-kho/phieu-xuat-approve.php` (mới): danh sách/chi tiết + phê duyệt/từ chối.
- `routes/web.php`: `xuat-kho/phieu-xuat/approve` (GET/POST).
- `config/permissions.php`: `issue` + ROLE_MANAGER; thêm `issue-approve` cho ROLE_DIRECTOR.
- `config/menu.php`: mục duyệt phiếu xuất cho BGĐ.

### CSDL

- `database/migrations/20261130_09_phieuxuat_pheduyet.sql`: `maNhanVienDuyet`, `ngayDuyet`, FK, mở CHECK trạng thái cho `'Chờ duyệt'` (đã chạy bản sao + chính, có backup).

### Kiểm thử

- End-to-end trên bản sao: lập nháp **không đổi tồn**, tự duyệt **bị chặn**, BGĐ duyệt **trừ đúng 3 kg**, YCXK chuyển “Đã xuất kho”, 1 bút toán sổ cái.
- `php -l`: Pass toàn bộ tệp thay đổi. HTTP/UI: **Not run**.


## [Batch 3E] — 30/11/2026 — Hàng cách ly & giải phóng giữ chỗ

### Mã nguồn (8 Model)

- Công thức tồn khả dụng đổi sang `soLuongTon − soLuongCachLy`: `TonKho`, `PhieuXuatKho`, `PhieuYeuCauXuatKho`, `PhieuDieuChuyen`, `PhieuDieuChinhTonKho`, `HangBatThuong`, `LoHang`, `ViTriLuuTru`.
- `HangBatThuong`: ghi nhận/quét tự động tăng `soLuongCachLy` (≤ `soLuongTon`).
- `PhieuDieuChinhTonKho`: trả NCC/tiêu hủy giảm cả tồn và cách ly; hạ cấp chất lượng giải phóng cách ly.

### Dữ liệu

- `database/migrations/20261130_07_giai_phong_giu_cho.sql`: giải phóng 1.100 kg giữ chỗ (`soLuongDaGiu` → 0), 3 dòng `DeXuatLoHang` → “Đã giải phóng”.
- `database/migrations/20261130_08_backfill_cach_ly.sql`: 19 dòng / 436 kg vào trạng thái cách ly.
- Backup: `database/backups/feed_wms_before_b3e_20261130.sql`.

### Kiểm thử

- `php -l` 8 Model Pass; migration chạy Pass trên bản sao và CSDL chính; `SUM(soLuongTon)` không đổi.
- HTTP/UI/E2E: **Not run**.

### Tồn tại

- Phiếu xuất kho do QL lập → BGĐ duyệt: cần migration mở CHECK trạng thái + tách luồng trừ tồn (Batch 3F).



### Thay đổi mã nguồn

- `config/permissions.php`: `xuat-kho` thêm `ROLE_DIRECTOR` cho `view`; `request` thêm `ROLE_MANAGER`; thêm action `approve-director` (`ROLE_DIRECTOR`).
- `routes/web.php`: thêm `xuat-kho/yeu-cau/approve-director` (GET) và `.../approve-director/save` (POST).
- `app/Models/PhieuYeuCauXuatKho.php`: `search()`/`find()` nhận `$scopeKho`; `approve()`/`reject()` nhận `$isDirector`; chặn Quản lý kho duyệt phiếu do Quản lý kho lập; thêm `isCreatedByManager()`.
- `app/Controllers/XuatKhoController.php`: `requestScope()` (fail-closed khi chưa phân công kho), `approvalScope()`, `notifyApproversOfRequest()`; thêm `approveDirectorRequest()`, `saveDirectorApproval()`; lọc phạm vi kho cho danh sách/chi tiết/FEFO/lập phiếu.
- `app/Views/xuat-kho/yeu-cau/{approve,index}.php`: route duyệt theo cấp; nút “Duyệt (BGĐ)”.
- `config/menu.php`: mục menu duyệt YCXK cho Ban giám đốc.

### Dữ liệu

- `database/migrations/20261130_06_backfill_ycxk_theo_loai_hang.sql`: bổ sung kho khi dòng hàng ánh xạ duy nhất một kho.
- `database/seed_data.sql`: khối `[39/38]` backfill `maKho` cho YCXK trong dữ liệu mẫu (bằng chứng phiếu xuất → nhóm hàng).

### Kiểm thử

- `php -l` Pass; route↔controller↔permission Pass; phạm vi kho và cấp duyệt kiểm bằng truy vấn đọc-only Pass.
- HTTP/UI/end-to-end: **Not run** (không có phiên đăng nhập thật/trình duyệt).

### Tồn tại

- 7 YCXK demo trải 2 kho vẫn `maKho = NULL` → cần chọn phương án A/B/C (xem `BATCH_3D_REPORT.md`).
- Q4 (cách ly) và Q5 (chuyển giữ chỗ) chưa triển khai.



## [Batch 1] — 30/11/2026

### Thay đổi mã nguồn

- `app/Controllers/Controller.php`: `forbidden()` nhận thông điệp tuỳ chọn, truyền tới trang 403.
- `app/Controllers/ErrorController.php`: `show(int $code, string $message = '')`; hiển thị lý do nghiệp vụ (escape HTML).
- `app/Controllers/BaoCaoController.php`: đọc `readAttempt` qua `Core\Request`, truyền sang view.
- `app/Views/bao-cao/detail.php`: dùng biến `$readAttempt` thay `$_GET['readAttempt']`.
- `app/Controllers/KiemKeController.php`: bỏ 4 truy vấn SQL trực tiếp; dùng `DanhMuc`/`TonKho`.
- `app/Models/DanhMuc.php`: thêm `khuVucHoatDongTheoKho()`, `viTriTheoKho()`.
- `app/Models/TonKho.php`: thêm `lotsTrongKho()`.

### CSDL

- Không thay đổi. Không migration.

### Tài liệu

- Thêm `docs/ACT_PRE_IMPLEMENTATION_REVIEW.md`, `docs/BATCH_1_REPORT.md`.
- Cập nhật `docs/FEATURE_BACKLOG.md` (Batch 1, G-1→G-7).

### Kiểm thử

- `php -l`: Pass (toàn bộ `app/`, `core/`, `config/`, `routes/`).
- Method trùng: Pass (0).
- Route → Controller::method: Pass (0 lỗi).
- SQL tương đương read-only: Pass (K010001: 3 khu vực, 18 vị trí, 52 dòng tồn).
- HTTP/Browser/Integration runtime: **Not run** (chưa có môi trường/CSDL migrate).

## [Batch 2] — 30/11/2026

### Database (chỉ bản sao)

- Tạo bản sao `feed_wms_test_b2` từ `feed_wms` (40 bảng, 105 dòng TonKho).
- Chạy `cap-nhat-db-cu.sql` với **tên CSDL thay thế khi chạy** (phương án B); không sửa script gốc.
- Kết quả: 42 bảng; có `BienBanKiemKe.maViTri`, `PhuongAnXuLy.moTa`, `PhamViKiemKe`, `SnapshotTonKhoKiemKe`; CHECK trạng thái mới; trigger append-only giữ nguyên; dữ liệu không mất.
- **CSDL chính:** đã backup (`database/backups/feed_wms_before_upgrade_20261130.sql`) và **migrate `feed_wms` thành công** (42 bảng; cột/bảng/CHECK mới; dữ liệu 32/36/105/48 giữ nguyên; test app path + rollback đạt).

### Kiểm thử

- Đọc cột mới: Pass.
- Insert/Update với trạng thái mới (DinhKy, Chờ xử lý, Đang xử lý, DieuChinhTang) qua PHP mysqli + rollback: Pass.
- Trigger chặn UPDATE/DELETE sổ cái: Pass.
- Chi tiết: `docs/BATCH_2_REPORT.md`.

## [Batch 3A] — 30/11/2026

### Thay đổi mã nguồn

- `core/Permission.php`: admin chỉ `view/inventory/history`.
- `app/Models/KetQuaKiemKe.php`, `ChatLuong.php`, `BienBanKiemKe.php`: bỏ ngoại lệ admin khi ghi/duyệt; kiểm kê fail-closed khi không có kho.
- `app/Controllers/BaoCaoController.php`, `app/Models/BaoCao.php`, `LuuTruBaoCao.php`: admin được **xem** báo cáo/lịch sử.

### Kiểm thử

- `php -l`: Pass; method trùng: 0.
- Mô phỏng Permission: admin view=1, write/approve=0; manager giữ quyền.
- HTTP/Browser: **Not run**.
- Chi tiết: `docs/BATCH_3A_REPORT.md`.

## [Batch 3B — hạ tầng CSDL] — 30/11/2026

### Database (bản sao + chính)

- Backup `feed_wms` → `database/backups/feed_wms_before_3b_20261130.sql`.
- Chạy migrations: `PhanCongKho`; `YCXK.maKho`; `maKhoNhan` (2 bảng); `TonKho.soLuongCachLy` + CHECK.
- Backfill YCXK: 36/48 xác định kho, **12 phiếu NULL** (chờ xác nhận); không chuyển đổi giữ chỗ (1.100 kg / 3 dòng `Đã giữ chỗ`).

### Mã nguồn

- **Chưa sửa code** sử dụng cột/bảng mới (Batch 3C/4).

### Kiểm thử

- Schema/cột/FK/CHECK: Pass trên bản sao và chính; dữ liệu không mất.
- Runtime app theo cột mới: **Not run** (code chưa đổi).
- Chi tiết: `docs/BATCH_3B_SCHEMA_REPORT.md`.

## [Batch 3C — YCXK theo kho, backend] — 30/11/2026

### Mã nguồn

- `PhieuYeuCauXuatKho`: lập yêu cầu gán `maKho` từ phân công; chặn sửa/duyệt/từ chối khi thiếu kho; chống tự duyệt; `approve/reject` nhận phạm vi kho.
- `PhieuXuatKho`: FEFO/issue chỉ dùng kho của yêu cầu; chặn phiếu thiếu kho/lệch kho.
- `XuatKhoController`: truyền `warehouseScope()` khi duyệt/từ chối.

### Kiểm thử

- `php -l`: Pass. Runtime HTTP: **Not run**.
- 12 YCXK NULL bị chặn ở backend; chưa có màn hình xác nhận kho.
- Chi tiết: `docs/BATCH_3C_REPORT.md`.



