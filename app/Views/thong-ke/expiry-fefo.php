<?php
/**
 * Báo cáo hạn sử dụng / FEFO (G-04).
 * Biến: $rows, $thongKe, $tongDong, $filters, $khoOptions, $nhomOptions, $hanLabels, $scope, $error.
 */
$badge = [
    'binh-thuong' => 'badge-ok',
    'sap-het-han' => 'badge-warn',
    'het-han'     => 'badge-danger',
    'khong-hsd'   => 'badge',
];
$qty = fn($v) => number_format((float)$v, 2, ',', '.');
?>
<?php if ($error !== ''): ?>
    <?php render_alert('error', $error); ?>
<?php endif; ?>

<?php
$fields = [
    'loaiHangHoa' => ['label' => 'Nhóm hàng', 'type' => 'select', 'options' => $nhomOptions],
    'trangThaiHan' => ['label' => 'Trạng thái hạn', 'type' => 'select', 'options' => $hanLabels],
];
if ($scope === null) {
    $fields = ['maKho' => ['label' => 'Kho', 'type' => 'select', 'options' => $khoOptions]] + $fields;
}
render_search_form($fields, $filters, route('bao-cao/han-su-dung'));
?>

<div class="card">
    <div class="card-head">
        <h3>Tình trạng hạn sử dụng</h3>
        <span class="muted"><?= fmt_number((int)$tongDong) ?> dòng tồn còn hàng</span>
    </div>
    <div class="page-actions" style="margin-bottom:10px">
        <?php foreach ($hanLabels as $key => $label): ?>
            <span class="badge <?= e($badge[$key] ?? 'badge') ?>">
                <?= e($label) ?>: <?= fmt_number((int)($thongKe[$key] ?? 0)) ?>
            </span>
        <?php endforeach; ?>
    </div>

    <?php
    $columns = [
        // Gộp mã + nhóm vào dưới tên hàng để bảng vừa khung hiển thị (không mất thông tin).
        'tenHangHoa'   => ['label' => 'Hàng hóa', 'render' => fn($r) => '<strong>' . e((string)$r['tenHangHoa']) . '</strong><br><span class="muted">'
            . e((string)$r['maHangHoa'] . ' · ' . (string)$r['loaiHangHoa']) . '</span>'],
        'maLoHang'     => ['label' => 'Mã lô'],
        'tenKho'       => ['label' => 'Kho', 'render' => fn($r) => e((string)$r['maKho'] . ' — ' . (string)$r['tenKho'])],
        'tenViTri'     => ['label' => 'Vị trí', 'render' => fn($r) => '<span style="white-space:nowrap" title="' . e((string)$r['maViTri']) . '">' . e((string)$r['tenViTri']) . '</span>'],
        'soLuongTon'   => ['label' => 'Tồn (kg)', 'render' => fn($r) => e($qty($r['soLuongTon']))],
        'soLuongCachLy' => ['label' => 'Cách ly', 'render' => fn($r) => e($qty($r['soLuongCachLy']))],
        'ngayHetHan'   => ['label' => 'Hạn sử dụng', 'render' => fn($r) => $r['ngayHetHan'] !== null
            ? e(fmt_date((string)$r['ngayHetHan']))
            : '<span class="badge">Không có HSD</span>'],
        'soNgayConLai' => ['label' => 'Còn lại (ngày)', 'render' => fn($r) => $r['soNgayConLai'] === null
            ? '—'
            : ((int)$r['soNgayConLai'] < 0 ? 'Quá hạn ' . fmt_number(abs((int)$r['soNgayConLai'])) . ' ngày' : e((string)(int)$r['soNgayConLai']))],
        'trangThaiHan' => ['label' => 'Trạng thái', 'render' => fn($r) => '<span class="badge ' . e($badge[$r['trangThaiHan']] ?? 'badge') . '">'
            . e($hanLabels[$r['trangThaiHan']] ?? (string)$r['trangThaiHan']) . '</span>'],
    ];
    // Người dùng bị cố định một kho: cột Kho thừa (cùng quy tắc ẩn bộ lọc Kho) — chỉ hiện khi xem toàn hệ thống.
    if ($scope !== null) {
        unset($columns['tenKho']);
    }
    render_data_table($columns, $rows, [
        'stt'   => true,
        'empty' => 'Không có dòng tồn nào phù hợp với điều kiện lọc.',
    ]);
    ?>
    <p class="muted">
        Sắp xếp theo hạn sử dụng tăng dần (FEFO); lô không có hạn sử dụng xếp cuối.
        Tồn khả dụng = Tồn − Cách ly. Ngưỡng “sắp hết hạn”: <?= (int)config('expiry_warning_days', 30) ?> ngày.
    </p>
</div>
