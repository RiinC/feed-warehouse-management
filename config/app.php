<?php
/**
 * Cấu hình ứng dụng. Đọc bằng config('khóa') hoặc config('khóa', 'mặc định').
 */
return [
    'name'         => 'FeedWare',
    'version'      => '0.0',         // FeedWare V0.0 — First Stable Release (xem file VERSION)
    'tagline'      => 'Quản lý kho nhà máy sản xuất thức ăn chăn nuôi',
    'short_name'   => 'FW',
    'timezone'     => 'Asia/Ho_Chi_Minh',
    // Subdomain hosting dùng URL gốc; localhost vẫn tự nhận thư mục dự án.
    'base_url'     => preg_match('/^warehouse\.leonovar\.io\.vn(?::[0-9]+)?$/i', $_SERVER['HTTP_HOST'] ?? '') ? '/' : '',
    'url_rewrite'  => true,          // true: URL đẹp /hang-hoa/create (cần .htaccess/rewrite). false: index.php?r=hang-hoa/create
    'session_name' => 'fw_session',
    // false = an lỗi khi chạy thật (mặc định). Bật khi phát triển: set FW_DEBUG=1 trong môi trường.
    'debug'        => filter_var(getenv('FW_DEBUG') ?: '0', FILTER_VALIDATE_BOOLEAN),
    'per_page'     => 10,            // số dòng mỗi trang cho danh sách
    'expiry_warning_days' => 30,     // ngưỡng cảnh báo lô sắp hết hạn (UC28/UC30)
];
