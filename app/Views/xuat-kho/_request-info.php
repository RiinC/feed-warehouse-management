<?php
/**
 * Thông tin header của yêu cầu xuất kho.
 * Biến: $request.
 */
$detailMode = $detailMode ?? false;
?>
<?php if ($detailMode): ?>
<?php
$leftRows = [
    'Loại yêu cầu' => (string)$request['loaiYeuCauXuat'],
];
if (!empty($request['maDonHang'])) {
    $leftRows['Đơn hàng'] = (string)$request['maDonHang'] . (!empty($request['tenKhachHang']) ? ' — ' . (string)$request['tenKhachHang'] : '');
    $leftRows['Ngày giao dự kiến'] = fmt_date($request['ngayGiaoDuKien'] ?? null) ?: '—';
    $leftRows['Trạng thái đơn hàng'] = (string)($request['trangThaiDonHang'] ?? '—');
}
if (!empty($request['maKeHoach'])) {
    $leftRows['Kế hoạch sản xuất'] = (string)$request['maKeHoach'] . (!empty($request['maXuong']) ? ' — Xưởng ' . (string)$request['maXuong'] : '');
    $leftRows['Thời gian kế hoạch'] = (fmt_date($request['ngayBatDau'] ?? null) ?: '—') . ' – ' . (fmt_date($request['ngayKetThuc'] ?? null) ?: '—');
    if (!empty($request['trangThaiKeHoach'])) {
        $leftRows['Trạng thái kế hoạch'] = (string)$request['trangThaiKeHoach'];
    }
}
if (!empty($request['lyDoXuat'])) {
    $leftRows['Lý do xuất'] = (string)$request['lyDoXuat'];
}
if ((string)$request['trangThai'] === \App\Models\PhieuYeuCauXuatKho::STATUS_REJECTED) {
    $leftRows['Lý do từ chối'] = !empty(trim((string)($request['lyDoTuChoi'] ?? '')))
        ? (string)$request['lyDoTuChoi']
        : 'Không có lý do từ chối được ghi nhận.';
}

$commonRows = [
    'Mã yêu cầu'   => (string)$request['maYeuCauXuat'],
    'Người lập'    => (string)($request['tenNhanVienLap'] ?? '—'),
    'Ngày yêu cầu' => fmt_datetime($request['ngayYeuCau']) ?: '—',
    'Người duyệt'  => (string)($request['tenNhanVienDuyet'] ?? '—'),
    'Ngày duyệt'   => fmt_datetime($request['ngayDuyet'] ?? null) ?: '—',
];
if (isset($detailCount)) {
    $commonRows['Số dòng hàng hóa'] = (int)$detailCount . ' dòng';
}

render_kv_pair_cards(
    [
        'title' => 'Thông tin yêu cầu',
        'rows'  => $leftRows,
    ],
    [
        'title'       => 'Thông tin chung',
        'headerRight' => xuat_kho_status_badge((string)$request['trangThai']),
        'rows'        => $commonRows,
    ]
);
?>
<?php else: ?>
<div class="card">
    <div class="card-head">
        <h3>Thông tin yêu cầu</h3>
        <?= xuat_kho_status_badge((string)$request['trangThai']) ?>
    </div>
    <div class="xk-summary-grid">
        <div><span class="label">Mã yêu cầu</span><span class="value"><?= e($request['maYeuCauXuat']) ?></span></div>
        <div><span class="label">Loại yêu cầu</span><span class="value"><?= e($request['loaiYeuCauXuat']) ?></span></div>
        <div><span class="label">Người lập</span><span class="value"><?= e($request['tenNhanVienLap'] ?? '') ?></span></div>
        <div><span class="label">Ngày yêu cầu</span><span class="value"><?= e(fmt_datetime($request['ngayYeuCau'])) ?></span></div>

        <?php if (!empty($request['maDonHang'])): ?>
            <div><span class="label">Đơn hàng</span><span class="value"><?= e($request['maDonHang']) ?> — <?= e($request['tenKhachHang'] ?? '') ?></span></div>
            <div><span class="label">Ngày giao dự kiến</span><span class="value"><?= e(fmt_date($request['ngayGiaoDuKien'] ?? null)) ?></span></div>
            <div><span class="label">Trạng thái đơn hàng</span><span class="value"><?= e($request['trangThaiDonHang'] ?? '') ?></span></div>
        <?php endif; ?>

        <?php if (!empty($request['maKeHoach'])): ?>
            <div><span class="label">Kế hoạch sản xuất</span><span class="value"><?= e($request['maKeHoach']) ?> — Xưởng <?= e($request['maXuong'] ?? '') ?></span></div>
            <div><span class="label">Thời gian kế hoạch</span><span class="value"><?= e(fmt_date($request['ngayBatDau'] ?? null)) ?> – <?= e(fmt_date($request['ngayKetThuc'] ?? null)) ?></span></div>
            <div><span class="label">Trạng thái kế hoạch</span><span class="value"><?= e($request['trangThaiKeHoach'] ?? '') ?></span></div>
        <?php endif; ?>

        <?php if (!empty($request['lyDoXuat'])): ?>
            <div class="xk-span-2"><span class="label">Lý do xuất</span><span class="value"><?= e($request['lyDoXuat']) ?></span></div>
        <?php endif; ?>

        <?php if (!empty($request['maNhanVienDuyet'])): ?>
            <div><span class="label">Người duyệt</span><span class="value"><?= e($request['tenNhanVienDuyet'] ?? $request['maNhanVienDuyet']) ?></span></div>
            <div><span class="label">Ngày duyệt</span><span class="value"><?= e(fmt_datetime($request['ngayDuyet'] ?? null)) ?></span></div>
        <?php endif; ?>
    </div>

    <?php if (!empty($request['lyDoTuChoi'])): ?>
        <div class="alert alert-error" style="margin-top:14px;margin-bottom:0">
            <span><b>Lý do từ chối:</b> <?= e($request['lyDoTuChoi']) ?></span>
        </div>
    <?php endif; ?>
</div>
<?php endif; ?>
