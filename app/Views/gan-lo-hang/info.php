<?php
$source = trim((string)($lot['tenKhuVucNguon'] ?? '') . ' — ' . (string)($lot['tenViTriNguon'] ?? ''));
if ($source === '—') { $source = 'Đã xác định khi tiếp nhận'; }
$reason = 'Phân bổ vị trí nhập kho sau khi QC đạt';
partial('components/inbound-allocation-steps', ['current' => 2]);
?>
<div class="card">
    <h2>Thông tin lô hàng</h2>
    <?php render_detail_table([
        'Mã lô' => $lot['maLoHang'], 'Hàng hóa' => $lot['tenHangHoa'] ?? '—',
        'Kho' => $lot['tenKho'] ?? $lot['maKho'],
        'Vị trí nguồn đã xác định' => $source,
        'Khu vực đích' => $position['tenKhuVuc'] ?? '—',
        'Vị trí đích' => $position['tenViTri'] ?? $draft['maViTri'],
        'Còn phải phân bổ' => fmt_number((float)$lot['conLai'], 2) . ' kg',
        'Sức chứa còn lại tại đích' => fmt_number(max(0, (float)$position['sucChuaToiDa'] - (float)$position['daDung']), 2) . ' kg',
    ]); ?>
</div>
<form method="post" action="<?= e(route('gan-lo-hang/info')) ?>" class="card" data-validate novalidate>
    <?= csrf_field() ?>
    <h2>Nhập thông tin phân bổ</h2>
    <div class="filter-grid">
        <div class="field">
            <label for="soLuong">Số lượng phân bổ (kg) <span class="req">*</span></label>
            <input id="soLuong" name="soLuong" type="text" inputmode="decimal" data-qty="positive" data-min="0.01" data-max="<?= e($max) ?>" value="<?= e($defaultQty) ?>" required>
            <span class="muted small">Tối đa <?= e(fmt_number($max, 2)) ?> kg theo lượng còn lại và sức chứa vị trí.</span>
        </div>
        <div class="field">
            <label for="lyDo">Lý do phân bổ</label>
            <textarea id="lyDo" rows="3" readonly><?= e($reason) ?></textarea>
        </div>
    </div>
    <div class="page-actions">
        <button type="submit" class="btn btn-primary">Tiếp tục</button>
        <a class="btn" href="<?= e(route('gan-lo-hang/location')) ?>">Quay lại chọn vị trí</a>
    </div>
</form>
