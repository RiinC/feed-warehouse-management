<?php
/** Review an already received and fully allocated lot before the employee confirms warehouse intake. */
$e = static fn($v): string => htmlspecialchars(is_scalar($v) ? (string)$v : '', ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
$num = static fn($v): string => is_numeric($v) ? rtrim(rtrim(number_format((float)$v, 6, ',', '.'), '0'), ',') : '—';
$date = static fn($v): string => !empty($v) && strtotime((string)$v) !== false ? date('d/m/Y H:i', strtotime((string)$v)) : '—';
$base = base_url() . '/nhap-kho';
$detailUrl = $base . '/detail?' . http_build_query(['maLoHang' => $loHang['maLoHang']]);
$docs = [
    'Phiếu tiếp nhận' => $data['maPhieuTiepNhan'] ?? '',
    'Phiếu giao nhà cung cấp' => $data['maPhieuGiao'] ?? '',
    'Xưởng sản xuất' => $data['maXuong'] ?? '',
    'Biên bản QC' => $data['maBienBan'] ?? '',
    'Yêu cầu nhập kho' => $data['maYeuCauNhap'] ?? '',
];
?>
<div class="card">
    <div class="card-head">
        <strong>Thông tin phiếu nhập kho</strong>
        <span class="badge badge-warn">Chờ nhân viên xác nhận nhập kho</span>
    </div>
    <?php render_detail_table([
        'Mã lô hàng' => $data['maLoHang'],
        'Hàng hóa' => $data['tenLoHang'],
        'Kho nhận' => $data['tenKho'],
        'Thời gian tiếp nhận' => $date($loHang['thoiGianTiepNhan'] ?? null),
        'Số lượng thực nhận' => $num($data['soLuongNhap']) . ' ' . $data['donViTinh'],
        'Khối lượng quy đổi' => $num($data['soLuongChuanKg']) . ' kg',
        'Trạng thái chất lượng' => 'Đã đạt chuẩn',
    ]); ?>
</div>
<div class="card">
    <div class="card-head"><strong>Vị trí quản lý kho đã phân bổ</strong><span class="muted"><?= count($data['phanBo'] ?? []) ?> vị trí</span></div>
    <div class="table-wrap"><table class="table">
        <thead><tr><th>STT</th><th>Mã phiếu phân bổ</th><th>Vị trí</th><th class="num">Số lượng (kg)</th></tr></thead>
        <tbody>
        <?php foreach (($data['phanBo'] ?? []) as $i => $allocation): ?>
            <tr>
                <td><?= $i + 1 ?></td>
                <td><?= $e($allocation['maLuuKho'] ?? '—') ?></td>
                <td><?= $e($allocation['tenViTri']) ?> <span class="muted"><?= $e($allocation['maViTri']) ?></span></td>
                <td class="num"><?= $num($allocation['soLuongKg']) ?></td>
            </tr>
        <?php endforeach; ?>
        </tbody>
    </table></div>
</div>
<div class="card">
    <div class="card-head"><strong>Chứng từ liên quan</strong><span class="muted">Được lấy từ phiếu tiếp nhận và QC</span></div>
    <?php render_detail_table($docs); ?>
    <p class="muted small">Khi xác nhận, hệ thống lập phiếu nhập kho, ghi nhận tồn vào các vị trí đã phân bổ và cập nhật lịch sử kho.</p>
    <form method="post" action="<?= $e($base . '/create') ?>">
        <?= csrf_field() ?>
        <input type="hidden" name="maLoHang" value="<?= $e($loHang['maLoHang']) ?>">
        <div class="page-actions">
            <a class="btn" href="<?= $e($detailUrl) ?>">Xem chi tiết phiếu</a>
            <button type="submit" name="hanhDong" value="xacNhan" class="btn btn-primary">Xác nhận</button>
        </div>
    </form>
</div>
