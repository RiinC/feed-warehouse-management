<?php
/**
 * UC22 — Đề xuất lô hàng xuất kho theo FEFO.
 * Biến: $request (null nếu chưa chọn), $details, $lines, $canIssue, $approved.
 */
?>
<?php if ($request === null): ?>
    <div class="card">
        <div class="card-head"><h3>Chọn yêu cầu đã duyệt để xem FEFO</h3></div>
        <div class="xk-fefo-table">
        <div class="xk-fefo-table">
        <?php
        render_data_table([
            'maYeuCauXuat' => ['label' => 'Mã yêu cầu'],
            'loaiYeuCauXuat' => ['label' => 'Loại'],
            'tenNhanVienLap' => ['label' => 'Người lập'],
            'ngayYeuCau' => ['label' => 'Ngày yêu cầu', 'render' => fn($r) => e(fmt_datetime($r['ngayYeuCau']))],
            'trangThai' => ['label' => 'Trạng thái', 'render' => fn($r) => xuat_kho_status_badge((string)$r['trangThai'])],
        ], $approved, [
            'stt' => true,
            'empty' => 'Chưa có yêu cầu xuất kho nào đã duyệt.',
            'actions' => fn($r) => '<a class="btn btn-sm btn-primary" href="'
                . e(route('xuat-kho/fefo', ['id' => $r['maYeuCauXuat']])) . '">Xem FEFO</a>',
        ]);
        ?>
    </div>
<?php else: ?>
    <div class="xk-fefo-page">
    <?php partial('xuat-kho/_request-info', ['request' => $request, 'detailMode' => true]); ?>
    <div class="card xk-fefo-status-card">
        <div class="xk-fefo-status-row">
            <span class="label">Trạng thái đề xuất FEFO</span>
            <?php if ($fefoAccepted): ?>
                <span class="badge badge-ok">Đã chấp nhận</span>
            <?php elseif (($fefoStatus ?? '') === 'Đã đề xuất'): ?>
                <span class="badge badge-info">Đã đề xuất</span>
            <?php else: ?>
                <span class="badge">Chưa đề xuất</span>
            <?php endif; ?>
        </div>
        <?php if ($fefoAccepted): ?>
            <small class="muted"><?= !empty($fefoStaged) ? 'Hàng đã được điều chuyển đến khu xuất theo FIFO.' : 'Phương án FEFO đã được chấp nhận; tiếp tục xác nhận điều chuyển hàng đến khu xuất.' ?></small>
        <?php elseif ($request['trangThai'] === \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED && $canIssue): ?>
            <form method="post" action="<?= e(route('xuat-kho/fefo/accept')) ?>" class="xk-fefo-accept-form">
                <?= csrf_field() ?>
                <input type="hidden" name="maYeuCauXuat" value="<?= e($request['maYeuCauXuat']) ?>">
                <button type="submit" class="btn btn-primary"
                        data-confirm="Xác nhận chấp nhận phương án FEFO này?">Chấp nhận đề xuất FEFO</button>
            </form>
        <?php else: ?>
            <small class="muted">Chưa thể chấp nhận FEFO do yêu cầu chưa duyệt hoặc tồn kho không đủ.</small>
        <?php endif; ?>
    </div>

    <?php if ($request['trangThai'] !== \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED): ?>
        <?php render_alert('warning', 'Yêu cầu chưa được duyệt. Đề xuất FEFO chỉ mang tính tham khảo; chưa thể lập phiếu xuất.'); ?>
    <?php endif; ?>

    <?php foreach ($lines as $line): ?>
        <?php
        $detail = $line['detail'];
        $unit = (string)$detail['donViTinh'];
        $shortage = (float)$line['shortageKg'];
        ?>
        <div class="card xk-fefo-card">
            <div class="card-head">
                <h3><?= e($detail['maHangHoa'] . ' — ' . $detail['tenHangHoa']) ?></h3>
                <?php if ($shortage > 0.01): ?>
                    <span class="badge badge-danger">Thiếu <?= e(xuat_kho_number($shortage)) ?> kg</span>
                <?php else: ?>
                    <span class="badge badge-ok">Đủ hàng</span>
                <?php endif; ?>
            </div>

            <div class="xk-summary-grid">
                <div><span class="label">Số lượng yêu cầu</span><span class="value"><?= e(xuat_kho_number($detail['soLuongYeuCau'])) ?> <?= e($unit) ?></span></div>
                <div><span class="label">Quy đổi</span><span class="value"><?= e(xuat_kho_number($line['requiredKg'])) ?> kg</span></div>
                <div><span class="label">Tồn khả dụng</span><span class="value"><?= e(xuat_kho_number($line['availableKg'])) ?> kg</span></div>
                <div><span class="label">Hệ số quy đổi</span><span class="value"><?= e(xuat_kho_number($line['coefficient'])) ?></span></div>
            </div>

            <?php if ($shortage > 0.01): ?>
                <?php render_alert('warning', 'Tồn khả dụng không đủ cho số lượng yêu cầu. Cần bổ sung hàng trước khi lập phiếu xuất.'); ?>
            <?php endif; ?>

            <div class="xk-fefo-table">
            <?php
            render_data_table([
                'maLoHang' => ['label' => 'Lô hàng'],
                'ngayHetHan' => ['label' => 'Hạn sử dụng', 'render' => fn($r) => e(fmt_date($r['ngayHetHan']))],
                'tenKho' => ['label' => 'Kho'],
                'tenKhuVuc' => ['label' => 'Khu vực'],
                'tenViTri' => ['label' => 'Vị trí'],
                'availableKg' => [
                    'label' => 'Khả dụng (KG)',
                    'class' => 'num',
                    'render' => fn($r) => e(xuat_kho_number($r['availableKg'])),
                ],
                'suggestedKg' => [
                    'label' => 'Đề xuất (KG)',
                    'class' => 'num',
                    'render' => fn($r) => $r['suggestedKg'] > 0 ? e(xuat_kho_number($r['suggestedKg'])) : '<span class="muted">—</span>',
                ],
                'isSuggested' => [
                    'label' => 'FEFO',
                    'render' => fn($r) => $r['isSuggested']
                        ? '<span class="badge badge-ok">Đề xuất</span>'
                        : '<span class="muted">—</span>',
                ],
            ], $line['rows'], ['stt' => true, 'empty' => 'Không có lô hàng còn tồn, chưa hết hạn và đạt chất lượng.']);
            ?>
            </div>
        </div>
    <?php endforeach; ?>

    <div class="page-actions">
        <?php if ($fefoAccepted && !empty($fefoStaged) && $request['trangThai'] === \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED && $canIssue && can('xuat-kho', 'issue')): ?>
            <a class="btn btn-primary" href="<?= e(route('xuat-kho/phieu-xuat', ['id' => $request['maYeuCauXuat']])) ?>">Lập phiếu xuất kho</a>
        <?php elseif ($fefoAccepted && $request['trangThai'] === \App\Models\PhieuYeuCauXuatKho::STATUS_APPROVED && $canIssue && can('xuat-kho', 'fefo')): ?>
            <a class="btn btn-primary" href="<?= e(route('xuat-kho/fefo/transfer', ['id' => $request['maYeuCauXuat']])) ?>">Tiếp tục điều chuyển hàng</a>
        <?php else: ?>
            <span class="muted">Chưa thể lập phiếu xuất: yêu cầu chưa duyệt, đã có phiếu, hoặc tồn kho không đủ.</span>
        <?php endif; ?>
        <a class="btn btn-ghost" href="<?= e(route('xuat-kho/yeu-cau')) ?>">Quay lại danh sách</a>
    </div>
    </div>
<?php endif; ?>
