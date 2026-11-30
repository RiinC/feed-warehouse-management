# HƯỚNG DẪN SỬ DỤNG — FEEDWARE

Dành cho Nhân viên kho, Nhân viên QC, Quản lý kho, Ban giám đốc.

## 1. Đăng nhập & giao diện chung

- Đăng nhập bằng tài khoản được cấp; menu bên trái chỉ hiện chức năng bạn có quyền.
- Thanh tiêu đề: chuông thông báo (việc cần xử lý) và tên/vai trò người dùng.
- **Trang cá nhân**: bấm tên mình ở thanh tiêu đề hoặc menu **Hệ thống → Trang cá nhân** để:
  - xem mã nhân viên, tên đăng nhập, vai trò, kho làm việc, lần đăng nhập gần nhất;
  - **cập nhật họ tên / số điện thoại / email** (không được trùng với nhân viên khác);
  - **tự đổi mật khẩu** (phải nhập đúng mật khẩu hiện tại; mật khẩu mới ≥ 6 ký tự và khác mật khẩu cũ).
- Vai trò và kho làm việc do quản trị viên thay đổi (menu **Hệ thống → Nhân sự**).
- **QC được phân công nhiều kho**: chọn **Kho làm việc** ở thanh tiêu đề — mọi trang sẽ lọc theo kho đó.

## 2. Tiếp nhận hàng (UC06)

1. Menu **Tiếp nhận hàng vào kho** → danh sách chứng từ chờ tiếp nhận.
2. Kiểm tra cột **Kho nhận**:
   - “Chưa chỉ định” → nhờ Quản lý kho/Quản trị viên chỉ định (nút **Chỉ định kho**).
   - Đã có kho → bấm **Tiếp nhận**.
3. Nhập số lượng thực nhận, ngày sản xuất/hạn sử dụng cho từng dòng; chọn **vị trí tiếp nhận tạm** (chỉ vị trí của kho bạn).
4. Bấm **Xác nhận** → kiểm tra lại → **Ghi nhận**. Hệ thống tạo phiếu tiếp nhận + lô hàng ở trạng thái **Chờ kiểm định** (chưa có tồn kho).

Lưu ý: bạn chỉ tiếp nhận được chứng từ **được chỉ định cho kho mình**.

## 3. Kiểm tra chất lượng (QC)

1. Menu **Chất lượng** → danh sách lô chờ kiểm tra (theo kho làm việc).
2. Ghi nhận kết quả theo từng tiêu chí; lô đạt → **Đã đạt chuẩn**.
3. Quản lý kho **xác nhận kết quả**; chỉ lô đạt mới được nhập kho.

## 4. Nhập kho (UC10)

1. Menu **Nhập kho → Lập phiếu nhập kho**; chọn lô đã đạt chuẩn + vị trí lưu trữ.
2. Hệ thống kiểm tra sức chứa, trạng thái vị trí; ghi nhận → tồn kho tăng, ghi sổ cái.

## 5. Gán lô vào vị trí (UC16)

- Menu **Gán lô hàng** → chọn lô còn khối lượng chưa phân bổ → chọn vị trí → gán.
- Gán vị trí **không làm tăng tổng tồn**, chỉ phân bổ vị trí lưu trữ.

## 6. Điều chuyển nội bộ (UC17)

1. Menu **Điều chuyển** → chọn lô, vị trí nguồn, vị trí đích, số lượng (≤ tồn khả dụng tại nguồn).
2. Gửi phiếu → **Quản lý kho duyệt** → nhân viên **thực hiện** để cập nhật tồn.
3. Chỉ điều chuyển **trong cùng kho**; không tự duyệt phiếu của chính mình.

## 7. Xuất kho (UC18–UC23)

1. **Nhân viên kho** lập **Yêu cầu xuất kho** (chọn hàng hóa, số lượng, lý do).
2. **Quản lý kho** (cùng kho) hoặc **Ban giám đốc** duyệt.
3. Chấp nhận đề xuất **FEFO** (lô hạn gần nhất) — nếu chọn lô khác phải ghi lý do.
4. Lập **phiếu xuất**:
   - Nhân viên kho lập → tồn kho trừ ngay.
   - **Quản lý kho lập → phiếu ở trạng thái “Chờ duyệt”, chưa trừ tồn**; Ban giám đốc duyệt tại **Duyệt phiếu xuất kho** (trừ tồn khi duyệt).
5. Không xuất được hàng **đang cách ly**, lô hết hạn, hoặc lô chưa đạt QC.

## 8. Kiểm kê (UC24–UC27)

1. Quản lý kho lập **biên bản kiểm kê** (chọn khu vực/vị trí thuộc kho).
2. Nhân viên/QC được giao ghi nhận số lượng thực tế.
3. Đối chiếu → đề xuất xử lý chênh lệch → Ban giám đốc duyệt → Quản lý kho thi hành.
4. Tồn kho **chỉ điều chỉnh** khi thi hành phương án đã duyệt.

## 9. Hàng bất thường (UC28)

1. Menu **Hàng bất thường** → ghi nhận (rách vỡ, ẩm mốc, hết hạn...).
2. Số lượng bị ghi nhận được **cách ly** — không xuất/điều chuyển/FEFO được.
3. Đề xuất phương án → BGĐ duyệt → Quản lý kho thi hành (trả NCC/tiêu hủy/hạ cấp).

## 10. Tra cứu tồn kho & báo cáo

- **Tồn kho**: xem theo lô/vị trí, theo mặt hàng; có cột **khả dụng** (đã trừ cách ly).
- **Báo cáo**: tồn kho, nhập, xuất, hạn sử dụng; Quản lý kho gửi BGĐ xem.
- Danh sách có dòng **“Hiển thị x–y trong tổng số N bản ghi”**; số thứ tự liên tục giữa các trang.

## 11. Câu hỏi thường gặp

| Tình huống | Cách xử lý |
|---|---|
| Không thấy dữ liệu | Tài khoản chưa được phân công kho → liên hệ Quản trị viên/Quản lý kho |
| Không tiếp nhận được chứng từ | Chứng từ chưa chỉ định kho hoặc thuộc kho khác |
| Không duyệt được phiếu | Bạn là người lập (chặn tự duyệt) / phiếu do Quản lý kho lập cần BGĐ duyệt |
| Số lượng xuất bị từ chối | Vượt tồn khả dụng (đã trừ phần cách ly) hoặc lô hết hạn/chưa đạt QC |
