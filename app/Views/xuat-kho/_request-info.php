<?php
/**
 * Thông tin header của yêu cầu xuất kho.
 * Biến: $request.
 */
$detailMode = $detailMode ?? false;
?>
<?php if ($detailMode): ?>
<section class="card xk-detail-info">
    <div class="xk-detail-info-title">
        <h3>Thông tin yêu cầu</h3>
    </div>
    <div class="xk-detail-table-wrap">
        <table class="xk-detail-table">
            <colgroup>
                <col class="xk-detail-info-col" style="width:28%">
                <col class="xk-detail-value-col" style="width:72%">
            </colgroup>
            <thead>
                <tr>
                    <th style="text-align:left">Thông tin</th>
                    <th style="text-align:left">Giá trị</th>
                </tr>
            </thead>
            <tbody>
                <tr>
                    <th scope="row" style="text-align:left;padding:11px 14px">Mã yêu cầu</th>
                    <td style="text-align:left;padding:11px 14px"><strong class="xk-detail-code-value"><?= e($request['maYeuCauXuat']) ?></strong></td>
                </tr>
                <tr>
                    <th scope="row" style="text-align:left;padding:11px 14px">Loại yêu cầu</th>
                    <td style="text-align:left;padding:11px 14px"><?= e($request['loaiYeuCauXuat']) ?></td>
                </tr>
                <tr>
                    <th scope="row" style="text-align:left;padding:11px 14px">Người lập</th>
                    <td style="text-align:left;padding:11px 14px"><?= e($request['tenNhanVienLap'] ?? '') ?></td>
                </tr>
                <tr>
                    <th scope="row" style="text-align:left;padding:11px 14px">Ngày yêu cầu</th>
                    <td style="text-align:left;padding:11px 14px"><?= e(fmt_datetime($request['ngayYeuCau'])) ?></td>
                </tr>
                <?php if (!empty($request['maDonHang'])): ?>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Đơn hàng</th>
                        <td class="xk-detail-order" style="text-align:left;padding:11px 14px"><?= e($request['maDonHang']) ?><?= !empty($request['tenKhachHang']) ? ' — ' . e($request['tenKhachHang']) : '' ?></td>
                    </tr>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Ngày giao dự kiến</th>
                        <td style="text-align:left;padding:11px 14px"><?= e(fmt_date($request['ngayGiaoDuKien'] ?? null)) ?></td>
                    </tr>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Trạng thái đơn hàng</th>
                        <td style="text-align:left;padding:11px 14px"><?= e($request['trangThaiDonHang'] ?? '') ?></td>
                    </tr>
                <?php endif; ?>
                <?php if (!empty($request['maKeHoach'])): ?>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Kế hoạch sản xuất</th>
                        <td style="text-align:left;padding:11px 14px"><?= e($request['maKeHoach']) ?><?= !empty($request['maXuong']) ? ' — Xưởng ' . e($request['maXuong']) : '' ?></td>
                    </tr>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Thời gian kế hoạch</th>
                        <td style="text-align:left;padding:11px 14px"><?= e(fmt_date($request['ngayBatDau'] ?? null)) ?> – <?= e(fmt_date($request['ngayKetThuc'] ?? null)) ?></td>
                    </tr>
                    <?php if (!empty($request['trangThaiKeHoach'])): ?>
                        <tr>
                            <th scope="row" style="text-align:left;padding:11px 14px">Trạng thái kế hoạch</th>
                            <td style="text-align:left;padding:11px 14px"><?= e($request['trangThaiKeHoach']) ?></td>
                        </tr>
                    <?php endif; ?>
                <?php endif; ?>
                <?php if (!empty($request['maNhanVienDuyet'])): ?>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Người duyệt</th>
                        <td style="text-align:left;padding:11px 14px"><?= e($request['tenNhanVienDuyet'] ?? $request['maNhanVienDuyet']) ?></td>
                    </tr>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Ngày duyệt</th>
                        <td style="text-align:left;padding:11px 14px"><?= e(fmt_datetime($request['ngayDuyet'] ?? null)) ?></td>
                    </tr>
                <?php endif; ?>
                <?php if (!empty($request['lyDoXuat'])): ?>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Lý do xuất</th>
                        <td style="text-align:left;padding:11px 14px"><?= e($request['lyDoXuat']) ?></td>
                    </tr>
                <?php endif; ?>
                <?php if ((string)$request['trangThai'] === \App\Models\PhieuYeuCauXuatKho::STATUS_REJECTED): ?>
                    <tr>
                        <th scope="row" style="text-align:left;padding:11px 14px">Lý do từ chối</th>
                        <td style="text-align:left;padding:11px 14px">
                            <?= !empty(trim((string)($request['lyDoTuChoi'] ?? '')))
                                ? e((string)$request['lyDoTuChoi'])
                                : 'Không có lý do từ chối được ghi nhận.' ?>
                        </td>
                    </tr>
                <?php endif; ?>
                <tr>
                    <th scope="row" style="text-align:left;padding:11px 14px">Trạng thái</th>
                    <td style="text-align:left;padding:11px 14px"><?= xuat_kho_status_badge((string)$request['trangThai']) ?></td>
                </tr>
            </tbody>
        </table>
    </div>

</section>
<?php else: ?>
<div class="card">
    <div class="card-head">
        <h3>Thông tin yêu cầu</h3>
        <?= xuat_kho_status_badge((string)$request['trangThai']) ?>
    </div>
    <div class="xk-summary-grid">
        <div><span class="label">Mã yêu cầu</span><span class="value"><?= e($request['maYeuCauXuat']) ?></span></div>
        <div><span class="label">Loại yêu cầu</span><span class="value"><?= e($request['loaiYeuCauXuat']) ?></span></div>
        <div><span class="label">Người lập</span><span class="value"><?= e($request['tenNhanVienLap'] ?? '') ?></span></div>
        <div><span class="label">Ngày yêu cầu</span><span class="value"><?= e(fmt_datetime($request['ngayYeuCau'])) ?></span></div>

        <?php if (!empty($request['maDonHang'])): ?>
            <div><span class="label">Đơn hàng</span><span class="value"><?= e($request['maDonHang']) ?> — <?= e($request['tenKhachHang'] ?? '') ?></span></div>
            <div><span class="label">Ngày giao dự kiến</span><span class="value"><?= e(fmt_date($request['ngayGiaoDuKien'] ?? null)) ?></span></div>
            <div><span class="label">Trạng thái đơn hàng</span><span class="value"><?= e($request['trangThaiDonHang'] ?? '') ?></span></div>
        <?php endif; ?>

        <?php if (!empty($request['maKeHoach'])): ?>
            <div><span class="label">Kế hoạch sản xuất</span><span class="value"><?= e($request['maKeHoach']) ?> — Xưởng <?= e($request['maXuong'] ?? '') ?></span></div>
            <div><span class="label">Thời gian kế hoạch</span><span class="value"><?= e(fmt_date($request['ngayBatDau'] ?? null)) ?> – <?= e(fmt_date($request['ngayKetThuc'] ?? null)) ?></span></div>
            <div><span class="label">Trạng thái kế hoạch</span><span class="value"><?= e($request['trangThaiKeHoach'] ?? '') ?></span></div>
        <?php endif; ?>

        <?php if (!empty($request['lyDoXuat'])): ?>
            <div class="xk-span-2"><span class="label">Lý do xuất</span><span class="value"><?= e($request['lyDoXuat']) ?></span></div>
        <?php endif; ?>

        <?php if (!empty($request['maNhanVienDuyet'])): ?>
            <div><span class="label">Người duyệt</span><span class="value"><?= e($request['tenNhanVienDuyet'] ?? $request['maNhanVienDuyet']) ?></span></div>
            <div><span class="label">Ngày duyệt</span><span class="value"><?= e(fmt_datetime($request['ngayDuyet'] ?? null)) ?></span></div>
        <?php endif; ?>
    </div>

    <?php if (!empty($request['lyDoTuChoi'])): ?>
        <div class="alert alert-error" style="margin-top:14px;margin-bottom:0">
            <span><b>Lý do từ chối:</b> <?= e($request['lyDoTuChoi']) ?></span>
        </div>
    <?php endif; ?>
</div>
<?php endif; ?>
