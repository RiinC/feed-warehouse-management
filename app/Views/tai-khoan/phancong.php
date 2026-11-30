<?php
/**
 * D-19 / C-2 — Phân công nhân viên QC theo kho.
 * Biến: $rows, $staff, $kho, $scope, $old, $error.
 */
$isAdmin = current_role() === ROLE_ADMIN;
?>
<?php if (!empty($error)): ?>
    <?php render_alert('error', $error); ?>
<?php endif; ?>

<div class="card">
    <div class="card-head"><h3>Phân công nhân viên QC vào kho</h3></div>
    <p class="text-muted">
        Quản lý kho và nhân viên kho luôn làm việc tại kho cố định của mình.
        Nhân viên QC có thể được phân công nhiều kho; khi làm việc, QC chọn kho trong phiên
        và backend chỉ chấp nhận kho đã được phân công.
    </p>

    <form method="post" action="<?= e(route('tai-khoan/phancong/save')) ?>" data-validate novalidate>
        <?= csrf_field() ?>
        <div class="form-grid">
            <div class="field">
                <label for="maNhanVien">Nhân viên QC <span class="req">*</span></label>
                <select id="maNhanVien" name="maNhanVien" required>
                    <option value="">— Chọn nhân viên —</option>
                    <?php foreach ($staff as $s): ?>
                        <option value="<?= e($s['maNhanVien']) ?>" <?= $old['maNhanVien'] === $s['maNhanVien'] ? 'selected' : '' ?>>
                            <?= e($s['maNhanVien'] . ' — ' . $s['hoTen']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="field">
                <label for="maKho">Kho <span class="req">*</span></label>
                <select id="maKho" name="maKho" required>
                    <option value="">— Chọn kho —</option>
                    <?php foreach ($kho as $k): ?>
                        <option value="<?= e($k['maKho']) ?>" <?= $old['maKho'] === $k['maKho'] ? 'selected' : '' ?>>
                            <?= e($k['maKho'] . ' — ' . $k['tenKho']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
                <?php if (!$isAdmin): ?>
                    <small class="text-muted">Bạn chỉ được phân công vào kho mình phụ trách.</small>
                <?php endif; ?>
            </div>

            <div class="field">
                <label for="tuNgay">Từ ngày</label>
                <input type="date" id="tuNgay" name="tuNgay" value="<?= e($old['tuNgay']) ?>">
            </div>

            <div class="field">
                <label for="denNgay">Đến ngày</label>
                <input type="date" id="denNgay" name="denNgay" value="<?= e($old['denNgay']) ?>">
                <small class="text-muted">Để trống = không thời hạn.</small>
            </div>
        </div>

        <div class="page-actions">
            <button type="submit" class="btn btn-primary">Lưu phân công</button>
        </div>
    </form>
</div>

<div class="card">
    <div class="card-head"><h3>Danh sách phân công</h3></div>
    <?php
    render_data_table([
        'maNhanVien' => ['label' => 'Nhân viên', 'render' => fn($r) => e($r['maNhanVien'] . ' — ' . $r['hoTen'])],
        'tenKho'     => ['label' => 'Kho', 'render' => fn($r) => e($r['maKho'] . ' — ' . $r['tenKho'])],
        'tuNgay'     => ['label' => 'Từ ngày', 'render' => fn($r) => e($r['tuNgay'] ?? '—')],
        'denNgay'    => ['label' => 'Đến ngày', 'render' => fn($r) => e($r['denNgay'] ?? '—')],
        'trangThai'  => ['label' => 'Trạng thái'],
    ], $rows, [
        'stt'   => true,
        'empty' => 'Chưa có phân công nào.',
        'actions' => function ($r) {
            if ((string)$r['trangThai'] !== \App\Models\PhanCongKho::TT_ACTIVE) {
                return '<span class="text-muted">—</span>';
            }
            return '<form method="post" action="' . e(route('tai-khoan/phancong/end')) . '" class="inline-form">'
                . csrf_field()
                . '<input type="hidden" name="maPhanCong" value="' . e((string)$r['maPhanCong']) . '">'
                . '<button type="submit" class="btn btn-sm btn-danger"'
                . ' data-confirm="Kết thúc phân công của ' . e($r['hoTen']) . ' tại kho ' . e($r['maKho']) . '?">Kết thúc</button>'
                . '</form>';
        },
    ]);
    ?>
</div>
