<?php
/** Danh sách chứng từ chờ tiếp nhận. */
if ($error) {
    render_alert('error', $error);
}
if ($invalid) {
    render_alert('warning', $invalid);
}
?>
<div class="card filter-card">
    <div class="card-head"><strong>Bộ lọc chứng từ</strong></div>
    <form method="get" action="<?= e(route('tiep-nhan')) ?>">
        <div class="filter-grid" style="align-items:end;">
            <div class="field" style="margin-bottom:0;">
                <label for="q">Số chứng từ</label>
                <input id="q" name="q" value="<?= e($q) ?>" placeholder="VD: PG2611010001" maxlength="40">
            </div>
            <div class="field" style="margin-bottom:0;">
                <label for="loai">Loại chứng từ</label>
                <select id="loai" name="loai">
                    <option value="">Tất cả loại chứng từ</option>
                    <option value="ncc" <?= $loai === 'ncc' ? 'selected' : '' ?>>Phiếu giao hàng NCC</option>
                    <option value="xuong" <?= $loai === 'xuong' ? 'selected' : '' ?>>Yêu cầu nhập thành phẩm từ xưởng</option>
                </select>
            </div>
            <div class="field" style="margin-bottom:0;">
                <label for="maKho">Kho nhận</label>
                <select id="maKho" name="maKho">
                    <option value="">Tất cả kho trong phạm vi</option>
                    <?php foreach ($khoOptions as $k): ?>
                        <option value="<?= e($k['maKho']) ?>" <?= $maKhoLoc === (string)$k['maKho'] ? 'selected' : '' ?>><?= e($k['maKho'] . ' — ' . $k['tenKho']) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>
            <div class="filter-actions" style="display:flex;gap:8px;align-items:center;margin:0;flex-wrap:wrap;">
                <button class="btn btn-primary" type="submit">Tìm kiếm</button>
                <a class="btn" href="<?= e(route('tiep-nhan')) ?>">Làm mới</a>
            </div>
        </div>
    </form>
</div>
<?php if (!empty($canCreateRequest)) {
    echo '<div class="card" style="display:flex;justify-content:flex-end"><a class="btn btn-primary" href="' . e(route('tiep-nhan/tao-yeu-cau')) . '">Tạo yêu cầu nhập từ xưởng</a></div>';
}
?>
<div class="card">
    <div class="card-head"><b>Chứng từ tiếp nhận / đang xử lý</b><span class="muted">Phiếu còn chờ nhận được ưu tiên hiển thị trước · <?= fmt_number($total) ?> chứng từ</span></div>
    <?php
    render_data_table([
        'soChungTu' => 'Số chứng từ',
        'loai'      => ['label' => 'Loại chứng từ', 'render' => fn($r) => e($r['loai'] === 'ncc' ? 'Phiếu giao hàng NCC' : 'Yêu cầu nhập thành phẩm')],
        'nguonGiao' => 'Nhà cung cấp / Xưởng giao',
        'ngayGiao'  => ['label' => 'Ngày giao', 'render' => fn($r) => e(fmt_date($r['ngayGiao']))],
        'tenKhoNhan' => ['label' => 'Kho nhận', 'render' => fn($r) => !empty($r['maKhoNhan'])
            ? e((string)$r['maKhoNhan'] . ' — ' . (string)$r['tenKhoNhan'])
            : '<span class="badge badge-warn">Chưa chỉ định</span>'],
        'tinhTrang' => ['label' => 'Tình trạng', 'render' => fn($r) => '<span class="badge ' . (in_array($r['tinhTrang'], ['Chờ xác nhận', 'Đã nhận một phần'], true) ? 'badge-warn' : (in_array($r['tinhTrang'], ['Đã kiểm tra', 'Đã nhập kho'], true) ? 'badge-success' : 'badge-info')) . '">' . e($r['tinhTrang']) . '</span>'],
    ], $rows, [
        'empty'   => $invalid ? 'Vui lòng nhập lại số chứng từ.' : ($q !== '' ? 'Không tìm thấy chứng từ phù hợp.' : 'Hiện chưa có chứng từ trong luồng tiếp nhận.'),
        'actions' => function ($r) use ($canReceive, $canAssign, $khoOptions) {
            $detail = !empty($r['coPhieuTiepNhan'])
                ? '<a class="btn btn-sm" href="' . e(route('tiep-nhan/chi-tiet', ['chung_tu' => $r['soChungTu']])) . '">Chi tiết</a> '
                : '';
            // Yêu cầu từ xưởng không chọn kho trước: người bấm tiếp nhận sẽ gắn kho của mình.
            if (($r['loai'] ?? '') === 'xuong' && empty($r['maKhoNhan'])) {
                if (empty($r['coTheTiepNhan'])) return $detail . '<span class="text-muted">Đang xử lý</span>';
                return $canReceive
                    ? '<a class="btn btn-sm btn-primary" href="' . e(route('tiep-nhan', ['chung_tu' => $r['soChungTu']])) . '">Tiếp nhận</a>'
                    : '<span class="text-muted">Chờ nhân viên kho tiếp nhận</span>';
            }
            // Chưa chỉ định kho nhận: cho phép Quản trị viên / Quản lý kho chỉ định ngay tại dòng
            if (empty($r['maKhoNhan'])) {
                if (!$canAssign || !$khoOptions) {
                    return $detail . '<span class="text-muted">Chờ chỉ định kho</span>';
                }
                $html = '<form method="post" action="' . e(route('tiep-nhan/chi-dinh-kho')) . '" class="inline-form">'
                    . csrf_field()
                    . '<input type="hidden" name="soChungTu" value="' . e((string)$r['soChungTu']) . '">'
                    . '<select name="maKho" required>';
                foreach ($khoOptions as $k) {
                    $html .= '<option value="' . e((string)$k['maKho']) . '">' . e((string)$k['maKho'] . ' — ' . (string)($k['tenKho'] ?? '')) . '</option>';
                }
                $html .= '</select> <button type="submit" class="btn btn-sm btn-primary"'
                    . ' data-confirm="Chỉ định kho đã chọn nhận chứng từ ' . e((string)$r['soChungTu']) . '? Sau khi chỉ định không đổi được sang kho khác.">Chỉ định kho</button>'
                    . '</form>';
                return $detail . $html;
            }

            if (empty($r['coTheTiepNhan'])) {
                return $detail !== '' ? $detail : '<span class="text-muted">Đang xử lý</span>';
            }
            return $detail . ($canReceive
                ? '<a class="btn btn-sm btn-primary" href="' . e(route('tiep-nhan', ['chung_tu' => $r['soChungTu']])) . '">Tiếp nhận</a>'
                : '<span class="text-muted">Chờ nhân viên tiếp nhận</span>');
        },
    ]);
    render_pagination($page, $total, $perPage, route('tiep-nhan'));
    ?>
</div>
