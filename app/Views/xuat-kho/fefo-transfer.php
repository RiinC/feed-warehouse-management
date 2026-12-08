<?php
$e = static fn($v) => htmlspecialchars((string)($v ?? ''), ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
partial('components/inbound-allocation-steps', [
    'current' => 3,
    'stepLabels' => ['Chọn lô theo FIFO', 'Chọn vị trí đích', 'Xác nhận'],
    'title' => 'Quy trình điều chuyển vị trí xuất kho',
    'description' => 'Hai bước FIFO và thông tin lô/vị trí nguồn đã được tự điền. Hệ thống chọn vị trí tập kết xuất phù hợp; bạn chỉ cần xác nhận.',
]);
?>
<div class="card">
    <h2>Xem lại thông tin điều chuyển</h2>
    <p class="muted small">Vị trí đích thuộc đúng kho của yêu cầu. Nếu kho chưa có khu tập kết xuất hoặc còn thiếu sức chứa, hệ thống tự tạo thêm vị trí.</p>
    <div class="table-wrap">
        <table class="table">
            <thead>
            <tr><th>STT</th><th>Hàng hóa</th><th>Mã lô</th><th>Vị trí nguồn</th><th class="num">Số lượng</th><th>Vị trí đích</th></tr>
            </thead>
            <tbody>
            <?php $n = 0; foreach ($lines as $line): foreach ($line['rows'] as $row): $n++; ?>
                <tr>
                    <td><?= $n ?></td>
                    <td><?= $e($line['detail']['tenHangHoa'] ?? '—') ?></td>
                    <td><?= $e($row['maLoHang'] ?? '—') ?></td>
                    <td><?= $e(($row['tenKhuVuc'] ?? '') . ' — ' . ($row['tenViTri'] ?? '')) ?></td>
                    <td class="num"><?= $e(xuat_kho_number($row['suggestedKg'] ?? 0)) ?> kg</td>
                    <td>Khu tập kết xuất hàng — tự chọn theo sức chứa</td>
                </tr>
            <?php endforeach; endforeach; ?>
            <?php if ($n === 0): ?><tr><td colspan="6" class="empty-row">Không có lô hàng trong phương án FIFO.</td></tr><?php endif; ?>
            </tbody>
        </table>
    </div>
</div>
<form method="post" action="<?= e(route('xuat-kho/fefo/transfer/confirm')) ?>" class="card">
    <?= csrf_field() ?>
    <input type="hidden" name="maYeuCauXuat" value="<?= $e($request['maYeuCauXuat'] ?? '') ?>">
    <div class="page-actions">
        <a class="btn btn-ghost" href="<?= e(route('xuat-kho/fefo', ['id' => $request['maYeuCauXuat'] ?? ''])) ?>">Quay lại FIFO</a>
        <button type="submit" class="btn btn-primary" data-confirm="Xác nhận chuyển các lô theo phương án FIFO đến vị trí tập kết xuất?">Xác nhận</button>
    </div>
</form>
