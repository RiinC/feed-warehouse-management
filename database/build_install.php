<?php
/**
 * Sinh tự động các file cài đặt từ NGUỒN CHUẨN — không sửa tay các file đầu ra.
 *
 *   php database/build_install.php           # ghi lại 2 file đầu ra
 *   php database/build_install.php --check   # chỉ kiểm tra đầu ra có khớp nguồn không (exit 1 nếu lệch)
 *
 * Nguồn:  schema.sql -> seed_data.sql -> thong-bao.sql -> migrations/2026*.sql (theo thứ tự tên file)
 * Đầu ra: migrations/00_TAT_CA_MIGRATIONS.sql   (chỉ phần migration, dùng khi nâng cấp CSDL cũ)
 *         FEEDWARE_V0.0_INSTALL.sql             (cài mới: chỉ cần import file này)
 */
const FW_VERSION = '0.0';

$dir = __DIR__;
$read = static function (string $path): string {
    $s = file_get_contents($path);
    if ($s === false) {
        fwrite(STDERR, "Không đọc được: $path\n");
        exit(2);
    }
    // bỏ BOM, chuẩn hoá xuống dòng
    $s = preg_replace('/^\xEF\xBB\xBF/', '', $s);
    return rtrim(str_replace("\r\n", "\n", $s)) . "\n";
};

$migrations = glob($dir . '/migrations/2026*.sql');
sort($migrations, SORT_STRING);
if (!$migrations) {
    fwrite(STDERR, "Không có migration nào.\n");
    exit(2);
}

// ---- 00_TAT_CA_MIGRATIONS.sql ----
$n = count($migrations);
$all  = "-- =====================================================================\n";
$all .= "-- FEEDWARE — GỘP TOÀN BỘ MIGRATION (01 → " . sprintf('%02d', $n) . ")\n";
$all .= "-- SINH TỰ ĐỘNG bởi database/build_install.php — KHÔNG SỬA TAY.\n";
$all .= "-- Dùng để NÂNG CẤP CSDL cũ. Cài mới: import FEEDWARE_V" . FW_VERSION . "_INSTALL.sql (đã gồm file này).\n";
$all .= "-- Client khuyến nghị: --default-character-set=utf8mb4\n";
$all .= "-- =====================================================================\n";
$i = 0;
foreach ($migrations as $f) {
    $i++;
    $all .= "\n-- ---------------------------------------------------------------------\n";
    $all .= "-- [$i] " . basename($f) . "\n";
    $all .= "-- ---------------------------------------------------------------------\n";
    $all .= $read($f);
}

// ---- FEEDWARE_V0.0_INSTALL.sql ----
$install  = "-- =====================================================================\n";
$install .= "-- FEEDWARE V" . FW_VERSION . " — FIRST STABLE RELEASE — FILE CÀI ĐẶT DUY NHẤT\n";
$install .= "-- SINH TỰ ĐỘNG bởi database/build_install.php — KHÔNG SỬA TAY.\n";
$install .= "-- Thứ tự: schema.sql -> seed_data.sql -> thong-bao.sql -> $n migration.\n";
$install .= "-- Cách dùng: tạo CSDL trống (hoặc để file tự tạo) rồi import MỘT file này.\n";
$install .= "--   phpMyAdmin: chọn tab Nhập (Import) -> chọn file này -> Thực hiện.\n";
$install .= "--   Dòng lệnh : mysql -u root --default-character-set=utf8mb4 < FEEDWARE_V" . FW_VERSION . "_INSTALL.sql\n";
$install .= "-- CSDL đích: feed_wms (utf8mb4). KHÔNG import lại lên CSDL đang có dữ liệu.\n";
$install .= "-- =====================================================================\n";
$install .= "SET NAMES utf8mb4;\n";
$parts = [
    'schema.sql'    => $read($dir . '/schema.sql'),
    'seed_data.sql' => $read($dir . '/seed_data.sql'),
    'thong-bao.sql' => $read($dir . '/thong-bao.sql'),
];
foreach ($parts as $name => $body) {
    $install .= "\n-- #####################################################################\n";
    $install .= "-- # PHẦN: $name\n";
    $install .= "-- #####################################################################\n";
    $install .= $body;
}
$install .= "\n-- #####################################################################\n";
$install .= "-- # PHẦN: MIGRATION (01 → " . sprintf('%02d', $n) . ")\n";
$install .= "-- #####################################################################\n";
$install .= "USE `feed_wms`;\nSET NAMES utf8mb4;\n";
$install .= preg_replace('/^.*?\n(?=\n-- -{20,}\n-- \[1\])/s', '', $all, 1);
$install .= "\n-- Hết file cài đặt FeedWare V" . FW_VERSION . ".\n";

$outputs = [
    $dir . '/migrations/00_TAT_CA_MIGRATIONS.sql' => $all,
    $dir . '/FEEDWARE_V' . FW_VERSION . '_INSTALL.sql' => $install,
];

$check = in_array('--check', $argv, true);
$bad = 0;
foreach ($outputs as $path => $content) {
    if ($check) {
        $cur = is_file($path) ? $read($path) : '';
        $same = hash('sha256', $cur) === hash('sha256', $content);
        echo ($same ? 'KHỚP   ' : 'LỆCH   ') . basename($path) . "\n";
        $bad += $same ? 0 : 1;
    } else {
        file_put_contents($path, $content);
        echo 'Đã ghi ' . basename($path) . ' (' . number_format(strlen($content)) . " byte)\n";
    }
}
exit($bad ? 1 : 0);
