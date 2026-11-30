<?php
/**
 * lo-hang/index — Tra cứu thông tin lô hàng (UC05). Chi tiết lô mở thành cửa sổ ngay trong trang.
 * Biến từ LoHangController::index(). CSS: assets/css/pages/products.css
 */
if ($error) {
    render_alert('error', $error);
}
if ($invalid) {
    render_alert('warning', $invalid);
}

$filtersUi = [
    'q' => ['label' => 'Mã lô hoặc tên hàng', 'type' => 'text', 'placeholder' => 'Nhập mã lô, mã hàng hoặc tên hàng...'],
];
// Người dùng làm việc cố định một kho: không hiện ô lọc Kho (không cần thiết, dữ liệu đã giới hạn theo kho)
if ($tenKhoCoDinh === null) {
    $filtersUi['kho'] = ['label' => 'Kho', 'type' => 'select', 'options' => $viTriOptions['kho']];
}
$filtersUi['khu'] = ['label' => 'Khu vực', 'type' => 'select', 'options' => $viTriOptions['khu']]
    + ($tenKhoCoDinh === null ? ['parent' => 'kho', 'groups' => $viTriOptions['khuGroup']] : []);
$filtersUi['viTri'] = ['label' => 'Vị trí', 'type' => 'select', 'options' => $viTriOptions['viTri'],
    'parent' => 'khu', 'groups' => $viTriOptions['viTriGroup']];
$filtersUi['trangThai'] = ['label' => 'Trạng thái lô hàng', 'type' => 'select', 'options' => $trangThaiOptions];
render_search_form($filtersUi, $filters, route('lo-hang'));

// Kho / khu vực: mỗi tên một lần (không lặp lại theo từng vị trí)
$lines = fn($v) => $v === null || $v === '' ? '—' : implode('<br>', array_map('e', explode('|', $v)));
// Vị trí: liệt kê đủ tất cả vị trí, mỗi vị trí một thẻ nhỏ xếp dọc (rê chuột xem số lượng tồn tại vị trí đó)
$posChips = function (array $r) {
    if ($r['tenViTri'] === null || $r['tenViTri'] === '') {
        return '—';
    }
    $h = '';
    foreach (explode('|', $r['tenViTri']) as $it) {
        [$ten, $sl] = array_pad(explode('~', $it, 2), 2, '0');
        $h .= '<span class="pos-chip" title="' . e($ten . ': ' . fmt_number((float)$sl, 2) . ' kg') . '">' . e($ten) . '</span>';
    }
    return '<div class="pos-chips">' . $h . '</div>';
};
$badge = ['Còn hạn' => 'badge-ok', 'Hết hạn' => 'badge-danger', 'Đã xuất hết' => '', 'Ngừng sử dụng' => 'badge-warn'];
?>
<div class="card lo-hang-list">
    <div class="card-head"><b>Danh sách lô hàng</b><span class="muted"><?= fmt_number($total) ?> lô hàng</span></div>
    <?php
    $cols = [
        'maLoHang'   => 'Mã lô hàng',
        'maHangHoa'  => 'Mã hàng',
        'tenHangHoa' => 'Tên hàng',
        'ngayNhap'   => ['label' => 'Ngày nhập', 'render' => fn($r) => e(fmt_date($r['ngayNhap']))],
        'ngayHetHan' => ['label' => 'HSD', 'render' => fn($r) => e(fmt_date($r['ngayHetHan']))],
        'tenKho'     => ['label' => 'Kho', 'render' => fn($r) => $lines($r['tenKho'])],
        'tenKhuVuc'  => ['label' => 'Khu vực', 'render' => fn($r) => $lines($r['tenKhuVuc'])],
        'tenViTri'   => ['label' => 'Vị trí', 'class' => 'col-vitri', 'render' => $posChips],
        'soLuongTon' => ['label' => 'SL tồn (kg)', 'class' => 'num', 'render' => fn($r) => e(fmt_number($r['soLuongTon'], 2))],
        'trangThaiHienThi' => ['label' => 'Trạng thái', 'render' => fn($r) => '<span class="badge ' . e($badge[$r['trangThaiHienThi']] ?? '') . '">' . e($r['trangThaiHienThi']) . '</span>'],
    ];
    // Người dùng làm việc cố định một kho: ẩn cột Kho (mọi dòng cùng một kho)
    if ($tenKhoCoDinh !== null) {
        unset($cols['tenKho']);
    }
    render_data_table($cols, $rows, [
        'empty'   => $error ? 'Không thể thực hiện tra cứu' : ($invalid ? 'Vui lòng nhập lại tiêu chí tìm kiếm.' : ($hasFilter ? 'Không tìm thấy lô hàng' : 'Chưa có lô hàng nào.')),
        'actions' => fn($r) => '<a class="btn btn-sm" href="' . e(route('lo-hang', ['mode' => 'view', 'id' => $r['maLoHang']] + $listQuery)) . '">Xem chi tiết</a>',
    ]);
    render_pagination($page, $total, $perPage, route('lo-hang'));
    ?>
</div>
<?php if ($detail): ?>
<div class="modal" id="loHangModal">
    <a class="modal-backdrop" href="<?= e($closeUrl) ?>" aria-label="Đóng"></a>
    <div class="modal-dialog modal-lg" role="dialog" aria-modal="true" aria-labelledby="loTitle">
        <h3 id="loTitle">Chi tiết lô hàng <?= e($detail['maLoHang']) ?></h3>
        <dl class="detail-grid">
            <dt>Mã lô hàng</dt><dd><?= e($detail['maLoHang']) ?></dd>
            <dt>Mã hàng</dt><dd><?= e($detail['maHangHoa']) ?></dd>
            <dt>Tên hàng</dt><dd><?= e($detail['tenHangHoa']) ?></dd>
            <dt>Nguồn / Nhà cung cấp</dt>
            <dd><?= $detail['tenNCC'] ? e($detail['tenNCC']) : ($detail['tenXuong'] ? 'Xưởng sản xuất: ' . e($detail['tenXuong']) : '—') ?></dd>
            <dt>Số lô nhà cung cấp</dt><dd><?= e($detail['soLoNhaCungCap'] ?: '—') ?></dd>
            <dt>Ngày sản xuất</dt><dd><?= e(fmt_date($detail['ngaySanXuat'])) ?></dd>
            <dt>Ngày nhập</dt><dd><?= e(fmt_datetime($detail['ngayNhap'])) ?></dd>
            <dt>Hạn sử dụng</dt><dd><?= e(fmt_date($detail['ngayHetHan'])) ?></dd>
            <dt>Số lượng ban đầu</dt><dd><?= e(fmt_number($detail['soLuongBanDau'], 2)) ?> kg</dd>
            <dt>Chất lượng (QC)</dt><dd><?= e($detail['trangThaiQC']) ?></dd>
            <dt>Trạng thái lô</dt><dd><span class="badge <?= e($badge[$detail['trangThaiHienThi']] ?? '') ?>"><?= e($detail['trangThaiHienThi']) ?></span> <span class="muted">(<?= e($detail['trangThaiVongDoi']) ?>)</span></dd>
        </dl>
        <h4 class="sub-title">Số lượng tồn tại từng vị trí</h4>
        <?php
        render_data_table([
            'tenKho'    => 'Kho',
            'tenKhuVuc' => 'Khu vực',
            'tenViTri'  => 'Vị trí',
            'soLuongTon' => ['label' => 'Tồn (kg)', 'class' => 'num', 'render' => fn($r) => e(fmt_number($r['soLuongTon'], 2))],
            'soLuongDaGiu' => ['label' => 'Đã giữ (kg)', 'class' => 'num', 'render' => fn($r) => e(fmt_number($r['soLuongDaGiu'], 2))],
        ], $detail['viTriChiTiet'], ['empty' => 'Lô hàng chưa được xếp vào vị trí lưu trữ nào.']);
        ?>
        <div class="modal-actions"><a class="btn btn-primary" href="<?= e($closeUrl) ?>">Đóng</a></div>
    </div>
</div>
<?php endif; ?>
