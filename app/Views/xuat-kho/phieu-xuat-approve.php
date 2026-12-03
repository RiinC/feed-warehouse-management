<?php
/**
 * Batch 3F — Ban giám đốc duyệt phiếu xuất kho do Quản lý kho lập.
 * Biến: $slip (null nếu đang xem danh sách), $details, $pending, $error.
 */
$qty = function ($v) {
    return number_format((float)$v, 2, ',', '.');
};
?>
<?php if ($slip === null): ?>
    <div class="card">
        <div class="card-head"><h3>Phiếu xuất kho đang chờ duyệt</h3></div>
        <?php
        render_data_table([
            'maPhieuXuat'     => ['label' => 'Mã phiếu xuất'],
            'maYeuCauXuat'    => ['label' => 'Yêu cầu xuất'],
            'tenKho'          => ['label' => 'Kho'],
            'tenNhanVienLap'  => ['label' => 'Người lập'],
            'ghiChu'          => ['label' => 'Ghi chú'],
        ], $pending, [
            'stt'   => true,
            'empty' => 'Không có phiếu xuất nào đang chờ Ban giám đốc duyệt.',
            'actions' => fn($r) => '<a class="btn btn-sm btn-primary" href="'
                . e(route('xuat-kho/phieu-xuat/approve', ['id' => $r['maPhieuXuat']])) . '">Xem &amp; duyệt</a>',
        ]);
        ?>
    </div>
<?php else: ?>
    <?php if ($error !== ''): ?>
        <?php render_alert('error', $error); ?>
    <?php endif; ?>

    <div class="card">
        <div class="card-head"><h3>Thông tin phiếu xuất <?= e($slip['maPhieuXuat']) ?></h3></div>
        <dl class="detail-grid">
            <dt>Kho xuất</dt><dd><strong><?= e($slip['tenKho']) ?></strong></dd>
            <dt>Yêu cầu xuất kho</dt><dd><?= e($slip['maYeuCauXuat']) ?></dd>
            <dt>Loại yêu cầu</dt><dd><?= e($slip['loaiYeuCauXuat']) ?></dd>
            <dt>Người lập</dt><dd><?= e($slip['tenNhanVienLap']) ?></dd>
            <dt>Trạng thái</dt><dd><?= e($slip['trangThai']) ?></dd>
            <dt>Ghi chú</dt><dd><?= e((string)($slip['ghiChu'] ?? '—')) ?></dd>
        </dl>
    </div>

    <div class="card">
        <div class="card-head"><h3>Chi tiết xuất kho (đề nghị duyệt)</h3></div>
        <?php
        render_data_table([
            'maLoHang'     => ['label' => 'Mã lô'],
            'tenHangHoa'   => ['label' => 'Hàng hóa'],
            'tenViTri'     => ['label' => 'Vị trí'],
            'soLuongXuat'  => ['label' => 'Số lượng', 'render' => fn($r) => e($qty($r['soLuongXuat'])) . ' ' . e($r['donViTinh'])],
            'soLuongChuanKg' => ['label' => 'Quy đổi (kg)', 'render' => fn($r) => e($qty($r['soLuongChuanKg']))],
            'ngayHetHan'   => ['label' => 'Hạn sử dụng', 'render' => fn($r) => e((string)$r['ngayHetHan'])],
        ], $details, [
            'stt'   => true,
            'empty' => 'Phiếu xuất không có dòng chi tiết.',
        ]);
        ?>
    </div>

    <div class="card">
        <div class="card-head"><h3>Quyết định phê duyệt</h3></div>
        <p class="text-muted">Tồn kho chỉ được trừ khi bạn bấm “Phê duyệt”. Hệ thống sẽ kiểm tra lại tồn khả dụng (đã trừ phần cách ly) tại thời điểm duyệt.</p>

        <form method="post" action="<?= e(route('xuat-kho/phieu-xuat/approve/save')) ?>">
            <?= csrf_field() ?>
            <input type="hidden" name="maPhieuXuat" value="<?= e($slip['maPhieuXuat']) ?>">
            <input type="hidden" name="action" value="approve">
            <div class="page-actions">
                <button type="submit" class="btn btn-primary"
                        data-confirm="Duyệt phiếu xuất <?= e($slip['maPhieuXuat']) ?> và trừ tồn kho theo các dòng đã chọn?">Phê duyệt</button>
                <button type="button" class="btn btn-danger" id="showRejectFormIssue">Từ chối</button>
                <a class="btn btn-ghost" href="<?= e(route('xuat-kho/phieu-xuat/approve')) ?>">Hủy</a>
            </div>
        </form>

        <form id="rejectFormIssue" method="post" action="<?= e(route('xuat-kho/phieu-xuat/approve/save')) ?>" hidden data-validate novalidate>
            <?= csrf_field() ?>
            <input type="hidden" name="maPhieuXuat" value="<?= e($slip['maPhieuXuat']) ?>">
            <input type="hidden" name="action" value="reject">
            <div class="field">
                <label for="lyDoTuChoiIssue">Lý do từ chối</label>
                <textarea id="lyDoTuChoiIssue" name="lyDoTuChoi" rows="3" maxlength="200"
                          placeholder="Nhập lý do từ chối phiếu xuất" required></textarea>
            </div>
            <div class="page-actions">
                <button type="submit" class="btn btn-danger"
                        data-confirm="Từ chối phiếu xuất <?= e($slip['maPhieuXuat']) ?>? Tồn kho sẽ không thay đổi.">Xác nhận từ chối</button>
                <button type="button" class="btn btn-ghost" id="cancelRejectFormIssue">Hủy</button>
            </div>
        </form>
    </div>

    <script>
    (function () {
        var show = document.getElementById('showRejectFormIssue');
        var form = document.getElementById('rejectFormIssue');
        var cancel = document.getElementById('cancelRejectFormIssue');
        if (show && form) {
            show.addEventListener('click', function () { form.hidden = false; show.hidden = true; });
        }
        if (cancel && form) {
            cancel.addEventListener('click', function () { form.hidden = true; if (show) { show.hidden = false; } });
        }
    })();
    </script>
<?php endif; ?>
