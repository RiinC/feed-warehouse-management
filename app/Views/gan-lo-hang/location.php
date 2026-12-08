<?php
partial('components/inbound-allocation-steps', ['current' => 1]);
?>
<div class="card">
    <h2>Lô hàng và vị trí nguồn đã xác định</h2>
    <?php render_detail_table([
        'Mã lô' => $lot['maLoHang'], 'Hàng hóa' => $lot['tenHangHoa'] ?? '—',
        'Kho (cố định)' => $lot['tenKho'] ?? $lot['maKho'],
        'Vị trí nguồn' => $lot['tenViTriNguon'] ?? 'Đã xác định khi tiếp nhận',
        'Khu vực nguồn' => $lot['tenKhuVucNguon'] ?? '—',
    ]); ?>
</div>
<form method="get" action="<?= e(route('gan-lo-hang/location')) ?>" class="card filter-card">
    <div class="filter-grid">
        <div class="field"><label for="destArea">Khu vực đích</label>
            <select id="destArea" name="khuVuc" onchange="this.form.submit()">
                <option value="">Tất cả khu vực</option>
                <?php foreach ($areas as $ma => $ten): ?><option value="<?= e($ma) ?>" <?= (string)$khuVuc === (string)$ma ? 'selected' : '' ?>><?= e($ten) ?></option><?php endforeach; ?>
            </select>
        </div>
        <div class="field filter-actions">
            <button type="submit" class="btn btn-primary btn-filter-search"><?= icon('search', 16) ?> Tìm kiếm</button>
            <a class="btn btn-filter-reset" href="<?= e(route('gan-lo-hang/location')) ?>" title="Làm mới bộ lọc" aria-label="Làm mới bộ lọc"><?= icon('repeat', 16) ?></a>
        </div>
    </div>
</form>
<form method="post" action="<?= e(route('gan-lo-hang/assign')) ?>" class="card" data-validate novalidate>
    <?= csrf_field() ?>
    <h2>Chọn vị trí đích</h2>
    <p class="muted small">Chọn khu vực để lọc bảng, sau đó chọn vị trí còn sức chứa trong kho của lô. Vị trí nguồn đã được xác định tự động và không cần chọn lại.</p>
    <?php render_data_table([
        'chon' => ['label' => 'Chọn', 'render' => function ($p) use ($draft) {
            $checked = (string)($draft['maViTri'] ?? '') === (string)$p['maViTri'];
            return '<input type="radio" name="maViTriDich" value="' . e($p['maViTri']) . '" required' . ($checked ? ' checked' : '') . '>';
        }],
        'maViTri' => ['label' => 'Mã vị trí', 'class' => 'nowrap'],
        'tenViTri' => ['label' => 'Tên vị trí', 'class' => 'wrap'],
        'tenKhuVuc' => ['label' => 'Khu vực', 'class' => 'wrap'],
        'sucChuaToiDa' => ['label' => 'Sức chứa (kg)', 'class' => 'num nowrap'],
        'daDung' => ['label' => 'Đang dùng (kg)', 'class' => 'num nowrap'],
        'conLai' => ['label' => 'Còn lại (kg)', 'class' => 'num nowrap', 'render' => fn(array $p): string => e(fmt_number((float)$p['sucChuaToiDa'] - (float)$p['daDung'], 2))],
    ], $positions, [
        'stt' => true, 'stt_start' => max(0, ($page - 1) * $perPage),
        'empty' => 'Không còn vị trí đích khả dụng trong khu vực đã chọn.',
        'row_attrs' => fn(array $p): array => ['class' => 'selectable-row'],
    ]);
    render_pagination($page, $total, $perPage); ?>
    <div class="page-actions">
        <button type="submit" class="btn btn-primary">Tiếp tục</button>
        <a class="btn" href="<?= e(route('gan-lo-hang')) ?>">Quay lại</a>
    </div>
</form>
