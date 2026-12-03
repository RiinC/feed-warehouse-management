<?php
namespace App\Models;

use Core\Model;

/**
 * Số liệu tổng hợp cho trang KPI và báo cáo hạn sử dụng/FEFO (G-04).
 * Mọi truy vấn nhận $scope (null = toàn hệ thống; 'K...' = một kho) — áp phạm vi kho ngay trong SQL.
 */
class ThongKe extends Model
{
    /** KPI có dữ liệu thực tế trong CSDL. */
    public static function kpi(?string $scope, int $canhBaoNgay = 30): array
    {
        $p = [];
        $w = $scope === null ? '' : ' AND kv.maKho = ?';
        if ($scope !== null) {
            $p[] = $scope;
        }
        $hang = static::one(
            "SELECT COUNT(DISTINCT h.maHangHoa) AS soMaHang, COUNT(DISTINCT t.maLoHang) AS soLo
             FROM TonKho t
             JOIN LoHang l ON l.maLoHang = t.maLoHang
             JOIN HangHoa h ON h.maHangHoa = l.maHangHoa
             JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
             JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
             WHERE t.soLuongTon > 0" . $w,
            $p
        );

        $p2 = [];
        $w2 = $scope === null ? '' : ' AND kv.maKho = ?';
        if ($scope !== null) {
            $p2[] = $scope;
        }
        $ton = static::one(
            "SELECT IFNULL(SUM(t.soLuongTon), 0) AS tongTon, IFNULL(SUM(t.soLuongCachLy), 0) AS tongCachLy
             FROM TonKho t
             JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
             JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
             WHERE 1 = 1" . $w2,
            $p2
        );

        $p3 = [];
        $w3 = $scope === null ? '' : ' AND kv.maKho = ?';
        if ($scope !== null) {
            $p3[] = $scope;
        }
        $p3[] = $canhBaoNgay;
        $han = static::one(
            "SELECT SUM(CASE WHEN l.ngayHetHan < CURDATE() THEN 1 ELSE 0 END) AS loHetHan,
                    SUM(CASE WHEN l.ngayHetHan >= CURDATE()
                              AND l.ngayHetHan <= DATE_ADD(CURDATE(), INTERVAL ? DAY) THEN 1 ELSE 0 END) AS loSapHetHan
             FROM TonKho t
             JOIN LoHang l ON l.maLoHang = t.maLoHang
             JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
             JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
             WHERE t.soLuongTon > 0" . $w3,
            $p3
        );

        $p4 = [];
        $w4 = $scope === null ? '' : ' AND maKhoNhan = ?';
        if ($scope !== null) {
            $p4[] = $scope;
        }
        $nhap = static::one(
            "SELECT COUNT(*) AS c FROM PhieuYeuCauNhapKho
             WHERE trangThai = 'Chờ xử lý' AND nguonNhap = 'Xưởng sản xuất'" . $w4,
            $p4
        );

        $p5 = [];
        $w5 = $scope === null ? '' : ' AND maKho = ?';
        if ($scope !== null) {
            $p5[] = $scope;
        }
        $xuat = static::one(
            "SELECT COUNT(*) AS c FROM PhieuYeuCauXuatKho WHERE trangThai = 'Chờ duyệt'" . $w5,
            $p5
        );

        return [
            'soMaHang'    => (int)($hang['soMaHang'] ?? 0),
            'soLoConTon'  => (int)($hang['soLo'] ?? 0),
            'tongTon'     => (float)($ton['tongTon'] ?? 0),
            'tongCachLy'  => (float)($ton['tongCachLy'] ?? 0),
            'loSapHetHan' => (int)($han['loSapHetHan'] ?? 0),
            'loHetHan'    => (int)($han['loHetHan'] ?? 0),
            'ycNhapCho'   => (int)($nhap['c'] ?? 0),
            'ycXuatCho'   => (int)($xuat['c'] ?? 0),
        ];
    }

    /**
     * Báo cáo hạn sử dụng / FEFO: mỗi dòng tồn còn hàng, kèm HSD + phân loại, sắp theo HSD tăng dần.
     * Lô không có HSD → phân loại "khong-hsd" và xếp cuối.
     */
    public static function expiryFefo(array $f, ?string $scope, int $canhBaoNgay = 30): array
    {
        $where = ['t.soLuongTon > 0'];
        $params = [];

        if ($scope !== null) {
            $where[] = 'kv.maKho = ?';
            $params[] = $scope;
        }
        $maKho = trim((string)($f['maKho'] ?? ''));
        if ($maKho !== '' && $scope === null) {
            $where[] = 'kv.maKho = ?';
            $params[] = $maKho;
        }
        $nhom = trim((string)($f['loaiHangHoa'] ?? ''));
        if ($nhom !== '' && in_array($nhom, HangHoa::LOAI, true)) {
            $where[] = 'h.loaiHangHoa = ?';
            $params[] = $nhom;
        }

        $rows = static::all(
            "SELECT h.maHangHoa, h.tenHangHoa, h.loaiHangHoa, l.maLoHang, l.ngayHetHan,
                    k.maKho, k.tenKho, v.maViTri, v.tenViTri, kv.tenKhuVuc,
                    t.soLuongTon, t.soLuongCachLy, (t.soLuongTon - t.soLuongCachLy) AS khaDung,
                    CASE WHEN l.ngayHetHan IS NULL THEN NULL
                         ELSE DATEDIFF(l.ngayHetHan, CURDATE()) END AS soNgayConLai
             FROM TonKho t
             JOIN LoHang l ON l.maLoHang = t.maLoHang
             JOIN HangHoa h ON h.maHangHoa = l.maHangHoa
             JOIN ViTriLuuTru v ON v.maViTri = t.maViTri
             JOIN KhuVuc kv ON kv.maKhuVuc = v.maKhuVuc
             JOIN Kho k ON k.maKho = kv.maKho
             WHERE " . implode(' AND ', $where) . "
             ORDER BY (l.ngayHetHan IS NULL) ASC, l.ngayHetHan ASC, h.tenHangHoa ASC, v.maViTri ASC",
            $params
        );

        $filter = trim((string)($f['trangThaiHan'] ?? ''));
        $out = [];
        $thongKe = ['binh-thuong' => 0, 'sap-het-han' => 0, 'het-han' => 0, 'khong-hsd' => 0];

        foreach ($rows as $r) {
            $ngay = $r['soNgayConLai'];
            if ($ngay === null) {
                $trangThai = 'khong-hsd';
            } elseif ((int)$ngay < 0) {
                $trangThai = 'het-han';
            } elseif ((int)$ngay <= $canhBaoNgay) {
                $trangThai = 'sap-het-han';
            } else {
                $trangThai = 'binh-thuong';
            }
            $thongKe[$trangThai]++;
            $r['trangThaiHan'] = $trangThai;
            if ($filter !== '' && $filter !== $trangThai) {
                continue;
            }
            $out[] = $r;
        }

        return ['rows' => $out, 'thongKe' => $thongKe, 'tongDong' => count($rows)];
    }

    /** Nhãn trạng thái hạn dùng cho view. */
    public static function hanLabels(): array
    {
        return [
            'binh-thuong'  => 'Bình thường',
            'sap-het-han'  => 'Sắp hết hạn',
            'het-han'      => 'Đã hết hạn',
            'khong-hsd'    => 'Không có HSD',
        ];
    }
}
