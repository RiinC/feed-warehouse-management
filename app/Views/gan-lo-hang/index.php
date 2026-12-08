<?php
/** Danh sách lô QC đạt đang chờ quản lý kho phân bổ và lịch sử. */
$canAssign = can('gan-lo-hang', 'assign');
$selectedLot = trim((string)($_GET['q'] ?? ''));
render_search_form(['q' => ['label' => 'Từ khóa', 'placeholder' => 'Mã lô hoặc tên hàng hóa']], $_GET);
?>
<div class="card">
    <div class="card-head">
        <h2 style="margin:0;">Lô chờ phân bổ vị trí</h2>
        <?php if (\Core\Auth::role() === ROLE_MANAGER): ?>
            <a class="btn btn-sm" href="<?= e(route('chat-luong/confirm-result')) ?>">Quay lại danh sách nhập kho</a>
        <?php endif; ?>
    </div>
    <p class="muted small">Quản lý kho phân bổ lô đã đạt QC vào vị trí lưu trữ. Lô và vị trí nguồn đã được xác định từ bước tiếp nhận; nhân viên đưa hàng đến vị trí đích rồi xác nhận ở mục Nhập kho.</p>
    <?php if ($canAssign): ?><form method="post" action="<?= e(route('gan-lo-hang/select')) ?>" class="inbound-select-form">
        <?= csrf_field() ?>
        <?php endif; ?>
        <div id="lotTable">
        <?php render_data_table([
            'chon' => ['label' => 'Chọn', 'render' => function ($r) use ($canAssign, $selectedLot) {
                if (!$canAssign) { return ''; }
                $checked = $selectedLot !== '' && $selectedLot === (string)$r['maLoHang'];
                return '<input type="radio" class="lot-radio" name="maLoHang" required value="' . e($r['maLoHang']) . '"' . ($checked ? ' checked' : '') . '>';
            }],
            'maLoHang' => ['label' => 'Mã lô', 'class' => 'nowrap'],
            'tenHangHoa' => ['label' => 'Hàng hóa', 'class' => 'wrap'],
            'tenKho' => ['label' => 'Kho', 'class' => 'wrap'],
            'ngayHetHan' => ['label' => 'Hạn sử dụng', 'class' => 'nowrap'],
            'daNhap' => ['label' => 'Tổng lượng (kg)', 'class' => 'num nowrap'],
            'daPhanBo' => ['label' => 'Đã gán (kg)', 'class' => 'num nowrap'],
            'conLai' => ['label' => 'Còn phải gán (kg)', 'class' => 'num nowrap'],
            'viTriHienTai' => ['label' => 'Vị trí / tình trạng', 'class' => 'wrap'],
        ], $rows, ['stt' => true, 'stt_start' => max(0, ($page - 1) * $perPage), 'empty' => 'Không có lô nào chờ phân bổ vị trí.']);
        render_pagination($page, $total, $perPage); ?>
        </div>
        <?php if ($canAssign): ?><div class="page-actions"><button type="submit" class="btn btn-primary">Tiếp tục chọn vị trí</button></div>
    </form><?php endif; ?>
</div>

<div class="card">
    <h2>Lịch sử phân bổ gần đây</h2>
    <?php render_data_table(['maLoHang' => ['label' => 'Mã lô', 'class' => 'nowrap'], 'tenHangHoa' => ['label' => 'Hàng hóa', 'class' => 'wrap'], 'maViTri' => ['label' => 'Vị trí', 'class' => 'nowrap'], 'soLuongPhanBo' => ['label' => 'Số lượng (kg)', 'class' => 'num nowrap'], 'hoTen' => ['label' => 'Người thực hiện', 'class' => 'nowrap'], 'thoiDiemPhanBo' => ['label' => 'Thời điểm', 'class' => 'nowrap'], 'trangThaiPb' => ['label' => 'Tình trạng', 'class' => 'nowrap', 'render' => function ($r) use ($canAssign) {
        if ($r['maPhieuNhapKho'] !== null) { return '<span class="badge badge-success">Đã nhập kho</span>'; }
        $h = '<span class="badge badge-warn">Chờ nhân viên xác nhận nhập kho</span>';
        if ($canAssign) {
            $h .= ' <form method="post" action="' . e(route('gan-lo-hang/cancel')) . '" style="display:inline">' . csrf_field() . '<input type="hidden" name="maLuuKho" value="' . e((string)$r['maLuuKho']) . '"><button class="btn btn-sm" type="submit" data-confirm="Hủy phân bổ này?">Hủy</button></form>';
        }
        return $h;
    }], 'ghiChu' => ['label' => 'Ghi chú', 'class' => 'wrap']], $history, ['stt' => true, 'empty' => 'Chưa có lần phân bổ nào.']); ?>
</div>
