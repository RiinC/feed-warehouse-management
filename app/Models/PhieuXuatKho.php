<?php
namespace App\Models;

use Core\Model;

/**
 * Phiếu xuất kho (UC22–UC23) + tính FEFO trên tồn kho hiện có.
 *
 * Quy tắc lấy từ tài liệu:
 * - Chỉ lô đã nhập kho, còn tồn, chưa hết hạn.
 * - Ưu tiên hạn sử dụng gần nhất; lô trước không đủ thì lấy lô kế tiếp.
 * - Phiếu xuất chỉ lập từ yêu cầu đã duyệt.
 * - Trừ tồn trong một transaction, không để tồn âm, không xuất lô hết hạn.
 *
 * Phần kỹ thuật bổ sung (đã ghi rõ trong báo cáo):
 * - Lượng khả dụng = soLuongTon - soLuongDaGiu (không lấy phần đang giữ chỗ).
 * - Chỉ xét lô có trangThaiQC = 'Đã đạt chuẩn' và trạng thái vòng đời không bị chặn.
 * - Đơn vị kg dùng hệ số 1; bao/thùng dùng HangHoa.heSoQuyDoi.
 * - Toàn bộ số lượng yêu cầu phải được xuất đủ trong một phiếu.
 */
class PhieuXuatKho extends Model
{
    public const STATUS_DONE = 'Đã xuất kho';
    /** Batch 3F: phiếu do Quản lý kho lập phải chờ Ban giám đốc duyệt. */
    public const STATUS_PENDING = 'Chờ duyệt';
    public const STATUS_CANCELLED = 'Đã hủy';

    /** Kho của nhân viên đang đăng nhập; null nếu không có (ví dụ Quản trị viên). */
    public static function warehouseOfStaff(string $staffId): ?string
    {
        $row = static::one('SELECT maKho FROM NhanVien WHERE maNhanVien = ?', [$staffId]);
        $maKho = $row['maKho'] ?? null;
        return $maKho !== null && $maKho !== '' ? (string)$maKho : null;
    }

    /**
     * Batch 3F — Lập phiếu xuất ở trạng thái "Chờ duyệt" (KHÔNG trừ tồn).
     * Dùng khi Quản lý kho lập phiếu; Ban giám đốc duyệt ở approveDraft().
     */
    public static function issueDraft(
        string $requestId,
        array $rawAllocations,
        string $staffId,
        string $lyDoChonKhac = '',
        string $ghiChu = ''
    ): string {
        return static::transaction(function () use ($requestId, $rawAllocations, $staffId, $lyDoChonKhac, $ghiChu) {
            $request = PhieuYeuCauXuatKho::findForUpdate($requestId);
            if (!$request) {
                throw new \RuntimeException('Không tìm thấy yêu cầu xuất kho.');
            }
            if ($request['trangThai'] !== PhieuYeuCauXuatKho::STATUS_APPROVED) {
                throw new \RuntimeException('Chỉ lập phiếu xuất từ yêu cầu đã duyệt.');
            }
            if (empty($request['maKho'])) {
                throw new \RuntimeException('Yêu cầu chưa xác định kho, không thể lập phiếu xuất. Cần xác nhận kho trước.');
            }
            $requestKho = (string)$request['maKho'];
            $staffKho = self::warehouseOfStaff($staffId);
            if ($staffKho !== null && $staffKho !== $requestKho) {
                throw new \RuntimeException('Yêu cầu xuất kho không thuộc kho bạn phụ trách.');
            }

            $existing = static::one(
                'SELECT maPhieuXuat FROM PhieuXuatKho WHERE maYeuCauXuat = ? FOR UPDATE',
                [$requestId]
            );
            if ($existing) {
                throw new \RuntimeException('Yêu cầu này đã có phiếu xuất kho.');
            }

            $proposal = self::buildProposal($requestId, $requestKho);
            if (!$proposal['request'] || !$proposal['lines']) {
                throw new \RuntimeException('Yêu cầu không có dòng hàng hóa để xuất.');
            }

            $allocations = self::normalizeSubmitted($proposal, $rawAllocations);
            if (self::differsFromProposal($proposal, $allocations) && trim($lyDoChonKhac) === '') {
                throw new \RuntimeException('Bạn đã chọn khác đề xuất FEFO; vui lòng ghi lý do.');
            }

            $rows = [];
            foreach ($proposal['lines'] as $line) {
                $detail = $line['detail'];
                $detailId = (string)$detail['maChiTietYeuCauXuat'];
                $coefficient = (float)$line['coefficient'];
                $given = $allocations[$detailId] ?? [];
                if (!$given) {
                    throw new \RuntimeException('Chưa chọn lô xuất cho hàng hóa ' . $detail['tenHangHoa'] . '.');
                }

                $sumKg = 0.0;
                foreach ($given as $key => $qtyUnit) {
                    $parts = explode('|', (string)$key, 2);
                    if (count($parts) !== 2 || $parts[0] === '' || $parts[1] === '') {
                        throw new \RuntimeException('Lô/vị trí xuất không hợp lệ.');
                    }
                    $qtyKg = round((float)$qtyUnit * $coefficient, 6);
                    if ($qtyKg <= 0) {
                        throw new \RuntimeException('Số lượng xuất phải lớn hơn 0.');
                    }
                    $sumKg += $qtyKg;
                    $rows[] = [
                        'maLoHang'    => $parts[0],
                        'maViTri'     => $parts[1],
                        'qtyUnit'     => $qtyUnit,
                        'qtyKg'       => $qtyKg,
                        'donViTinh'   => $detail['donViTinh'],
                        'coefficient' => $coefficient,
                    ];
                }

                if (abs($sumKg - (float)$line['requiredKg']) > 0.01) {
                    throw new \RuntimeException(
                        'Tổng số lượng xuất của hàng hóa ' . $detail['tenHangHoa'] . ' phải bằng số lượng yêu cầu.'
                    );
                }
            }

            if (!$rows) {
                throw new \RuntimeException('Chưa có lô hàng nào được chọn để xuất.');
            }

            $note = self::buildNote($lyDoChonKhac, $ghiChu);
            $maPhieuXuat = self::nextCode();

            static::exec(
                'INSERT INTO PhieuXuatKho
                    (maPhieuXuat, maYeuCauXuat, maKho, maNhanVienThuKho, ngayXuatKho, trangThai, ghiChu)
                 VALUES (?, ?, ?, ?, NULL, ?, ?)',
                [$maPhieuXuat, $requestId, $requestKho, $staffId, self::STATUS_PENDING, $note]
            );

            foreach ($rows as $row) {
                static::exec(
                    'INSERT INTO ChiTietPhieuXuatKho
                        (maPhieuXuat, maLoHang, maViTri, soLuongXuat, donViTinh, heSoQuyDoiApDung)
                     VALUES (?, ?, ?, ?, ?, ?)',
                    [$maPhieuXuat, $row['maLoHang'], $row['maViTri'], $row['qtyUnit'], $row['donViTinh'], $row['coefficient']]
                );
            }

            return $maPhieuXuat;
        });
    }

    /** Gộp ghi chú + lý do chọn khác FEFO, giới hạn 255 ký tự. */
    private static function buildNote(string $lyDoChonKhac, string $ghiChu): ?string
    {
        $parts = [];
        if (trim($lyDoChonKhac) !== '') {
            $parts[] = 'Lý do chọn lô khác FEFO: ' . trim($lyDoChonKhac);
        }
        if (trim($ghiChu) !== '') {
            $parts[] = trim($ghiChu);
        }
        if (!$parts) {
            return null;
        }
        return mb_substr(implode("\n", $parts), 0, 255);
    }

    public static function coefficientFor(string $unit, float $heSoQuyDoi): float
    {
        if ($unit === 'kg') {
            return 1.0;
        }
        return $heSoQuyDoi > 0 ? $heSoQuyDoi : 1.0;
    }

    /**
     * Đề xuất FEFO cho một yêu cầu.
     * $maKho: giới hạn theo kho của nhân viên; null = không giới hạn.
     *
     * @return array{request:?array,lines:array,canIssue:bool}
     */
    public static function buildProposal(string $requestId, ?string $maKho = null): array
    {
        $request = PhieuYeuCauXuatKho::find($requestId);
        if (!$request) {
            return ['request' => null, 'lines' => [], 'canIssue' => false];
        }
        // D-20/C-5: phiếu chưa xác định kho thì không thể đề xuất/xuất.
        if (empty($request['maKho'])) {
            return ['request' => $request, 'lines' => [], 'canIssue' => false];
        }
        if ($maKho !== null && (string)$request['maKho'] !== $maKho) {
            return ['request' => $request, 'lines' => [], 'canIssue' => false];
        }
        $scopeKho = (string)$request['maKho'];

        $details = PhieuYeuCauXuatKho::details($requestId);
        $canIssue = $request['trangThai'] === PhieuYeuCauXuatKho::STATUS_APPROVED
            && !PhieuYeuCauXuatKho::hasSlip($requestId);
        $lines = [];

        foreach ($details as $detail) {
            $coefficient = self::coefficientFor(
                (string)$detail['donViTinh'],
                (float)$detail['heSoQuyDoi']
            );
            $requiredKg = round((float)$detail['soLuongYeuCau'] * $coefficient, 6);
            $rows = self::eligibleRows((string)$detail['maHangHoa'], $scopeKho);
            $remainingKg = $requiredKg;
            $availableKg = 0.0;

            foreach ($rows as &$row) {
                $row['allocKey']     = $row['maLoHang'] . '|' . $row['maViTri'];
                $row['availableKg']  = round((float)$row['khaDungKg'], 6);
                $row['availableUnit'] = $coefficient > 0
                    ? round($row['availableKg'] / $coefficient, 3)
                    : 0.0;

                $suggestedKg = min($remainingKg, $row['availableKg']);
                if ($suggestedKg < 0) {
                    $suggestedKg = 0;
                }
                $row['suggestedKg']   = round($suggestedKg, 6);
                $row['suggestedUnit'] = $coefficient > 0
                    ? round($suggestedKg / $coefficient, 3)
                    : 0.0;
                $row['isSuggested']   = $row['suggestedKg'] > 0.000001;

                $remainingKg -= $suggestedKg;
                if ($remainingKg < 0.000001) {
                    $remainingKg = 0;
                }
                $availableKg += $row['availableKg'];
            }
            unset($row);

            $shortageKg = round(max(0, $remainingKg), 6);
            if ($shortageKg > 0.01) {
                $canIssue = false;
            }

            $lines[] = [
                'detail'       => $detail,
                'coefficient'  => $coefficient,
                'requiredKg'   => $requiredKg,
                'availableKg'  => round($availableKg, 6),
                'shortageKg'   => $shortageKg,
                'rows'         => $rows,
            ];
        }

        if (!$details) {
            $canIssue = false;
        }

        return ['request' => $request, 'lines' => $lines, 'canIssue' => $canIssue];
    }

    /**
     * Chuẩn hóa allocations từ form.
     * $raw: [maChiTietYeuCauXuat => ['maLoHang|maViTri' => soLuongTheoDonVi]]
     * Trả về cùng cấu trúc, chỉ giữ số lượng > 0.
     */
    public static function normalizeSubmitted(array $proposal, $raw): array
    {
        if (!is_array($raw)) {
            $raw = [];
        }

        $result = [];
        foreach ($proposal['lines'] as $line) {
            $detailId = (string)$line['detail']['maChiTietYeuCauXuat'];
            $validKeys = [];
            foreach ($line['rows'] as $row) {
                $validKeys[$row['allocKey']] = true;
            }

            $given = isset($raw[$detailId]) && is_array($raw[$detailId]) ? $raw[$detailId] : [];
            foreach ($given as $key => $value) {
                $key = (string)$key;
                $value = trim((string)$value);
                if ($value === '') {
                    continue;
                }
                if (!is_numeric($value) || (float)$value < 0) {
                    throw new \RuntimeException('Số lượng xuất của từng lô phải là số không âm.');
                }
                $qty = round((float)$value, 3);
                if ($qty <= 0) {
                    continue;
                }
                if (!isset($validKeys[$key])) {
                    throw new \RuntimeException('Lô/vị trí xuất không hợp lệ hoặc không còn đủ điều kiện.');
                }
                $result[$detailId][$key] = $qty;
            }
        }

        return $result;
    }

    /** Có khác đề xuất FEFO mặc định không? */
    public static function differsFromProposal(array $proposal, array $allocations): bool
    {
        $suggested = [];
        foreach ($proposal['lines'] as $line) {
            $detailId = (string)$line['detail']['maChiTietYeuCauXuat'];
            foreach ($line['rows'] as $row) {
                if (($row['suggestedUnit'] ?? 0) > 0.000001) {
                    $suggested[$detailId][$row['allocKey']] = round((float)$row['suggestedUnit'], 3);
                }
            }
        }

        $detailIds = array_unique(array_merge(array_keys($suggested), array_keys($allocations)));
        foreach ($detailIds as $detailId) {
            $a = $suggested[$detailId] ?? [];
            $b = $allocations[$detailId] ?? [];
            $keys = array_unique(array_merge(array_keys($a), array_keys($b)));
            foreach ($keys as $key) {
                if (abs(((float)($a[$key] ?? 0)) - ((float)($b[$key] ?? 0))) > 0.001) {
                    return true;
                }
            }
        }

        return false;
    }

    /**
     * Lập phiếu xuất kho và trừ tồn trong một transaction.
     * Trả về mã phiếu xuất.
     */
    public static function issue(
        string $requestId,
        array $rawAllocations,
        string $staffId,
        string $lyDoChonKhac = '',
        string $ghiChu = ''
    ): string {
        return static::transaction(function () use ($requestId, $rawAllocations, $staffId, $lyDoChonKhac, $ghiChu) {
            $request = PhieuYeuCauXuatKho::findForUpdate($requestId);
            if (!$request) {
                throw new \RuntimeException('Không tìm thấy yêu cầu xuất kho.');
            }
            if ($request['trangThai'] !== PhieuYeuCauXuatKho::STATUS_APPROVED) {
                throw new \RuntimeException('Chỉ lập phiếu xuất từ yêu cầu đã duyệt.');
            }
            if (empty($request['maKho'])) {
                throw new \RuntimeException('Yêu cầu chưa xác định kho, không thể lập phiếu xuất. Cần xác nhận kho trước.');
            }
            $requestKho = (string)$request['maKho'];
            $staffKho = self::warehouseOfStaff($staffId);
            if ($staffKho !== null && $staffKho !== $requestKho) {
                throw new \RuntimeException('Yêu cầu xuất kho không thuộc kho bạn phụ trách.');
            }

            $existing = static::one(
                'SELECT maPhieuXuat FROM PhieuXuatKho WHERE maYeuCauXuat = ? FOR UPDATE',
                [$requestId]
            );
            if ($existing) {
                throw new \RuntimeException('Yêu cầu này đã có phiếu xuất kho.');
            }

            $proposal = self::buildProposal($requestId, $requestKho);
            if (!$proposal['request'] || !$proposal['lines']) {
                throw new \RuntimeException('Yêu cầu không có dòng hàng hóa để xuất.');
            }

            $allocations = self::normalizeSubmitted($proposal, $rawAllocations);
            if (self::differsFromProposal($proposal, $allocations) && trim($lyDoChonKhac) === '') {
                throw new \RuntimeException('Bạn đã chọn khác đề xuất FEFO; vui lòng ghi lý do.');
            }

            $lockedRows = [];
            $detailUpdates = [];

            foreach ($proposal['lines'] as $line) {
                $detail = $line['detail'];
                $detailId = (string)$detail['maChiTietYeuCauXuat'];
                $coefficient = (float)$line['coefficient'];
                $requiredKg = (float)$line['requiredKg'];
                $given = $allocations[$detailId] ?? [];

                if (!$given) {
                    throw new \RuntimeException('Chưa chọn lô xuất cho hàng hóa ' . $detail['tenHangHoa'] . '.');
                }

                $sumKg = 0.0;
                foreach ($given as $key => $qtyUnit) {
                    $parts = explode('|', (string)$key, 2);
                    if (count($parts) !== 2) {
                        throw new \RuntimeException('Lô/vị trí xuất không hợp lệ.');
                    }
                    [$maLoHang, $maViTri] = $parts;

                    $ton = static::one(
                        'SELECT t.maLoHang, t.maViTri, t.soLuongTon, t.soLuongDaGiu, t.soLuongCachLy,
                                l.maHangHoa, l.ngayHetHan, l.trangThaiQC, l.trangThaiVongDoi,
                                kv.maKho
                         FROM TonKho t
                         JOIN LoHang l ON l.maLoHang = t.maLoHang
                         JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
                         JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
                         WHERE t.maLoHang = ? AND t.maViTri = ?
                         FOR UPDATE',
                        [$maLoHang, $maViTri]
                    );
                    if (!$ton) {
                        throw new \RuntimeException('Không tìm thấy tồn kho của lô/vị trí đã chọn.');
                    }
                    if ($ton['maHangHoa'] !== $detail['maHangHoa']) {
                        throw new \RuntimeException('Lô đã chọn không thuộc hàng hóa ' . $detail['tenHangHoa'] . '.');
                    }
                    if ($ton['ngayHetHan'] < date('Y-m-d')) {
                        throw new \RuntimeException('Lô ' . $maLoHang . ' đã hết hạn, không được xuất.');
                    }
                    if ($ton['trangThaiQC'] !== 'Đã đạt chuẩn') {
                        throw new \RuntimeException('Lô ' . $maLoHang . ' chưa đạt kiểm tra chất lượng.');
                    }
                    if (in_array($ton['trangThaiVongDoi'], ['Đang cách ly', 'Đã xuất hết', 'Đã thanh lý', 'Đã tiêu hủy'], true)) {
                        throw new \RuntimeException('Lô ' . $maLoHang . ' không còn ở trạng thái được phép xuất.');
                    }
                    if ($staffKho !== null && $ton['maKho'] !== $staffKho) {
                        throw new \RuntimeException('Lô/vị trí đã chọn không thuộc kho của bạn.');
                    }

                    $qtyKg = round((float)$qtyUnit * $coefficient, 6);
                    $availableKg = round((float)$ton['soLuongTon'] - (float)$ton['soLuongCachLy'], 6);
                    if ($qtyKg <= 0 || $qtyKg > $availableKg + 0.000001) {
                        throw new \RuntimeException('Số lượng xuất của lô ' . $maLoHang . ' vượt quá tồn khả dụng.');
                    }

                    $sumKg += $qtyKg;
                    $lockedRows[] = [
                        'maLoHang' => $maLoHang,
                        'maViTri'  => $maViTri,
                        'maKho'    => $ton['maKho'],
                        'qtyUnit'  => $qtyUnit,
                        'qtyKg'    => $qtyKg,
                        'before'   => (float)$ton['soLuongTon'],
                        'after'    => round((float)$ton['soLuongTon'] - $qtyKg, 6),
                        'detailId' => $detailId,
                        'donViTinh' => $detail['donViTinh'],
                        'coefficient' => $coefficient,
                    ];
                }

                if (abs($sumKg - $requiredKg) > 0.01) {
                    throw new \RuntimeException(
                        'Tổng số lượng xuất của hàng hóa ' . $detail['tenHangHoa'] . ' phải bằng số lượng yêu cầu.'
                    );
                }

                $detailUpdates[$detailId] = true;
            }

            if (!$lockedRows) {
                throw new \RuntimeException('Chưa có lô hàng nào được chọn để xuất.');
            }

            $khoSet = array_values(array_unique(array_column($lockedRows, 'maKho')));
            if ($staffKho !== null) {
                if ($khoSet !== [$staffKho]) {
                    throw new \RuntimeException('Các lô xuất phải thuộc cùng kho của bạn.');
                }
                $maKho = $staffKho;
            } else {
                if (count($khoSet) !== 1) {
                    throw new \RuntimeException('Các lô xuất phải thuộc cùng một kho.');
                }
                $maKho = $khoSet[0];
            }

            $maPhieuXuat = self::nextCode();

            $noteParts = [];
            if (trim($lyDoChonKhac) !== '') {
                $noteParts[] = 'Lý do chọn lô khác FEFO: ' . trim($lyDoChonKhac);
            }
            if (trim($ghiChu) !== '') {
                $noteParts[] = trim($ghiChu);
            }
            $note = $noteParts ? implode("\n", $noteParts) : null;
            if ($note !== null && mb_strlen($note) > 255) {
                $note = mb_substr($note, 0, 255);
            }

            static::exec(
                'INSERT INTO PhieuXuatKho
                    (maPhieuXuat, maYeuCauXuat, maKho, maNhanVienThuKho, ngayXuatKho, trangThai, ghiChu)
                 VALUES (?, ?, ?, ?, NOW(), ?, ?)',
                [$maPhieuXuat, $requestId, $maKho, $staffId, self::STATUS_DONE, $note]
            );

            foreach ($lockedRows as $row) {
                static::exec(
                    'INSERT INTO ChiTietPhieuXuatKho
                        (maPhieuXuat, maLoHang, maViTri, soLuongXuat, donViTinh, heSoQuyDoiApDung)
                     VALUES (?, ?, ?, ?, ?, ?)',
                    [
                        $maPhieuXuat,
                        $row['maLoHang'],
                        $row['maViTri'],
                        $row['qtyUnit'],
                        $row['donViTinh'],
                        $row['coefficient'],
                    ]
                );

                $affected = static::exec(
                    'UPDATE TonKho
                     SET soLuongTon = ?
                     WHERE maLoHang = ? AND maViTri = ? AND soLuongTon - soLuongCachLy >= ?',
                    [$row['after'], $row['maLoHang'], $row['maViTri'], $row['qtyKg']]
                );
                if ($affected !== 1) {
                    throw new \RuntimeException('Tồn kho của lô ' . $row['maLoHang'] . ' đã thay đổi, vui lòng thử lại.');
                }

                static::exec(
                    'INSERT INTO LichSuBienDongTonKho
                        (maBienDong, maLoHang, maViTri, loaiGiaoDich, soLuongBienDong,
                         soLuongTonTruoc, soLuongTonSau, maChungTuLienQuan, maNhanVienThucHien, ghiChu)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                    [
                        self::nextLedgerCode(),
                        $row['maLoHang'],
                        $row['maViTri'],
                        'Xuất kho',
                        -1 * $row['qtyKg'],
                        $row['before'],
                        $row['after'],
                        $maPhieuXuat,
                        $staffId,
                        'Xuất kho theo phiếu ' . $maPhieuXuat,
                    ]
                );
            }

            foreach (array_keys($detailUpdates) as $detailId) {
                static::exec(
                    'UPDATE ChiTietYeuCauXuatKho
                     SET soLuongDaGiu = 0, soLuongThucXuat = soLuongYeuCau
                     WHERE maChiTietYeuCauXuat = ?',
                    [$detailId]
                );
            }

            $affected = static::exec(
                'UPDATE PhieuYeuCauXuatKho
                 SET trangThai = ?
                 WHERE maYeuCauXuat = ? AND trangThai = ?',
                [PhieuYeuCauXuatKho::STATUS_EXPORTED, $requestId, PhieuYeuCauXuatKho::STATUS_APPROVED]
            );
            if ($affected !== 1) {
                throw new \RuntimeException('Không cập nhật được trạng thái yêu cầu xuất kho.');
            }

            return $maPhieuXuat;
        });
    }

    /** Sinh mã PXK + YYMMDD + 4 số thứ tự trong ngày. */
    /** Danh sách phiếu xuất đang chờ Ban giám đốc duyệt (lọc theo kho nếu có). */
    public static function pendingDrafts(?string $scopeKho = null, int $limit = 50): array
    {
        $sql = "SELECT p.maPhieuXuat, p.maYeuCauXuat, p.maKho, k.tenKho, p.maNhanVienThuKho,
                       n.hoTen AS tenNhanVienLap, p.ghiChu
                  FROM PhieuXuatKho p
                  JOIN Kho k ON k.maKho = p.maKho
                  JOIN NhanVien n ON n.maNhanVien = p.maNhanVienThuKho
                 WHERE p.trangThai = ?";
        $params = [self::STATUS_PENDING];
        if ($scopeKho !== null && $scopeKho !== '') {
            $sql .= ' AND p.maKho = ?';
            $params[] = $scopeKho;
        }
        $sql .= ' ORDER BY p.maPhieuXuat DESC LIMIT ' . max(1, min(200, $limit));
        return static::all($sql, $params);
    }

    /** Header phiếu xuất kèm tên kho/người lập/người duyệt. */
    public static function findDraft(string $maPhieuXuat): ?array
    {
        return static::one(
            "SELECT p.*, k.tenKho, n.hoTen AS tenNhanVienLap, n2.hoTen AS tenNhanVienDuyet,
                    y.loaiYeuCauXuat, y.lyDoXuat
               FROM PhieuXuatKho p
               JOIN Kho k ON k.maKho = p.maKho
               JOIN NhanVien n ON n.maNhanVien = p.maNhanVienThuKho
               LEFT JOIN NhanVien n2 ON n2.maNhanVien = p.maNhanVienDuyet
               JOIN PhieuYeuCauXuatKho y ON y.maYeuCauXuat = p.maYeuCauXuat
              WHERE p.maPhieuXuat = ?",
            [$maPhieuXuat]
        );
    }

    /** Chi tiết phiếu xuất kèm thông tin lô/hàng hóa để BGĐ xem trước khi duyệt. */
    public static function draftDetails(string $maPhieuXuat): array
    {
        return static::all(
            "SELECT ct.*, l.maHangHoa, l.ngayHetHan, l.trangThaiQC,
                    h.tenHangHoa, h.loaiHangHoa, h.donViTinhChuan,
                    v.tenViTri, kv.tenKhuVuc
               FROM ChiTietPhieuXuatKho ct
               JOIN LoHang l ON l.maLoHang = ct.maLoHang
               JOIN HangHoa h ON h.maHangHoa = l.maHangHoa
               JOIN ViTriLuuTru v ON v.maViTri = ct.maViTri
               JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
              WHERE ct.maPhieuXuat = ?
              ORDER BY ct.maChiTietPhieuXuat",
            [$maPhieuXuat]
        );
    }

    /**
     * Batch 3F — Ban giám đốc duyệt phiếu xuất "Chờ duyệt": trừ tồn, ghi sổ cái,
     * chuyển phiếu và yêu cầu sang "Đã xuất kho". Kiểm tra lại tồn khả dụng trong transaction.
     */
    public static function approveDraft(string $maPhieuXuat, string $staffId): void
    {
        static::transaction(function () use ($maPhieuXuat, $staffId) {
            $slip = static::one(
                'SELECT * FROM PhieuXuatKho WHERE maPhieuXuat = ? FOR UPDATE',
                [$maPhieuXuat]
            );
            if (!$slip) {
                throw new \RuntimeException('Không tìm thấy phiếu xuất kho ' . $maPhieuXuat . '.');
            }
            if ($slip['trangThai'] !== self::STATUS_PENDING) {
                throw new \RuntimeException('Chỉ duyệt được phiếu xuất đang ở trạng thái Chờ duyệt.');
            }
            if ((string)$slip['maNhanVienThuKho'] === $staffId) {
                throw new \RuntimeException('Bạn không được tự duyệt phiếu xuất do chính mình lập.');
            }

            $details = static::all(
                'SELECT ct.maChiTietPhieuXuat, ct.maLoHang, ct.maViTri, ct.soLuongXuat,
                        ct.heSoQuyDoiApDung, l.ngayHetHan, l.trangThaiQC, l.trangThaiVongDoi
                   FROM ChiTietPhieuXuatKho ct
                   JOIN LoHang l ON l.maLoHang = ct.maLoHang
                  WHERE ct.maPhieuXuat = ?
                  ORDER BY ct.maChiTietPhieuXuat',
                [$maPhieuXuat]
            );
            if (!$details) {
                throw new \RuntimeException('Phiếu xuất không có dòng chi tiết nào.');
            }

            foreach ($details as $d) {
                $ton = static::one(
                    'SELECT t.soLuongTon, t.soLuongCachLy, kv.maKho
                       FROM TonKho t
                       JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
                       JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
                      WHERE t.maLoHang = ? AND t.maViTri = ?
                      FOR UPDATE',
                    [$d['maLoHang'], $d['maViTri']]
                );
                if (!$ton) {
                    throw new \RuntimeException('Không tìm thấy tồn kho của lô ' . $d['maLoHang'] . ' tại vị trí đã chọn.');
                }
                if ((string)$ton['maKho'] !== (string)$slip['maKho']) {
                    throw new \RuntimeException('Lô ' . $d['maLoHang'] . ' không thuộc kho của phiếu xuất.');
                }
                if ((string)$d['ngayHetHan'] < date('Y-m-d')) {
                    throw new \RuntimeException('Lô ' . $d['maLoHang'] . ' đã hết hạn, không được xuất.');
                }
                if ((string)$d['trangThaiQC'] !== 'Đã đạt chuẩn') {
                    throw new \RuntimeException('Lô ' . $d['maLoHang'] . ' chưa đạt kiểm tra chất lượng.');
                }
                if (in_array((string)$d['trangThaiVongDoi'], ['Đang cách ly', 'Đã xuất hết', 'Đã thanh lý', 'Đã tiêu hủy'], true)) {
                    throw new \RuntimeException('Lô ' . $d['maLoHang'] . ' không còn ở trạng thái được phép xuất.');
                }

                $qtyKg = round((float)$d['soLuongXuat'] * (float)$d['heSoQuyDoiApDung'], 6);
                $avail = round((float)$ton['soLuongTon'] - (float)$ton['soLuongCachLy'], 6);
                if ($qtyKg <= 0 || $qtyKg > $avail + 0.000001) {
                    throw new \RuntimeException('Tồn khả dụng của lô ' . $d['maLoHang'] . ' không đủ (còn ' . $avail . ' kg).');
                }

                $after = round((float)$ton['soLuongTon'] - $qtyKg, 6);
                $affected = static::exec(
                    'UPDATE TonKho SET soLuongTon = ?, ngayCapNhatCuoi = NOW()
                      WHERE maLoHang = ? AND maViTri = ? AND soLuongTon - soLuongCachLy >= ?',
                    [$after, $d['maLoHang'], $d['maViTri'], $qtyKg]
                );
                if ($affected !== 1) {
                    throw new \RuntimeException('Tồn kho của lô ' . $d['maLoHang'] . ' đã thay đổi, vui lòng thử lại.');
                }

                static::exec(
                    'INSERT INTO LichSuBienDongTonKho
                        (maBienDong, maLoHang, maViTri, loaiGiaoDich, soLuongBienDong,
                         soLuongTonTruoc, soLuongTonSau, maChungTuLienQuan, maNhanVienThucHien, ghiChu)
                     VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
                    [
                        self::nextLedgerCode(), $d['maLoHang'], $d['maViTri'], 'Xuất kho',
                        -1 * $qtyKg, (float)$ton['soLuongTon'], $after, $maPhieuXuat, $staffId,
                        'Xuất kho theo phiếu ' . $maPhieuXuat . ' (duyệt bởi Ban giám đốc)',
                    ]
                );
            }

            $affected = static::exec(
                'UPDATE PhieuXuatKho
                    SET trangThai = ?, ngayXuatKho = NOW(), maNhanVienDuyet = ?, ngayDuyet = NOW()
                  WHERE maPhieuXuat = ? AND trangThai = ?',
                [self::STATUS_DONE, $staffId, $maPhieuXuat, self::STATUS_PENDING]
            );
            if ($affected !== 1) {
                throw new \RuntimeException('Phiếu xuất đã được xử lý bởi người khác, vui lòng tải lại trang.');
            }

            $affected = static::exec(
                'UPDATE PhieuYeuCauXuatKho SET trangThai = ? WHERE maYeuCauXuat = ? AND trangThai = ?',
                [PhieuYeuCauXuatKho::STATUS_EXPORTED, (string)$slip['maYeuCauXuat'], PhieuYeuCauXuatKho::STATUS_APPROVED]
            );
            if ($affected !== 1) {
                throw new \RuntimeException('Không cập nhật được trạng thái yêu cầu xuất kho.');
            }

            static::exec(
                'UPDATE ChiTietYeuCauXuatKho SET soLuongDaGiu = 0, soLuongThucXuat = soLuongYeuCau
                  WHERE maYeuCauXuat = ?',
                [(string)$slip['maYeuCauXuat']]
            );
        });
    }

    /** Ban giám đốc từ chối phiếu xuất đang chờ duyệt (không trừ tồn). */
    public static function rejectDraft(string $maPhieuXuat, string $staffId, string $reason): void
    {
        $reason = trim($reason);
        if ($reason === '') {
            throw new \RuntimeException('Vui lòng nhập lý do từ chối phiếu xuất.');
        }

        static::transaction(function () use ($maPhieuXuat, $staffId, $reason) {
            $slip = static::one(
                'SELECT * FROM PhieuXuatKho WHERE maPhieuXuat = ? FOR UPDATE',
                [$maPhieuXuat]
            );
            if (!$slip) {
                throw new \RuntimeException('Không tìm thấy phiếu xuất kho ' . $maPhieuXuat . '.');
            }
            if ($slip['trangThai'] !== self::STATUS_PENDING) {
                throw new \RuntimeException('Chỉ từ chối được phiếu xuất đang ở trạng thái Chờ duyệt.');
            }
            if ((string)$slip['maNhanVienThuKho'] === $staffId) {
                throw new \RuntimeException('Bạn không được tự xử lý phiếu xuất do chính mình lập.');
            }

            $note = trim(((string)($slip['ghiChu'] ?? '')) . "\nTừ chối: " . $reason);
            $affected = static::exec(
                'UPDATE PhieuXuatKho SET trangThai = ?, maNhanVienDuyet = ?, ngayDuyet = NOW(), ghiChu = ?
                  WHERE maPhieuXuat = ? AND trangThai = ?',
                [self::STATUS_CANCELLED, $staffId, mb_substr($note, 0, 255), $maPhieuXuat, self::STATUS_PENDING]
            );
            if ($affected !== 1) {
                throw new \RuntimeException('Phiếu xuất đã được xử lý bởi người khác, vui lòng tải lại trang.');
            }
        });
    }

    public static function nextCode(): string
    {
        $prefix = 'PXK' . date('ymd');
        $row = static::one(
            'SELECT MAX(maPhieuXuat) AS maxCode FROM PhieuXuatKho WHERE maPhieuXuat LIKE ?',
            [$prefix . '%']
        );
        $seq = 1;
        if (!empty($row['maxCode'])) {
            $seq = ((int)substr((string)$row['maxCode'], -4)) + 1;
        }
        if ($seq > 9999) {
            throw new \RuntimeException('Đã hết số thứ tự phiếu xuất trong ngày.');
        }
        return $prefix . str_pad((string)$seq, 4, '0', STR_PAD_LEFT);
    }

    /** Sinh mã biến động BDTK + YYMMDD + 6 số thứ tự trong ngày. */
    private static function nextLedgerCode(): string
    {
        $prefix = 'BDTK' . date('ymd');
        $row = static::one(
            'SELECT MAX(maBienDong) AS maxCode FROM LichSuBienDongTonKho WHERE maBienDong LIKE ?',
            [$prefix . '%']
        );
        $seq = 1;
        if (!empty($row['maxCode'])) {
            $seq = ((int)substr((string)$row['maxCode'], -6)) + 1;
        }
        if ($seq > 999999) {
            throw new \RuntimeException('Đã hết số thứ tự biến động tồn kho trong ngày.');
        }
        return $prefix . str_pad((string)$seq, 6, '0', STR_PAD_LEFT);
    }

    /** Các dòng tồn kho còn khả dụng của một hàng hóa, sắp theo FEFO. */
    private static function eligibleRows(string $maHangHoa, ?string $maKho = null): array
    {
        $sql =
            'SELECT t.maLoHang, t.maViTri, t.soLuongTon, t.soLuongDaGiu, t.soLuongCachLy,
                    (t.soLuongTon - t.soLuongCachLy) AS khaDungKg,
                    l.ngayHetHan, l.maHangHoa, l.trangThaiQC, l.trangThaiVongDoi,
                    v.tenViTri, kv.tenKhuVuc, kv.maKho, kv.loaiKhuVuc, k.tenKho
             FROM TonKho t
             JOIN LoHang l ON l.maLoHang = t.maLoHang
             JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
             JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
             JOIN Kho k ON k.maKho = kv.maKho
             WHERE l.maHangHoa = ?
               AND (t.soLuongTon - t.soLuongCachLy) > 0.000001
               AND l.ngayHetHan >= CURDATE()
               AND l.trangThaiQC = ?
               AND l.trangThaiVongDoi NOT IN (?, ?, ?, ?)';

        $params = [
            $maHangHoa,
            'Đã đạt chuẩn',
            'Đang cách ly',
            'Đã xuất hết',
            'Đã thanh lý',
            'Đã tiêu hủy',
        ];

        if ($maKho !== null && $maKho !== '') {
            $sql .= ' AND kv.maKho = ?';
            $params[] = $maKho;
        }

        $sql .= ' ORDER BY l.ngayHetHan ASC, l.maLoHang ASC, t.maViTri ASC';

        return static::all($sql, $params);
    }
}
