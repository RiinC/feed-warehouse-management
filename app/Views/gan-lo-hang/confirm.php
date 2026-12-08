<?php partial('components/inbound-allocation-steps', ['current' => 3]); ?>
<div class="card">
    <h2>Xem lại phiếu phân bổ vị trí</h2>
    <?php render_detail_table([
        'Mã lô' => $draft['maLoHang'],
        'Hàng hóa' => $lot['tenHangHoa'] ?? '—',
        'Kho nhận' => $lot['tenKho'] ?? $draft['maKho'],
        'Vị trí nguồn (đã chọn khi tiếp nhận)' => ($lot['tenKhuVucNguon'] ?? '') . ' — ' . ($lot['tenViTriNguon'] ?? 'Đã xác định'),
        'Vị trí nhập' => ($pos['tenKhuVuc'] ?? '') . ' — ' . ($pos['tenViTri'] ?? $draft['maViTri']),
        'Số lượng phân bổ' => fmt_number((float)$draft['soLuong'], 2) . ' kg',
        'Lý do phân bổ' => $draft['ghiChu'] !== '' ? $draft['ghiChu'] : '—',
        'Trạng thái sau khi lập phiếu' => ['html' => '<span class="badge badge-warn">Đã lập phiếu — chờ nhân viên xác nhận nhập kho</span>'],
    ]); ?>
    <p class="muted small">Sau khi xác nhận, nhân viên kho sẽ đưa hàng đến vị trí này và xác nhận nhập kho. Tồn kho chỉ tăng sau bước đó.</p>
</div>
<form method="post" action="<?= e(route('gan-lo-hang/store')) ?>" class="card">
    <?= csrf_field() ?>
    <div class="page-actions">
        <a class="btn" href="<?= e(route('gan-lo-hang/info')) ?>">Quay lại chỉnh sửa</a>
        <button type="submit" class="btn btn-primary" data-confirm="Bạn chắc chắn lập phiếu phân bổ vị trí này?">Xác nhận lập phiếu</button>
    </div>
</form>
