# CLAUDE HANDOVER — FEEDWARE (điểm bắt đầu)

Bộ tài liệu này giúp một Agent/Developer mới hiểu FeedWare **mà không cần lịch sử hội thoại**.
Để tránh trùng lặp, các tài liệu chuyên sâu đã có trong `docs/` được **trích dẫn**, không sao chép lại.

## Đọc theo thứ tự
1. `CLAUDE_REVIEW_GUIDE.md` — quy tắc làm việc, cảnh báo, nơi cần thận trọng.
2. `docs/SYSTEM_ARCHITECTURE.md` — kiến trúc MVC, luồng request, bảo mật.
3. `docs/DATABASE_DOCUMENTATION.md` + `DATABASE_GUIDE (mục 5 dưới)` — bảng, bất biến tồn kho.
4. `docs/BUSINESS_DECISIONS.md` — quyết định nghiệp vụ đã chốt (Q/C/D).
5. `docs/WAREHOUSE_DATA_SCOPE.md` + `docs/PERMISSION_MATRIX.md` — phạm vi kho & quyền.
6. `docs/APPROVAL_WORKFLOW.md` — luồng phê duyệt 2 cấp.
7. `USE_CASE_IMPLEMENTATION_MAP.md`, `KNOWN_ISSUES_AND_TECHNICAL_DEBT.md`.
8. `DEPLOYMENT_AND_ENVIRONMENT.md`, `TEST_DATA_AND_DEMO_GUIDE.md`.

## Tóm tắt dự án
- WMS nội bộ 1 nhà máy, **nhiều kho** (Nguyên liệu/Thành phẩm/Phụ gia/Bao bì/Tổng hợp/Hàng lỗi).
- PHP thuần MVC tự xây (`public/`, `app/`, `core/`, `config/`, `routes/`), MariaDB, mysqli prepared.
- 21 Controller · 30 Model · 58 GET + 57 POST route · 43 bảng · 14 migration · 21 tài liệu `docs/`.
- Trạng thái: **READY WITH LIMITATIONS** (nghiệp vụ đạt, tồn kho 0 lệch; còn F-03/F-05, UI/POST chưa kiểm thử).

## Bất biến quan trọng nhất
`TonKho.soLuongTon` của mỗi (lô, vị trí) **luôn bằng tổng bút toán** `LichSuBienDongTonKho` cùng cặp khóa (hiện 0 lệch). Khả dụng = `soLuongTon − soLuongCachLy`. Sổ cái **append-only** (trigger chặn UPDATE/DELETE) — muốn điều chỉnh phải tạo bút toán mới, không sửa lịch sử.