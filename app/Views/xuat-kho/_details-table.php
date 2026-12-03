<?php
/**
 * Bảng hàng hóa của yêu cầu xuất kho.
 * Biến: $details.
 */
$detailMode = $detailMode ?? false;
?>
<?php if ($detailMode): ?>
<section class="card xk-detail-lines">
    <div class="card-head xk-detail-lines-head">
        <h3>Hàng hóa trong yêu cầu</h3>
        <span class="xk-detail-count"><?= count($details) ?> dòng hàng</span>
    </div>
    <div class="xk-detail-table">
    <?php
    render_data_table([
        'maHangHoa'       => ['label' => 'Mã hàng'],
        'tenHangHoa'      => ['label' => 'Tên hàng hóa'],
        'donViTinh'       => ['label' => 'ĐVT'],
        'soLuongYeuCau'   => ['label' => 'Số lượng yêu cầu', 'class' => 'num', 'render' => fn($r) => e(xuat_kho_number($r['soLuongYeuCau']))],
        'soLuongDaGiu'    => ['label' => 'Đã giữ chỗ', 'class' => 'num', 'render' => fn($r) => e(xuat_kho_number($r['soLuongDaGiu']))],
        'soLuongThucXuat' => ['label' => 'Đã xuất', 'class' => 'num', 'render' => fn($r) => e(xuat_kho_number($r['soLuongThucXuat']))],
    ], $details, ['stt' => true, 'empty' => 'Chưa có dòng hàng hóa.']);
    ?>
    </div>
</section>
<?php else: ?>
<div class="card">
    <div class="card-head">
        <h3>Hàng hóa</h3>
        <span class="muted"><?= count($details) ?> dòng</span>
    </div>
    <?php
    render_data_table([
        'maHangHoa'       => ['label' => 'Mã hàng'],
        'tenHangHoa'      => ['label' => 'Tên hàng hóa'],
        'donViTinh'       => ['label' => 'ĐVT'],
        'soLuongYeuCau'   => ['label' => 'Số lượng yêu cầu', 'class' => 'num', 'render' => fn($r) => e(xuat_kho_number($r['soLuongYeuCau']))],
        'soLuongDaGiu'    => ['label' => 'Đã giữ chỗ', 'class' => 'num', 'render' => fn($r) => e(xuat_kho_number($r['soLuongDaGiu']))],
        'soLuongThucXuat' => ['label' => 'Đã xuất', 'class' => 'num', 'render' => fn($r) => e(xuat_kho_number($r['soLuongThucXuat']))],
    ], $details, ['stt' => true, 'empty' => 'Chưa có dòng hàng hóa.']);
    ?>
</div>
<?php endif; ?>
