<?php
partial('components/inbound-allocation-steps', ['current' => 3, 'complete' => true]);
$status = $record['maPhieuNhapKho'] !== null ? 'Đã nhập kho' : 'Chờ nhân viên xác nhận nhập kho';
?>
<div class="card">
    <div class="card-head"><h2 style="margin:0">Chi tiết phiếu phân bổ <?= e($record['maLuuKho']) ?></h2><span class="badge <?= $status === 'Đã nhập kho' ? 'badge-success' : 'badge-warn' ?>"><?= e($status) ?></span></div>
    <?php render_detail_table([
        'Mã phiếu phân bổ' => $record['maLuuKho'],
        'Mã lô' => $record['maLoHang'],
        'Hàng hóa' => $record['tenHangHoa'],
        'Kho' => $record['tenKho'],
        'Vị trí nhập' => $record['tenKhuVuc'] . ' — ' . $record['tenViTri'],
        'Số lượng' => fmt_number((float)$record['soLuongPhanBo'], 2) . ' kg',
        'Người lập' => $record['hoTen'],
        'Thời gian lập' => date('d/m/Y H:i', strtotime($record['thoiDiemPhanBo'])),
        'Trạng thái' => ['html' => '<span class="badge ' . ($status === 'Đã nhập kho' ? 'badge-success' : 'badge-warn') . '">' . e($status) . '</span>'],
        'Ghi chú' => $record['ghiChu'] ?: '—',
    ]); ?>
    <div class="page-actions">
        <?php if (\Core\Auth::role() === ROLE_MANAGER): ?><a class="btn" href="<?= e(route('chat-luong/confirm-result')) ?>">Danh sách nhập kho</a><?php endif; ?>
    </div>
</div>
