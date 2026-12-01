<?php
/**
 * UC20 — Chi tiết yêu cầu xuất kho.
 * Biến: $request, $details, $hasSlip.
 */
$status = (string)$request['trangThai'];
$id = (string)$request['maYeuCauXuat'];
$meId = (string)(current_user()['maNhanVien'] ?? '');
$isAdmin = current_role() === ROLE_ADMIN;
?>
<div class="xk-detail-page">
<?php partial('xuat-kho/_request-info', ['request' => $request, 'detailMode' => true]); ?>
<?php partial('xuat-kho/_details-table', ['details' => $details, 'detailMode' => true]); ?>

<?php if ($hasSlip): ?>
    <?php render_alert('info', 'Yêu cầu này đã có phiếu xuất kho.'); ?>
<?php endif; ?>

<div class="page-actions xk-detail-actions">
    <a class="btn btn-ghost" href="<?= e(route('xuat-kho/yeu-cau')) ?>">Quay lại danh sách</a>

    <?php if (in_array($status, [\App\Models\PhieuYeuCauXuatKho::STATUS_PENDING, \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED], true) && !$hasSlip && can('xuat-kho', 'cancel')): ?>
        <form method='post' action='<?= e(route('xuat-kho/yeu-cau/cancel')) ?>' style='display:inline'>
            <?= csrf_field() ?>
            <input type='hidden' name='maYeuCauXuat' value='<?= e($id) ?>'>
            <button type='submit' class='btn btn-danger'>Hủy yêu cầu</button>
        </form>
    <?php endif; ?>

    <?php if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_PENDING
        && can('xuat-kho', 'request')
        && ($isAdmin || (string)$request['maNhanVienLap'] === $meId)): ?>
        <a class="btn" href="<?= e(route('xuat-kho/yeu-cau/edit', ['id' => $id])) ?>">Sửa yêu cầu</a>
    <?php endif; ?>

    <?php if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_PENDING && can('xuat-kho', 'approve')): ?>
        <a class="btn btn-primary" href="<?= e(route('xuat-kho/yeu-cau/approve', ['id' => $id])) ?>">Phê duyệt</a>
    <?php endif; ?>

    <?php if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED && can('xuat-kho', 'fefo')): ?>
        <a class="btn" href="<?= e(route('xuat-kho/fefo', ['id' => $id])) ?>">Xem FEFO</a>
    <?php endif; ?>

    <?php if ($status === \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED && !$hasSlip && can('xuat-kho', 'issue')): ?>
        <a class="btn btn-primary" href="<?= e(route('xuat-kho/phieu-xuat', ['id' => $id])) ?>">Lập phiếu xuất</a>
    <?php endif; ?>
</div>
</div>
