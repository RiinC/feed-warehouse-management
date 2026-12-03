# MA TRẬN PHÂN QUYỀN — FEEDWARE (ĐỀ XUẤT)

| | |
|---|---|
| Phiên bản | 0.9 — 30/11/2026 |
| Trạng thái | **Đề xuất để triển khai ở Đợt 5.** Chưa áp dụng; `config/permissions.php` và `core/Permission.php` **chưa thay đổi**. |
| Căn cứ | `docs/BUSINESS_DECISIONS.md` (D-01→D-23, C-1→C-7, Q-C7) |
| Nguyên tắc | Một nguồn quyền duy nhất; không hard-code vai trò; mọi action ghi/duyệt kèm phạm vi kho; không tự duyệt; admin không thao tác nghiệp vụ |

## 1. Vai trò

| Khóa | Vai trò | Phạm vi dữ liệu | Ghi chú |
|---|---|---|---|
| `admin` | Quản trị viên | **Xem toàn bộ phiếu/báo cáo**; quản trị hệ thống | Không tạo/sửa/duyệt/thực hiện (Q-C7) |
| `manager` | Quản lý kho | Kho mình phụ trách (`NhanVien.maKho`) | Duyệt YCXK/điều chuyển/kiểm kê trong kho; không tự duyệt |
| `warehouse` | Nhân viên kho | Kho mình phụ trách | Lập yêu cầu, nhập/xuất/gán/điều chuyển theo kho |
| `inventory` | Nhân viên QC | **Kho được phân công** (nhiều kho, chọn trong phiên) | Phân công bởi admin/quản lý kho (C-2) |
| `director` | Ban giám đốc | Báo cáo, tồn kho tổng hợp, duyệt cấp 2 | Duyệt YCXK/phương án do quản lý lập; không sửa dữ liệu kho |

## 2. Ma trận quyền theo module/action

Ký hiệu: `V` xem, `C` tạo, `E` sửa, `S` ngừng sử dụng, `A` duyệt, `X` thực hiện; `—` không có quyền. Mọi quyền đều kèm phạm vi kho tương ứng.

| Module / action | admin | manager | warehouse | inventory | director |
|---|:-:|:-:|:-:|:-:|:-:|
| `dashboard/view` | V | V | V | V | V |
| `thong-bao/view` | V | V | V | V | V |
| `hang-hoa/view` | V | V | V | — | — |
| `hang-hoa/create|edit|stop` | — | C/E/S | — | — | — |
| `lo-hang/view` | V | V (kho) | V (kho) | V (kho phân công) | — |
| `tiep-nhan/view` | V | V (kho) | V (kho) | — | — |
| `tiep-nhan/create` | — | — | C (kho nhận) | — | — |
| `tiep-nhan/assign` (Batch 5) | A (mọi kho) | A (chỉ kho mình) | — | — | — |
| `chat-luong/view` | V | V (kho) | — | V (kho phân công) | — |
| `chat-luong/record` | — | — | — | C (kho phân công) | — |
| `chat-luong/confirm` | — | A (kho chứa lô) | — | — | — |
| `nhap-kho/view` | V | V (kho) | V (kho) | V (kho phân công) | — |
| `nhap-kho/create` | — | — | C (kho, 5 nhóm) | — | — |
| `nhap-kho/history` | V | V (kho) | V (kho) | V (kho phân công) | — |
| `vi-tri-luu-tru/view` | V | V (kho) | V (kho) | — | — |
| `vi-tri-luu-tru/create|edit|stop` | — | C/E/S (kho) | — | — | — |
| `gan-lo-hang/view` | V | V (kho) | V (kho) | — | — |
| `gan-lo-hang/assign` | — | — | C (kho) | — | — |
| `dieu-chuyen/view` | V | V (kho/phiếu) | V (phiếu mình) | — | — |
| `dieu-chuyen/create` | — | C (kho) | C (kho) | — | — |
| `dieu-chuyen/approve` | — | A (kho nguồn) | — | — | — |
| `dieu-chuyen/execute` | — | — | X (phiếu mình) | — | — |
| `xuat-kho/view` | V | V (kho) | V (kho) | — | V (báo cáo) |
| `xuat-kho/request` | — | C (kho) | C (kho) | — | — |
| `xuat-kho/approve` | — | A (kho; NV lập) | — | — | — |
| `xuat-kho/approve-director` (mới, G-4) | — | — | — | — | A (YCXK do QL lập) |
| `xuat-kho/fefo` | — | — | X (kho của phiếu) | — | — |
| `xuat-kho/issue` | — | C (kho; lập phiếu **Chờ duyệt**) | X (kho của phiếu) | — | — |
| `xuat-kho/issue-approve` (Batch 3F) | — | — | — | — | A (duyệt phiếu xuất của QL kho, trừ tồn) |
| `kiem-ke/view` | V | V (kho) | V (được giao) | V (được giao) | — |
| `kiem-ke/create` | — | C (kho) | — | — | — |
| `kiem-ke/record` | — | — | C (được giao) | C (được giao) | — |
| `kiem-ke/reconcile` | — | E (kho) | — | — | — |
| `kiem-ke/handle` | — | A/X (kho) | — | — | A phương án |
| `hang-bat-thuong/view` | V | V (kho) | V (kho) | V (kho phân công) | V |
| `hang-bat-thuong/record` | — | C (kho) | C (kho) | C (kho phân công) | — |
| `hang-bat-thuong/propose` | — | C (kho) | C (kho) | C (kho phân công) | — |
| `hang-bat-thuong/handle` | — | — | — | — | A |
| `hang-bat-thuong/execute` | — | X (kho) | — | — | — |
| `ton-kho/view` | V | V (kho) | V (kho) | V (kho phân công) | V |
| `bao-cao/view|inventory` | V | V (kho) | — | — | V |
| `bao-cao/send|history|delete` | — | C/V/Delete (kho) | — | — | — |
| `bao-cao/read` | — | — | — | — | V |
| `tai-khoan/*` | V/C/E/S (cấu hình tài khoản) | — | — | — | — |
| `tai-khoan/phancong` (Batch 4) | V + A (toàn bộ kho) | V + A (chỉ kho mình) | — | — | — |
| `tai-khoan/create` · `store` (Batch 10) | C (cấp tài khoản) | — | — | — | — |
| `tai-khoan/edit` · `update` · `reset-password` (Batch 10) | E (sửa/đặt lại mật khẩu) | — | — | — | — |
| `tai-khoan/toggle-status` (Batch 10) | L (khóa/mở khóa; không khóa chính mình, không khóa admin cuối) | — | — | — | — |
| `tai-khoan/nhanvien` · `.../edit` (Batch 11) | V (xem nhân sự, kèm kho & tài khoản) | V (chỉ xem) | — | — | — |
| `tai-khoan/nhanvien/store` · `.../update` (Batch 11) | C/E (thêm nhân sự, đổi vai trò/kho/trạng thái) | — | — | — | — |
| `tai-khoan/phanquyen` (Batch 11) | V (xem ma trận quyền) | V | — | — | — |
| `tai-khoan/kho-lam-viec` (Batch 4) | — | — | — | C (chọn kho trong phiên, chỉ kho được phân công) | — |
| `phan-cong-kho/*` (mới) | C/E | C/E (kho mình) | — | — | — |

## 3. Quy tắc phạm vi kho (áp dụng tại backend)

1. **Nguồn phạm vi:** `NhanVien.maKho` (manager/warehouse); `PhanCongKho` (QC); admin/director xem toàn bộ theo bảng trên.
2. **Xác định kho của dữ liệu:** `TonKho.maViTri → ViTriLuuTru.maKhuVuc → KhuVuc.maKho`; lô đang tiếp nhận qua `PhieuTiepNhan.maViTriTam`/`maKhoNhan`.
3. **Mọi action nhận ID** phải kiểm tra: (a) quyền action; (b) bản ghi thuộc kho được phép; (c) trạng thái cho phép; (d) quan hệ người lập/người duyệt.
4. **Không tin** `maKho`, `role`, `user_id`, trạng thái, người duyệt từ trình duyệt.
5. **Không lọc bằng JavaScript**; lọc ngay trong SQL/Model.
6. Người dùng chưa được phân công kho: **fail-closed**, thông báo rõ; không tự lấy kho đầu tiên.

## 4. Quy tắc phê duyệt

| Nghiệp vụ | Người lập | Người duyệt hợp lệ | Chống tự duyệt |
|---|---|---|---|
| Điều chuyển | NV kho (**hoặc QL kho**) | QL kho nguồn; BGĐ nếu QL lập | Model + CHECK CSDL |
| YCXK | NV kho **hoặc QL kho** | QL kho cùng kho **hoặc** BGĐ; QL lập → BGĐ (**action riêng `xuat-kho/approve-director`**, G-4) | Model + CHECK CSDL (bổ sung) |
| QC confirm | QC ghi nhận | QL kho cùng kho chứa lô | Không cho người ghi tự xác nhận |
| Phương án xử lý (HBT/kiểm kê) | NV/QL/QC | BGĐ | Bổ sung kiểm tra |
| Đóng biên bản kiểm kê | — | QL kho (sau khi xử lý chênh lệch) | Idempotent, chặn đóng sớm |

- Không xác định được người duyệt → **không tự duyệt**, không chọn người bất kỳ; báo cho người lập và ghi nhận để quản trị xử lý.
- Thông báo gửi theo `(kho, người lập, cấp duyệt)`, không broadcast toàn bộ vai trò.

## 5. Ghi chú triển khai

- Bảng này là **đích đến**; ma trận hiện tại trong `config/permissions.php` vẫn giữ nguyên cho tới Đợt 5.
- Khi triển khai: cập nhật `config/permissions.php`, `core/Permission.php`, bỏ literal vai trò trong Controller/Model, bổ sung `assertInScope()`, cập nhật menu theo `canRoute`.
- Các action mới cần route riêng: `phan-cong-kho/*`, duyệt YCXK cấp BGĐ, xác nhận kho cho YCXK thiếu kho, xác nhận kho nhận chứng từ.
- Không thêm vai trò mới trong đợt này; `ROLE_INVENTORY` tiếp tục đại diện QC.

> **Trạng thái triển khai (Batch 3A):** quy tắc admin view-only đã được hiện thực tập trung tại `core/Permission.php` (admin chỉ `view`, `inventory`, `history`); chưa sửa `config/permissions.php`. Các mục 3B (phạm vi kho YCXK/QC/chứng từ) chưa triển khai vì cần migration.



## Cập nhật 01/12/2026 (chủ dự án chốt)

- `kiem-ke/propose` (đề xuất phương án): Quản lý kho, Nhân viên kho (trưởng đoàn của biên bản).
- `kiem-ke/approve`, `kiem-ke/reject` (phê duyệt phương án): **chỉ Ban giám đốc** (trước đây là Quản lý kho). Ban giám đốc được `view` module kiểm kê.
- `kiem-ke/handle-discrepancy` (xem): QL kho, NV kho, BGĐ (`discrepancy`). `kiem-ke/execute` (thi hành): Quản lý kho.
- `xuat-kho/fefo`, `xuat-kho/phieu-xuat` (lập phiếu): **chỉ Quản lý kho**; Nhân viên kho chỉ lập yêu cầu xuất. Phiếu do QL lập → BGĐ duyệt (`issue-approve`).
- `gan-lo-hang/cancel` (hủy phân bổ chờ nhập kho): quyền `gan-lo-hang.assign` (Nhân viên kho).
