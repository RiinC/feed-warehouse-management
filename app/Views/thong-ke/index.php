<?php
/**
 * KPI tổng quan (G-04). Biến: $kpi, $scope, $error.
 * Số liệu lấy trực tiếp từ CSDL theo phạm vi kho của người dùng.
 */
$scopeLabel = $scope === null
    ? 'Toàn hệ thống'
    : ($scope === '' ? 'Chưa được phân công kho' : 'Kho ' . $scope);
$qty = fn($v) => number_format((float)$v, 2, ',', '.');
?>
<?php if ($error !== ''): ?>
    <?php render_alert('error', $error); ?>
<?php endif; ?>

<div class="card">
    <div class="card-head">
        <h3>Tổng quan KPI</h3>
        <span class="muted">Phạm vi: <?= e($scopeLabel) ?></span>
    </div>

    <?php if ($scope === ''): ?>
        <?php render_alert('warning', 'Tài khoản của bạn chưa được phân công kho nên chưa có số liệu. Vui lòng liên hệ quản trị viên.'); ?>
    <?php else: ?>
        <div class="kpi-grid">
            <div class="kpi-card">
                <span class="kpi-label">Tổng số mã hàng còn tồn</span>
                <strong class="kpi-value"><?= fmt_number((int)$kpi['soMaHang']) ?></strong>
            </div>
            <div class="kpi-card">
                <span class="kpi-label">Tổng số lô còn tồn</span>
                <strong class="kpi-value"><?= fmt_number((int)$kpi['soLoConTon']) ?></strong>
            </div>
            <div class="kpi-card">
                <span class="kpi-label">Tổng số lượng tồn (kg)</span>
                <strong class="kpi-value"><?= e($qty($kpi['tongTon'])) ?></strong>
            </div>
            <div class="kpi-card">
                <span class="kpi-label">Trong đó đang cách ly (kg)</span>
                <strong class="kpi-value"><?= e($qty($kpi['tongCachLy'])) ?></strong>
            </div>
            <div class="kpi-card">
                <span class="kpi-label">Lô sắp hết hạn</span>
                <strong class="kpi-value badge-warn-text"><?= fmt_number((int)$kpi['loSapHetHan']) ?></strong>
            </div>
            <div class="kpi-card">
                <span class="kpi-label">Lô đã hết hạn</span>
                <strong class="kpi-value badge-danger-text"><?= fmt_number((int)$kpi['loHetHan']) ?></strong>
            </div>
            <div class="kpi-card">
                <span class="kpi-label">Yêu cầu nhập (xưởng) chờ xử lý</span>
                <strong class="kpi-value"><?= fmt_number((int)$kpi['ycNhapCho']) ?></strong>
            </div>
            <div class="kpi-card">
                <span class="kpi-label">Yêu cầu xuất kho chờ duyệt</span>
                <strong class="kpi-value"><?= fmt_number((int)$kpi['ycXuatCho']) ?></strong>
            </div>
        </div>
        <p class="muted">
            Công thức: đếm trên tồn kho còn hàng (<code>soLuongTon &gt; 0</code>) theo phạm vi kho;
            “sắp hết hạn” theo ngưỡng cảnh báo <?= (int)config('expiry_warning_days', 30) ?> ngày;
            “đã hết hạn” khi <code>ngayHetHan &lt; CURDATE()</code>.
        </p>
    <?php endif; ?>

    <div class="page-actions">
        <a class="btn btn-primary" href="<?= e(route('bao-cao/han-su-dung')) ?>">Báo cáo hạn sử dụng (FEFO)</a>
        <a class="btn btn-ghost" href="<?= e(route('bao-cao')) ?>">Báo cáo tồn kho</a>
    </div>
</div>
