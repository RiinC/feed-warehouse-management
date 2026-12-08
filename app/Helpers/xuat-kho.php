<?php
/**
 * Hàm hiển thị riêng cho module Xuất kho.
 * Được nạp tự động bởi core/bootstrap.php (glob app/Helpers/*.php).
 */

use App\Models\PhieuYeuCauXuatKho;

/** Nhãn + màu trạng thái yêu cầu xuất kho. */
function xuat_kho_status_badge(string $status): string
{
    $map = [
        PhieuYeuCauXuatKho::STATUS_PENDING  => 'badge badge-warn',
        PhieuYeuCauXuatKho::STATUS_APPROVED => 'badge badge-info',
        PhieuYeuCauXuatKho::STATUS_REJECTED => 'badge badge-danger',
        'Đang giữ chỗ'                       => 'badge badge-info',
        'Đang xuất'                          => 'badge badge-warn',
        PhieuYeuCauXuatKho::STATUS_EXPORTED => 'badge badge-ok',
        'Đã hủy'                             => 'badge',
    ];
    $label = PhieuYeuCauXuatKho::statusLabels()[$status] ?? $status;
    return '<span class="' . e($map[$status] ?? 'badge') . '">' . e($label) . '</span>';
}

/** Các lựa chọn trạng thái cho bộ lọc. */
function xuat_kho_status_options(): array
{
    return PhieuYeuCauXuatKho::statusLabels();
}

/** Các lựa chọn loại yêu cầu cho bộ lọc/form. */
function xuat_kho_type_options(): array
{
    return PhieuYeuCauXuatKho::typeLabels();
}

/** In <option> đơn vị tính. */
function xuat_kho_unit_options(string $selected = 'kg'): string
{
    $html = '';
    foreach (PhieuYeuCauXuatKho::unitLabels() as $value => $label) {
        $html .= '<option value="' . e($value) . '"' . ($value === $selected ? ' selected' : '') . '>' . e($label) . '</option>';
    }
    return $html;
}

/** In <option> hàng hóa đang kinh doanh. */
function xuat_kho_product_options(array $products, string $selected = ''): string
{
    $html = '';
    foreach ($products as $p) {
        $availableText = xuat_kho_number($p['availableKg'] ?? 0) . ' kg';
        $label = $p['maHangHoa'] . ' — ' . $p['tenHangHoa'] . ' — Tồn: ' . $availableText;
        $html .= '<option value="' . e($p['maHangHoa']) . '"'
            . ' data-unit="' . e((string)($p['donViTinhChuan'] ?? 'kg')) . '"'
            . ' data-coefficient="' . e((string)$p['heSoQuyDoi']) . '"'
            . ' data-available-kg="' . e((string)($p['availableKg'] ?? 0)) . '"'
            . ((string)$p['maHangHoa'] === $selected ? ' selected' : '') . '>'
            . e($label) . '</option>';
    }
    return $html;
}

/** Số lượng hiển thị: tối đa 3 chữ số thập phân, bỏ số 0 thừa. */
function xuat_kho_number($value, int $decimals = 3): string
{
    $s = number_format((float)$value, $decimals, ',', '.');
    if (strpos($s, ',') !== false) {
        $s = rtrim($s, '0');
        $s = rtrim($s, ',');
    }
    return $s === '' ? '0' : $s;
}
