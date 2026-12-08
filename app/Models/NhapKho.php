<?php
namespace App\Models;

use Core\Model;
use DomainException;

/**
 * UC10 - Lập phiếu nhập kho CHÍNH THỨC cho một lô.
 * Quy trình đã chốt: tiếp nhận → kiểm tra chất lượng (đạt) → PHÂN BỔ lô vào vị trí lưu trữ (UC16, chưa đổi tồn)
 * → nhập kho chính thức: tồn kho tăng đúng tại các vị trí đã phân bổ, mỗi vị trí 1 bút toán sổ cái.
 */
class NhapKho extends Model
{
    private static function khoa(bool $khoa): string
    {
        return $khoa ? ' FOR UPDATE' : '';
    }

    private static function khoPhuTrach(string $maNhanVien, bool $khoa, ?string $maKhoDich = null): array
    {
        $nv = static::one('SELECT maNhanVien, hoTen, vaiTro, trangThai, maKho FROM NhanVien WHERE maNhanVien = ?' . static::khoa($khoa), [$maNhanVien]);
        if (!$nv || $nv['vaiTro'] !== 'Nhân viên kho' || $nv['trangThai'] !== 'Đang làm việc') {
            throw new DomainException('Bạn không có quyền lập phiếu nhập kho.');
        }
        $maKho = $maKhoDich ?? (string)($nv['maKho'] ?? '');
        if ($maKho === '') throw new DomainException('Không xác định được kho nhận của phiếu nhập.');
        $kho = static::one('SELECT * FROM Kho WHERE maKho = ?' . static::khoa($khoa), [$maKho]);
        if (!$kho || $kho['trangThai'] !== 'Đang hoạt động') {
            throw new DomainException('Kho phụ trách không thuộc phạm vi nhập kho hoặc không hoạt động.');
        }
        $kho['hoTenNhanVien'] = $nv['hoTen'];
        return $kho;
    }

    /** Chỉ các vị trí tiếp nhận tạm đang sử dụng, thuộc kho phân công. */
    public static function layDanhSachViTriUC10(string $maNhanVien): array
    {
        $kho = static::khoPhuTrach($maNhanVien, false);
        return static::all("SELECT vt.maViTri, vt.tenViTri, kv.tenKhuVuc, vt.sucChuaToiDa,
            vt.trangThai, COALESCE(t.tonKg, 0) AS soLuongDangChua,
            GREATEST(0, vt.sucChuaToiDa - COALESCE(t.tonKg, 0)) AS sucChuaConLai
            FROM ViTriLuuTru vt INNER JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc
            LEFT JOIN (SELECT maViTri, SUM(soLuongTon) AS tonKg FROM TonKho GROUP BY maViTri) t ON t.maViTri = vt.maViTri
            WHERE kv.maKho = ? AND kv.trangThai = 'Đang hoạt động' AND kv.loaiKhuVuc = 'Tiếp nhận tạm'
              AND vt.trangThai IN ('Đang để trống', 'Đang chứa hàng')
              AND vt.sucChuaToiDa > COALESCE(t.tonKg, 0)
            ORDER BY kv.maKhuVuc, vt.day, vt.ke, vt.tang, vt.o", [$kho['maKho']]);
    }

    private static function soHopLe($giaTri): bool
    {
        return (is_string($giaTri) || is_float($giaTri) || is_int($giaTri))
            && is_numeric($giaTri) && is_finite((float)$giaTri);
    }

    /** Kiểm tra đầu vào; không nhận kho, đơn vị, hệ số hoặc chứng từ từ POST. */
    private static function kiemTraDauVao(string $maLoHang, string $maNhanVien, $soLuongNhap, string $ghiChu): float
    {
        if (!preg_match('/^LO[0-9]{10}$/D', $maLoHang) || !preg_match('/^NV[0-9]{6}$/D', $maNhanVien)) {
            throw new DomainException('Thông tin lô hàng hoặc nhân viên không hợp lệ.');
        }
        if (!static::soHopLe($soLuongNhap) || (float)$soLuongNhap <= 0) throw new DomainException('Số lượng nhập không hợp lệ.');
        if (!mb_check_encoding($ghiChu, 'UTF-8') || mb_strlen($ghiChu, 'UTF-8') > 255 || strpos($ghiChu, "\0") !== false) {
            throw new DomainException('Ghi chú không hợp lệ hoặc vượt quá 255 ký tự.');
        }
        return (float)$soLuongNhap;
    }

    /** Đọc lại tất cả dữ liệu có ảnh hưởng đến việc nhập kho. Khi lưu, dùng khóa hàng. */
    private static function chuanBiUC10(string $maLoHang, string $maNhanVien, $soLuongNhap, string $ghiChu, bool $khoa): array
    {
        $ghiChu = trim($ghiChu);
        $soLuong = static::kiemTraDauVao($maLoHang, $maNhanVien, $soLuongNhap, $ghiChu);
        // Thứ tự khóa: lô -> nhân viên -> chứng từ/kho đích -> vị trí -> tồn kho.
        $lo = static::one('SELECT * FROM LoHang WHERE maLoHang = ?' . static::khoa($khoa), [$maLoHang]);
        if (!$lo) throw new DomainException('Lô hàng không tồn tại.');
        if ($lo['trangThaiVongDoi'] !== 'Đã tạo') throw new DomainException('Lô hàng đã được nhập kho hoặc không còn ở trạng thái chờ nhập kho.');
        if ($lo['trangThaiQC'] !== 'Đã đạt chuẩn') throw new DomainException('Lô hàng chưa được xác nhận đạt chất lượng.');
        $ptn = static::one('SELECT * FROM PhieuTiepNhan WHERE maPhieuTiepNhan = ?' . static::khoa($khoa), [$lo['maPhieuTiepNhan']]);
        if (!$ptn || in_array($ptn['trangThai'], ['Đã hủy','Đã từ chối tiếp nhận'], true)) throw new DomainException('Thiếu phiếu tiếp nhận hợp lệ.');
        $khoTiepNhan = static::one('SELECT kv.maKho FROM ViTriLuuTru vt JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc WHERE vt.maViTri = ?' . static::khoa($khoa), [$ptn['maViTriTam']]);
        if (!$khoTiepNhan) throw new DomainException('Không xác định được kho nhận của phiếu tiếp nhận.');
        $kho = static::khoPhuTrach($maNhanVien, $khoa, (string)$khoTiepNhan['maKho']);
        $hh = static::one('SELECT * FROM HangHoa WHERE maHangHoa = ?' . static::khoa($khoa), [$lo['maHangHoa']]);
        if (!$hh || !in_array($hh['loaiHangHoa'], ['Nguyên liệu', 'Thành phẩm', 'Bao bì', 'Bán thành phẩm', 'Phụ gia'], true)) {
            throw new DomainException('Loại hàng hóa của lô không hợp lệ để nhập kho.');
        }
        $daNhap = static::one("SELECT ct.maChiTietPhieuNhap FROM ChiTietPhieuNhapKho ct INNER JOIN PhieuNhapKho pn ON pn.maPhieuNhapKho = ct.maPhieuNhapKho WHERE ct.maLoHang = ? AND pn.trangThai <> 'Đã hủy' LIMIT 1" . static::khoa($khoa), [$maLoHang]);
        if ($daNhap) throw new DomainException('Lô hàng đã được lập phiếu nhập kho.');
        $banDau = (float)$lo['soLuongBanDau'];
        if (!is_finite($banDau) || $banDau <= 0 || $soLuong > $banDau) throw new DomainException('Số lượng nhập vượt quá số lượng được phép nhập.');
        if ($soLuong < $banDau && preg_match('/[\p{L}\p{N}]/u', $ghiChu) !== 1) throw new DomainException('Vui lòng ghi chú lý do nhập thiếu so với số lượng tiếp nhận.');
        $dvt = $hh['donViTinhChuan'];
        $heSo = $dvt === 'kg' ? 1.0 : (float)$hh['heSoQuyDoi'];
        $kg = $soLuong * $heSo;
        if (!in_array($dvt, ['kg','bao','thùng'], true) || !is_finite($heSo) || $heSo <= 0 || !is_finite($kg) || $kg <= 0) throw new DomainException('Đơn vị tính hoặc hệ số quy đổi không hợp lệ.');
        $bb = static::all("SELECT maBienBan, maNhanVienDuyet, ngayXacNhan FROM BienBanKiemDinhChatLuong WHERE maLoHang = ? AND trangThai = 'Đã duyệt' AND ketLuan = 'Đạt' AND maNhanVienDuyet IS NOT NULL AND ngayXacNhan IS NOT NULL" . static::khoa($khoa), [$maLoHang]);
        if (count($bb) !== 1) throw new DomainException('Cần đúng một biên bản kiểm định đã được xác nhận đạt.');
        // Tự động tìm yêu cầu nhập theo nguồn và mặt hàng; không chọn ngẫu nhiên.
        $yc = static::all("SELECT yc.maYeuCauNhap, yc.trangThai, ct.maChiTietYeuCauNhap, ct.soLuongYeuCau, ct.donViTinh
            FROM PhieuYeuCauNhapKho yc INNER JOIN ChiTietYeuCauNhapKho ct ON ct.maYeuCauNhap = yc.maYeuCauNhap
            WHERE ct.maHangHoa = ? AND yc.trangThai IN ('Chờ xử lý','Đang nhập kho')
            AND ((yc.nguonNhap = 'Nhà cung cấp' AND yc.maPhieuGiao = ?) OR (yc.nguonNhap = 'Xưởng sản xuất' AND yc.maXuong = ?))
            ORDER BY yc.maYeuCauNhap" . static::khoa($khoa), [$lo['maHangHoa'], $ptn['maPhieuGiao'], $ptn['maXuong']]);
        if (count($yc) !== 1) throw new DomainException(count($yc) === 0 ? 'Không tìm thấy phiếu yêu cầu nhập kho hợp lệ.' : 'Có nhiều phiếu yêu cầu nhập phù hợp. Cần đối chiếu chứng từ trước khi nhập kho.');
        // Lô chưa nhập không được có tồn dương ở bất kỳ vị trí nào.
        if (static::one('SELECT maTonKho FROM TonKho WHERE maLoHang = ? AND soLuongTon > 0 LIMIT 1' . static::khoa($khoa), [$maLoHang])) throw new DomainException('Lô hàng đã có tồn kho. Cần kiểm tra dữ liệu trước khi nhập.');
        // BẮT BUỘC đã phân bổ vị trí (UC16) với tổng đúng bằng số lượng nhập (kg).
        $pb = static::all('SELECT lk.maLuuKho, lk.maViTri, lk.soLuongPhanBo FROM LuuKho lk WHERE lk.maLoHang = ? AND lk.maPhieuNhapKho IS NULL ORDER BY lk.maLuuKho' . static::khoa($khoa), [$maLoHang]);
        $tongPb = 0.0;
        foreach ($pb as $x) $tongPb += (float)$x['soLuongPhanBo'];
        if (!$pb) throw new DomainException('Lô hàng chưa được phân bổ vào vị trí lưu trữ. Hãy phân bổ tại mục "Gán lô hàng" trước, rồi quay lại nhập kho chính thức.');
        if (abs($tongPb - $kg) > 0.0005) throw new DomainException('Số lượng đã phân bổ vị trí (' . rtrim(rtrim(number_format($tongPb, 3, '.', ''), '0'), '.') . ' kg) phải bằng số lượng nhập (' . rtrim(rtrim(number_format($kg, 3, '.', ''), '0'), '.') . ' kg). Hãy phân bổ thêm/hủy bớt tại mục "Gán lô hàng".');
        // Kiểm tra lại từng vị trí: thuộc kho, còn hoạt động, đủ sức chứa (tồn thực tế + phân bổ chờ nhập của lô khác).
        $phanBo = [];
        foreach ($pb as $x) {
            $vt = static::one("SELECT vt.maViTri, vt.tenViTri, vt.sucChuaToiDa, vt.trangThai, kv.maKho, kv.trangThai AS trangThaiKhuVuc FROM ViTriLuuTru vt JOIN KhuVuc kv ON kv.maKhuVuc = vt.maKhuVuc WHERE vt.maViTri = ?" . static::khoa($khoa), [$x['maViTri']]);
            // Vị trí có thể đã đầy vì chính phần phân bổ đang chờ nhập; tổng sức chứa được kiểm tra ngay dưới.
            if (!$vt || $vt['maKho'] !== $kho['maKho'] || $vt['trangThaiKhuVuc'] !== 'Đang hoạt động' || !in_array($vt['trangThai'], ['Đang để trống','Đang chứa hàng','Đã lấp đầy'], true)) throw new DomainException('Vị trí ' . $x['maViTri'] . ' không còn sử dụng được trong kho bạn phụ trách. Hãy phân bổ lại.');
            $ton = (float)(static::one('SELECT IFNULL(SUM(soLuongTon),0) AS s FROM TonKho WHERE maViTri = ?', [$x['maViTri']])['s'] ?? 0);
            $khac = (float)(static::one('SELECT IFNULL(SUM(soLuongPhanBo),0) AS s FROM LuuKho WHERE maViTri = ? AND maPhieuNhapKho IS NULL AND maLoHang <> ?', [$x['maViTri'], $maLoHang])['s'] ?? 0);
            if ($ton + $khac + (float)$x['soLuongPhanBo'] > (float)$vt['sucChuaToiDa'] + 0.000001) throw new DomainException('Vị trí ' . $x['maViTri'] . ' không đủ sức chứa. Hãy phân bổ lại.');
            $phanBo[] = ['maLuuKho'=>(int)$x['maLuuKho'],'maViTri'=>$x['maViTri'],'tenViTri'=>$vt['tenViTri'],'soLuongKg'=>(float)$x['soLuongPhanBo'],'sucChuaToiDa'=>(float)$vt['sucChuaToiDa'],'tonHienTai'=>$ton];
        }
        return ['maLoHang'=>$maLoHang,'maNhanVien'=>$maNhanVien,'maKho'=>$kho['maKho'],'tenKho'=>$kho['tenKho'],
            'hoTenNhanVien'=>$kho['hoTenNhanVien'],'phanBo'=>$phanBo,'tenLoHang'=>$hh['tenHangHoa'],
            'soLuongTiepNhan'=>$banDau,'soLuongNhap'=>$soLuong,'donViTinh'=>$dvt,'heSoQuyDoiApDung'=>$heSo,'soLuongChuanKg'=>$kg,
            'maPhieuTiepNhan'=>$ptn['maPhieuTiepNhan'],'maPhieuGiao'=>$ptn['maPhieuGiao'],'maXuong'=>$ptn['maXuong'],
            'maBienBan'=>$bb[0]['maBienBan'],'maYeuCauNhap'=>$yc[0]['maYeuCauNhap'],'ghiChu'=>$ghiChu];
    }

    /** Bản xem trước chỉ đọc; Controller lưu dữ liệu xác nhận vào session. */
    public static function kiemTraNhapKhoUC10(string $maLoHang, string $maNhanVien, $soLuongNhap, string $ghiChu = ''): array
    {
        return static::chuanBiUC10($maLoHang,$maNhanVien,$soLuongNhap,$ghiChu,false);
    }

    private static function taoMaPhieuNhapKho(): string
    {
        return MaChungTu::next('PhieuNhapKho');
    }

    private static function taoMaBienDong(): string
    {
        return MaChungTu::next('LichSuBienDongTonKho');
    }

    /** Gọi sau xác nhận. $duLieuDaXacNhan phải lấy từ session phía máy chủ. */
    public static function lapPhieuNhapKhoUC10(string $maLoHang, string $maNhanVien, $soLuongNhap, string $ghiChu, array $duLieuDaXacNhan): array
    {
        return static::transaction(function () use ($maLoHang,$maNhanVien,$soLuongNhap,$ghiChu,$duLieuDaXacNhan) {
            $d = static::chuanBiUC10($maLoHang,$maNhanVien,$soLuongNhap,$ghiChu,true);
            // Chứng từ, lượng, kho và phân bổ vị trí không được đổi so với lúc người dùng xác nhận.
            foreach (['maLoHang','maNhanVien','maKho','maPhieuTiepNhan','maPhieuGiao','maXuong','maBienBan','maYeuCauNhap','soLuongTiepNhan','soLuongNhap','donViTinh','heSoQuyDoiApDung','soLuongChuanKg','ghiChu'] as $key) {
                if (!array_key_exists($key,$duLieuDaXacNhan) || $duLieuDaXacNhan[$key] !== $d[$key]) throw new DomainException('Thông tin nhập kho đã thay đổi. Vui lòng kiểm tra và xác nhận lại.');
            }
            $dau = array_map(fn($p) => $p['maLuuKho'] . ':' . $p['maViTri'] . ':' . round($p['soLuongKg'], 6), $d['phanBo']);
            $dauCu = array_map(fn($p) => $p['maLuuKho'] . ':' . $p['maViTri'] . ':' . round($p['soLuongKg'], 6), (array)($duLieuDaXacNhan['phanBo'] ?? []));
            if ($dau !== $dauCu) throw new DomainException('Phân bổ vị trí đã thay đổi. Vui lòng kiểm tra và xác nhận lại.');
            $ma = static::taoMaPhieuNhapKho();
            $kgTong = $d['soLuongChuanKg'];
            $note = $d['ghiChu'] === '' ? null : $d['ghiChu'];
            static::exec("INSERT INTO PhieuNhapKho (maPhieuNhapKho,maYeuCauNhap,maKho,maNhanVienThuKho,ngayNhapKho,trangThai,ghiChu) VALUES (?,?,?,?,NOW(),'Đã nhập kho',?)", [$ma,$d['maYeuCauNhap'],$d['maKho'],$maNhanVien,$note]);
            $soDong = count($d['phanBo']);
            $daNhapDvt = 0.0;
            foreach ($d['phanBo'] as $i => $p) {
                $kg = $p['soLuongKg'];
                // Dòng cuối lấy phần còn lại để tổng số lượng chi tiết khớp đúng số lượng nhập (tránh sai số làm tròn).
                $sl = ($i === $soDong - 1) ? round($d['soLuongNhap'] - $daNhapDvt, 6) : round($kg / $d['heSoQuyDoiApDung'], 6);
                $daNhapDvt += $sl;
                static::exec('INSERT INTO ChiTietPhieuNhapKho (maPhieuNhapKho,maLoHang,maViTri,soLuongNhap,donViTinh,heSoQuyDoiApDung) VALUES (?,?,?,?,?,?)', [$ma,$maLoHang,$p['maViTri'],$sl,$d['donViTinh'],$d['heSoQuyDoiApDung']]);
                // soLuongChuanKg là GENERATED, không INSERT trực tiếp.
                $tk = static::one('SELECT maTonKho, soLuongTon FROM TonKho WHERE maLoHang = ? AND maViTri = ? FOR UPDATE', [$maLoHang,$p['maViTri']]);
                $truoc = (float)($tk['soLuongTon'] ?? 0);
                $sau = round($truoc + $kg, 6);
                if ($tk === null) {
                    static::exec('INSERT INTO TonKho (maLoHang,maViTri,soLuongTon,soLuongDaGiu) VALUES (?,?,?,0)', [$maLoHang,$p['maViTri'],$sau]);
                } else {
                    static::exec('UPDATE TonKho SET soLuongTon = ?, ngayCapNhatCuoi = NOW() WHERE maTonKho = ?', [$sau,$tk['maTonKho']]);
                }
                $bd = static::taoMaBienDong();
                static::exec("INSERT INTO LichSuBienDongTonKho (maBienDong,maLoHang,maViTri,loaiGiaoDich,soLuongBienDong,soLuongTonTruoc,soLuongTonSau,maChungTuLienQuan,maNhanVienThucHien,thoiGianPhatSinh,ghiChu) VALUES (?,?,?,'Nhập kho',?,?,?,?,?,NOW(),?)", [$bd,$maLoHang,$p['maViTri'],$kg,$truoc,$sau,$ma,$maNhanVien,$note]);
                // Gắn dòng phân bổ với phiếu nhập: từ đây phần chiếm chỗ do TonKho đảm nhiệm.
                static::exec('UPDATE LuuKho SET maPhieuNhapKho = ? WHERE maLuuKho = ? AND maPhieuNhapKho IS NULL', [$ma,$p['maLuuKho']]);
                ViTriLuuTru::refreshStatus($p['maViTri']);
            }
            if (static::exec("UPDATE LoHang SET trangThaiVongDoi = 'Đang lưu kho' WHERE maLoHang = ? AND trangThaiVongDoi = 'Đã tạo' AND trangThaiQC = 'Đã đạt chuẩn'", [$maLoHang]) !== 1) throw new DomainException('Lô hàng không còn đủ điều kiện nhập kho.');
            // Yêu cầu kết thúc sau khi mọi mặt hàng đã có phiếu nhập hoàn tất.
            static::exec("UPDATE PhieuYeuCauNhapKho y SET y.trangThai = CASE
                WHEN NOT EXISTS (
                    SELECT 1 FROM ChiTietYeuCauNhapKho yc
                    WHERE yc.maYeuCauNhap = y.maYeuCauNhap AND NOT EXISTS (
                        SELECT 1 FROM ChiTietPhieuNhapKho c
                        JOIN PhieuNhapKho pn ON pn.maPhieuNhapKho = c.maPhieuNhapKho AND pn.trangThai = 'Đã nhập kho'
                        JOIN LoHang l ON l.maLoHang = c.maLoHang AND l.maHangHoa = yc.maHangHoa
                        JOIN PhieuTiepNhan ptn ON ptn.maPhieuTiepNhan = l.maPhieuTiepNhan AND ptn.maXuong = y.maXuong
                        WHERE pn.maYeuCauNhap = y.maYeuCauNhap
                    )
                ) THEN 'Đã hoàn tất' ELSE 'Đang nhập kho' END
                WHERE y.maYeuCauNhap = ?", [$d['maYeuCauNhap']]);
            $phieu = static::one('SELECT ngayNhapKho FROM PhieuNhapKho WHERE maPhieuNhapKho = ?', [$ma]);
            return array_merge($d,['thanhCong'=>true,'maPhieuNhapKho'=>$ma,'ngayNhapKho'=>$phieu['ngayNhapKho'],'soLuongTonSau'=>$kgTong,'trangThaiLo'=>'Đã nhập kho','trangThaiVongDoi'=>'Đang lưu kho','thongBao'=>'Lập phiếu nhập kho thành công']);
        });
    }
    // =================================================
    // UC11 - TRA CỨU LỊCH SỬ NHẬP KHO (chỉ đọc)
    // =================================================

    /** Kho được phân công của quản lý; kể cả kho đã ngừng hoạt động vẫn xem được lịch sử. */
    public static function layKhoPhuTrachUC11(string $maNhanVien): ?array
    {
        return static::one("SELECT k.maKho, k.tenKho, k.loaiKho, k.trangThai
            FROM NhanVien nv INNER JOIN Kho k ON k.maKho = nv.maKho
            WHERE nv.maNhanVien = ? AND nv.vaiTro = 'Quản lý kho'
              AND nv.trangThai = 'Đang làm việc'", [$maNhanVien]);
    }

    /** Điều kiện dùng chung, không cho phép mở rộng sang kho khác. */
    private static function phamViUC11(): string
    {
        return "pn.trangThai = 'Đã nhập kho' AND pn.ngayNhapKho IS NOT NULL
            AND EXISTS (SELECT 1 FROM NhanVien nv
                WHERE nv.maNhanVien = ? AND nv.vaiTro = 'Quản lý kho'
                  AND nv.trangThai = 'Đang làm việc' AND nv.maKho = pn.maKho)";
    }

    private static function ngayHopLeUC11(string $ngay): bool
    {
        if (!preg_match('/^[0-9]{4}-[0-9]{2}-[0-9]{2}$/D', $ngay)) return false;
        $d = \DateTime::createFromFormat('!Y-m-d', $ngay);
        return $d !== false && $d->format('Y-m-d') === $ngay
            && $ngay >= '1000-01-01' && $ngay <= '9999-12-31';
    }

    private static function boLocUC11(string $maNhanVien, string $maPhieuNhapKho,
        string $tuNgay, string $denNgay): array
    {
        if (($maPhieuNhapKho !== '' && !preg_match('/^PNK[0-9]{10}$/D', $maPhieuNhapKho))
            || ($tuNgay !== '' && !static::ngayHopLeUC11($tuNgay))
            || ($denNgay !== '' && !static::ngayHopLeUC11($denNgay))) {
            throw new DomainException('Thông tin lọc không hợp lệ');
        }
        if ($tuNgay !== '' && $denNgay !== '' && $tuNgay > $denNgay) {
            throw new DomainException('Ngày bắt đầu không được lớn hơn ngày kết thúc');
        }
        $sql = static::phamViUC11();
        $params = [$maNhanVien];
        if ($maPhieuNhapKho !== '') {
            $sql .= ' AND pn.maPhieuNhapKho = ?';
            $params[] = $maPhieuNhapKho;
        }
        if ($tuNgay !== '') {
            $sql .= ' AND pn.ngayNhapKho >= ?';
            $params[] = $tuNgay . ' 00:00:00';
        }
        if ($denNgay !== '') {
            // DATETIME của schema hiện tại có độ chính xác đến giây.
            $sql .= ' AND pn.ngayNhapKho <= ?';
            $params[] = $denNgay . ' 23:59:59';
        }
        return [$sql, $params];
    }

    public static function demPhieuNhapKhoUC11(string $maNhanVien,
        string $maPhieuNhapKho = '', string $tuNgay = '', string $denNgay = ''): int
    {
        [$where, $params] = static::boLocUC11($maNhanVien, $maPhieuNhapKho, $tuNgay, $denNgay);
        $row = static::one('SELECT COUNT(*) AS tongSo FROM PhieuNhapKho pn WHERE ' . $where, $params);
        return (int)($row['tongSo'] ?? 0);
    }

    /** Một dòng cho mỗi phiếu, không JOIN chi tiết gây trùng phiếu khi phân trang. */
    public static function traCuuLichSuNhapKhoUC11(string $maNhanVien,
        string $maPhieuNhapKho = '', string $tuNgay = '', string $denNgay = '',
        int $trang = 1, int $soLuongMoiTrang = 10): array
    {
        [$where, $params] = static::boLocUC11($maNhanVien, $maPhieuNhapKho, $tuNgay, $denNgay);
        $soLuongMoiTrang = max(1, min(100, $soLuongMoiTrang));
        $trang = max(1, min($trang, intdiv(PHP_INT_MAX, $soLuongMoiTrang)));
        $offset = ($trang - 1) * $soLuongMoiTrang;
        return static::all("SELECT pn.maPhieuNhapKho, pn.ngayNhapKho,
                DATE(pn.ngayNhapKho) AS ngayLapPhieu, TIME(pn.ngayNhapKho) AS thoiGianLap,
                pn.maKho, pn.trangThai, nvLap.hoTen AS tenNhanVienLap
            FROM PhieuNhapKho pn
            LEFT JOIN NhanVien nvLap ON nvLap.maNhanVien = pn.maNhanVienThuKho
            WHERE " . $where .
            ' ORDER BY pn.ngayNhapKho DESC, pn.maPhieuNhapKho DESC LIMIT ' . $soLuongMoiTrang . ' OFFSET ' . $offset, $params);
    }

    /** Chi tiết phiếu chỉ được truy xuất nếu quản lý có quyền đối với chính kho của phiếu. */
    public static function chiTietPhieuNhapKhoUC11(string $maPhieuNhapKho, string $maNhanVien): ?array
    {
        if (!preg_match('/^PNK[0-9]{10}$/D', $maPhieuNhapKho)) {
            throw new DomainException('Thông tin lọc không hợp lệ');
        }
        $phieu = static::one("SELECT pn.maPhieuNhapKho, pn.maYeuCauNhap, pn.maKho,
                k.tenKho, pn.maNhanVienThuKho, nv.hoTen AS tenNhanVienLap,
                pn.ngayNhapKho, DATE(pn.ngayNhapKho) AS ngayLapPhieu,
                TIME(pn.ngayNhapKho) AS thoiGianLap, pn.trangThai, pn.ghiChu
            FROM PhieuNhapKho pn INNER JOIN Kho k ON k.maKho = pn.maKho
            INNER JOIN NhanVien nv ON nv.maNhanVien = pn.maNhanVienThuKho
            WHERE " . static::phamViUC11() . ' AND pn.maPhieuNhapKho = ?', [$maNhanVien, $maPhieuNhapKho]);
        if ($phieu === null) return null;

        // Dùng dữ liệu trên chứng từ lịch sử, không dùng tồn kho hiện tại để tính số đã nhập.
        $chiTiet = static::all("SELECT ct.maChiTietPhieuNhap, ct.maLoHang,
                hh.maHangHoa, hh.tenHangHoa, ct.maViTri, vt.tenViTri,
                ct.soLuongNhap, ct.donViTinh, ct.heSoQuyDoiApDung, ct.soLuongChuanKg
            FROM ChiTietPhieuNhapKho ct
            INNER JOIN PhieuNhapKho pn ON pn.maPhieuNhapKho = ct.maPhieuNhapKho
            INNER JOIN LoHang lh ON lh.maLoHang = ct.maLoHang
            INNER JOIN HangHoa hh ON hh.maHangHoa = lh.maHangHoa
            INNER JOIN ViTriLuuTru vt ON vt.maViTri = ct.maViTri
            WHERE " . static::phamViUC11() . ' AND pn.maPhieuNhapKho = ? ORDER BY ct.maChiTietPhieuNhap', [$maNhanVien, $maPhieuNhapKho]);

        // Kiểm tra lại phạm vi nếu phân công hoặc trạng thái thay đổi giữa hai truy vấn.
        if (!static::one('SELECT pn.maPhieuNhapKho FROM PhieuNhapKho pn WHERE ' . static::phamViUC11()
            . ' AND pn.maPhieuNhapKho = ?', [$maNhanVien, $maPhieuNhapKho])) return null;
        $theoDonVi = [];
        $tongKg = 0.0;
        foreach ($chiTiet as $dong) {
            $dvt = $dong['donViTinh'];
            $theoDonVi[$dvt] = ($theoDonVi[$dvt] ?? 0.0) + (float)$dong['soLuongNhap'];
            $tongKg += (float)$dong['soLuongChuanKg'];
        }
        // Nếu khác đơn vị, hiển thị tổng chuẩn kg; vẫn giữ nguyên từng dòng chi tiết.
        $phieu['soLuongThucNhap'] = count($theoDonVi) === 1 ? reset($theoDonVi) : ($chiTiet ? $tongKg : null);
        $phieu['donViTinh'] = count($theoDonVi) === 1 ? array_key_first($theoDonVi) : ($chiTiet ? 'kg' : null);
        $phieu['tongSoLuongChuanKg'] = $chiTiet ? $tongKg : null;
        $phieu['soLuongTheoDonVi'] = $theoDonVi;
        $phieu['chiTiet'] = $chiTiet;
        return $phieu;
    }
}
