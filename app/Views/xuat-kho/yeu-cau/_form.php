<?php
/**
 * Form dùng chung cho UC18 (lập) và UC19 (sửa).
 * Biến: $old, $error, $isEdit, $formAction, $products, $orders, $plans, $id.
 */
$oldLines = is_array($old['lines'] ?? null) ? array_values($old['lines']) : [];
if (!$oldLines) {
    $oldLines = [
        ['maHangHoa' => '', 'soLuong' => '', 'donViTinh' => 'kg'],
        ['maHangHoa' => '', 'soLuong' => '', 'donViTinh' => 'kg'],
        ['maHangHoa' => '', 'soLuong' => '', 'donViTinh' => 'kg'],
    ];
} else {
    $oldLines[] = ['maHangHoa' => '', 'soLuong' => '', 'donViTinh' => 'kg'];
}
?>
<?php if ($error !== ''): ?>
    <?php render_alert('error', $error); ?>
<?php endif; ?>

<form method="post" action="<?= e(route($formAction)) ?>" class="xk-request-form" data-validate novalidate data-xk-form>
    <?= csrf_field() ?>
    <?php if ($isEdit): ?>
        <input type="hidden" name="maYeuCauXuat" value="<?= e($id ?: ($old['maYeuCauXuat'] ?? '')) ?>">
    <?php endif; ?>

    <div class="card">
        <div class="card-head"><h3>Thông tin chung</h3></div>
        <div class="xk-form-grid">
            <div class="field">
                <label for="maYeuCauHienThi">Mã yêu cầu</label>
                <input id="maYeuCauHienThi" type="text" value="<?= e($id ?: \App\Models\PhieuYeuCauXuatKho::nextCode()) ?>" readonly class="xk-readonly">
            </div>

            <div class="field">
                <label for="loaiYeuCauXuat">Loại yêu cầu <span class="xk-required">*</span></label>
                <select id="loaiYeuCauXuat" name="loaiYeuCauXuat" required>
                    <option value="">-- Chọn loại yêu cầu --</option>
                    <?php foreach (xuat_kho_type_options() as $value => $label): ?>
                        <option value="<?= e($value) ?>"<?= ((string)($old['loaiYeuCauXuat'] ?? '') === (string)$value ? ' selected' : '') ?>><?= e($label) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="field" data-xk-type-field="<?= e(\App\Models\PhieuYeuCauXuatKho::TYPE_SALE) ?>">
                <label for="maDonHang">Đơn vị xuất <span class="xk-required" data-xk-sale-required>*</span></label>
                <select id="maDonHang" name="maDonHang" data-xk-order>
                    <option value="">-- Chọn đơn vị xuất --</option>
                    <?php $orderUnits = []; ?>
                    <?php foreach ($orders as $order): ?>
                        <?php
                        $unitName = trim((string)($order['tenKhachHang'] ?? ''));
                        if ($unitName === '' || isset($orderUnits[$unitName])) {
                            continue;
                        }
                        $orderUnits[$unitName] = (string)$order['maDonHang'];
                        ?>
                        <option value="<?= e($order['maDonHang']) ?>"
                                data-ngay-giao="<?= e((string)($order['ngayGiaoDuKien'] ?? '')) ?>"
                                data-trang-thai="<?= e((string)($order['trangThai'] ?? '')) ?>"
                                <?= ((string)($old['maDonHang'] ?? '') === (string)$order['maDonHang'] ? ' selected' : '') ?>>
                            <?= e($unitName) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
                <small class="muted">Khách hàng / đơn hàng xuất bán.</small>
            </div>

            <?php
            $defaultDeliveryDate = (string)($old['ngayGiaoDuKien'] ?? '');
            if ($defaultDeliveryDate === '' && !$isEdit) {
                $defaultDeliveryDate = date('Y-m-d', strtotime('+3 days'));
            }
            ?>
            <div class="field" data-xk-type-field="<?= e(\App\Models\PhieuYeuCauXuatKho::TYPE_SALE) ?>">
                <label for="ngayGiaoDuKien">Ngày giao dự kiến <span class="xk-required" data-xk-sale-required>*</span></label>
                <input id="ngayGiaoDuKien" name="ngayGiaoDuKien" type="date"
                       min="<?= e(date('Y-m-d', strtotime('+1 day'))) ?>"
                       value="<?= e($defaultDeliveryDate) ?>" required>
            </div>

            <div class="field" data-xk-type-field="<?= e(\App\Models\PhieuYeuCauXuatKho::TYPE_SALE) ?>">
                <label for="trangThaiDonHang">Trạng thái đơn hàng</label>
                <input id="trangThaiDonHang" type="text" value="<?= e((string)($old['trangThaiDonHang'] ?? '')) ?>" readonly class="xk-readonly">
            </div>

            <div class="field">
                <label for="nguoiLap">Người lập</label>
                <input id="nguoiLap" type="text" value="<?= e((string)(current_user()['hoTen'] ?? '')) ?>" readonly class="xk-readonly">
            </div>

            <div class="field">
                <label for="ngayYeuCau">Ngày yêu cầu</label>
                <input id="ngayYeuCau" type="text" value="<?= e(date('d/m/Y H:i')) ?>" readonly class="xk-readonly">
            </div>

            <div class="field">
                <label for="trangThaiYeuCau">Trạng thái</label>
                <input id="trangThaiYeuCau" type="text" value="<?= e($isEdit ? (string)($old['trangThai'] ?? 'Chờ duyệt') : 'Chờ duyệt') ?>" readonly class="xk-readonly">
            </div>

            <div class="field" data-xk-type-field="<?= e(\App\Models\PhieuYeuCauXuatKho::TYPE_PRODUCTION) ?>">
                <label for="maKeHoach">Chọn kế hoạch sản xuất <span class="xk-required" data-xk-plan-required>*</span></label>
                <select id="maKeHoach" name="maKeHoach" data-xk-plan>
                    <option value="">-- Chọn kế hoạch --</option>
                    <?php foreach ($plans as $plan): ?>
                        <option value="<?= e($plan['maKeHoach']) ?>"
                                data-ma-xuong="<?= e((string)$plan['maXuong']) ?>"
                                data-ten-xuong="<?= e((string)($plan['tenXuong'] ?? '')) ?>"
                                data-trang-thai="<?= e((string)$plan['trangThai']) ?>"
                                <?= ((string)($old['maKeHoach'] ?? '') === (string)$plan['maKeHoach'] ? ' selected' : '') ?>>
                            <?= e((string)$plan['maKeHoach']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="field" data-xk-type-field="<?= e(\App\Models\PhieuYeuCauXuatKho::TYPE_PRODUCTION) ?>">
                <label for="maXuong">Chọn xưởng <span class="xk-required">*</span></label>
                <select id="maXuong" name="maXuong" required>
                    <option value="">-- Chọn xưởng --</option>
                    <?php foreach ($plans as $plan): ?>
                        <?php
                        static $renderedWorkshops = [];
                        $workshopId = (string)$plan['maXuong'];
                        if (isset($renderedWorkshops[$workshopId])) continue;
                        $renderedWorkshops[$workshopId] = true;
                        ?>
                        <option value="<?= e($workshopId) ?>"<?= ((string)($old['maXuong'] ?? '') === $workshopId ? ' selected' : '') ?>><?= e((string)($plan['tenXuong'] ?? $workshopId)) ?></option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="field" data-xk-type-field="<?= e(\App\Models\PhieuYeuCauXuatKho::TYPE_RETURN) ?>">
                <label for="maNCC">Chọn nhà cung cấp <span class="xk-required" data-xk-supplier-required>*</span></label>
                <select id="maNCC" name="maNCC">
                    <option value="">-- Chọn nhà cung cấp --</option>
                    <?php foreach ($suppliers as $supplier): ?>
                        <option value="<?= e((string)$supplier['maNCC']) ?>"<?= ((string)($old['maNCC'] ?? '') === (string)$supplier['maNCC'] ? ' selected' : '') ?>>
                            <?= e((string)$supplier['tenNCC']) ?>
                        </option>
                    <?php endforeach; ?>
                </select>
            </div>

            <div class="field xk-reason-field">
                <label for="lyDoXuat">Lý do xuất <span class="xk-required" data-xk-reason-required>*</span></label>
                <textarea id="lyDoXuat" name="lyDoXuat" rows="2" maxlength="200" placeholder="Bắt buộc với Xuất trả NCC và Xuất hủy"><?= e($old['lyDoXuat'] ?? '') ?></textarea>
            </div>
        </div>
    </div>

    <div class="card">
        <div class="card-head">
            <h3>Hàng hóa xuất kho</h3>
            <button type="button" class="btn btn-sm" data-add-line><?= icon('plus', 14) ?> Thêm dòng</button>
        </div>
        <div class="table-wrap">
            <table class="table xk-lines-table">
                <thead>
                <tr>
                    <th style="width:42px">STT</th>
                    <th>Hàng hóa <span class="xk-required">*</span></th>
                    <th style="width:110px">Đơn vị</th>
                    <th style="width:140px">Số lượng <span class="xk-required">*</span></th>
                    <th style="width:90px"></th>
                </tr>
                </thead>
                <tbody data-line-body data-next-index="<?= count($oldLines) ?>">
                <?php foreach ($oldLines as $i => $line): ?>
                    <tr>
                        <td class="xk-line-stt"><?= $i + 1 ?></td>
                        <td>
                            <div class="field xk-line-field">
                                <select name="lines[<?= (int)$i ?>][maHangHoa]">
                                    <option value="">-- Chọn hàng hóa --</option>
                                    <?= xuat_kho_product_options($products, (string)($line['maHangHoa'] ?? '')) ?>
                                </select>
                            </div>
                        </td>
                        <td>
                            <select name="lines[<?= (int)$i ?>][donViTinh]">
                                <?= xuat_kho_unit_options((string)($line['donViTinh'] ?? 'kg')) ?>
                            </select>
                        </td>
                        <td>
                            <div class="field xk-line-field">
                                <input type="text" inputmode="decimal" name="lines[<?= (int)$i ?>][soLuong]" value="<?= e((string)($line['soLuong'] ?? '')) ?>" placeholder="0">
                            </div>
                        </td>
                        <td class="xk-line-actions">
                            <button type="button" class="btn btn-ghost btn-sm" data-remove-line title="Xóa dòng">Xóa</button>
                        </td>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    </div>

    <div class="page-actions xk-form-actions">
        <button type="submit" class="btn btn-primary"><?= $isEdit ? 'Lưu thay đổi' : 'Lập yêu cầu' ?></button>
        <a class="btn btn-ghost" href="<?= e(route('xuat-kho/yeu-cau')) ?>">Hủy</a>
    </div>
</form>

<template id="xkLineTemplate">
    <tr>
        <td class="xk-line-stt"></td>
        <td>
            <div class="field xk-line-field">
                <select name="lines[__INDEX__][maHangHoa]">
                    <option value="">-- Chọn hàng hóa --</option>
                    <?= xuat_kho_product_options($products, '') ?>
                </select>
            </div>
        </td>
        <td>
            <select name="lines[__INDEX__][donViTinh]">
                <?= xuat_kho_unit_options('kg') ?>
            </select>
        </td>
        <td>
            <div class="field xk-line-field">
                <input type="text" inputmode="decimal" name="lines[__INDEX__][soLuong]" value="" placeholder="0">
            </div>
        </td>
        <td class="xk-line-actions">
            <button type="button" class="btn btn-ghost btn-sm" data-remove-line title="Xóa dòng">Xóa</button>
        </td>
    </tr>
</template>

<script src="<?= e(asset('js/xuat-kho.js')) ?>?v=20261208_3"></script>
