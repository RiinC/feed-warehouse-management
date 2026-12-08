<?php
$steps = $stepLabels ?? ['Chọn vị trí đích', 'Nhập thông tin', 'Xác nhận'];
$current = (int)($current ?? 1);
$complete = (bool)($complete ?? false);
$title = (string)($title ?? 'Quy trình phân bổ vị trí nhập');
$description = (string)($description ?? 'Lô hàng và vị trí nguồn đã tự xác định; chọn vị trí đích, nhập thông tin phân bổ rồi xác nhận lập phiếu.');
?>
<div class="card">
    <h2><?= e($title) ?></h2>
    <p class="muted small"><?= e($description) ?></p>
    <div class="inbound-steps">
        <?php foreach ($steps as $i => $label): $n = $i + 1; ?>
            <?php if ($i > 0): ?><span class="inbound-step-line"></span><?php endif; ?>
            <div class="inbound-step <?= $n < $current || ($complete && $n === $current) ? 'done' : ($n === $current ? 'active' : '') ?>"><span class="num"><?= $n ?></span><span><?= e($label) ?></span></div>
        <?php endforeach; ?>
    </div>
</div>
