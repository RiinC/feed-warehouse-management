<?php
/** Read-only detail for a QC-passed lot after warehouse allocation. */
$e = static fn($v): string => htmlspecialchars((string)($v ?? ''), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
$num = static fn($v): string => is_numeric($v) ? rtrim(rtrim(number_format((float)$v, 3, ',', '.'), '0'), ',') : '—';
$lot = $loHang ?? [];
$allocations = $phanBo ?? [];
$base = base_url() . '/nhap-kho';
$confirmUrl = $base . '/create';
$code = (string)($lot['maLoHang'] ?? '');
?>
<div class="card">
    <div class="card-head">
        <strong>Chi tiết lô hàng</strong>
        <a class="btn" href="<?= $e($base) ?>">Quay lại danh sách</a>
    </div>
    <div class="table-wrap"><table class="table">
        <thead><tr><th>Thông tin</th><th>Giá trị</th></tr></thead>
        <tbody>
            <tr><th>Mã lô</th><td><?= $e($code) ?></td></tr>
            <tr><th>Hàng hóa</th><td><?= $e($lot['tenLoHang'] ?? '') ?></td></tr>
            <tr><th>Số lượng tiếp nhận</th><td><?= $num($lot['soLuongTiepNhan'] ?? null) ?> <?= $e($lot['donViTinh'] ?? '') ?></td></tr>
            <tr><th>Trạng thái chất lượng</th><td><?= $e($lot['trangThaiChatLuong'] ?? '') ?></td></tr>
            <tr><th>Kho</th><td><?= $e(($lot['maKho'] ?? '') . ' — ' . ($lot['tenKho'] ?? '')) ?></td></tr>
        </tbody>
    </table></div>
</div>
<div class="card">
    <div class="card-head"><strong>Vị trí quản lý kho đã phân bổ</strong><span class="muted"><?= count($allocations) ?> vị trí</span></div>
    <div class="table-wrap"><table class="table">
        <thead><tr><th>STT</th><th>Khu vực</th><th>Vị trí</th><th class="num">Số lượng phân bổ (kg)</th></tr></thead>
        <tbody>
        <?php if (!$allocations): ?>
            <tr><td colspan="4" class="empty-row">Chưa có vị trí được phân bổ.</td></tr>
        <?php else: foreach ($allocations as $i => $allocation): ?>
            <tr>
                <td><?= $i + 1 ?></td>
                <td><?= $e($allocation['tenKhuVuc'] ?? '—') ?></td>
                <td><?= $e(($allocation['maViTri'] ?? '') . ' — ' . ($allocation['tenViTri'] ?? '')) ?></td>
                <td class="num"><?= $num($allocation['soLuongPhanBo'] ?? null) ?></td>
            </tr>
        <?php endforeach; endif; ?>
        </tbody>
    </table></div>
    <div class="modal-actions">
        <a class="btn" href="<?= $e($base) ?>">Quay lại</a>
        <form method="post" action="<?= $e($confirmUrl) ?>" style="display:inline;">
            <?= csrf_field() ?>
            <input type="hidden" name="maLoHang" value="<?= $e($code) ?>">
            <button type="submit" name="hanhDong" value="xacNhan" class="btn btn-primary">Xác nhận</button>
        </form>
    </div>
</div>
