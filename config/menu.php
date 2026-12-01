<?php
/**
 * DANH MỤC CHỨC NĂNG của hệ thống (dùng cho trang Tổng quan và làm nguồn nhãn/icon cho menu).
 *
 * CHỈ khai báo các TRANG QUẢN LÝ CHÍNH của module (lối tắt ở trang Tổng quan). Thao tác Thêm/Sửa/Ngừng sử dụng/
 * Phê duyệt... nằm trong trang chính nên không có lối tắt riêng; các mục đó xem khối "CHỜ TRIỂN KHAI" ở cuối file.
 *
 * Mỗi mục: ['label', 'icon', 'route', 'show']
 *   - route : đường dẫn route (routes/web.php). QUYỀN lấy từ chính route đó (module + action), không khai báo lại ở đây.
 *   - show = 'menu' (mặc định): hiện ở trang Tổng quan; 'dash': chỉ hiện ở trang Tổng quan; 'none': không hiện
 *             (trang cần chọn một bản ghi trước: sửa, ngừng sử dụng, chi tiết...).
 * Bố cục sidebar theo vai trò: config/menu-layout.php.
 */
return [
    [
        'title' => 'Tổng quan',
        'items' => [
            ['label' => 'Tổng quan', 'icon' => 'home', 'route' => 'dashboard'],
        ],
    ],
    [
        'title' => 'Hàng hóa & nhập kho',
        'items' => [
            ['label' => 'Hàng hóa', 'icon' => 'package', 'route' => 'hang-hoa'],
            ['label' => 'Lô hàng', 'icon' => 'layers', 'route' => 'lo-hang'],
            ['label' => 'Tiếp nhận hàng', 'icon' => 'inbox', 'route' => 'tiep-nhan'],
            ['label' => 'Kiểm tra chất lượng', 'icon' => 'clipboard', 'route' => 'chat-luong'],
            ['label' => 'Gán lô hàng (phân bổ vị trí)', 'icon' => 'link', 'route' => 'gan-lo-hang'],
            ['label' => 'Nhập kho', 'icon' => 'download', 'route' => 'nhap-kho'],
            ['label' => 'Lịch sử nhập kho', 'icon' => 'list', 'route' => 'nhap-kho/history'],
        ],
    ],
    [
        'title' => 'Lưu trữ & điều chuyển',
        'items' => [
            ['label' => 'Vị trí lưu trữ', 'icon' => 'pin', 'route' => 'vi-tri-luu-tru'],
            ['label' => 'Điều chuyển nội bộ', 'icon' => 'repeat', 'route' => 'dieu-chuyen'],
        ],
    ],
    [
        'title' => 'Xuất kho',
        'items' => [
            ['label' => 'Yêu cầu xuất kho', 'icon' => 'upload', 'route' => 'xuat-kho/yeu-cau'],
        ],
    ],
    [
        'title' => 'Kiểm kê & báo cáo',
        'items' => [
            ['label' => 'Kiểm kê kho', 'icon' => 'list', 'route' => 'kiem-ke'],
            ['label' => 'Hàng bất thường', 'icon' => 'alert', 'route' => 'hang-bat-thuong'],
            ['label' => 'Tồn kho', 'icon' => 'archive', 'route' => 'ton-kho'],
            ['label' => 'Báo cáo', 'icon' => 'chart', 'route' => 'bao-cao'],
            ['label' => 'Tổng quan KPI', 'icon' => 'chart', 'route' => 'thong-ke'],
            ['label' => 'Hạn sử dụng (FEFO)', 'icon' => 'chart', 'route' => 'bao-cao/han-su-dung'],
        ],
    ],
    [
        'title' => 'Hệ thống',
        'items' => [
            ['label' => 'Trang cá nhân', 'icon' => 'users', 'route' => 'ca-nhan'],
            ['label' => 'Tài khoản', 'icon' => 'users', 'route' => 'tai-khoan'],
            ['label' => 'Nhân sự', 'icon' => 'users', 'route' => 'tai-khoan/nhanvien'],
            ['label' => 'Phân quyền', 'icon' => 'users', 'route' => 'tai-khoan/phanquyen'],
            ['label' => 'Phân công QC – kho', 'icon' => 'users', 'route' => 'tai-khoan/phancong'],
            ['label' => 'Thông báo', 'icon' => 'bell', 'route' => 'thong-bao', 'show' => 'none'],
        ],
    ],
];

/*
=====================================================================================
CHỜ TRIỂN KHAI — lối tắt/mục danh mục của các route thao tác (route tương ứng đang comment ở routes/web.php)
Khi triển khai: bỏ comment route, rồi đưa chức năng vào trang quản lý chính (nút Thêm mới / thao tác theo dòng)
thay vì thêm lại mục Sidebar. Chi tiết: docs/FEATURE_BACKLOG.md
=====================================================================================
  ['label' => 'Ghi nhận kết quả kiểm tra', 'icon' => 'clipboard', 'route' => 'chat-luong/record-result', 'show' => 'dash'],
  ['label' => 'Xác nhận kết quả kiểm tra', 'icon' => 'clipboard', 'route' => 'chat-luong/confirm-result', 'show' => 'dash'],
  ['label' => 'Lập phiếu nhập kho', 'icon' => 'plus', 'route' => 'nhap-kho/create', 'show' => 'dash'],
  ['label' => 'Lập yêu cầu xuất kho', 'icon' => 'plus', 'route' => 'xuat-kho/yeu-cau/create', 'show' => 'dash'],
  ['label' => 'Sửa yêu cầu xuất kho', 'icon' => 'upload', 'route' => 'xuat-kho/yeu-cau/edit', 'show' => 'none'],
  ['label' => 'Phê duyệt yêu cầu xuất kho', 'icon' => 'clipboard', 'route' => 'xuat-kho/yeu-cau/approve', 'show' => 'dash'],
  ['label' => 'Duyệt yêu cầu xuất kho (Ban giám đốc)', 'icon' => 'clipboard', 'route' => 'xuat-kho/yeu-cau/approve-director', 'show' => 'dash'],
  ['label' => 'Đề xuất lô FEFO', 'icon' => 'list', 'route' => 'xuat-kho/fefo'],
  ['label' => 'Phiếu xuất kho', 'icon' => 'clipboard', 'route' => 'xuat-kho/phieu-xuat'],
  ['label' => 'Duyệt phiếu xuất kho (Ban giám đốc)', 'icon' => 'clipboard', 'route' => 'xuat-kho/phieu-xuat/approve', 'show' => 'dash'],
  ['label' => 'Lập biên bản kiểm kê', 'icon' => 'plus', 'route' => 'kiem-ke/create', 'show' => 'dash'],
  ['label' => 'Ghi nhận kết quả kiểm kê', 'icon' => 'clipboard', 'route' => 'kiem-ke/record-result', 'show' => 'dash'],
  ['label' => 'Đối chiếu số liệu kiểm kê', 'icon' => 'repeat', 'route' => 'kiem-ke/reconcile', 'show' => 'dash'],
  ['label' => 'Xử lý chênh lệch kiểm kê', 'icon' => 'alert', 'route' => 'kiem-ke/handle-discrepancy', 'show' => 'dash'],
  ['label' => 'Tổng quan KPI', 'icon' => 'chart', 'route' => 'thong-ke', 'show' => 'dash'],
  ['label' => 'Báo cáo hạn sử dụng (FEFO)', 'icon' => 'chart', 'route' => 'bao-cao/han-su-dung', 'show' => 'none'],
*/
