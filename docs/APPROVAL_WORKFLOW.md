# QUY TRÌNH & CƠ CHẾ PHÊ DUYỆT — FEEDWARE

Cập nhật: 30/11/2026 · Nguồn: `PhieuYeuCauXuatKho`, `PhieuXuatKho`, `PhieuDieuChuyen`, `BienBanKiemKe`, `PhuongAnXuLy`, `routes/web.php`, `config/permissions.php`

## 1. Nguyên tắc chung

1. **Không tự phê duyệt**: người lập phiếu không được duyệt/xử lý phiếu của chính mình (chặn ở Model, không chỉ ẩn nút).
2. **Đúng thẩm quyền**: người duyệt phải đúng vai trò và đúng phạm vi kho (xem `WAREHOUSE_DATA_SCOPE.md`).
3. **Phê duyệt ≠ thực hiện**: duyệt không làm thay đổi tồn kho; chỉ thao tác thực hiện mới ghi tồn + sổ cái.
4. **Kiểm tra trạng thái tại backend** (CAS): mọi chuyển trạng thái dùng `UPDATE … WHERE trangThai = <cũ>` và kiểm số dòng ảnh hưởng; hai người duyệt đồng thời chỉ một người thành công.
5. **Ghi vết**: mỗi phiếu lưu người lập, người duyệt, thời điểm duyệt; mọi biến động tồn có bút toán sổ cái (append-only).

## 2. Ma trận thẩm quyền

| Phiếu | Người lập | Người duyệt | Ghi chú |
|---|---|---|---|
| Yêu cầu xuất kho (YCXK) | Nhân viên kho | Quản lý kho **cùng kho** **hoặc** Ban giám đốc | `xuat-kho/approve` (QL), `xuat-kho/approve-director` (BGĐ) |
| YCXK do **Quản lý kho** lập | Quản lý kho | **Chỉ Ban giám đốc** | Model chặn QL duyệt phiếu do QL lập |
| Phiếu xuất kho do **Nhân viên kho** lập | Nhân viên kho | Không cần duyệt | `PhieuXuatKho::issue()` trừ tồn ngay |
| Phiếu xuất kho do **Quản lý kho** lập | Quản lý kho | **Chỉ Ban giám đốc** | `issueDraft()` (Chờ duyệt, chưa trừ tồn) → `approveDraft()` |
| Phiếu điều chuyển nội bộ | Nhân viên kho | Quản lý kho cùng kho | 3 lớp chặn tự duyệt: UI, model, CHECK CSDL |
| Biên bản kiểm kê → Phương án xử lý chênh lệch | Quản lý kho | **Ban giám đốc** | Quản lý kho thi hành sau khi duyệt |
| Hàng bất thường → Phương án xử lý | NV/QL/QC ghi nhận | **Ban giám đốc** | Quản lý kho thi hành |
| Chỉ định kho nhận chứng từ | — | Admin (mọi kho) / Quản lý kho (kho mình) | Không đổi được kho sau khi đã chỉ định |

## 3. Luồng YCXK → duyệt → FEFO → phiếu xuất

```mermaid
stateDiagram-v2
    [*] --> ChoDuyet: NV kho lập (maKho bắt buộc)
    ChoDuyet --> DaDuyet: QL cùng kho duyệt (NV lập)\nhoặc BGĐ duyệt (QL lập)
    ChoDuyet --> TuChoi: từ chối + lý do
    DaDuyet --> DaXuatKho: lập phiếu xuất (NV: trừ tồn ngay)
    DaDuyet --> ChoDuyetPhieuXuat: QL lập phiếu xuất (Chờ duyệt)
    ChoDuyetPhieuXuat --> DaXuatKho: BGĐ duyệt (kiểm tra lại tồn, trừ tồn)
    ChoDuyetPhieuXuat --> DaHuy: BGĐ từ chối
    TuChoi --> [*]
    DaHuy --> [*]
    DaXuatKho --> [*]
```

Ràng buộc đã cài:
- YCXK `maKho` rỗng (dữ liệu cũ chưa xác định kho) → **chặn sửa/duyệt/FEFO/lập phiếu xuất**.
- FEFO chỉ đề xuất lô: còn tồn khả dụng (`ton − cachLy`), chưa hết hạn, `Đã đạt chuẩn`, không thuộc trạng thái cách ly/thanh lý; chọn khác phải ghi lý do.
- Phiếu xuất chỉ trừ tồn khi **thực hiện/duyệt**, kiểm tra lại hạn dùng, QC, vòng đời lô, thuộc kho của phiếu, tồn khả dụng.

## 4. Luồng kiểm kê → xử lý chênh lệch

```mermaid
flowchart LR
    A[Quản lý kho lập biên bản] --> B[Ghi nhận số lượng thực tế]
    B --> C[Đối chiếu sổ sách]
    C --> D{Chênh lệch?}
    D -- Không --> E[Đóng biên bản]
    D -- Có --> F[Phương án xử lý]
    F --> G[BGĐ duyệt]
    G --> H[Quản lý kho thi hành]
    H --> I[Phiếu điều chỉnh + bút toán sổ cái]
```

- Tồn **chỉ điều chỉnh** khi thi hành phương án đã duyệt (`PhieuDieuChinhTonKho::execute()`), sinh `PhieuDieuChinhTonKho` + bút toán; trả NCC/tiêu huỷ giảm cả `soLuongTon` và `soLuongCachLy`; hạ cấp chất lượng giải phóng cách ly.
- Kiểm tra lại số sách tại thời điểm thi hành: nếu tồn đã thay đổi so với lúc kiểm → chặn và yêu cầu kiểm kê lại.

## 5. Luồng điều chuyển nội bộ

Người lập chọn lô + vị trí nguồn + vị trí đích + số lượng (≤ tồn khả dụng tại nguồn, ≤ sức chứa còn lại của đích) → gửi → **Quản lý kho cùng kho duyệt** → nhân viên **thực hiện** (ghi 2 bút toán: nguồn giảm, đích tăng; tổng tồn kho không đổi). Phiếu chỉ áp dụng **trong cùng kho** (quyết định Q8: chưa hỗ trợ liên kho).

## 6. Thông báo

- NV kho lập YCXK → thông báo **Quản lý kho phụ trách kho đó** (không broadcast toàn bộ quản lý); nếu không có quản lý → BGĐ.
- Quản lý kho lập YCXK hoặc phiếu xuất → thông báo **Ban giám đốc**.
- Kết quả duyệt/từ chối → thông báo **người lập**, kèm lý do khi từ chối.

## 7. Trạng thái và lịch sử

| Đối tượng | Trạng thái chính |
|---|---|
| YCXK | Chờ duyệt → Đã duyệt / Đã từ chối → Đã xuất kho |
| Phiếu xuất | Chờ duyệt → Đã xuất kho / Đã hủy |
| Phiếu điều chuyển | Chờ duyệt → Đã duyệt → Hoàn tất (hoặc Đã từ chối) |
| Biên bản kiểm kê | Đang kiểm → Đã ghi nhận → Đang xử lý → Đã đóng |
| Phương án xử lý | Chờ duyệt → Đang xử lý (đã duyệt) → Hoàn tất / Từ chối |

Mọi chuyển trạng thái đều kiểm trạng thái nguồn tại backend; lịch sử biến động tồn nằm trong `LichSuBienDongTonKho` (không sửa/xoá được). Lịch sử phê duyệt chi tiết dùng cột người duyệt/ngày duyệt trên phiếu (theo quyết định Q10, chưa tách bảng riêng).

---

## Cập nhật 01/12/2026 — quy trình đã chốt với chủ dự án (thay thế mọi mô tả cũ trái ngược ở trên)

| Nghiệp vụ | Người thực hiện | Người duyệt | Ghi chú |
|---|---|---|---|
| **Xuất kho** — Yêu cầu xuất kho (YCXK) | **Nhân viên kho** lập (Quản lý kho vẫn được lập) | **Quản lý kho** duyệt YCXK cùng kho (không tự duyệt YCXK do chính mình lập) | UC18–UC21 |
| **Xuất kho** — Phiếu xuất | **Quản lý kho** chọn lô FEFO, chấp nhận đề xuất FEFO và **lập phiếu xuất** (trạng thái *Chờ duyệt*, chưa trừ tồn) | **Ban giám đốc** duyệt → tồn bị trừ + sổ cái; YCXK chuyển *Đã xuất kho* | UC22–UC23. Nhân viên kho **không** lập phiếu xuất |
| **Kiểm kê** — Phương án xử lý chênh lệch | **Nhân viên kho (trưởng đoàn kiểm kê)** hoặc **Quản lý kho** đề xuất | **Ban giám đốc** phê duyệt/từ chối | Thông báo gửi BGĐ khi có đề xuất; thông báo lại cho người đề xuất + QL kho khi được duyệt |
| **Kiểm kê** — Thi hành điều chỉnh tồn | **Quản lý kho** (sau khi BGĐ đã duyệt; thi hành đúng một lần) | — | `PhieuDieuChinhTonKho` + 1 bút toán |
| **Nhập kho** | QC (đạt) → **Phân bổ lô vào vị trí** (Gán lô hàng, *chưa đổi tồn*) → **Nhập kho chính thức** (Nhập kho: tồn tăng đúng tại các vị trí đã phân bổ, mỗi vị trí 1 bút toán) | — | Không thể nhập kho khi chưa phân bổ đủ; tổng phân bổ phải đúng bằng số lượng nhập (kg). Phân bổ chờ nhập có thể hủy trước khi nhập kho |

Ma trận quyền tương ứng (`config/permissions.php`): `kiem-ke.propose` = Quản lý kho + Nhân viên kho; `kiem-ke.approve` = Ban giám đốc; `kiem-ke.discrepancy` (xem trang xử lý) = QL kho + NV kho + BGĐ; `kiem-ke.handle` = QL kho (trả lại/xác nhận/hủy biên bản, thi hành); `xuat-kho.fefo` và `xuat-kho.issue` = Quản lý kho; `xuat-kho.issue-approve` = Ban giám đốc.
