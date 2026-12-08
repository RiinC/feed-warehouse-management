<?php
$head = $head ?? [];
$rows = $rows ?? [];
?>
<div class="card">
    <div class="card-head"><h2 style="margin:0">Chi tiết chứng từ <?= e($head['soChungTu'] ?? '') ?></h2></div>
    <?php render_detail_table([
        'Nhà cung cấp / Xưởng giao' => $head['nguonGiao'] ?? '',
        'Kho nhận' => ($head['maKho'] ?? '') . ' — ' . ($head['tenKho'] ?? ''),
        'Vị trí tiếp nhận tạm' => ($head['tenKhuVuc'] ?? '') . ' — ' . ($head['tenViTri'] ?? ''),
    ]); ?>
</div>
<div class="card">
    <h2>Các lô hàng đã tiếp nhận</h2>
    <?php render_data_table([
        'maPhieuTiepNhan' => ['label' => 'Mã phiếu tiếp nhận', 'class' => 'nowrap'],
        'maLoHang' => ['label' => 'Mã lô', 'class' => 'nowrap'],
        'maHangHoa' => ['label' => 'Mã hàng', 'class' => 'nowrap'],
        'tenHangHoa' => ['label' => 'Hàng hóa', 'class' => 'wrap'],
        'ngayTiepNhan' => ['label' => 'Thời gian nhận', 'class' => 'nowrap', 'render' => fn($r) => e(date('d/m/Y H:i', strtotime($r['ngayTiepNhan'])))],
        'nguoiTiepNhan' => ['label' => 'Người nhận', 'class' => 'nowrap'],
        'soLoNhaCungCap' => ['label' => 'Số lô NCC', 'class' => 'nowrap'],
        'soLuongBanDau' => ['label' => 'Số lượng (kg)', 'class' => 'num nowrap', 'render' => fn($r) => e(fmt_number((float)$r['soLuongBanDau'], 2))],
        'ngaySanXuat' => ['label' => 'Ngày sản xuất', 'class' => 'nowrap', 'render' => fn($r) => e(fmt_date($r['ngaySanXuat']))],
        'ngayHetHan' => ['label' => 'Hạn sử dụng', 'class' => 'nowrap', 'render' => fn($r) => e(fmt_date($r['ngayHetHan']))],
        'trangThaiQC' => ['label' => 'Tình trạng QC', 'class' => 'nowrap'],
    ], $rows, ['stt' => true, 'empty' => 'Phiếu chưa có lô hàng.']); ?>
    <div class="page-actions"><a class="btn" href="<?= e(route('tiep-nhan')) ?>">Quay lại danh sách</a></div>
</div>
