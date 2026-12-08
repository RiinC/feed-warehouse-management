<?php
/**
 * UC20 — Chi tiết yêu cầu xuất kho.
 * Biến: $request, $details, $hasSlip.
 */
?>
<div class="xk-detail-page">
<?php partial('xuat-kho/_request-info', ['request' => $request, 'detailMode' => true, 'detailCount' => count($details)]); ?>
<?php partial('xuat-kho/_details-table', ['details' => $details, 'detailMode' => true]); ?>

<?php if ($hasSlip): ?>
    <?php render_alert('info', 'Yêu cầu này đã có phiếu xuất kho.'); ?>
<?php endif; ?>

</div>
