-- MariaDB dump 10.19  Distrib 10.4.32-MariaDB, for Win64 (AMD64)
--
-- Host: localhost    Database: feed_wms
-- ------------------------------------------------------
-- Server version	10.4.32-MariaDB

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Current Database: `feed_wms`
--

CREATE DATABASE /*!32312 IF NOT EXISTS*/ `feed_wms` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci */;

USE `feed_wms`;

--
-- Table structure for table `bienbankiemdinhchatluong`
--

DROP TABLE IF EXISTS `bienbankiemdinhchatluong`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bienbankiemdinhchatluong` (
  `maBienBan` varchar(16) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maNhanVienQC` varchar(8) NOT NULL,
  `ngayKiemDinh` datetime NOT NULL DEFAULT current_timestamp(),
  `ketLuan` varchar(15) NOT NULL,
  `lyDoKhongDat` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `maNhanVienDuyet` varchar(8) DEFAULT NULL,
  `ngayXacNhan` datetime DEFAULT NULL,
  `trangThai` varchar(19) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ duyệt',
  `lyDoTuChoiDuyet` text DEFAULT NULL,
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maBienBan`),
  KEY `fk_BienBanKiemDinhCh_1` (`maLoHang`),
  KEY `fk_BienBanKiemDinhCh_2` (`maNhanVienQC`),
  KEY `fk_BienBanKiemDinhCh_3` (`maNhanVienDuyet`),
  KEY `idx_BBKDCL_trangThai` (`trangThai`,`ngayKiemDinh`),
  CONSTRAINT `fk_BienBanKiemDinhCh_1` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_BienBanKiemDinhCh_2` FOREIGN KEY (`maNhanVienQC`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_BienBanKiemDinhCh_3` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_BienBanKiemDinhCh_1` CHECK (`maBienBan` regexp '^BBKDCL[0-9]{10}$'),
  CONSTRAINT `ck_BienBanKiemDinhCh_2` CHECK (`ketLuan` in ('Đạt','Không đạt')),
  CONSTRAINT `ck_BienBanKiemDinhCh_3` CHECK (`trangThai` in ('Chờ duyệt','Đã duyệt','Đã từ chối','Đã yêu cầu kiểm lại')),
  CONSTRAINT `ck_BienBanKiemDinhCh_4` CHECK (`ketLuan` <> 'Không đạt' or `lyDoKhongDat` is not null and char_length(trim(`lyDoKhongDat`)) > 0),
  CONSTRAINT `ck_BienBanKiemDinhCh_5` CHECK (`ngayXacNhan` is null or `ngayXacNhan` >= `ngayKiemDinh`),
  CONSTRAINT `ck_BienBanKiemDinhCh_6` CHECK (`trangThai` = 'Chờ duyệt' or `maNhanVienDuyet` is not null and `ngayXacNhan` is not null),
  CONSTRAINT `ck_BienBanKiemDinhCh_7` CHECK (`trangThai` <> 'Đã từ chối' or `lyDoTuChoiDuyet` is not null and char_length(trim(`lyDoTuChoiDuyet`)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bienbankiemdinhchatluong`
--

LOCK TABLES `bienbankiemdinhchatluong` WRITE;
/*!40000 ALTER TABLE `bienbankiemdinhchatluong` DISABLE KEYS */;
INSERT INTO `bienbankiemdinhchatluong` VALUES ('BBKDCL2607040001','LO2607040001','NV000018','2026-07-04 10:00:00','Đạt',NULL,'NV000004','2026-07-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2607040001'),('BBKDCL2607040002','LO2607040002','NV000018','2026-07-04 10:15:00','Đạt',NULL,'NV000004','2026-07-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2607040002'),('BBKDCL2607070003','LO2607070003','NV000018','2026-07-07 10:00:00','Đạt',NULL,'NV000004','2026-07-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2607070003'),('BBKDCL2607070004','LO2607070004','NV000018','2026-07-07 10:15:00','Đạt',NULL,'NV000004','2026-07-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2607070004'),('BBKDCL2607100005','LO2607100005','NV000020','2026-07-10 10:00:00','Đạt',NULL,'NV000004','2026-07-10 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2607100005'),('BBKDCL2607130007','LO2607130007','NV000020','2026-07-13 10:00:00','Đạt',NULL,'NV000004','2026-07-13 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2607130007'),('BBKDCL2607160090','LO2607160090','NV000019','2026-07-16 09:30:00','Đạt',NULL,'NV000004','2026-07-16 10:30:00','Đã duyệt',NULL,'Kiểm định thành phẩm từ xưởng XSX000002'),('BBKDCL2607160095','LO2607040001','NV000018','2026-07-16 16:00:00','Đạt',NULL,'NV000004','2026-07-16 16:30:00','Đã duyệt',NULL,'Tái kiểm tra định kỳ lưu kho LO2607040001'),('BBKDCL2608040001','LO2608040001','NV000018','2026-08-04 10:00:00','Đạt',NULL,'NV000004','2026-08-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2608040001'),('BBKDCL2608040002','LO2608040002','NV000018','2026-08-04 10:15:00','Đạt',NULL,'NV000004','2026-08-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2608040002'),('BBKDCL2608070003','LO2608070003','NV000018','2026-08-07 10:00:00','Đạt',NULL,'NV000004','2026-08-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2608070003'),('BBKDCL2608070004','LO2608070004','NV000018','2026-08-07 10:15:00','Đạt',NULL,'NV000004','2026-08-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2608070004'),('BBKDCL2608100005','LO2608100005','NV000020','2026-08-10 10:00:00','Đạt',NULL,'NV000004','2026-08-10 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2608100005'),('BBKDCL2608130007','LO2608130007','NV000020','2026-08-13 10:00:00','Đạt',NULL,'NV000004','2026-08-13 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2608130007'),('BBKDCL2608160090','LO2608160090','NV000019','2026-08-16 09:30:00','Đạt',NULL,'NV000004','2026-08-16 10:30:00','Đã duyệt',NULL,'Kiểm định thành phẩm từ xưởng XSX000003'),('BBKDCL2608160095','LO2608040001','NV000018','2026-08-16 16:00:00','Đạt',NULL,'NV000004','2026-08-16 16:30:00','Đã duyệt',NULL,'Tái kiểm tra định kỳ lưu kho LO2608040001'),('BBKDCL2609040001','LO2609040001','NV000018','2026-09-04 10:00:00','Đạt',NULL,'NV000004','2026-09-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2609040001'),('BBKDCL2609040002','LO2609040002','NV000018','2026-09-04 10:15:00','Đạt',NULL,'NV000004','2026-09-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2609040002'),('BBKDCL2609070003','LO2609070003','NV000018','2026-09-07 10:00:00','Đạt',NULL,'NV000004','2026-09-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2609070003'),('BBKDCL2609070004','LO2609070004','NV000018','2026-09-07 10:15:00','Đạt',NULL,'NV000004','2026-09-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2609070004'),('BBKDCL2609100005','LO2609100005','NV000020','2026-09-10 10:00:00','Đạt',NULL,'NV000004','2026-09-10 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2609100005'),('BBKDCL2609130007','LO2609130007','NV000020','2026-09-13 10:00:00','Đạt',NULL,'NV000004','2026-09-13 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2609130007'),('BBKDCL2609160090','LO2609160090','NV000019','2026-09-16 09:30:00','Đạt',NULL,'NV000004','2026-09-16 10:30:00','Đã duyệt',NULL,'Kiểm định thành phẩm từ xưởng XSX000001'),('BBKDCL2609160095','LO2609040001','NV000018','2026-09-16 16:00:00','Đạt',NULL,'NV000004','2026-09-16 16:30:00','Đã duyệt',NULL,'Tái kiểm tra định kỳ lưu kho LO2609040001'),('BBKDCL2610047001','LO2610047001','NV000018','2026-10-04 10:00:00','Đạt',NULL,'NV000004','2026-10-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2610047001'),('BBKDCL2610047002','LO2610047002','NV000018','2026-10-04 10:15:00','Đạt',NULL,'NV000004','2026-10-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2610047002'),('BBKDCL2610050025','LO2610050024','NV000018','2026-10-05 10:30:00','Đạt',NULL,'NV000003','2026-10-05 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610050026','LO2610050025','NV000018','2026-10-05 10:30:00','Đạt',NULL,'NV000003','2026-10-05 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610060027','LO2610060026','NV000018','2026-10-06 10:30:00','Đạt',NULL,'NV000003','2026-10-06 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610077003','LO2610077003','NV000018','2026-10-07 10:00:00','Đạt',NULL,'NV000004','2026-10-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2610077003'),('BBKDCL2610077004','LO2610077004','NV000018','2026-10-07 10:15:00','Đạt',NULL,'NV000004','2026-10-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2610077004'),('BBKDCL2610080028','LO2610080027','NV000018','2026-10-08 10:30:00','Đạt',NULL,'NV000003','2026-10-08 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610100029','LO2610100028','NV000018','2026-10-10 10:30:00','Đạt',NULL,'NV000003','2026-10-10 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610100030','LO2610100029','NV000018','2026-10-10 10:30:00','Đạt',NULL,'NV000003','2026-10-10 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610100031','LO2610100030','NV000018','2026-10-10 10:30:00','Đạt',NULL,'NV000003','2026-10-10 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610100032','LO2610100031','NV000018','2026-10-10 10:30:00','Đạt',NULL,'NV000003','2026-10-10 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610107005','LO2610107005','NV000020','2026-10-10 10:00:00','Đạt',NULL,'NV000004','2026-10-10 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2610107005'),('BBKDCL2610120033','LO2610120032','NV000018','2026-10-12 10:30:00','Đạt',NULL,'NV000003','2026-10-12 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610120034','LO2610120033','NV000018','2026-10-12 10:30:00','Đạt',NULL,'NV000003','2026-10-12 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610120035','LO2610120034','NV000018','2026-10-12 10:30:00','Đạt',NULL,'NV000003','2026-10-12 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610137007','LO2610137007','NV000020','2026-10-13 10:00:00','Đạt',NULL,'NV000004','2026-10-13 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2610137007'),('BBKDCL2610140044','LO2610140043','NV000019','2026-10-14 10:30:00','Đạt',NULL,'NV000003','2026-10-14 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610140045','LO2610140044','NV000019','2026-10-14 10:30:00','Đạt',NULL,'NV000003','2026-10-14 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610150046','LO2610150045','NV000019','2026-10-15 10:30:00','Đạt',NULL,'NV000003','2026-10-15 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610150047','LO2610150046','NV000019','2026-10-15 10:30:00','Đạt',NULL,'NV000003','2026-10-15 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610160048','LO2610160047','NV000019','2026-10-16 10:30:00','Đạt',NULL,'NV000003','2026-10-16 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610160049','LO2610160048','NV000019','2026-10-16 10:30:00','Đạt',NULL,'NV000003','2026-10-16 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610167090','LO2610167090','NV000019','2026-10-16 09:30:00','Đạt',NULL,'NV000004','2026-10-16 10:30:00','Đã duyệt',NULL,'Kiểm định thành phẩm từ xưởng XSX000002'),('BBKDCL2610167095','LO2610047001','NV000018','2026-10-16 16:00:00','Đạt',NULL,'NV000004','2026-10-16 16:30:00','Đã duyệt',NULL,'Tái kiểm tra định kỳ lưu kho LO2610047001'),('BBKDCL2610170050','LO2610170049','NV000019','2026-10-17 10:30:00','Đạt',NULL,'NV000003','2026-10-17 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610170051','LO2610170050','NV000019','2026-10-17 10:30:00','Đạt',NULL,'NV000003','2026-10-17 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610180052','LO2610180051','NV000019','2026-10-18 10:30:00','Đạt',NULL,'NV000003','2026-10-18 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610180053','LO2610180052','NV000019','2026-10-18 10:30:00','Đạt',NULL,'NV000003','2026-10-18 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610190054','LO2610190053','NV000020','2026-10-19 10:30:00','Đạt',NULL,'NV000003','2026-10-19 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610190055','LO2610190054','NV000020','2026-10-19 10:30:00','Đạt',NULL,'NV000003','2026-10-19 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610190056','LO2610190055','NV000020','2026-10-19 10:30:00','Đạt',NULL,'NV000003','2026-10-19 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610190057','LO2610190056','NV000020','2026-10-19 10:30:00','Đạt',NULL,'NV000003','2026-10-19 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610190058','LO2610190057','NV000020','2026-10-19 10:30:00','Đạt',NULL,'NV000003','2026-10-19 13:30:00','Đã duyệt',NULL,'Kiểm định KCS đạt chỉ tiêu cảm quan và dinh dưỡng'),('BBKDCL2610200036','LO2610200035','NV000020','2026-10-20 10:30:00','Đạt',NULL,'NV000003','2026-10-20 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610210037','LO2610210036','NV000020','2026-10-21 10:30:00','Đạt',NULL,'NV000003','2026-10-21 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610210038','LO2610210037','NV000020','2026-10-21 10:30:00','Đạt',NULL,'NV000003','2026-10-21 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610210039','LO2610210038','NV000020','2026-10-21 10:30:00','Đạt',NULL,'NV000003','2026-10-21 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610220041','LO2610220040','NV000020','2026-10-22 10:30:00','Đạt',NULL,'NV000003','2026-10-22 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610220042','LO2610220041','NV000020','2026-10-22 10:30:00','Đạt',NULL,'NV000003','2026-10-22 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610230040','LO2610230039','NV000020','2026-10-23 10:30:00','Đạt',NULL,'NV000003','2026-10-23 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610230043','LO2610230042','NV000020','2026-10-23 10:30:00','Đạt',NULL,'NV000003','2026-10-23 13:30:00','Đã duyệt',NULL,'Lô hàng đạt đầy đủ tiêu chuẩn kiểm định đầu vào'),('BBKDCL2610240001','LO2610240001','NV000018','2026-10-24 10:30:00','Đạt',NULL,'NV000003','2026-10-24 13:30:00','Đã duyệt',NULL,'Chất lượng đạt chuẩn, lưu ý cảnh báo hạn sử dụng'),('BBKDCL2610240002','LO2610240002','NV000019','2026-10-24 10:30:00','Đạt',NULL,'NV000003','2026-10-24 13:30:00','Đã duyệt',NULL,'Chất lượng đạt chuẩn, ưu tiên xuất kho FEFO'),('BBKDCL2610240003','LO2610240003','NV000018','2026-10-24 10:00:00','Không đạt','Độ ẩm vượt chuẩn 15.8%, phát hiện nhiễm nấm mốc Aflatoxin','NV000003','2026-10-24 11:00:00','Đã duyệt',NULL,'Biên bản từ chối nhận hàng, lập thủ tục trả nhà cung cấp'),('BBKDCL2610250001','LO2610250001','NV000018','2026-10-25 09:30:00','Đạt',NULL,NULL,NULL,'Chờ duyệt',NULL,'Đang tiến hành đo kiểm tại phòng Lab, chờ quản lý duyệt'),('BBKDCL2611010001','LO2611010001','NV000018','2026-10-18 11:00:00','Đạt',NULL,'NV000003','2026-10-18 14:00:00','Chờ duyệt',NULL,'Lần kiểm sơ bộ, yêu cầu kiểm lại trước duyệt'),('BBKDCL2611010002','LO2611010001','NV000018','2026-10-18 11:00:00','Đạt',NULL,'NV000003','2026-10-18 14:00:00','Đã duyệt',NULL,'Kiểm định lô rawA'),('BBKDCL2611010003','LO2611010002','NV000018','2026-10-18 11:00:00','Đạt',NULL,'NV000003','2026-10-18 14:00:00','Đã duyệt',NULL,'Kiểm định lô rawB'),('BBKDCL2611010004','LO2611010003','NV000018','2026-10-18 11:00:00','Đạt',NULL,'NV000003','2026-10-18 14:00:00','Đã duyệt',NULL,'Kiểm định lô soy'),('BBKDCL2611020001','LO2611020001','NV000018','2026-10-19 11:00:00','Đạt',NULL,'NV000003','2026-10-19 14:00:00','Đã duyệt',NULL,'Kiểm định lô rice'),('BBKDCL2611020002','LO2611020002','NV000018','2026-10-19 11:00:00','Đạt',NULL,'NV000003','2026-10-19 14:00:00','Đã duyệt',NULL,'Kiểm định lô fish'),('BBKDCL2611020003','LO2611020003','NV000018','2026-10-19 11:00:00','Đạt',NULL,'NV000003','2026-10-19 14:00:00','Đã duyệt',NULL,'Đạt ở thời điểm nhận; sau đó hết hạn theo thời gian'),('BBKDCL2611020004','LO2611020004','NV000018','2026-10-19 11:00:00','Không đạt','Độ ẩm cao, có mốc và mùi lạ','NV000003','2026-10-19 14:00:00','Đã từ chối','Độ ẩm cao 17.3%, có mốc và mùi lạ, không đạt chuẩn nhập kho','Kiểm định lô badQC'),('BBKDCL2611020005','LO2611020005','NV000020','2026-10-19 11:00:00','Đạt',NULL,'NV000003','2026-10-19 14:00:00','Đã duyệt',NULL,'Kiểm định lô premix'),('BBKDCL2611020006','LO2611020006','NV000020','2026-10-19 11:00:00','Đạt',NULL,'NV000003','2026-10-19 14:00:00','Đã duyệt',NULL,'Kiểm định lô enzyme'),('BBKDCL2611020007','LO2611020007','NV000020','2026-10-19 11:00:00','Đạt',NULL,'NV000003','2026-10-19 14:00:00','Chờ duyệt',NULL,'Chờ kiểm nghiệm lại từ mẫu mới'),('BBKDCL2611030001','LO2611030001','NV000020','2026-10-20 11:00:00','Đạt',NULL,'NV000003','2026-10-20 14:00:00','Đã duyệt',NULL,'Kiểm định lô bag'),('BBKDCL2611030002','LO2611030002','NV000020','2026-10-20 11:00:00','Đạt',NULL,'NV000003','2026-10-20 14:00:00','Đã duyệt',NULL,'Kiểm định lô carton'),('BBKDCL2611030003','LO2611030003','NV000018','2026-10-20 11:00:00','Đạt',NULL,'NV000003','2026-10-20 14:00:00','Đã duyệt',NULL,'Kiểm định lô soon'),('BBKDCL2611030004','LO2611030004','NV000018','2026-10-20 11:00:00','Đạt',NULL,'NV000003','2026-10-20 14:00:00','Đã duyệt',NULL,'Kiểm định lô consumed'),('BBKDCL2611030005','LO2611030005','NV000018','2026-10-20 11:00:00','Đạt',NULL,'NV000003','2026-10-20 14:00:00','Đã duyệt',NULL,'Kiểm định lô backup'),('BBKDCL2611040001','LO2611040001','NV000018','2026-10-21 11:00:00','Không đạt','Nhiễm mốc, không đạt điều kiện nhập kho','NV000003','2026-10-21 14:00:00','Đã duyệt',NULL,'Kiểm định lô rejected'),('BBKDCL2611048001','LO2611048001','NV000018','2026-11-04 10:00:00','Đạt',NULL,'NV000004','2026-11-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2611048001'),('BBKDCL2611048002','LO2611048002','NV000018','2026-11-04 10:15:00','Đạt',NULL,'NV000004','2026-11-04 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2611048002'),('BBKDCL2611050001','LO2611050001','NV000018','2026-10-22 11:00:00','Đạt',NULL,NULL,NULL,'Chờ duyệt',NULL,'Chưa có người duyệt'),('BBKDCL2611050002','LO2611050002','NV000019','2026-10-22 11:00:00','Đạt',NULL,'NV000003','2026-10-22 14:00:00','Đã duyệt',NULL,'Kiểm định lô finishedPig'),('BBKDCL2611050003','LO2611050003','NV000019','2026-10-22 11:00:00','Đạt',NULL,'NV000003','2026-10-22 14:00:00','Đã duyệt',NULL,'Kiểm định lô finishedChicken'),('BBKDCL2611050004','LO2611050004','NV000020','2026-10-22 11:00:00','Đạt',NULL,'NV000003','2026-10-22 14:00:00','Đã duyệt',NULL,'Kiểm định lô semi'),('BBKDCL2611050005','LO2611050005','NV000020','2026-10-22 11:00:00','Đạt',NULL,'NV000003','2026-10-22 14:00:00','Đã duyệt',NULL,'Kiểm định lô destroy'),('BBKDCL2611060001','LO2611060001','NV000019','2026-10-23 11:00:00','Đạt',NULL,'NV000003','2026-10-23 14:00:00','Đã duyệt',NULL,'Kiểm định lô pendingPutaway'),('BBKDCL2611060002','LO2611060002','NV000018','2026-10-23 11:00:00','Đạt',NULL,NULL,NULL,'Chờ duyệt',NULL,'Kiểm định lô freshRejectedQC'),('BBKDCL2611060003','LO2611060002','NV000018','2026-10-24 09:00:00','Không đạt','Độ ẩm vượt chuẩn 15.5%, phát hiện tạp chất cơ học',NULL,NULL,'Chờ duyệt',NULL,'Biên bản kiểm tra lần 1 không đạt, chờ quản lý QC xem xét duyệt bác bỏ'),('BBKDCL2611060004','LO2611060002','NV000018','2026-10-24 14:00:00','Đạt',NULL,'NV000003','2026-10-24 15:00:00','Chờ duyệt',NULL,'Kiểm tra lại lần 2 mẫu phân tích độ ẩm đạt 13.5%, chờ xét nghiệm vi sinh bổ sung'),('BBKDCL2611078003','LO2611078003','NV000018','2026-11-07 10:00:00','Đạt',NULL,'NV000004','2026-11-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2611078003'),('BBKDCL2611078004','LO2611078004','NV000018','2026-11-07 10:15:00','Đạt',NULL,'NV000004','2026-11-07 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2611078004'),('BBKDCL2611108005','LO2611108005','NV000020','2026-11-10 10:00:00','Đạt',NULL,'NV000004','2026-11-10 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2611108005'),('BBKDCL2611138007','LO2611138007','NV000020','2026-11-13 10:00:00','Đạt',NULL,'NV000004','2026-11-13 11:30:00','Đã duyệt',NULL,'Kiểm định đạt tiêu chuẩn LO2611138007'),('BBKDCL2611168090','LO2611168090','NV000019','2026-11-16 09:30:00','Đạt',NULL,'NV000004','2026-11-16 10:30:00','Đã duyệt',NULL,'Kiểm định thành phẩm từ xưởng XSX000003'),('BBKDCL2611168095','LO2611048001','NV000018','2026-11-16 16:00:00','Đạt',NULL,'NV000004','2026-11-16 16:30:00','Đã duyệt',NULL,'Tái kiểm tra định kỳ lưu kho LO2611048001');
/*!40000 ALTER TABLE `bienbankiemdinhchatluong` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bienbankiemke`
--

DROP TABLE IF EXISTS `bienbankiemke`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bienbankiemke` (
  `maBienBanKiemKe` varchar(14) NOT NULL,
  `maKho` varchar(7) NOT NULL,
  `maKhuVuc` varchar(8) DEFAULT NULL,
  `maViTri` varchar(14) DEFAULT NULL,
  `maNhanVienTruongDoan` varchar(8) NOT NULL,
  `ngayBatDau` datetime NOT NULL DEFAULT current_timestamp(),
  `ngayKetThuc` datetime DEFAULT NULL,
  `loaiKiemKe` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `trangThai` varchar(20) NOT NULL DEFAULT 'Đang kiểm kê',
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maBienBanKiemKe`),
  KEY `fk_BienBanKiemKe_1` (`maKho`),
  KEY `fk_BienBanKiemKe_2` (`maKhuVuc`),
  KEY `fk_BienBanKiemKe_3` (`maNhanVienTruongDoan`),
  KEY `idx_BBKK_trangThai` (`trangThai`,`ngayBatDau`),
  KEY `idx_BBKK_vitri` (`maViTri`),
  CONSTRAINT `fk_BienBanKiemKe_1` FOREIGN KEY (`maKho`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `fk_BienBanKiemKe_2` FOREIGN KEY (`maKhuVuc`) REFERENCES `khuvuc` (`maKhuVuc`),
  CONSTRAINT `fk_BienBanKiemKe_3` FOREIGN KEY (`maNhanVienTruongDoan`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_BienBanKiemKe_4` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `ck_BienBanKiemKe_1` CHECK (`maBienBanKiemKe` regexp '^BBKK[0-9]{10}$'),
  CONSTRAINT `ck_BienBanKiemKe_4` CHECK (`ngayKetThuc` is null or `ngayKetThuc` >= `ngayBatDau`),
  CONSTRAINT `ck_BienBanKiemKe_2` CHECK (`loaiKiemKe` in ('Định kỳ','Đột xuất','Theo mặt hàng','DinhKy','DotXuat','TheoMatHang')),
  CONSTRAINT `ck_BienBanKiemKe_3` CHECK (`trangThai` in ('Đang kiểm kê','Đã hoàn thành','Đã duyệt điều chỉnh','Đã hủy','Chờ xử lý','Đang xử lý','Hoàn tất','Từ chối')),
  CONSTRAINT `ck_BienBanKiemKe_5` CHECK (`trangThai` in ('Đã hoàn thành','Hoàn tất') and `ngayKetThuc` is not null or `trangThai` in ('Đang kiểm kê','Đã duyệt điều chỉnh','Đã hủy','Chờ xử lý','Đang xử lý','Từ chối') and `ngayKetThuc` is null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bienbankiemke`
--

LOCK TABLES `bienbankiemke` WRITE;
/*!40000 ALTER TABLE `bienbankiemke` DISABLE KEYS */;
INSERT INTO `bienbankiemke` VALUES ('BBKK2607250001','K010001','KV010001',NULL,'NV000003','2026-07-25 08:00:00','2026-07-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê tháng 2026-07 đợt 1'),('BBKK2607250004','K020001','KV010002',NULL,'NV000005','2026-07-25 08:00:00','2026-07-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê thành phẩm tháng 2026-07'),('BBKK2607260002','K010001','KV010001',NULL,'NV000003','2026-07-26 08:00:00','2026-07-26 11:30:00','Đột xuất','Đã hoàn thành','Đợt kiểm kê tháng 2026-07 đợt 2'),('BBKK2607270003','K010001','KV010001',NULL,'NV000003','2026-07-27 08:00:00','2026-07-27 11:30:00','Theo mặt hàng','Đã hoàn thành','Đợt kiểm kê tháng 2026-07 đợt 3'),('BBKK2608250001','K010001','KV010001',NULL,'NV000003','2026-08-25 08:00:00','2026-08-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê tháng 2026-08 đợt 1'),('BBKK2608250004','K020001','KV010002',NULL,'NV000005','2026-08-25 08:00:00','2026-08-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê thành phẩm tháng 2026-08'),('BBKK2608260002','K010001','KV010001',NULL,'NV000003','2026-08-26 08:00:00','2026-08-26 11:30:00','Đột xuất','Đã hoàn thành','Đợt kiểm kê tháng 2026-08 đợt 2'),('BBKK2608270003','K010001','KV010001',NULL,'NV000003','2026-08-27 08:00:00','2026-08-27 11:30:00','Theo mặt hàng','Đã hoàn thành','Đợt kiểm kê tháng 2026-08 đợt 3'),('BBKK2609250001','K010001','KV010001',NULL,'NV000003','2026-09-25 08:00:00','2026-09-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê tháng 2026-09 đợt 1'),('BBKK2609250004','K020001','KV010002',NULL,'NV000005','2026-09-25 08:00:00','2026-09-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê thành phẩm tháng 2026-09'),('BBKK2609260002','K010001','KV010001',NULL,'NV000003','2026-09-26 08:00:00','2026-09-26 11:30:00','Đột xuất','Đã hoàn thành','Đợt kiểm kê tháng 2026-09 đợt 2'),('BBKK2609270003','K010001','KV010001',NULL,'NV000003','2026-09-27 08:00:00','2026-09-27 11:30:00','Theo mặt hàng','Đã hoàn thành','Đợt kiểm kê tháng 2026-09 đợt 3'),('BBKK2610257001','K010001','KV010001',NULL,'NV000003','2026-10-25 08:00:00','2026-10-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê tháng 2026-10 đợt 1'),('BBKK2610257004','K020001','KV010002',NULL,'NV000005','2026-10-25 08:00:00','2026-10-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê thành phẩm tháng 2026-10'),('BBKK2610267002','K010001','KV010001',NULL,'NV000003','2026-10-26 08:00:00','2026-10-26 11:30:00','Đột xuất','Đã hoàn thành','Đợt kiểm kê tháng 2026-10 đợt 2'),('BBKK2610277003','K010001','KV010001',NULL,'NV000003','2026-10-27 08:00:00','2026-10-27 11:30:00','Theo mặt hàng','Đã hoàn thành','Đợt kiểm kê tháng 2026-10 đợt 3'),('BBKK2611090001','K010001','KV010001',NULL,'NV000003','2026-10-26 14:00:00','2026-10-26 16:00:00','Định kỳ','Đã hoàn thành','Đã duyệt 2 sai lệch và lập 2 phiếu điều chỉnh'),('BBKK2611090002','K010001','KV010001',NULL,'NV000003','2026-10-26 14:00:00','2026-10-26 16:00:00','Đột xuất','Đã hoàn thành','Hoàn thành nhưng chưa phê duyệt điều chỉnh'),('BBKK2611090003','K030001','KV010003',NULL,'NV000003','2026-10-26 14:00:00','2026-10-26 16:00:00','Theo mặt hàng','Đã hoàn thành','Kết quả theo mặt hàng phụ gia'),('BBKK2611090004','K020001','KV010002',NULL,'NV000003','2026-10-26 14:00:00','2026-10-26 16:00:00','Theo mặt hàng','Đã hoàn thành','Theo mặt hàng thành phẩm'),('BBKK2611090005','K040001','KV010004',NULL,'NV000003','2026-10-26 14:00:00','2026-10-26 16:00:00','Định kỳ','Đã hoàn thành','Kiểm kê bao bì không có sai số'),('BBKK2611100001','K010001','KV010001',NULL,'NV000003','2026-10-27 14:00:00',NULL,'Định kỳ','Đang kiểm kê','Mới kiểm một phần, không có dòng cho vị trí chưa đếm'),('BBKK2611100002','K010001','KV010001',NULL,'NV000003','2026-10-27 14:00:00',NULL,'Đột xuất','Đã hủy','Biên bản hủy, ngayKetThuc NULL theo phương án đang áp dụng'),('BBKK2611110001','K010001','KV010001',NULL,'NV000003','2026-10-27 15:00:00','2026-10-27 17:00:00','Định kỳ','Đã hoàn thành','Kiểm kê định kỳ cuối tháng 10 kho nguyên liệu K01'),('BBKK2611110002','K020001','KV010002',NULL,'NV000003','2026-10-27 16:00:00',NULL,'Đột xuất','Đang kiểm kê','Kiểm tra đột xuất kho thành phẩm sau ca đóng bao'),('BBKK2611110003','K030001','KV010003',NULL,'NV000003','2026-10-27 16:30:00','2026-10-27 17:30:00','Theo mặt hàng','Đã hoàn thành','Kiểm kê chuyên đề phụ gia và vi chất'),('BBKK2611110004','K050001','KV010005',NULL,'NV000008','2026-10-27 15:00:00','2026-10-27 17:00:00','Định kỳ','Đã hoàn thành','Kiểm kê định kỳ cuối tháng 10 trung tâm phân phối K05'),('BBKK2611169901','K060001','KV030099',NULL,'NV000021','2026-11-16 10:00:00',NULL,'Đột xuất','Đang kiểm kê','Kiểm kê đột xuất khu cách ly hàng lỗi'),('BBKK2611258001','K010001','KV010001',NULL,'NV000003','2026-11-25 08:00:00','2026-11-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê tháng 2026-11 đợt 1'),('BBKK2611258004','K020001','KV010002',NULL,'NV000005','2026-11-25 08:00:00','2026-11-25 11:30:00','Định kỳ','Đã hoàn thành','Đợt kiểm kê thành phẩm tháng 2026-11'),('BBKK2611268002','K010001','KV010001',NULL,'NV000003','2026-11-26 08:00:00','2026-11-26 11:30:00','Đột xuất','Đã hoàn thành','Đợt kiểm kê tháng 2026-11 đợt 2'),('BBKK2611278003','K010001','KV010001',NULL,'NV000003','2026-11-27 08:00:00','2026-11-27 11:30:00','Theo mặt hàng','Đã hoàn thành','Đợt kiểm kê tháng 2026-11 đợt 3');
/*!40000 ALTER TABLE `bienbankiemke` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `bienbantrahang`
--

DROP TABLE IF EXISTS `bienbantrahang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `bienbantrahang` (
  `maBienBanTraHang` varchar(14) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maPhieuGiao` varchar(12) DEFAULT NULL,
  `soLuongTra` double NOT NULL,
  `maNhanVienLap` varchar(8) NOT NULL,
  `ngayTraHang` datetime DEFAULT NULL,
  `lyDoTraHang` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `daiDienNhaCungCap` varchar(60) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ xuất trả',
  PRIMARY KEY (`maBienBanTraHang`),
  KEY `fk_BienBanTraHang_1` (`maLoHang`),
  KEY `fk_BienBanTraHang_2` (`maPhieuGiao`),
  KEY `fk_BienBanTraHang_3` (`maNhanVienLap`),
  CONSTRAINT `fk_BienBanTraHang_1` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_BienBanTraHang_2` FOREIGN KEY (`maPhieuGiao`) REFERENCES `phieugiaoncc` (`maPhieuGiao`),
  CONSTRAINT `fk_BienBanTraHang_3` FOREIGN KEY (`maNhanVienLap`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_BienBanTraHang_1` CHECK (`maBienBanTraHang` regexp '^BBTH[0-9]{10}$'),
  CONSTRAINT `ck_BienBanTraHang_2` CHECK (`soLuongTra` > 0),
  CONSTRAINT `ck_BienBanTraHang_3` CHECK (char_length(trim(`lyDoTraHang`)) > 0),
  CONSTRAINT `ck_BienBanTraHang_4` CHECK (`trangThai` in ('Chờ xuất trả','Đã trả hàng','Bị từ chối nhận','Đã hủy')),
  CONSTRAINT `ck_BienBanTraHang_5` CHECK (`trangThai` = 'Đã trả hàng' and `ngayTraHang` is not null or `trangThai` in ('Chờ xuất trả','Chờ xuất trả','Bị từ chối nhận','Đã hủy') and `ngayTraHang` is null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `bienbantrahang`
--

LOCK TABLES `bienbantrahang` WRITE;
/*!40000 ALTER TABLE `bienbantrahang` DISABLE KEYS */;
INSERT INTO `bienbantrahang` VALUES ('BBTH2607280001','LO2607040001','PG2607040001',20,'NV000007','2026-07-28 10:00:00','Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Đã trả hàng'),('BBTH2607290002','LO2607040001','PG2607040001',20,'NV000007',NULL,'Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Chờ xuất trả'),('BBTH2608280001','LO2608040001','PG2608040001',20,'NV000007','2026-08-28 10:00:00','Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Đã trả hàng'),('BBTH2608290002','LO2608040001','PG2608040001',20,'NV000007',NULL,'Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Chờ xuất trả'),('BBTH2609280001','LO2609040001','PG2609040001',20,'NV000007','2026-09-28 10:00:00','Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Đã trả hàng'),('BBTH2609290002','LO2609040001','PG2609040001',20,'NV000007',NULL,'Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Chờ xuất trả'),('BBTH2610287001','LO2610047001','PG2610047001',20,'NV000007','2026-10-28 10:00:00','Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Đã trả hàng'),('BBTH2610297002','LO2610047001','PG2610047001',20,'NV000007',NULL,'Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Chờ xuất trả'),('BBTH2610307003','LO2610047001','PG2610047001',20,'NV000007',NULL,'Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Bị từ chối nhận'),('BBTH2611050001','LO2611040001','PG2611040001',300,'NV000007','2026-10-22 15:00:00','Lô bị QC từ chối trước nhập; không giảm TonKho lần nữa','Đại diện NCC thử nghiệm','Đã trả hàng'),('BBTH2611090001','LO2611010003','PG2611010001',500,'NV000007','2026-10-26 15:00:00','Đã xuất kho trả NCC 10 bao: đối chiếu PXK XuatTraNCC','Đại diện NCC thử nghiệm','Đã trả hàng'),('BBTH2611100001','LO2611020002','PG2611020001',75,'NV000007',NULL,'Lập biên bản đề nghị trả 3 bao, chưa xuất',NULL,'Chờ xuất trả'),('BBTH2611100002','LO2611020001','PG2611020001',40,'NV000007',NULL,'NCC chưa chấp thuận nguyên nhân trả',NULL,'Bị từ chối nhận'),('BBTH2611100003','LO2611020005',NULL,25,'NV000007',NULL,'Chưa truy xuất chứng từ gốc, chờ đối chiếu phiếu giao',NULL,'Chờ xuất trả'),('BBTH2611100004','LO2611020003','PG2611020002',50,'NV000007',NULL,'Hàng lỗi quy cách đang làm việc thủ tục trả NCC','Nguyễn Văn Đại Diện','Chờ xuất trả'),('BBTH2611100005','LO2611020004','PG2611020002',20,'NV000007',NULL,'Hủy yêu cầu trả hàng do nhà cung cấp đồng ý giảm trừ công nợ',NULL,'Đã hủy'),('BBTH2611100006','LO2611020002','PG2611020001',50,'NV000007','2026-10-27 15:30:00','Đã xuất kho trả nhà cung cấp 50 kg bột mì lỗi quy cách','Nguyễn Văn Đại Diện NCC','Đã trả hàng'),('BBTH2611100007','LO2611020002','PG2611020001',30,'NV000007',NULL,'Lập biên bản chờ nhà cung cấp xác nhận phương án thu hồi','Trần Thị Giao Nhận NCC','Chờ xuất trả'),('BBTH2611100008','LO2611010003','PG2611010001',20,'NV000007',NULL,'Nhà cung cấp từ chối nhận lại do lỗi bảo quản phía kho khách hàng',NULL,'Bị từ chối nhận'),('BBTH2611288001','LO2611048001','PG2611048001',20,'NV000007','2026-11-28 10:00:00','Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Đã trả hàng'),('BBTH2611298002','LO2611048001','PG2611048001',20,'NV000007',NULL,'Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Chờ xuất trả'),('BBTH2611308003','LO2611048001','PG2611048001',20,'NV000007',NULL,'Rách vỡ bao bì được NCC đồng ý đổi mới','Đại diện nhà cung cấp tiếp nhận','Bị từ chối nhận');
/*!40000 ALTER TABLE `bienbantrahang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chenhlechkiemke`
--

DROP TABLE IF EXISTS `chenhlechkiemke`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chenhlechkiemke` (
  `maChenhLech` varchar(16) NOT NULL,
  `maKetQuaKiemKe` varchar(16) NOT NULL,
  `loaiChenhLech` varchar(20) NOT NULL,
  `soLuongChenhLech` double NOT NULL,
  `nguyenNhan` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `moTaChiTiet` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maChenhLech`),
  UNIQUE KEY `uq_ChenhLechKiemKe_1` (`maKetQuaKiemKe`),
  CONSTRAINT `fk_ChenhLechKiemKe_1` FOREIGN KEY (`maKetQuaKiemKe`) REFERENCES `ketquakiemke` (`maKetQuaKiemKe`),
  CONSTRAINT `ck_ChenhLechKiemKe_1` CHECK (`maChenhLech` regexp '^CLKK[0-9]{12}$'),
  CONSTRAINT `ck_ChenhLechKiemKe_2` CHECK (`loaiChenhLech` in ('Thừa','Thiếu','Không chênh lệch')),
  CONSTRAINT `ck_ChenhLechKiemKe_3` CHECK (`soLuongChenhLech` >= 0),
  CONSTRAINT `ck_ChenhLechKiemKe_5` CHECK (`loaiChenhLech` = 'Không chênh lệch' and `soLuongChenhLech` = 0 or `loaiChenhLech` in ('Thừa','Thiếu') and `soLuongChenhLech` > 0),
  CONSTRAINT `ck_ChenhLechKiemKe_6` CHECK (`loaiChenhLech` = 'Không chênh lệch' and `nguyenNhan` is null or `loaiChenhLech` in ('Thừa','Thiếu') and `nguyenNhan` is not null),
  CONSTRAINT `ck_ChenhLechKiemKe_7` CHECK (`nguyenNhan` <> 'Khác' or `moTaChiTiet` is not null and char_length(trim(`moTaChiTiet`)) > 0),
  CONSTRAINT `ck_ChenhLechKiemKe_4` CHECK (`nguyenNhan` is null or `nguyenNhan` in ('Hao hụt','Sai sót','Thất thoát','Chưa cập nhật','HaoHut','SaiSot','ThatThoat','ChuaCapNhat'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chenhlechkiemke`
--

LOCK TABLES `chenhlechkiemke` WRITE;
/*!40000 ALTER TABLE `chenhlechkiemke` DISABLE KEYS */;
INSERT INTO `chenhlechkiemke` VALUES ('CLKK260725000001','KQKK260725000004','Thiếu',10,'Hao hụt','Hao hụt độ ẩm lưu kho'),('CLKK260725000002','KQKK260725000005','Thừa',10,'Sai sót','Sai sót ghi thẻ kho pallet'),('CLKK260725000003','KQKK260725000006','Thiếu',5,'Thất thoát','Thất thoát bao rách'),('CLKK260725000004','KQKK260725000007','Thừa',15,'Chưa cập nhật','Chưa cập nhật chứng từ kịp thời'),('CLKK260825000001','KQKK260825000004','Thiếu',10,'Hao hụt','Hao hụt độ ẩm lưu kho'),('CLKK260825000002','KQKK260825000005','Thừa',10,'Sai sót','Sai sót ghi thẻ kho pallet'),('CLKK260825000003','KQKK260825000006','Thiếu',5,'Thất thoát','Thất thoát bao rách'),('CLKK260825000004','KQKK260825000007','Thừa',15,'Chưa cập nhật','Chưa cập nhật chứng từ kịp thời'),('CLKK260925000001','KQKK260925000004','Thiếu',10,'Hao hụt','Hao hụt độ ẩm lưu kho'),('CLKK260925000002','KQKK260925000005','Thừa',10,'Sai sót','Sai sót ghi thẻ kho pallet'),('CLKK260925000003','KQKK260925000006','Thiếu',5,'Thất thoát','Thất thoát bao rách'),('CLKK260925000004','KQKK260925000007','Thừa',15,'Chưa cập nhật','Chưa cập nhật chứng từ kịp thời'),('CLKK261025007001','KQKK261025007004','Thiếu',10,'Hao hụt','Hao hụt độ ẩm lưu kho'),('CLKK261025007002','KQKK261025007005','Thừa',10,'Sai sót','Sai sót ghi thẻ kho pallet'),('CLKK261025007003','KQKK261025007006','Thiếu',5,'Thất thoát','Thất thoát bao rách'),('CLKK261025007004','KQKK261025007007','Thừa',15,'Chưa cập nhật','Chưa cập nhật chứng từ kịp thời'),('CLKK261109000001','KQKK261109000001','Thiếu',20,'Hao hụt','Thiếu 20 kg do rơi vãi đã được xác minh'),('CLKK261109000002','KQKK261109000002','Thừa',10,'Chưa cập nhật','Thừa 10 kg từ cân lại pallet'),('CLKK261109000003','KQKK261109000003','Không chênh lệch',0,NULL,'Đã kiểm đếm đúng bằng sổ sách'),('CLKK261109000004','KQKK261109000004','Thiếu',5,'Hao hụt','Chờ xác minh hao hụt độ ẩm'),('CLKK261109000005','KQKK261109000005','Thừa',10,'Sai sót','Có dấu hiệu để nhầm pallet giữa hai ô'),('CLKK261109000006','KQKK261109000006','Không chênh lệch',0,NULL,'Đã đếm xác nhận 0 kg; không phải chưa đếm'),('CLKK261109000007','KQKK261109000007','Thừa',10,'Chưa cập nhật','Thừa 10 kg, đang rà soát chứng từ'),('CLKK261109000008','KQKK261109000008','Không chênh lệch',0,NULL,'Không chênh lệch'),('CLKK261109000009','KQKK261109000009','Thiếu',1,'Hao hụt','Thiếu 1 kg, cần kiểm tra lại cân'),('CLKK261109000010','KQKK261109000010','Thiếu',20,'Sai sót','Thiếu 20 kg do nghi nhầm nhận dạng lô'),('CLKK261109000011','KQKK261109000011','Không chênh lệch',0,NULL,'Bao bì đúng sổ'),('CLKK261109000012','KQKK261109000012','Không chênh lệch',0,NULL,'Thùng carton đúng sổ'),('CLKK261110000001','KQKK261110000001','Không chênh lệch',0,NULL,'Một vị trí đã hoàn thành kiểm đếm'),('CLKK261110000002','KQKK261110000002','Thiếu',20,'Thất thoát','Thiếu 20 kg nghi vấn thất thoát trong ca trực đêm, lập biên bản chờ xác minh camera'),('CLKK261110000003','KQKK261110000003','Thừa',10,'Chưa cập nhật','Thừa 10 kg do nhà cung cấp đóng dư chưa cập nhật phiếu cân'),('CLKK261111000001','KQKK261111000002','Thiếu',10,'Hao hụt','Hao hụt tự nhiên do bảo quản'),('CLKK261111000002','KQKK261111000003','Thừa',10,'Sai sót','Sai sót ghi nhận thẻ kho đợt nhập trước'),('CLKK261111000003','KQKK261111000004','Thiếu',20,'Thất thoát','Nghi vấn thất thoát rách bao chưa báo cáo'),('CLKK261111000004','KQKK261111000005','Thừa',15,'Chưa cập nhật','Thừa 15 kg chưa cập nhật mẻ đóng gói bổ sung'),('CLKK261111000005','KQKK261111000008','Thiếu',5,'Hao hụt','Hao hụt bay hơi vi chất'),('CLKK261125008001','KQKK261125008004','Thiếu',10,'Hao hụt','Hao hụt độ ẩm lưu kho'),('CLKK261125008002','KQKK261125008005','Thừa',10,'Sai sót','Sai sót ghi thẻ kho pallet'),('CLKK261125008003','KQKK261125008006','Thiếu',5,'Thất thoát','Thất thoát bao rách'),('CLKK261125008004','KQKK261125008007','Thừa',15,'Chưa cập nhật','Chưa cập nhật chứng từ kịp thời');
/*!40000 ALTER TABLE `chenhlechkiemke` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chitietdonhang`
--

DROP TABLE IF EXISTS `chitietdonhang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chitietdonhang` (
  `maChiTietDonHang` bigint(20) NOT NULL AUTO_INCREMENT,
  `maDonHang` varchar(12) NOT NULL,
  `maHangHoa` varchar(10) NOT NULL,
  `soLuongDat` double NOT NULL,
  `soLuongDaXuat` double NOT NULL DEFAULT 0,
  `donViTinh` varchar(5) NOT NULL,
  PRIMARY KEY (`maChiTietDonHang`),
  UNIQUE KEY `uq_ChiTietDonHang_1` (`maDonHang`,`maHangHoa`),
  KEY `fk_ChiTietDonHang_2` (`maHangHoa`),
  CONSTRAINT `fk_ChiTietDonHang_1` FOREIGN KEY (`maDonHang`) REFERENCES `donhang` (`maDonHang`),
  CONSTRAINT `fk_ChiTietDonHang_2` FOREIGN KEY (`maHangHoa`) REFERENCES `hanghoa` (`maHangHoa`),
  CONSTRAINT `ck_ChiTietDonHang_1` CHECK (`soLuongDat` > 0),
  CONSTRAINT `ck_ChiTietDonHang_2` CHECK (`soLuongDaXuat` >= 0),
  CONSTRAINT `ck_ChiTietDonHang_3` CHECK (`donViTinh` in ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietDonHang_4` CHECK (`soLuongDaXuat` <= `soLuongDat`)
) ENGINE=InnoDB AUTO_INCREMENT=44 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chitietdonhang`
--

LOCK TABLES `chitietdonhang` WRITE;
/*!40000 ALTER TABLE `chitietdonhang` DISABLE KEYS */;
INSERT INTO `chitietdonhang` VALUES (1,'DH2611060001','HH01000001',250,250,'kg'),(2,'DH2611070001','HH01000001',500,500,'kg'),(3,'DH2611070002','HH02000001',40,10,'bao'),(4,'DH2611070003','HH02000002',20,0,'bao'),(5,'DH2611070004','HH02000001',10,0,'bao'),(6,'DH2611070005','HH04000002',50,50,'thùng'),(7,'DH2611080001','HH01000001',400,0,'kg'),(8,'DH2611080002','HH02000001',30,30,'bao'),(9,'DH2611080003','HH01000003',20,0,'bao'),(10,'DH2611080004','HH04000001',30,0,'bao'),(11,'DH2611090001','HH01000001',50,0,'kg'),(12,'DH2611090001','HH05000001',5,0,'bao'),(13,'DH2611090002','HH04000002',5,0,'thùng'),(14,'DH2607180001','HH02000001',50,50,'bao'),(15,'DH2607180001','HH01000001',200,200,'kg'),(16,'DH2607200002','HH02000001',50,50,'bao'),(17,'DH2607200002','HH01000001',200,200,'kg'),(18,'DH2607220003','HH02000001',50,50,'bao'),(19,'DH2607240004','HH02000001',50,0,'bao'),(20,'DH2608180001','HH02000002',50,50,'bao'),(21,'DH2608180001','HH01000001',200,200,'kg'),(22,'DH2608200002','HH02000002',50,50,'bao'),(23,'DH2608200002','HH01000001',200,200,'kg'),(24,'DH2608220003','HH02000002',50,50,'bao'),(25,'DH2608240004','HH02000002',50,0,'bao'),(26,'DH2609180001','HH02000003',50,50,'bao'),(27,'DH2609180001','HH01000001',200,200,'kg'),(28,'DH2609200002','HH02000003',50,50,'bao'),(29,'DH2609200002','HH01000001',200,200,'kg'),(30,'DH2609220003','HH02000003',50,50,'bao'),(31,'DH2609240004','HH02000003',50,0,'bao'),(32,'DH2610187001','HH02000004',50,50,'bao'),(33,'DH2610187001','HH01000001',200,200,'kg'),(34,'DH2610207002','HH02000004',50,50,'bao'),(35,'DH2610207002','HH01000001',200,200,'kg'),(36,'DH2610227003','HH02000004',50,50,'bao'),(37,'DH2610247004','HH02000004',50,0,'bao'),(38,'DH2611188001','HH02000005',50,50,'bao'),(39,'DH2611188001','HH01000001',200,200,'kg'),(40,'DH2611208002','HH02000005',50,50,'bao'),(41,'DH2611208002','HH01000001',200,200,'kg'),(42,'DH2611228003','HH02000005',50,50,'bao'),(43,'DH2611248004','HH02000005',50,0,'bao');
/*!40000 ALTER TABLE `chitietdonhang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chitietkehoachsanxuat`
--

DROP TABLE IF EXISTS `chitietkehoachsanxuat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chitietkehoachsanxuat` (
  `maChiTietKeHoach` bigint(20) NOT NULL AUTO_INCREMENT,
  `maKeHoach` varchar(14) NOT NULL,
  `maHangHoa` varchar(10) NOT NULL,
  `loaiDong` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `soLuongKeHoach` double NOT NULL,
  `soLuongThucTe` double NOT NULL DEFAULT 0,
  `donViTinh` varchar(5) NOT NULL,
  PRIMARY KEY (`maChiTietKeHoach`),
  UNIQUE KEY `uq_ChiTietKeHoachSan_1` (`maKeHoach`,`maHangHoa`,`loaiDong`),
  KEY `fk_ChiTietKeHoachSan_2` (`maHangHoa`),
  CONSTRAINT `fk_ChiTietKeHoachSan_1` FOREIGN KEY (`maKeHoach`) REFERENCES `kehoachsanxuat` (`maKeHoach`),
  CONSTRAINT `fk_ChiTietKeHoachSan_2` FOREIGN KEY (`maHangHoa`) REFERENCES `hanghoa` (`maHangHoa`),
  CONSTRAINT `ck_ChiTietKeHoachSan_1` CHECK (`loaiDong` in ('Nguyên liệu cần cấp','Thành phẩm dự kiến')),
  CONSTRAINT `ck_ChiTietKeHoachSan_2` CHECK (`soLuongKeHoach` > 0),
  CONSTRAINT `ck_ChiTietKeHoachSan_3` CHECK (`soLuongThucTe` >= 0),
  CONSTRAINT `ck_ChiTietKeHoachSan_4` CHECK (`donViTinh` in ('kg','bao','thùng'))
) ENGINE=InnoDB AUTO_INCREMENT=42 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chitietkehoachsanxuat`
--

LOCK TABLES `chitietkehoachsanxuat` WRITE;
/*!40000 ALTER TABLE `chitietkehoachsanxuat` DISABLE KEYS */;
INSERT INTO `chitietkehoachsanxuat` VALUES (1,'KHSX2611070001','HH01000001','Nguyên liệu cần cấp',250,300,'kg'),(2,'KHSX2611070001','HH02000001','Thành phẩm dự kiến',20,0,'bao'),(3,'KHSX2611070002','HH05000001','Nguyên liệu cần cấp',2,2,'bao'),(4,'KHSX2611070002','HH03000001','Thành phẩm dự kiến',80,82,'kg'),(5,'KHSX2611080001','HH01000003','Nguyên liệu cần cấp',20,0,'bao'),(6,'KHSX2611080001','HH05000002','Nguyên liệu cần cấp',3,0,'thùng'),(7,'KHSX2611080002','HH01000002','Nguyên liệu cần cấp',15,0,'bao'),(8,'KHSX2611090001','HH01000004','Nguyên liệu cần cấp',10,10,'bao'),(9,'KHSX2611090001','HH02000002','Thành phẩm dự kiến',10,10,'bao'),(10,'KHSX2611100001','HH01000001','Nguyên liệu cần cấp',500,0,'kg'),(11,'KHSX2611100001','HH02000001','Thành phẩm dự kiến',30,0,'bao'),(12,'KHSX2611110001','HH01000001','Nguyên liệu cần cấp',500,200,'kg'),(13,'KHSX2611110001','HH01000002','Nguyên liệu cần cấp',200,100,'kg'),(14,'KHSX2611110001','HH02000001','Thành phẩm dự kiến',25,0,'bao'),(15,'KHSX2611120001','HH01000003','Nguyên liệu cần cấp',300,0,'kg'),(16,'KHSX2611120001','HH03000001','Thành phẩm dự kiến',100,0,'kg'),(17,'KHSX2607100001','HH01000001','Nguyên liệu cần cấp',1000,1000,'kg'),(18,'KHSX2607100001','HH01000002','Nguyên liệu cần cấp',500,500,'kg'),(19,'KHSX2607100001','HH02000001','Thành phẩm dự kiến',60,60,'bao'),(20,'KHSX2607200002','HH01000003','Nguyên liệu cần cấp',800,400,'kg'),(21,'KHSX2607200002','HH02000003','Thành phẩm dự kiến',40,0,'bao'),(22,'KHSX2608100001','HH01000001','Nguyên liệu cần cấp',1000,1000,'kg'),(23,'KHSX2608100001','HH01000002','Nguyên liệu cần cấp',500,500,'kg'),(24,'KHSX2608100001','HH02000002','Thành phẩm dự kiến',60,60,'bao'),(25,'KHSX2608200002','HH01000003','Nguyên liệu cần cấp',800,400,'kg'),(26,'KHSX2608200002','HH02000003','Thành phẩm dự kiến',40,0,'bao'),(27,'KHSX2609100001','HH01000001','Nguyên liệu cần cấp',1000,1000,'kg'),(28,'KHSX2609100001','HH01000002','Nguyên liệu cần cấp',500,500,'kg'),(29,'KHSX2609100001','HH02000003','Thành phẩm dự kiến',60,60,'bao'),(30,'KHSX2609200002','HH01000003','Nguyên liệu cần cấp',800,400,'kg'),(31,'KHSX2609200002','HH02000003','Thành phẩm dự kiến',40,0,'bao'),(32,'KHSX2610107001','HH01000001','Nguyên liệu cần cấp',1000,1000,'kg'),(33,'KHSX2610107001','HH01000002','Nguyên liệu cần cấp',500,500,'kg'),(34,'KHSX2610107001','HH02000004','Thành phẩm dự kiến',60,60,'bao'),(35,'KHSX2610207002','HH01000003','Nguyên liệu cần cấp',800,400,'kg'),(36,'KHSX2610207002','HH02000003','Thành phẩm dự kiến',40,0,'bao'),(37,'KHSX2611108001','HH01000001','Nguyên liệu cần cấp',1000,1000,'kg'),(38,'KHSX2611108001','HH01000002','Nguyên liệu cần cấp',500,500,'kg'),(39,'KHSX2611108001','HH02000005','Thành phẩm dự kiến',60,60,'bao'),(40,'KHSX2611208002','HH01000003','Nguyên liệu cần cấp',800,400,'kg'),(41,'KHSX2611208002','HH02000003','Thành phẩm dự kiến',40,0,'bao');
/*!40000 ALTER TABLE `chitietkehoachsanxuat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chitietphieugiaoncc`
--

DROP TABLE IF EXISTS `chitietphieugiaoncc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chitietphieugiaoncc` (
  `maChiTietPhieuGiao` bigint(20) NOT NULL AUTO_INCREMENT,
  `maPhieuGiao` varchar(12) NOT NULL,
  `maHangHoa` varchar(10) NOT NULL,
  `soLoNCC` varchar(50) DEFAULT NULL,
  `ngaySanXuatNCC` date DEFAULT NULL,
  `hanSuDungNCC` date DEFAULT NULL,
  `soLuongGiao` double NOT NULL,
  `soLuongThucNhan` double DEFAULT NULL,
  `donViTinh` varchar(5) NOT NULL,
  `heSoQuyDoiApDung` double NOT NULL DEFAULT 1,
  PRIMARY KEY (`maChiTietPhieuGiao`),
  UNIQUE KEY `uq_ChiTietPhieuGiaoN_1` (`maPhieuGiao`,`maHangHoa`,`soLoNCC`),
  KEY `fk_ChiTietPhieuGiaoN_2` (`maHangHoa`),
  CONSTRAINT `fk_ChiTietPhieuGiaoN_1` FOREIGN KEY (`maPhieuGiao`) REFERENCES `phieugiaoncc` (`maPhieuGiao`),
  CONSTRAINT `fk_ChiTietPhieuGiaoN_2` FOREIGN KEY (`maHangHoa`) REFERENCES `hanghoa` (`maHangHoa`),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_1` CHECK (`ngaySanXuatNCC` is null or `hanSuDungNCC` is null or `hanSuDungNCC` >= `ngaySanXuatNCC`),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_2` CHECK (`soLuongGiao` > 0),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_3` CHECK (`soLuongThucNhan` is null or `soLuongThucNhan` >= 0),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_4` CHECK (`donViTinh` in ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietPhieuGiaoN_5` CHECK (`heSoQuyDoiApDung` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=82 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chitietphieugiaoncc`
--

LOCK TABLES `chitietphieugiaoncc` WRITE;
/*!40000 ALTER TABLE `chitietphieugiaoncc` DISABLE KEYS */;
INSERT INTO `chitietphieugiaoncc` VALUES (1,'PG2611010001','HH01000001','NGO-2611-A','2026-10-01','2027-02-01',12000,12000,'kg',1),(2,'PG2611010001','HH01000001','NGO-2611-B','2026-10-01','2027-02-01',1000,1000,'kg',1),(3,'PG2611010001','HH01000002','DAU-2611-A','2026-10-01','2027-02-01',100,100,'bao',50),(4,'PG2611020001','HH01000003','GAO-2611-A','2026-10-01','2027-02-01',80,80,'bao',40),(5,'PG2611020001','HH01000004','BOTCA-2611-A','2026-10-01','2027-02-01',40,40,'bao',25),(6,'PG2611020001','HH01000001','NGO-HSD-CU','2026-07-01','2026-10-20',300,300,'kg',1),(7,'PG2611020001','HH01000002','DAU-KHONGDAT','2026-10-01','2027-02-01',5,0,'bao',50),(8,'PG2611020002','HH05000001','PREMIX-2611-A','2026-10-01','2027-02-01',100,100,'bao',25),(9,'PG2611020002','HH05000002','MEN-2611-A','2026-10-01','2027-02-01',80,80,'thùng',5),(10,'PG2611020002','HH05000003','CHONGMOC-TAIKIEM','2026-10-01','2027-02-01',120,NULL,'kg',1),(11,'PG2611030001','HH04000001','BAO-2611-A','2026-10-01','2027-02-01',1000,1000,'bao',0.12),(12,'PG2611030001','HH04000002','THUNG-2611-A','2026-10-01','2027-02-01',400,400,'thùng',0.65),(13,'PG2611030002','HH01000001','NGO-2611-CANHAN','2026-09-15','2026-11-17',500,500,'kg',1),(14,'PG2611030002','HH01000001','NGO-2611-XUATHET','2026-10-01','2026-11-11',250,250,'kg',1),(15,'PG2611030002','HH01000001','NGO-2611-DUPHONG','2026-10-01','2027-02-01',2000,2000,'kg',1),(16,'PG2611040001','HH01000002','DAU-LOI-2611','2026-10-01','2027-02-01',6,0,'bao',50),(17,'PG2611050001','HH01000003','GAO-CHO-CAN','2026-10-01','2027-02-01',12,NULL,'bao',40),(18,'PG2611050001','HH01000004',NULL,'2026-10-01','2027-02-01',10,5,'bao',25),(19,'PG2611060001','HH01000002','DAU-CHO-XE','2026-10-01','2027-02-01',15,NULL,'bao',50),(20,'PG2610050010','HH01000005','SAN-2610-01','2026-09-20','2027-03-20',2000,2000,'kg',1),(21,'PG2610050010','HH01000015','BAP-2610-01','2026-09-22','2027-03-22',2000,2000,'kg',1),(22,'PG2610060011','HH01000006','BOTSAN-2610-01','2026-09-25','2027-03-25',2000,2000,'kg',1),(23,'PG2610080012','HH01000007','DAUTUONG-2610-01','2026-09-26','2027-03-26',3000,3000,'kg',1),(24,'PG2610100013','HH01000008','CAIDAU-2610-01','2026-09-28','2027-03-28',2000,2000,'kg',1),(25,'PG2610100013','HH01000009','HUONGDUONG-2610-01','2026-09-28','2027-03-28',1500,1500,'kg',1),(26,'PG2610100013','HH01000013','DAUNANH-2610-01','2026-09-29','2027-03-29',2000,2000,'kg',1),(27,'PG2610100013','HH01000014','DAUCO-2610-01','2026-09-29','2027-03-29',2000,2000,'kg',1),(28,'PG2610120014','HH01000010','BOTCA-2610-01','2026-09-30','2027-01-30',3000,3000,'kg',1),(29,'PG2610120014','HH01000011','THITXUONG-2610-01','2026-09-30','2027-01-30',2000,2000,'kg',1),(30,'PG2610120014','HH01000012','GIACAM-2610-01','2026-09-30','2027-01-30',1500,1500,'kg',1),(31,'PG2610200015','HH04000004','JUMBO-2610-01','2026-10-15','2028-10-15',500,500,'bao',2.5),(32,'PG2610210016','HH04000005','PE25-2610-01','2026-10-16','2028-10-16',20000,20000,'bao',0.05),(33,'PG2610210016','HH04000007','CARTON-2610-01','2026-10-16','2028-10-16',2500,2500,'thùng',0.4),(34,'PG2610210016','HH04000018','CHIMAY-2610-01','2026-10-16','2028-10-16',1200,1200,'kg',1),(35,'PG2610230017','HH05000003','PREMIX-TS-2610','2026-10-19','2027-04-19',40,40,'bao',25),(36,'PG2610220018','HH05000004','LYS-2610-01','2026-10-18','2027-04-18',80,80,'bao',25),(37,'PG2610220019','HH05000005','MET-2610-01','2026-10-18','2027-04-18',80,80,'bao',25),(38,'PG2610230020','HH05000006','PHYTASE-2610-01','2026-10-19','2027-04-19',60,60,'bao',25),(39,'PG2610240001','HH01000001','NGO-FEFO-2610','2026-06-01','2026-11-28',500,500,'kg',1),(40,'PG2610250001','HH01000001','NGO-CHOQC-01','2026-09-25','2027-03-25',1000,1000,'kg',1),(41,'PG2610240002','HH01000002','CAM-REJECT-01','2026-09-20','2027-01-20',500,500,'kg',1),(42,'PG2607040001','HH01000001','LOT-2607-01','2026-07-01','2027-01-01',10000,10000,'kg',1),(43,'PG2607040001','HH01000002','LOT-2607-02','2026-07-01','2027-01-01',5000,5000,'kg',1),(44,'PG2607070002','HH01000003','LOT-2607-03','2026-07-01','2027-01-01',8000,8000,'kg',1),(45,'PG2607070002','HH01000004','LOT-2607-04','2026-07-01','2027-01-01',4000,4000,'kg',1),(46,'PG2607100003','HH05000004','LOT-2607-01','2026-07-01','2027-01-01',200,200,'bao',25),(47,'PG2607100003','HH05000005','LOT-2607-02','2026-07-01','2027-01-01',150,150,'bao',25),(48,'PG2607130004','HH05000001','LOT-2607-01','2026-07-01','2027-01-01',5000,5000,'bao',1),(49,'PG2607130004','HH05000002','LOT-2607-02','2026-07-01','2027-01-01',3000,3000,'bao',1),(50,'PG2608040001','HH01000001','LOT-2608-01','2026-08-01','2027-02-01',10000,10000,'kg',1),(51,'PG2608040001','HH01000002','LOT-2608-02','2026-08-01','2027-02-01',5000,5000,'kg',1),(52,'PG2608070002','HH01000003','LOT-2608-03','2026-08-01','2027-02-01',8000,8000,'kg',1),(53,'PG2608070002','HH01000004','LOT-2608-04','2026-08-01','2027-02-01',4000,4000,'kg',1),(54,'PG2608100003','HH05000004','LOT-2608-01','2026-08-01','2027-02-01',200,200,'bao',25),(55,'PG2608100003','HH05000005','LOT-2608-02','2026-08-01','2027-02-01',150,150,'bao',25),(56,'PG2608130004','HH05000001','LOT-2608-01','2026-08-01','2027-02-01',5000,5000,'bao',1),(57,'PG2608130004','HH05000002','LOT-2608-02','2026-08-01','2027-02-01',3000,3000,'bao',1),(58,'PG2609040001','HH01000001','LOT-2609-01','2026-09-01','2027-03-01',10000,10000,'kg',1),(59,'PG2609040001','HH01000002','LOT-2609-02','2026-09-01','2027-03-01',5000,5000,'kg',1),(60,'PG2609070002','HH01000003','LOT-2609-03','2026-09-01','2027-03-01',8000,8000,'kg',1),(61,'PG2609070002','HH01000004','LOT-2609-04','2026-09-01','2027-03-01',4000,4000,'kg',1),(62,'PG2609100003','HH05000004','LOT-2609-01','2026-09-01','2027-03-01',200,200,'bao',25),(63,'PG2609100003','HH05000005','LOT-2609-02','2026-09-01','2027-03-01',150,150,'bao',25),(64,'PG2609130004','HH05000001','LOT-2609-01','2026-09-01','2027-03-01',5000,5000,'bao',1),(65,'PG2609130004','HH05000002','LOT-2609-02','2026-09-01','2027-03-01',3000,3000,'bao',1),(66,'PG2610047001','HH01000001','LOT-2610-01','2026-10-01','2027-04-01',10000,10000,'kg',1),(67,'PG2610047001','HH01000002','LOT-2610-02','2026-10-01','2027-04-01',5000,5000,'kg',1),(68,'PG2610077002','HH01000003','LOT-2610-03','2026-10-01','2027-04-01',8000,8000,'kg',1),(69,'PG2610077002','HH01000004','LOT-2610-04','2026-10-01','2027-04-01',4000,4000,'kg',1),(70,'PG2610107003','HH05000004','LOT-2610-01','2026-10-01','2027-04-01',200,200,'bao',25),(71,'PG2610107003','HH05000005','LOT-2610-02','2026-10-01','2027-04-01',150,150,'bao',25),(72,'PG2610137004','HH05000001','LOT-2610-01','2026-10-01','2027-04-01',5000,5000,'bao',1),(73,'PG2610137004','HH05000002','LOT-2610-02','2026-10-01','2027-04-01',3000,3000,'bao',1),(74,'PG2611048001','HH01000001','LOT-2611-01','2026-11-01','2027-05-01',10000,10000,'kg',1),(75,'PG2611048001','HH01000002','LOT-2611-02','2026-11-01','2027-05-01',5000,5000,'kg',1),(76,'PG2611078002','HH01000003','LOT-2611-03','2026-11-01','2027-05-01',8000,8000,'kg',1),(77,'PG2611078002','HH01000004','LOT-2611-04','2026-11-01','2027-05-01',4000,4000,'kg',1),(78,'PG2611108003','HH05000004','LOT-2611-01','2026-11-01','2027-05-01',200,200,'bao',25),(79,'PG2611108003','HH05000005','LOT-2611-02','2026-11-01','2027-05-01',150,150,'bao',25),(80,'PG2611138004','HH05000001','LOT-2611-01','2026-11-01','2027-05-01',5000,5000,'bao',1),(81,'PG2611138004','HH05000002','LOT-2611-02','2026-11-01','2027-05-01',3000,3000,'bao',1);
/*!40000 ALTER TABLE `chitietphieugiaoncc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chitietphieunhapkho`
--

DROP TABLE IF EXISTS `chitietphieunhapkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chitietphieunhapkho` (
  `maChiTietPhieuNhap` bigint(20) NOT NULL AUTO_INCREMENT,
  `maPhieuNhapKho` varchar(13) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `soLuongNhap` double NOT NULL,
  `donViTinh` varchar(5) NOT NULL,
  `heSoQuyDoiApDung` double NOT NULL DEFAULT 1,
  `soLuongChuanKg` double GENERATED ALWAYS AS (`soLuongNhap` * `heSoQuyDoiApDung`) STORED,
  PRIMARY KEY (`maChiTietPhieuNhap`),
  UNIQUE KEY `uq_ChiTietPhieuNhapK_1` (`maPhieuNhapKho`,`maLoHang`,`maViTri`),
  KEY `fk_ChiTietPhieuNhapK_2` (`maLoHang`),
  KEY `fk_ChiTietPhieuNhapK_3` (`maViTri`),
  CONSTRAINT `fk_ChiTietPhieuNhapK_1` FOREIGN KEY (`maPhieuNhapKho`) REFERENCES `phieunhapkho` (`maPhieuNhapKho`),
  CONSTRAINT `fk_ChiTietPhieuNhapK_2` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_ChiTietPhieuNhapK_3` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `ck_ChiTietPhieuNhapK_1` CHECK (`soLuongNhap` > 0),
  CONSTRAINT `ck_ChiTietPhieuNhapK_2` CHECK (`donViTinh` in ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietPhieuNhapK_3` CHECK (`heSoQuyDoiApDung` > 0),
  CONSTRAINT `ck_ChiTietPhieuNhapK_4` CHECK (`donViTinh` <> 'kg' or `heSoQuyDoiApDung` = 1)
) ENGINE=InnoDB AUTO_INCREMENT=91 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chitietphieunhapkho`
--

LOCK TABLES `chitietphieunhapkho` WRITE;
/*!40000 ALTER TABLE `chitietphieunhapkho` DISABLE KEYS */;
INSERT INTO `chitietphieunhapkho` VALUES (1,'PNK2611010001','LO2611010001','VT010101010001',7000,'kg',1,7000),(2,'PNK2611010001','LO2611010001','VT010102010002',5000,'kg',1,5000),(3,'PNK2611010001','LO2611010002','VT010201010003',1000,'kg',1,1000),(4,'PNK2611010001','LO2611010003','VT010202010004',100,'bao',50,5000),(5,'PNK2611020001','LO2611020001','VT010301010005',80,'bao',40,3200),(6,'PNK2611020001','LO2611020002','VT010202010004',40,'bao',25,1000),(7,'PNK2611020001','LO2611020003','VT010302010006',300,'kg',1,300),(8,'PNK2611020002','LO2611020005','VT010101010043',100,'bao',25,2500),(9,'PNK2611020002','LO2611020006','VT010102010044',80,'thùng',5,400),(10,'PNK2611030001','LO2611030001','VT010101010061',1000,'bao',0.12,120),(11,'PNK2611030001','LO2611030002','VT010102010062',400,'thùng',0.65,260),(12,'PNK2611030002','LO2611030003','VT010201010003',500,'kg',1,500),(13,'PNK2611030002','LO2611030004','VT010201010003',250,'kg',1,250),(14,'PNK2611030003','LO2611030005','VT010102010080',2000,'kg',1,2000),(15,'PNK2611050001','LO2611050002','VT010101010019',200,'bao',20,4000),(16,'PNK2611050001','LO2611050003','VT010102010020',120,'bao',25,3000),(17,'PNK2611050002','LO2611050004','VT010101010079',600,'kg',1,600),(18,'PNK2611050002','LO2611050005','VT010101010079',50,'kg',1,50),(19,'PNK2611060001','LO2611060001','VT010101010019',5,'bao',20,100),(20,'PNK2610050011','LO2610050024','VT010102010002',2000,'kg',1,2000),(21,'PNK2610050011','LO2610050025','VT010202010004',2000,'kg',1,2000),(22,'PNK2610060012','LO2610060026','VT010102010002',2000,'kg',1,2000),(23,'PNK2610080013','LO2610080027','VT010201010003',3000,'kg',1,3000),(24,'PNK2610100014','LO2610100028','VT010201010003',2000,'kg',1,2000),(25,'PNK2610100014','LO2610100029','VT010201010003',1500,'kg',1,1500),(26,'PNK2610100014','LO2610100030','VT010301010005',2000,'kg',1,2000),(27,'PNK2610100014','LO2610100031','VT010301010005',2000,'kg',1,2000),(28,'PNK2610120015','LO2610120032','VT010302010006',3000,'kg',1,3000),(29,'PNK2610120015','LO2610120033','VT010302010006',2000,'kg',1,2000),(30,'PNK2610120015','LO2610120034','VT010302010006',1500,'kg',1,1500),(31,'PNK2610200016','LO2610200035','VT010101010061',500,'bao',2.5,1250),(32,'PNK2610210017','LO2610210036','VT010102010062',20000,'bao',0.05,1000),(33,'PNK2610210017','LO2610210037','VT010201010063',2500,'thùng',0.4,1000),(34,'PNK2610210017','LO2610210038','VT010202010064',1200,'kg',1,1200),(35,'PNK2610230018','LO2610230039','VT010101010043',40,'bao',25,1000),(36,'PNK2610220019','LO2610220040','VT010102010044',80,'bao',25,2000),(37,'PNK2610220020','LO2610220041','VT010201010045',80,'bao',25,2000),(38,'PNK2610230021','LO2610230042','VT010202010046',60,'bao',25,1500),(39,'PNK2610140022','LO2610140043','VT010102010020',70,'bao',25,1750),(40,'PNK2610140022','LO2610140044','VT010201010021',80,'bao',25,2000),(41,'PNK2610150023','LO2610150045','VT010201010021',80,'bao',25,2000),(42,'PNK2610150023','LO2610150046','VT010202010022',80,'bao',25,2000),(43,'PNK2610160024','LO2610160047','VT010202010022',80,'bao',25,2000),(44,'PNK2610160024','LO2610160048','VT010301010023',80,'bao',25,2000),(45,'PNK2610170025','LO2610170049','VT010301010023',50,'bao',40,2000),(46,'PNK2610170025','LO2610170050','VT010302010024',50,'bao',40,2000),(47,'PNK2610180026','LO2610180051','VT010302010024',50,'bao',25,1250),(48,'PNK2610180026','LO2610180052','VT010302010024',50,'bao',25,1250),(49,'PNK2610190027','LO2610190053','VT010101010079',3000,'kg',1,3000),(50,'PNK2610190027','LO2610190054','VT010102010080',3000,'kg',1,3000),(51,'PNK2610190027','LO2610190055','VT010201010081',3500,'kg',1,3500),(52,'PNK2610190027','LO2610190056','VT010202010082',3000,'kg',1,3000),(53,'PNK2610190027','LO2610190057','VT010301010083',3000,'kg',1,3000),(54,'PNK2610240001','LO2610240001','VT010101010001',500,'kg',1,500),(55,'PNK2610240002','LO2610240002','VT010101010019',20,'bao',20,400),(56,'PNK2607040001','LO2607040001','VT010101010001',10000,'kg',1,10000),(57,'PNK2607040001','LO2607040002','VT010102010002',5000,'kg',1,5000),(58,'PNK2607070002','LO2607070003','VT010201010003',8000,'kg',1,8000),(59,'PNK2607070002','LO2607070004','VT010202010004',4000,'kg',1,4000),(60,'PNK2607100003','LO2607100005','VT010202010046',200,'bao',25,5000),(61,'PNK2607130004','LO2607130007','VT010201010045',5000,'bao',1,5000),(62,'PNK2607160090','LO2607160090','VT010101010019',500,'bao',25,12500),(63,'PNK2608040001','LO2608040001','VT010101010001',10000,'kg',1,10000),(64,'PNK2608040001','LO2608040002','VT010102010002',5000,'kg',1,5000),(65,'PNK2608070002','LO2608070003','VT010201010003',8000,'kg',1,8000),(66,'PNK2608070002','LO2608070004','VT010202010004',4000,'kg',1,4000),(67,'PNK2608100003','LO2608100005','VT010202010046',200,'bao',25,5000),(68,'PNK2608130004','LO2608130007','VT010201010045',5000,'bao',1,5000),(69,'PNK2608160090','LO2608160090','VT010102010020',500,'bao',25,12500),(70,'PNK2609040001','LO2609040001','VT010101010001',10000,'kg',1,10000),(71,'PNK2609040001','LO2609040002','VT010102010002',5000,'kg',1,5000),(72,'PNK2609070002','LO2609070003','VT010201010003',8000,'kg',1,8000),(73,'PNK2609070002','LO2609070004','VT010202010004',4000,'kg',1,4000),(74,'PNK2609100003','LO2609100005','VT010202010046',200,'bao',25,5000),(75,'PNK2609130004','LO2609130007','VT010201010045',5000,'bao',1,5000),(76,'PNK2609160090','LO2609160090','VT010201010021',500,'bao',25,12500),(77,'PNK2610047001','LO2610047001','VT010101010001',10000,'kg',1,10000),(78,'PNK2610047001','LO2610047002','VT010102010002',5000,'kg',1,5000),(79,'PNK2610077002','LO2610077003','VT010201010003',8000,'kg',1,8000),(80,'PNK2610077002','LO2610077004','VT010202010004',4000,'kg',1,4000),(81,'PNK2610107003','LO2610107005','VT010202010046',200,'bao',25,5000),(82,'PNK2610137004','LO2610137007','VT010201010045',5000,'bao',1,5000),(83,'PNK2610167090','LO2610167090','VT010202010022',500,'bao',25,12500),(84,'PNK2611048001','LO2611048001','VT010101010001',10000,'kg',1,10000),(85,'PNK2611048001','LO2611048002','VT010102010002',5000,'kg',1,5000),(86,'PNK2611078002','LO2611078003','VT010201010003',8000,'kg',1,8000),(87,'PNK2611078002','LO2611078004','VT010202010004',4000,'kg',1,4000),(88,'PNK2611108003','LO2611108005','VT010202010046',200,'bao',25,5000),(89,'PNK2611138004','LO2611138007','VT010201010045',5000,'bao',1,5000),(90,'PNK2611168090','LO2611168090','VT010301010023',500,'bao',25,12500);
/*!40000 ALTER TABLE `chitietphieunhapkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chitietphieuxuatkho`
--

DROP TABLE IF EXISTS `chitietphieuxuatkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chitietphieuxuatkho` (
  `maChiTietPhieuXuat` bigint(20) NOT NULL AUTO_INCREMENT,
  `maPhieuXuat` varchar(13) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `soLuongXuat` double NOT NULL,
  `donViTinh` varchar(5) NOT NULL,
  `heSoQuyDoiApDung` double NOT NULL DEFAULT 1,
  `soLuongChuanKg` double GENERATED ALWAYS AS (`soLuongXuat` * `heSoQuyDoiApDung`) STORED,
  PRIMARY KEY (`maChiTietPhieuXuat`),
  UNIQUE KEY `uq_ChiTietPhieuXuatK_1` (`maPhieuXuat`,`maLoHang`,`maViTri`),
  KEY `fk_ChiTietPhieuXuatK_2` (`maLoHang`),
  KEY `fk_ChiTietPhieuXuatK_3` (`maViTri`),
  CONSTRAINT `fk_ChiTietPhieuXuatK_1` FOREIGN KEY (`maPhieuXuat`) REFERENCES `phieuxuatkho` (`maPhieuXuat`),
  CONSTRAINT `fk_ChiTietPhieuXuatK_2` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_ChiTietPhieuXuatK_3` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `ck_ChiTietPhieuXuatK_1` CHECK (`soLuongXuat` > 0),
  CONSTRAINT `ck_ChiTietPhieuXuatK_2` CHECK (`donViTinh` in ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietPhieuXuatK_3` CHECK (`heSoQuyDoiApDung` > 0),
  CONSTRAINT `ck_ChiTietPhieuXuatK_4` CHECK (`donViTinh` <> 'kg' or `heSoQuyDoiApDung` = 1)
) ENGINE=InnoDB AUTO_INCREMENT=39 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chitietphieuxuatkho`
--

LOCK TABLES `chitietphieuxuatkho` WRITE;
/*!40000 ALTER TABLE `chitietphieuxuatkho` DISABLE KEYS */;
INSERT INTO `chitietphieuxuatkho` VALUES (1,'PXK2611060001','LO2611030004','VT010201010003',250,'kg',1,250),(2,'PXK2611070001','LO2611030003','VT010201010003',500,'kg',1,500),(3,'PXK2611070002','LO2611050002','VT010101010019',10,'bao',20,200),(4,'PXK2611080001','LO2611030002','VT010102010062',50,'thùng',0.65,32.5),(5,'PXK2611080002','LO2611010002','VT010201010003',300,'kg',1,300),(6,'PXK2611090001','LO2611010003','VT010202010004',10,'bao',50,500),(7,'PXK2611090002','LO2611050005','VT010101010079',50,'kg',1,50),(8,'PXK2611090003','LO2611050002','VT010101010019',30,'bao',20,600),(9,'PXK2611090004','LO2611050002','VT010101010019',10,'bao',20,200),(10,'PXK2611100001','LO2611010001','VT010101010001',100,'kg',1,100),(11,'PXK2611100001','LO2611010003','VT010202010004',50,'kg',1,50),(12,'PXK2611100002','LO2611010001','VT010102010002',200,'kg',1,200),(13,'PXK2611100003','LO2611020002','VT010202010004',50,'kg',1,50),(14,'PXK2607180001','LO2607160090','VT010101010019',50,'bao',25,1250),(15,'PXK2607180005','LO2607040001','VT010101010001',200,'kg',1,200),(16,'PXK2607200002','LO2607160090','VT010101010019',50,'bao',25,1250),(17,'PXK2607210003','LO2607040001','VT010101010001',1000,'kg',1,1000),(18,'PXK2607220004','LO2607040002','VT010102010002',50,'kg',1,50),(19,'PXK2608180001','LO2608160090','VT010102010020',50,'bao',25,1250),(20,'PXK2608180005','LO2608040001','VT010101010001',200,'kg',1,200),(21,'PXK2608200002','LO2608160090','VT010102010020',50,'bao',25,1250),(22,'PXK2608210003','LO2608040001','VT010101010001',1000,'kg',1,1000),(23,'PXK2608220004','LO2608040002','VT010102010002',50,'kg',1,50),(24,'PXK2609180001','LO2609160090','VT010201010021',50,'bao',25,1250),(25,'PXK2609180005','LO2609040001','VT010101010001',200,'kg',1,200),(26,'PXK2609200002','LO2609160090','VT010201010021',50,'bao',25,1250),(27,'PXK2609210003','LO2609040001','VT010101010001',1000,'kg',1,1000),(28,'PXK2609220004','LO2609040002','VT010102010002',50,'kg',1,50),(29,'PXK2610187001','LO2610167090','VT010202010022',50,'bao',25,1250),(30,'PXK2610187005','LO2610047001','VT010101010001',200,'kg',1,200),(31,'PXK2610207002','LO2610167090','VT010202010022',50,'bao',25,1250),(32,'PXK2610217003','LO2610047001','VT010101010001',1000,'kg',1,1000),(33,'PXK2610227004','LO2610047002','VT010102010002',50,'kg',1,50),(34,'PXK2611188001','LO2611168090','VT010301010023',50,'bao',25,1250),(35,'PXK2611188005','LO2611048001','VT010101010001',200,'kg',1,200),(36,'PXK2611208002','LO2611168090','VT010301010023',50,'bao',25,1250),(37,'PXK2611218003','LO2611048001','VT010101010001',1000,'kg',1,1000),(38,'PXK2611228004','LO2611048002','VT010102010002',50,'kg',1,50);
/*!40000 ALTER TABLE `chitietphieuxuatkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chitietyeucaunhapkho`
--

DROP TABLE IF EXISTS `chitietyeucaunhapkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chitietyeucaunhapkho` (
  `maChiTietYeuCauNhap` bigint(20) NOT NULL AUTO_INCREMENT,
  `maYeuCauNhap` varchar(14) NOT NULL,
  `maHangHoa` varchar(10) NOT NULL,
  `soLuongYeuCau` double NOT NULL,
  `donViTinh` varchar(5) NOT NULL,
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maChiTietYeuCauNhap`),
  UNIQUE KEY `uq_ChiTietYeuCauNhap_1` (`maYeuCauNhap`,`maHangHoa`),
  KEY `fk_ChiTietYeuCauNhap_2` (`maHangHoa`),
  CONSTRAINT `fk_ChiTietYeuCauNhap_1` FOREIGN KEY (`maYeuCauNhap`) REFERENCES `phieuyeucaunhapkho` (`maYeuCauNhap`),
  CONSTRAINT `fk_ChiTietYeuCauNhap_2` FOREIGN KEY (`maHangHoa`) REFERENCES `hanghoa` (`maHangHoa`),
  CONSTRAINT `ck_ChiTietYeuCauNhap_1` CHECK (`soLuongYeuCau` > 0),
  CONSTRAINT `ck_ChiTietYeuCauNhap_2` CHECK (`donViTinh` in ('kg','bao','thùng'))
) ENGINE=InnoDB AUTO_INCREMENT=100 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chitietyeucaunhapkho`
--

LOCK TABLES `chitietyeucaunhapkho` WRITE;
/*!40000 ALTER TABLE `chitietyeucaunhapkho` DISABLE KEYS */;
INSERT INTO `chitietyeucaunhapkho` VALUES (1,'YCNK2611010001','HH01000001',13000,'kg','Dòng yêu cầu nhập main'),(2,'YCNK2611010001','HH01000002',100,'bao','Dòng yêu cầu nhập main'),(3,'YCNK2611020001','HH01000003',80,'bao','Dòng yêu cầu nhập extra'),(4,'YCNK2611020001','HH01000004',40,'bao','Dòng yêu cầu nhập extra'),(5,'YCNK2611020001','HH01000001',300,'kg','Dòng yêu cầu nhập extra'),(6,'YCNK2611020002','HH05000001',100,'bao','Dòng yêu cầu nhập add'),(7,'YCNK2611020002','HH05000002',80,'thùng','Dòng yêu cầu nhập add'),(8,'YCNK2611030001','HH04000001',1000,'bao','Dòng yêu cầu nhập pkg'),(9,'YCNK2611030001','HH04000002',400,'thùng','Dòng yêu cầu nhập pkg'),(10,'YCNK2611030002','HH01000001',2750,'kg','Dòng yêu cầu nhập new'),(11,'YCNK2611050001','HH02000001',200,'bao','Dòng yêu cầu nhập finished'),(12,'YCNK2611050001','HH02000002',120,'bao','Dòng yêu cầu nhập finished'),(13,'YCNK2611050002','HH03000001',650,'kg','Dòng yêu cầu nhập semi'),(14,'YCNK2611060001','HH02000001',5,'bao','Dòng yêu cầu nhập pendingPutaway'),(15,'YCNK2611060002','HH01000003',12,'bao','Dòng yêu cầu nhập awaitQC'),(16,'YCNK2611060003','HH03000001',100,'kg','Dòng yêu cầu nhập cancelImport'),(17,'YCNK2610050011','HH01000005',2000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(18,'YCNK2610050011','HH01000015',2000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(19,'YCNK2610060012','HH01000006',2000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(20,'YCNK2610080013','HH01000007',3000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(21,'YCNK2610100014','HH01000008',2000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(22,'YCNK2610100014','HH01000009',1500,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(23,'YCNK2610100014','HH01000013',2000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(24,'YCNK2610100014','HH01000014',2000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(25,'YCNK2610120015','HH01000010',3000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(26,'YCNK2610120015','HH01000011',2000,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(27,'YCNK2610120015','HH01000012',1500,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(28,'YCNK2610200016','HH04000004',500,'bao','Yêu cầu nhập theo kết quả kiểm định đạt'),(29,'YCNK2610210017','HH04000005',20000,'bao','Yêu cầu nhập theo kết quả kiểm định đạt'),(30,'YCNK2610210017','HH04000007',2500,'thùng','Yêu cầu nhập theo kết quả kiểm định đạt'),(31,'YCNK2610210017','HH04000018',1200,'kg','Yêu cầu nhập theo kết quả kiểm định đạt'),(32,'YCNK2610230018','HH05000003',40,'bao','Yêu cầu nhập theo kết quả kiểm định đạt'),(33,'YCNK2610220019','HH05000004',80,'bao','Yêu cầu nhập theo kết quả kiểm định đạt'),(34,'YCNK2610220020','HH05000005',80,'bao','Yêu cầu nhập theo kết quả kiểm định đạt'),(35,'YCNK2610230021','HH05000006',60,'bao','Yêu cầu nhập theo kết quả kiểm định đạt'),(36,'YCNK2610140022','HH02000003',70,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(37,'YCNK2610140022','HH02000004',80,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(38,'YCNK2610150023','HH02000007',80,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(39,'YCNK2610150023','HH02000008',80,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(40,'YCNK2610160024','HH02000009',80,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(41,'YCNK2610160024','HH02000010',80,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(42,'YCNK2610170025','HH02000012',50,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(43,'YCNK2610170025','HH02000013',50,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(44,'YCNK2610180026','HH02000014',50,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(45,'YCNK2610180026','HH02000015',50,'bao','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(46,'YCNK2610190027','HH03000002',3000,'kg','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(47,'YCNK2610190027','HH03000004',3000,'kg','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(48,'YCNK2610190027','HH03000007',3500,'kg','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(49,'YCNK2610190027','HH03000008',3000,'kg','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(50,'YCNK2610190027','HH03000009',3000,'kg','Yêu cầu nhập kho thành phẩm đạt chuẩn'),(51,'YCNK2610240001','HH01000001',500,'kg','Lô cận hạn 28/11/2026'),(52,'YCNK2610240002','HH02000001',20,'bao','Lô cám heo cận hạn 05/12/2026'),(53,'YCNK2611060004','HH01000001',300,'kg','Ngô hạt kiểm định không đạt'),(54,'YCNK2611060005','HH03000001',50,'kg','Thức ăn thủy sản chờ nhập'),(55,'YCNK2607040001','HH01000001',10000,'kg','Yêu cầu nhập Ngô hạt vàng Mỹ'),(56,'YCNK2607040001','HH01000002',5000,'kg','Yêu cầu nhập Khô đậu nành Brazil'),(57,'YCNK2607070002','HH01000003',8000,'kg','Yêu cầu nhập Bột mì lúa mì'),(58,'YCNK2607070002','HH01000004',4000,'kg','Yêu cầu nhập Bột cá biển 60% đạm'),(59,'YCNK2607100003','HH05000004',200,'bao','Yêu cầu nhập L-Lysine HCL 98.5%'),(60,'YCNK2607100003','HH05000005',150,'bao','Yêu cầu nhập DL-Methionine 99%'),(61,'YCNK2607130004','HH05000001',5000,'bao','Yêu cầu nhập Premix vitamin heo'),(62,'YCNK2607130004','HH05000002',3000,'bao','Yêu cầu nhập Bao PP tráng màng 50kg'),(63,'YCNK2607160090','HH02000001',500,'bao','Nhập 500 bao thành phẩm'),(64,'YCNK2608040001','HH01000001',10000,'kg','Yêu cầu nhập Ngô hạt vàng Mỹ'),(65,'YCNK2608040001','HH01000002',5000,'kg','Yêu cầu nhập Khô đậu nành Brazil'),(66,'YCNK2608070002','HH01000003',8000,'kg','Yêu cầu nhập Bột mì lúa mì'),(67,'YCNK2608070002','HH01000004',4000,'kg','Yêu cầu nhập Bột cá biển 60% đạm'),(68,'YCNK2608100003','HH05000004',200,'bao','Yêu cầu nhập L-Lysine HCL 98.5%'),(69,'YCNK2608100003','HH05000005',150,'bao','Yêu cầu nhập DL-Methionine 99%'),(70,'YCNK2608130004','HH05000001',5000,'bao','Yêu cầu nhập Premix vitamin heo'),(71,'YCNK2608130004','HH05000002',3000,'bao','Yêu cầu nhập Bao PP tráng màng 50kg'),(72,'YCNK2608160090','HH02000002',500,'bao','Nhập 500 bao thành phẩm'),(73,'YCNK2609040001','HH01000001',10000,'kg','Yêu cầu nhập Ngô hạt vàng Mỹ'),(74,'YCNK2609040001','HH01000002',5000,'kg','Yêu cầu nhập Khô đậu nành Brazil'),(75,'YCNK2609070002','HH01000003',8000,'kg','Yêu cầu nhập Bột mì lúa mì'),(76,'YCNK2609070002','HH01000004',4000,'kg','Yêu cầu nhập Bột cá biển 60% đạm'),(77,'YCNK2609100003','HH05000004',200,'bao','Yêu cầu nhập L-Lysine HCL 98.5%'),(78,'YCNK2609100003','HH05000005',150,'bao','Yêu cầu nhập DL-Methionine 99%'),(79,'YCNK2609130004','HH05000001',5000,'bao','Yêu cầu nhập Premix vitamin heo'),(80,'YCNK2609130004','HH05000002',3000,'bao','Yêu cầu nhập Bao PP tráng màng 50kg'),(81,'YCNK2609160090','HH02000003',500,'bao','Nhập 500 bao thành phẩm'),(82,'YCNK2610047001','HH01000001',10000,'kg','Yêu cầu nhập Ngô hạt vàng Mỹ'),(83,'YCNK2610047001','HH01000002',5000,'kg','Yêu cầu nhập Khô đậu nành Brazil'),(84,'YCNK2610077002','HH01000003',8000,'kg','Yêu cầu nhập Bột mì lúa mì'),(85,'YCNK2610077002','HH01000004',4000,'kg','Yêu cầu nhập Bột cá biển 60% đạm'),(86,'YCNK2610107003','HH05000004',200,'bao','Yêu cầu nhập L-Lysine HCL 98.5%'),(87,'YCNK2610107003','HH05000005',150,'bao','Yêu cầu nhập DL-Methionine 99%'),(88,'YCNK2610137004','HH05000001',5000,'bao','Yêu cầu nhập Premix vitamin heo'),(89,'YCNK2610137004','HH05000002',3000,'bao','Yêu cầu nhập Bao PP tráng màng 50kg'),(90,'YCNK2610167090','HH02000004',500,'bao','Nhập 500 bao thành phẩm'),(91,'YCNK2611048001','HH01000001',10000,'kg','Yêu cầu nhập Ngô hạt vàng Mỹ'),(92,'YCNK2611048001','HH01000002',5000,'kg','Yêu cầu nhập Khô đậu nành Brazil'),(93,'YCNK2611078002','HH01000003',8000,'kg','Yêu cầu nhập Bột mì lúa mì'),(94,'YCNK2611078002','HH01000004',4000,'kg','Yêu cầu nhập Bột cá biển 60% đạm'),(95,'YCNK2611108003','HH05000004',200,'bao','Yêu cầu nhập L-Lysine HCL 98.5%'),(96,'YCNK2611108003','HH05000005',150,'bao','Yêu cầu nhập DL-Methionine 99%'),(97,'YCNK2611138004','HH05000001',5000,'bao','Yêu cầu nhập Premix vitamin heo'),(98,'YCNK2611138004','HH05000002',3000,'bao','Yêu cầu nhập Bao PP tráng màng 50kg'),(99,'YCNK2611168090','HH02000005',500,'bao','Nhập 500 bao thành phẩm');
/*!40000 ALTER TABLE `chitietyeucaunhapkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `chitietyeucauxuatkho`
--

DROP TABLE IF EXISTS `chitietyeucauxuatkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `chitietyeucauxuatkho` (
  `maChiTietYeuCauXuat` bigint(20) NOT NULL AUTO_INCREMENT,
  `maYeuCauXuat` varchar(14) NOT NULL,
  `maHangHoa` varchar(10) NOT NULL,
  `soLuongYeuCau` double NOT NULL,
  `soLuongDaGiu` double NOT NULL DEFAULT 0,
  `soLuongThucXuat` double NOT NULL DEFAULT 0,
  `donViTinh` varchar(5) NOT NULL,
  PRIMARY KEY (`maChiTietYeuCauXuat`),
  UNIQUE KEY `uq_ChiTietYeuCauXuat_1` (`maYeuCauXuat`,`maHangHoa`),
  KEY `fk_ChiTietYeuCauXuat_2` (`maHangHoa`),
  CONSTRAINT `fk_ChiTietYeuCauXuat_1` FOREIGN KEY (`maYeuCauXuat`) REFERENCES `phieuyeucauxuatkho` (`maYeuCauXuat`),
  CONSTRAINT `fk_ChiTietYeuCauXuat_2` FOREIGN KEY (`maHangHoa`) REFERENCES `hanghoa` (`maHangHoa`),
  CONSTRAINT `ck_ChiTietYeuCauXuat_1` CHECK (`soLuongYeuCau` > 0),
  CONSTRAINT `ck_ChiTietYeuCauXuat_2` CHECK (`soLuongDaGiu` >= 0),
  CONSTRAINT `ck_ChiTietYeuCauXuat_3` CHECK (`soLuongThucXuat` >= 0),
  CONSTRAINT `ck_ChiTietYeuCauXuat_4` CHECK (`donViTinh` in ('kg','bao','thùng')),
  CONSTRAINT `ck_ChiTietYeuCauXuat_5` CHECK (`soLuongDaGiu` + `soLuongThucXuat` <= `soLuongYeuCau`)
) ENGINE=InnoDB AUTO_INCREMENT=61 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `chitietyeucauxuatkho`
--

LOCK TABLES `chitietyeucauxuatkho` WRITE;
/*!40000 ALTER TABLE `chitietyeucauxuatkho` DISABLE KEYS */;
INSERT INTO `chitietyeucauxuatkho` VALUES (1,'YCXK2611060001','HH01000001',250,0,250,'kg'),(2,'YCXK2611070001','HH01000001',500,0,500,'kg'),(3,'YCXK2611070002','HH02000001',10,0,10,'bao'),(4,'YCXK2611080001','HH02000001',20,10,0,'bao'),(5,'YCXK2611080002','HH02000002',20,20,0,'bao'),(6,'YCXK2611080003','HH01000003',20,0,0,'bao'),(7,'YCXK2611080004','HH04000001',30,0,0,'bao'),(8,'YCXK2611080005','HH02000001',10,0,0,'bao'),(9,'YCXK2611080006','HH01000001',400,400,0,'kg'),(10,'YCXK2611080007','HH01000001',300,0,300,'kg'),(11,'YCXK2611080008','HH01000003',10,0,0,'bao'),(12,'YCXK2611090001','HH01000002',10,0,10,'bao'),(13,'YCXK2611090002','HH01000004',3,0,0,'bao'),(14,'YCXK2611090003','HH03000001',50,0,50,'kg'),(15,'YCXK2611090004','HH01000004',10,0,0,'bao'),(16,'YCXK2611080009','HH04000002',50,0,50,'thùng'),(17,'YCXK2611090005','HH02000001',30,0,30,'bao'),(18,'YCXK2611090006','HH01000001',50,0,0,'kg'),(19,'YCXK2611090006','HH05000001',5,0,0,'bao'),(20,'YCXK2611100001','HH01000001',100,0,100,'kg'),(21,'YCXK2611100001','HH01000002',50,0,50,'kg'),(22,'YCXK2611100002','HH01000001',200,0,200,'kg'),(23,'YCXK2611100003','HH01000004',50,0,50,'kg'),(24,'YCXK2611100004','HH01000003',100,0,0,'kg'),(25,'YCXK2611100004','HH05000001',2,0,0,'bao'),(26,'YCXK2607180001','HH02000001',50,0,50,'bao'),(27,'YCXK2607180001','HH01000001',200,0,200,'kg'),(28,'YCXK2607200002','HH02000001',50,0,50,'bao'),(29,'YCXK2607210003','HH01000001',1000,0,1000,'kg'),(30,'YCXK2607220004','HH01000002',50,0,50,'kg'),(31,'YCXK2607230005','HH02000001',30,0,0,'bao'),(32,'YCXK2607230005','HH01000001',100,0,0,'kg'),(33,'YCXK2608180001','HH02000002',50,0,50,'bao'),(34,'YCXK2608180001','HH01000001',200,0,200,'kg'),(35,'YCXK2608200002','HH02000002',50,0,50,'bao'),(36,'YCXK2608210003','HH01000001',1000,0,1000,'kg'),(37,'YCXK2608220004','HH01000002',50,0,50,'kg'),(38,'YCXK2608230005','HH02000002',30,0,0,'bao'),(39,'YCXK2608230005','HH01000001',100,0,0,'kg'),(40,'YCXK2609180001','HH02000003',50,0,50,'bao'),(41,'YCXK2609180001','HH01000001',200,0,200,'kg'),(42,'YCXK2609200002','HH02000003',50,0,50,'bao'),(43,'YCXK2609210003','HH01000001',1000,0,1000,'kg'),(44,'YCXK2609220004','HH01000002',50,0,50,'kg'),(45,'YCXK2609230005','HH02000003',30,0,0,'bao'),(46,'YCXK2609230005','HH01000001',100,0,0,'kg'),(47,'YCXK2610187001','HH02000004',50,0,50,'bao'),(48,'YCXK2610187001','HH01000001',200,0,200,'kg'),(49,'YCXK2610207002','HH02000004',50,0,50,'bao'),(50,'YCXK2610217003','HH01000001',1000,0,1000,'kg'),(51,'YCXK2610227004','HH01000002',50,0,50,'kg'),(52,'YCXK2610237005','HH02000004',30,0,0,'bao'),(53,'YCXK2610237005','HH01000001',100,0,0,'kg'),(54,'YCXK2611188001','HH02000005',50,0,50,'bao'),(55,'YCXK2611188001','HH01000001',200,0,200,'kg'),(56,'YCXK2611208002','HH02000005',50,0,50,'bao'),(57,'YCXK2611218003','HH01000001',1000,0,1000,'kg'),(58,'YCXK2611228004','HH01000002',50,0,50,'kg'),(59,'YCXK2611238005','HH02000005',30,0,0,'bao'),(60,'YCXK2611238005','HH01000001',100,0,0,'kg');
/*!40000 ALTER TABLE `chitietyeucauxuatkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `dexuatlohang`
--

DROP TABLE IF EXISTS `dexuatlohang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `dexuatlohang` (
  `maDeXuat` varchar(16) NOT NULL,
  `maYeuCauXuat` varchar(14) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `soLuongDeXuat` double NOT NULL,
  `soLuongThucLay` double DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đã giữ chỗ',
  `ngayDeXuat` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`maDeXuat`),
  UNIQUE KEY `uq_DeXuatLoHang_1` (`maYeuCauXuat`,`maLoHang`,`maViTri`),
  KEY `fk_DeXuatLoHang_3` (`maViTri`),
  KEY `idx_DXLH_lo_vitri` (`maLoHang`,`maViTri`,`trangThai`),
  KEY `idx_DXLH_yc_tt` (`maYeuCauXuat`,`trangThai`),
  CONSTRAINT `fk_DeXuatLoHang_1` FOREIGN KEY (`maYeuCauXuat`) REFERENCES `phieuyeucauxuatkho` (`maYeuCauXuat`),
  CONSTRAINT `fk_DeXuatLoHang_2` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_DeXuatLoHang_3` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `ck_DeXuatLoHang_1` CHECK (`maDeXuat` regexp '^DXLH[0-9]{12}$'),
  CONSTRAINT `ck_DeXuatLoHang_2` CHECK (`soLuongDeXuat` > 0),
  CONSTRAINT `ck_DeXuatLoHang_3` CHECK (`soLuongThucLay` >= 0),
  CONSTRAINT `ck_DeXuatLoHang_4` CHECK (`trangThai` in ('Đã giữ chỗ','Đã xuất','Đã giải phóng')),
  CONSTRAINT `ck_DeXuatLoHang_5` CHECK (`soLuongThucLay` is null or `soLuongThucLay` <= `soLuongDeXuat`),
  CONSTRAINT `ck_DeXuatLoHang_6` CHECK (`trangThai` <> 'Đã xuất' or `soLuongThucLay` is not null and `soLuongThucLay` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `dexuatlohang`
--

LOCK TABLES `dexuatlohang` WRITE;
/*!40000 ALTER TABLE `dexuatlohang` DISABLE KEYS */;
INSERT INTO `dexuatlohang` VALUES ('DXLH260718000001','YCXK2607180001','LO2607160090','VT010101010019',50,50,'Đã xuất','2026-07-18 10:15:00'),('DXLH260718000002','YCXK2607180001','LO2607040001','VT010101010001',200,200,'Đã xuất','2026-07-18 10:15:00'),('DXLH260720000003','YCXK2607200002','LO2607160090','VT010101010019',50,50,'Đã xuất','2026-07-20 10:15:00'),('DXLH260721000004','YCXK2607210003','LO2607040001','VT010101010001',1000,1000,'Đã xuất','2026-07-21 09:45:00'),('DXLH260722000005','YCXK2607220004','LO2607040002','VT010102010002',50,50,'Đã xuất','2026-07-22 15:15:00'),('DXLH260723000006','YCXK2607230005','LO2607160090','VT010101010019',30,0,'Đã giải phóng','2026-07-23 16:15:00'),('DXLH260818000001','YCXK2608180001','LO2608160090','VT010102010020',50,50,'Đã xuất','2026-08-18 10:15:00'),('DXLH260818000002','YCXK2608180001','LO2608040001','VT010101010001',200,200,'Đã xuất','2026-08-18 10:15:00'),('DXLH260820000003','YCXK2608200002','LO2608160090','VT010102010020',50,50,'Đã xuất','2026-08-20 10:15:00'),('DXLH260821000004','YCXK2608210003','LO2608040001','VT010101010001',1000,1000,'Đã xuất','2026-08-21 09:45:00'),('DXLH260822000005','YCXK2608220004','LO2608040002','VT010102010002',50,50,'Đã xuất','2026-08-22 15:15:00'),('DXLH260823000006','YCXK2608230005','LO2608160090','VT010102010020',30,0,'Đã giải phóng','2026-08-23 16:15:00'),('DXLH260918000001','YCXK2609180001','LO2609160090','VT010201010021',50,50,'Đã xuất','2026-09-18 10:15:00'),('DXLH260918000002','YCXK2609180001','LO2609040001','VT010101010001',200,200,'Đã xuất','2026-09-18 10:15:00'),('DXLH260920000003','YCXK2609200002','LO2609160090','VT010201010021',50,50,'Đã xuất','2026-09-20 10:15:00'),('DXLH260921000004','YCXK2609210003','LO2609040001','VT010101010001',1000,1000,'Đã xuất','2026-09-21 09:45:00'),('DXLH260922000005','YCXK2609220004','LO2609040002','VT010102010002',50,50,'Đã xuất','2026-09-22 15:15:00'),('DXLH260923000006','YCXK2609230005','LO2609160090','VT010201010021',30,0,'Đã giải phóng','2026-09-23 16:15:00'),('DXLH261018007001','YCXK2610187001','LO2610167090','VT010202010022',50,50,'Đã xuất','2026-10-18 10:15:00'),('DXLH261018007002','YCXK2610187001','LO2610047001','VT010101010001',200,200,'Đã xuất','2026-10-18 10:15:00'),('DXLH261020007003','YCXK2610207002','LO2610167090','VT010202010022',50,50,'Đã xuất','2026-10-20 10:15:00'),('DXLH261021007004','YCXK2610217003','LO2610047001','VT010101010001',1000,1000,'Đã xuất','2026-10-21 09:45:00'),('DXLH261022007005','YCXK2610227004','LO2610047002','VT010102010002',50,50,'Đã xuất','2026-10-22 15:15:00'),('DXLH261023007006','YCXK2610237005','LO2610167090','VT010202010022',30,0,'Đã giải phóng','2026-10-23 16:15:00'),('DXLH261106000001','YCXK2611060001','LO2611030004','VT010201010003',250,250,'Đã xuất','2026-10-23 10:00:00'),('DXLH261107000002','YCXK2611070001','LO2611030003','VT010201010003',500,500,'Đã xuất','2026-10-24 10:00:00'),('DXLH261107000003','YCXK2611070002','LO2611050002','VT010101010019',200,200,'Đã xuất','2026-10-24 10:00:00'),('DXLH261108000004','YCXK2611080009','LO2611030002','VT010102010062',32.5,32.5,'Đã xuất','2026-10-25 10:00:00'),('DXLH261108000005','YCXK2611080007','LO2611010002','VT010201010003',300,300,'Đã xuất','2026-10-25 10:00:00'),('DXLH261108000010','YCXK2611080002','LO2611050003','VT010102010020',500,NULL,'Đã giải phóng','2026-10-25 10:00:00'),('DXLH261108000011','YCXK2611080006','LO2611010002','VT010201010003',400,NULL,'Đã giải phóng','2026-10-25 10:00:00'),('DXLH261108000012','YCXK2611080005','LO2611050002','VT010101010019',200,0,'Đã giải phóng','2026-10-25 10:00:00'),('DXLH261109000006','YCXK2611090001','LO2611010003','VT010202010004',500,500,'Đã xuất','2026-10-26 10:00:00'),('DXLH261109000007','YCXK2611090003','LO2611050005','VT010101010079',50,50,'Đã xuất','2026-10-26 10:00:00'),('DXLH261109000008','YCXK2611090005','LO2611050002','VT010101010019',600,600,'Đã xuất','2026-10-26 10:00:00'),('DXLH261109000009','YCXK2611080001','LO2611050002','VT010101010019',200,0,'Đã giải phóng','2026-10-26 10:00:00'),('DXLH261110000001','YCXK2611100001','LO2611010001','VT010101010001',100,100,'Đã xuất','2026-10-27 08:45:00'),('DXLH261110000002','YCXK2611100001','LO2611010003','VT010202010004',50,50,'Đã xuất','2026-10-27 08:45:00'),('DXLH261110000003','YCXK2611100002','LO2611010001','VT010102010002',200,200,'Đã xuất','2026-10-27 10:20:00'),('DXLH261110000004','YCXK2611100003','LO2611020002','VT010202010004',50,50,'Đã xuất','2026-10-27 14:40:00'),('DXLH261118008001','YCXK2611188001','LO2611168090','VT010301010023',50,50,'Đã xuất','2026-11-18 10:15:00'),('DXLH261118008002','YCXK2611188001','LO2611048001','VT010101010001',200,200,'Đã xuất','2026-11-18 10:15:00'),('DXLH261120008003','YCXK2611208002','LO2611168090','VT010301010023',50,50,'Đã xuất','2026-11-20 10:15:00'),('DXLH261121008004','YCXK2611218003','LO2611048001','VT010101010001',1000,1000,'Đã xuất','2026-11-21 09:45:00'),('DXLH261122008005','YCXK2611228004','LO2611048002','VT010102010002',50,50,'Đã xuất','2026-11-22 15:15:00'),('DXLH261123008006','YCXK2611238005','LO2611168090','VT010301010023',30,0,'Đã giải phóng','2026-11-23 16:15:00');
/*!40000 ALTER TABLE `dexuatlohang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `donhang`
--

DROP TABLE IF EXISTS `donhang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `donhang` (
  `maDonHang` varchar(12) NOT NULL,
  `tenKhachHang` varchar(120) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `soDienThoai` varchar(15) DEFAULT NULL,
  `diaChiGiao` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `ngayDatHang` datetime NOT NULL DEFAULT current_timestamp(),
  `ngayGiaoDuKien` date NOT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ xuất kho',
  PRIMARY KEY (`maDonHang`),
  KEY `idx_DonHang_trangThai` (`trangThai`,`ngayGiaoDuKien`),
  CONSTRAINT `ck_DonHang_1` CHECK (`maDonHang` regexp '^DH[0-9]{10}$'),
  CONSTRAINT `ck_DonHang_2` CHECK (char_length(trim(`tenKhachHang`)) > 0),
  CONSTRAINT `ck_DonHang_3` CHECK (`soDienThoai` is null or char_length(trim(`soDienThoai`)) > 0),
  CONSTRAINT `ck_DonHang_4` CHECK (`trangThai` in ('Chờ xuất kho','Đang xuất kho','Đã xuất đủ','Đã hủy')),
  CONSTRAINT `ck_DonHang_5` CHECK (`ngayGiaoDuKien` >= cast(`ngayDatHang` as date))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `donhang`
--

LOCK TABLES `donhang` WRITE;
/*!40000 ALTER TABLE `donhang` DISABLE KEYS */;
INSERT INTO `donhang` VALUES ('DH2607180001','Công ty TNHH Thủy sản Bến Tre','0934567890','Châu Thành, Bến Tre','2026-07-18 08:00:00','2026-07-20','Đã xuất đủ'),('DH2607200002','Trang trại Bò sữa Mộc Châu Farm','0945678901','Mộc Châu, Sơn La','2026-07-20 08:00:00','2026-07-22','Đã xuất đủ'),('DH2607220003','Đại lý Thức ăn Chăn nuôi Hoàng Phát','0956789012','Long Khánh, Đồng Nai','2026-07-22 08:00:00','2026-07-24','Đã xuất đủ'),('DH2607240004','Trang trại Gia cầm Minh Dư','0967890123','Tuy Phước, Bình Định','2026-07-24 08:00:00','2026-07-26','Đang xuất kho'),('DH2608180001','Trang trại Bò sữa Mộc Châu Farm','0945678901','Mộc Châu, Sơn La','2026-08-18 08:00:00','2026-08-20','Đã xuất đủ'),('DH2608200002','Đại lý Thức ăn Chăn nuôi Hoàng Phát','0956789012','Long Khánh, Đồng Nai','2026-08-20 08:00:00','2026-08-22','Đã xuất đủ'),('DH2608220003','Trang trại Gia cầm Minh Dư','0967890123','Tuy Phước, Bình Định','2026-08-22 08:00:00','2026-08-24','Đã xuất đủ'),('DH2608240004','Trang trại Heo giống CP Bình Dương','0912345678','Thủ Dầu Một, Bình Dương','2026-08-24 08:00:00','2026-08-26','Đang xuất kho'),('DH2609180001','Đại lý Thức ăn Chăn nuôi Hoàng Phát','0956789012','Long Khánh, Đồng Nai','2026-09-18 08:00:00','2026-09-20','Đã xuất đủ'),('DH2609200002','Trang trại Gia cầm Minh Dư','0967890123','Tuy Phước, Bình Định','2026-09-20 08:00:00','2026-09-22','Đã xuất đủ'),('DH2609220003','Trang trại Heo giống CP Bình Dương','0912345678','Thủ Dầu Một, Bình Dương','2026-09-22 08:00:00','2026-09-24','Đã xuất đủ'),('DH2609240004','Hợp tác xã Chăn nuôi Gà thịt Tam Đảo','0923456789','Tam Đảo, Vĩnh Phúc','2026-09-24 08:00:00','2026-09-26','Đang xuất kho'),('DH2610187001','Trang trại Gia cầm Minh Dư','0967890123','Tuy Phước, Bình Định','2026-10-18 08:00:00','2026-10-20','Đã xuất đủ'),('DH2610207002','Trang trại Heo giống CP Bình Dương','0912345678','Thủ Dầu Một, Bình Dương','2026-10-20 08:00:00','2026-10-22','Đã xuất đủ'),('DH2610227003','Hợp tác xã Chăn nuôi Gà thịt Tam Đảo','0923456789','Tam Đảo, Vĩnh Phúc','2026-10-22 08:00:00','2026-10-24','Đã xuất đủ'),('DH2610247004','Công ty TNHH Thủy sản Bến Tre','0934567890','Châu Thành, Bến Tre','2026-10-24 08:00:00','2026-10-26','Đang xuất kho'),('DH2611060001','Trang trại Bình Minh - mua lô sát hạn trước','0930000001','Địa chỉ khách hàng minh họa','2026-10-23 07:00:00','2026-10-25','Đã xuất đủ'),('DH2611070001','Trang trại Nam Sơn - xuất ngô FEFO','0930000002','Địa chỉ khách hàng minh họa','2026-10-24 07:00:00','2026-10-26','Đã xuất đủ'),('DH2611070002','Đại lý Thức ăn Thành Công - giao một phần','0930000003','Địa chỉ khách hàng minh họa','2026-10-24 07:00:00','2026-10-26','Đang xuất kho'),('DH2611070003','Trại gà Hoàng Gia - giữ chỗ','0930000004','Địa chỉ khách hàng minh họa','2026-10-24 07:00:00','2026-10-26','Chờ xuất kho'),('DH2611070004','Trang trại hủy đặt hàng','0930000005','Địa chỉ khách hàng minh họa','2026-10-24 07:00:00','2026-10-26','Đã hủy'),('DH2611070005','Khách hàng đặt thùng carton','0930000006','Địa chỉ khách hàng minh họa','2026-10-24 07:00:00','2026-10-26','Đã xuất đủ'),('DH2611080001','Trại heo cần ngô tháng 11','0930000007','Địa chỉ khách hàng minh họa','2026-10-25 07:00:00','2026-10-27','Chờ xuất kho'),('DH2611080002','Đại lý Thức ăn Phúc An','0930000008','Địa chỉ khách hàng minh họa','2026-10-25 07:00:00','2026-10-27','Đã xuất đủ'),('DH2611080003','Đơn hàng đang chờ duyệt','0930000009','Địa chỉ khách hàng minh họa','2026-10-25 07:00:00','2026-10-27','Chờ xuất kho'),('DH2611080004','Đơn yêu cầu xuất đã bị từ chối','0930000010','Địa chỉ khách hàng minh họa','2026-10-25 07:00:00','2026-10-27','Chờ xuất kho'),('DH2611090001','Đơn nhiều mặt hàng chưa xuất','0930000011','Địa chỉ khách hàng minh họa','2026-10-26 07:00:00','2026-11-11','Chờ xuất kho'),('DH2611090002','Khách không khai điện thoại',NULL,NULL,'2026-10-26 07:00:00','2026-11-11','Chờ xuất kho'),('DH2611188001','Trang trại Heo giống CP Bình Dương','0912345678','Thủ Dầu Một, Bình Dương','2026-11-18 08:00:00','2026-11-20','Đã xuất đủ'),('DH2611208002','Hợp tác xã Chăn nuôi Gà thịt Tam Đảo','0923456789','Tam Đảo, Vĩnh Phúc','2026-11-20 08:00:00','2026-11-22','Đã xuất đủ'),('DH2611228003','Công ty TNHH Thủy sản Bến Tre','0934567890','Châu Thành, Bến Tre','2026-11-22 08:00:00','2026-11-24','Đã xuất đủ'),('DH2611248004','Trang trại Bò sữa Mộc Châu Farm','0945678901','Mộc Châu, Sơn La','2026-11-24 08:00:00','2026-11-26','Đang xuất kho');
/*!40000 ALTER TABLE `donhang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hangbatthuong`
--

DROP TABLE IF EXISTS `hangbatthuong`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `hangbatthuong` (
  `maHangBatThuong` varchar(13) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `loaiBatThuong` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `soLuong` double NOT NULL,
  `maNhanVienPhatHien` varchar(8) NOT NULL,
  `ngayPhatHien` datetime NOT NULL DEFAULT current_timestamp(),
  `hinhAnhMinhChung` varchar(255) DEFAULT NULL,
  `trangThai` varchar(20) NOT NULL DEFAULT 'Đang cách ly',
  `moTa` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maHangBatThuong`),
  KEY `fk_HangBatThuong_1` (`maLoHang`),
  KEY `fk_HangBatThuong_2` (`maViTri`),
  KEY `fk_HangBatThuong_3` (`maNhanVienPhatHien`),
  KEY `idx_HBT_trangThai` (`trangThai`,`ngayPhatHien`),
  CONSTRAINT `fk_HangBatThuong_1` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_HangBatThuong_2` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_HangBatThuong_3` FOREIGN KEY (`maNhanVienPhatHien`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_HangBatThuong_1` CHECK (`maHangBatThuong` regexp '^HBT[0-9]{10}$'),
  CONSTRAINT `ck_HangBatThuong_2` CHECK (`loaiBatThuong` in ('Rách vỡ','Hư hỏng','Hết hạn')),
  CONSTRAINT `ck_HangBatThuong_3` CHECK (`soLuong` > 0),
  CONSTRAINT `ck_HangBatThuong_5` CHECK (`loaiBatThuong` <> 'Khác' or `moTa` is not null and char_length(trim(`moTa`)) > 0),
  CONSTRAINT `ck_HangBatThuong_4` CHECK (`trangThai` in ('Đã ghi nhận','Đang cách ly','Đang xử lý','Đã xử lý','Đã thanh lý'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hangbatthuong`
--

LOCK TABLES `hangbatthuong` WRITE;
/*!40000 ALTER TABLE `hangbatthuong` DISABLE KEYS */;
INSERT INTO `hangbatthuong` VALUES ('HBT2607260001','LO2607040001','VT010101010001','Rách vỡ',20,'NV000006','2026-07-26 10:00:00',NULL,'Đang cách ly','Rách bao bì do va chạm xe nâng'),('HBT2607260002','LO2607040002','VT010102010002','Hư hỏng',15,'NV000006','2026-07-26 10:30:00',NULL,'Đang cách ly','Ẩm mốc cục bộ do tiếp xúc sàn'),('HBT2607260003','LO2607160090','VT010101010019','Hết hạn',10,'NV000007','2026-07-26 11:00:00',NULL,'Đang cách ly','Mẫu lưu hết hạn thử nghiệm'),('HBT2608260001','LO2608040001','VT010101010001','Rách vỡ',20,'NV000006','2026-08-26 10:00:00',NULL,'Đang cách ly','Rách bao bì do va chạm xe nâng'),('HBT2608260002','LO2608040002','VT010102010002','Hư hỏng',15,'NV000006','2026-08-26 10:30:00',NULL,'Đang cách ly','Ẩm mốc cục bộ do tiếp xúc sàn'),('HBT2608260003','LO2608160090','VT010102010020','Hết hạn',10,'NV000007','2026-08-26 11:00:00',NULL,'Đang cách ly','Mẫu lưu hết hạn thử nghiệm'),('HBT2609260001','LO2609040001','VT010101010001','Rách vỡ',20,'NV000006','2026-09-26 10:00:00',NULL,'Đang cách ly','Rách bao bì do va chạm xe nâng'),('HBT2609260002','LO2609040002','VT010102010002','Hư hỏng',15,'NV000006','2026-09-26 10:30:00',NULL,'Đang cách ly','Ẩm mốc cục bộ do tiếp xúc sàn'),('HBT2609260003','LO2609160090','VT010201010021','Hết hạn',10,'NV000007','2026-09-26 11:00:00',NULL,'Đang cách ly','Mẫu lưu hết hạn thử nghiệm'),('HBT2610267001','LO2610047001','VT010101010001','Rách vỡ',20,'NV000006','2026-10-26 10:00:00',NULL,'Đang cách ly','Rách bao bì do va chạm xe nâng'),('HBT2610267002','LO2610047002','VT010102010002','Hư hỏng',15,'NV000006','2026-10-26 10:30:00',NULL,'Đang cách ly','Ẩm mốc cục bộ do tiếp xúc sàn'),('HBT2610267003','LO2610167090','VT010202010022','Hết hạn',10,'NV000007','2026-10-26 11:00:00',NULL,'Đang cách ly','Mẫu lưu hết hạn thử nghiệm'),('HBT2611080001','LO2611010001','VT010101010001','Rách vỡ',100,'NV000006','2026-10-25 15:00:00','demo/rach-bao-01.jpg','Đang cách ly','Rách mép 2 bao, chờ đóng gói lại'),('HBT2611080002','LO2611020003','VT010000010013','Hư hỏng',100,'NV000013','2026-10-25 15:00:00',NULL,'Đang cách ly','Đã phân loại hàng mốc, chờ tiêu hủy theo quy trình'),('HBT2611080003','LO2611020002','VT010202010004','Hư hỏng',20,'NV000006','2026-10-25 15:00:00',NULL,'Đang cách ly','Bột cá có dấu hiệu biến chất, chưa xác minh'),('HBT2611080004','LO2611020001','VT010301010005','Hư hỏng',15,'NV000006','2026-10-25 15:00:00',NULL,'Đang cách ly','Phát hiện côn trùng trên bao, đã cách ly'),('HBT2611080005','LO2611030002','VT010102010062','Hư hỏng',5,'NV000012','2026-10-25 15:00:00',NULL,'Đã xử lý','Thùng móp, đã thay bao bì'),('HBT2611080006','LO2611020003','VT010000010013','Hết hạn',200,'NV000013','2026-10-25 15:00:00',NULL,'Đang cách ly','Lô đã quá hạn theo ngày hết hạn, cấm xuất bán'),('HBT2611080007','LO2611020005','VT010101010043','Hư hỏng',8,'NV000011','2026-10-25 15:00:00',NULL,'Đang cách ly','Nhãn cảnh báo in sai thông số định lượng, cần xác minh'),('HBT2611090001','LO2611050005','VT010101010079','Hư hỏng',50,'NV000017','2026-10-26 15:00:00',NULL,'Đã xử lý','Đã có chứng từ xuất hủy và số dư tồn bằng 0'),('HBT2611090002','LO2611010003','VT010202010004','Rách vỡ',500,'NV000006','2026-10-26 15:00:00',NULL,'Đã xử lý','Lỗi bao bì đã trả nhà cung cấp 10 bao'),('HBT2611090003','LO2611050004','VT010101010079','Hư hỏng',20,'NV000017','2026-10-26 15:00:00',NULL,'Đã xử lý','Chuyển hạ cấp chất lượng sau đánh giá'),('HBT2611090004','LO2611030001','VT010101010061','Hư hỏng',2,'NV000012','2026-10-26 15:00:00',NULL,'Đã xử lý','Sai nhãn lô hàng, đã thay nhãn và xử lý xong'),('HBT2611100001','LO2611020001','VT010301010005','Hư hỏng',20,'NV000006','2026-10-27 10:00:00',NULL,'Đang cách ly','Tấm gạo bị ngấm nước do dột mái kho, đề xuất tiêu hủy'),('HBT2611100002','LO2611020003','VT010000010013','Hết hạn',15,'NV000006','2026-10-27 10:30:00',NULL,'Đang cách ly','Ngô hạt vàng mẫu lưu quá hạn sử dụng, đề xuất tiêu hủy'),('HBT2611100003','LO2611020002','VT010202010004','Rách vỡ',30,'NV000006','2026-10-27 11:00:00',NULL,'Đang cách ly','Bột mì bao rách vỡ lẫn tạp chất, đề xuất xuất trả NCC'),('HBT2611100004','LO2611020005','VT010101010043','Hư hỏng',10,'NV000006','2026-10-27 11:30:00',NULL,'Đang cách ly','Premix vón cục cục bộ, đang cách ly chờ kiểm tra thêm'),('HBT2611268001','LO2611048001','VT010101010001','Rách vỡ',20,'NV000006','2026-11-26 10:00:00',NULL,'Đang cách ly','Rách bao bì do va chạm xe nâng'),('HBT2611268002','LO2611048002','VT010102010002','Hư hỏng',15,'NV000006','2026-11-26 10:30:00',NULL,'Đang cách ly','Ẩm mốc cục bộ do tiếp xúc sàn'),('HBT2611268003','LO2611168090','VT010301010023','Hết hạn',10,'NV000007','2026-11-26 11:00:00',NULL,'Đang cách ly','Mẫu lưu hết hạn thử nghiệm');
/*!40000 ALTER TABLE `hangbatthuong` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `hanghoa`
--

DROP TABLE IF EXISTS `hanghoa`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `hanghoa` (
  `maHangHoa` varchar(10) NOT NULL,
  `tenHangHoa` varchar(120) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `loaiHangHoa` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `donViTinhChuan` varchar(5) NOT NULL DEFAULT 'kg',
  `heSoQuyDoi` double NOT NULL DEFAULT 1,
  `moTa` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `dieuKienBaoQuan` varchar(150) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `hanSuDungTieuChuanNgay` smallint(5) unsigned DEFAULT NULL,
  `trangThai` varchar(16) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang kinh doanh',
  PRIMARY KEY (`maHangHoa`),
  KEY `idx_HangHoa_loai` (`loaiHangHoa`,`trangThai`),
  CONSTRAINT `ck_HangHoa_1` CHECK (`maHangHoa` regexp '^HH(01|02|03|04|05)[0-9]{6}$'),
  CONSTRAINT `ck_HangHoa_2` CHECK (char_length(trim(`tenHangHoa`)) > 0),
  CONSTRAINT `ck_HangHoa_3` CHECK (`loaiHangHoa` in ('Nguyên liệu','Thành phẩm','Bán thành phẩm','Bao bì','Phụ gia')),
  CONSTRAINT `ck_HangHoa_4` CHECK (`donViTinhChuan` in ('kg','bao','thùng')),
  CONSTRAINT `ck_HangHoa_5` CHECK (`heSoQuyDoi` > 0),
  CONSTRAINT `ck_HangHoa_6` CHECK (`hanSuDungTieuChuanNgay` >= 0),
  CONSTRAINT `ck_HangHoa_7` CHECK (`trangThai` in ('Đang kinh doanh','Đã ngừng sử dụng'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `hanghoa`
--

LOCK TABLES `hanghoa` WRITE;
/*!40000 ALTER TABLE `hanghoa` DISABLE KEYS */;
INSERT INTO `hanghoa` VALUES ('HH01000001','Ngô hạt vàng','Nguyên liệu','kg',1,'Ngô vàng nguyên hạt dùng phối trộn thức ăn chăn nuôi, độ ẩm tiêu chuẩn <= 14%','Silo hoặc kho khô ráo, thông thoáng, chống ẩm mốc',180,'Đang kinh doanh'),('HH01000002','Cám gạo','Nguyên liệu','kg',1,'Cám gạo giàu chất xơ, vitamin và khoáng chất, độ ẩm <= 12%','Để nơi khô ráo, tránh ánh nắng trực tiếp và độ ẩm cao',120,'Đang kinh doanh'),('HH01000003','Tấm gạo','Nguyên liệu','kg',1,'Tấm gạo sạch nguồn tinh bột dễ tiêu hóa cho gia súc, gia cầm','Khô thoáng, kiểm soát côn trùng định kỳ',180,'Đang kinh doanh'),('HH01000004','Bột mì','Nguyên liệu','kg',1,'Bột mì công nghiệp cung cấp năng lượng và tăng độ kết dính viên thức ăn','Khô mát, nhiệt độ dưới 30°C, tránh ẩm ướt',180,'Đang kinh doanh'),('HH01000005','Sắn lát khô','Nguyên liệu','kg',1,'Sắn lát phơi sấy khô giàu tinh bột, cung cấp năng lượng thô','Kho thông gió tự nhiên, chống ẩm mốc',180,'Đang kinh doanh'),('HH01000006','Bột sắn','Nguyên liệu','kg',1,'Bột củ sắn nghiền mịn dùng làm chất kết dính và tạo năng lượng','Bảo quản nơi khô ráo, tránh ánh nắng và ẩm ướt',180,'Đang kinh doanh'),('HH01000007','Khô đậu tương','Nguyên liệu','kg',1,'Khô dầu đậu tương ép trích ly giàu protein thực vật, độ đạm >= 46%','Kho thoáng khí, để trên pallet cách mặt sàn tối thiểu 15cm',180,'Đang kinh doanh'),('HH01000008','Khô cải dầu','Nguyên liệu','kg',1,'Bã hạt cải dầu sau trích ly giàu protein và khoáng chất, đạm 36-38%','Kho râm mát, khô ráo, thông gió tốt',180,'Đang kinh doanh'),('HH01000009','Khô hướng dương','Nguyên liệu','kg',1,'Bã khô hạt hướng dương bổ sung đạm và chất xơ tiêu hóa cho gia súc','Nơi khô thoáng, chống ẩm mốc và côn trùng',180,'Đang kinh doanh'),('HH01000010','Bột cá','Nguyên liệu','kg',1,'Bột cá biển sấy khô giàu protein và axit amin thiết yếu, độ đạm >= 60%','Kho mát 20-25°C, kín gió, tránh nắng trực tiếp',120,'Đang kinh doanh'),('HH01000011','Bột thịt xương','Nguyên liệu','kg',1,'Bột đạm động vật bổ sung canxi, phospho và protein, đạm >= 50%','Kho khô ráo, thoáng khí, kiểm soát động vật hại',120,'Đang kinh doanh'),('HH01000012','Bột phụ phẩm gia cầm','Nguyên liệu','kg',1,'Bột chế biến từ phụ phẩm gia cầm giàu đạm và năng lượng, đạm >= 60%','Kho mát, che chắn kỹ, tránh ẩm mốc',120,'Đang kinh doanh'),('HH01000013','Dầu đậu nành','Nguyên liệu','kg',1,'Dầu thực vật thô từ hạt đậu nành bổ sung lipid và năng lượng','Bồn chuyên dụng hoặc phuy kín, tránh ánh nắng và oxy hóa',240,'Đang kinh doanh'),('HH01000014','Dầu cọ','Nguyên liệu','kg',1,'Dầu cọ thô giàu axit béo bổ sung năng lượng cao trong khẩu phần','Bồn ủ ấm chuyên dụng hoặc phuy kín, nhiệt độ thích hợp',240,'Đang kinh doanh'),('HH01000015','Tinh bột bắp','Nguyên liệu','kg',1,'Tinh bột bắp tinh khiết cung cấp năng lượng tiêu hóa nhanh','Kho khô ráo, kê pallet, chống ẩm mốc',365,'Đang kinh doanh'),('HH01000016','Bột đá vôi','Nguyên liệu','kg',1,'Canxi cacbonat tự nhiên nghiền mịn bổ sung canxi cho vật nuôi','Nơi khô ráo, kê cao trên pallet, tránh dột nước',730,'Đang kinh doanh'),('HH01000017','Dicalcium phosphate','Nguyên liệu','kg',1,'Khoáng vô cơ bổ sung đồng thời canxi và phospho hữu dụng cao','Kho khô thoáng, tránh ẩm ướt vón cục',730,'Đang kinh doanh'),('HH01000018','Muối công nghiệp','Nguyên liệu','kg',1,'Natri clorua tinh khiết dùng cân bằng điện giải và vị giác cho vật nuôi','Kho khô ráo tuyệt đối, kê pallet kín, chống chảy nước',730,'Đang kinh doanh'),('HH01000019','Lúa mì hạt','Nguyên liệu','kg',1,'Hạt lúa mì nguyên cám nhập khẩu giàu năng lượng và protein thực vật','Silo chứa hoặc kho khô mát, thông gió chống sâu mọt',180,'Đang kinh doanh'),('HH01000020','Cám mì','Nguyên liệu','kg',1,'Phụ phẩm vỏ cám lúa mì giàu chất xơ tiêu hóa cho gia súc','Để nơi khô ráo, kê pallet cách sàn tối thiểu 15cm',150,'Đang kinh doanh'),('HH01000021','Khô đậu phộng','Nguyên liệu','kg',1,'Bã ép hạt lạc giàu đạm thực vật và axit béo chưa no, đạm >= 45%','Kho thoáng khí, tránh ẩm mốc sinh độc tố aflatoxin',120,'Đang kinh doanh'),('HH01000022','Khô dừa','Nguyên liệu','kg',1,'Cơm dừa sau trích ly dầu bổ sung xơ và chất béo thơm ngon cho bò thịt','Kho khô ráo, che chắn côn trùng và động vật gặm nhấm',180,'Đang kinh doanh'),('HH01000023','Bột huyết','Nguyên liệu','kg',1,'Máu động vật sấy phun chân không giàu lysine và protein cao cấp, đạm >= 80%','Kho mát < 25°C, bao bì ép kín tránh hút ẩm',180,'Đang kinh doanh'),('HH01000024','Bột lông vũ','Nguyên liệu','kg',1,'Lông gia cầm thủy phân áp suất cao giàu cystine và protein đậm đặc','Khô ráo, bao bì buộc kín chống ẩm và bốc mùi',180,'Đang kinh doanh'),('HH01000025','Bột xương','Nguyên liệu','kg',1,'Xương động vật hấp sấy nghiền mịn bổ sung canxi và phospho tự nhiên','Kho khô thoáng, kê pallet ngăn nắp',365,'Đang kinh doanh'),('HH01000026','Dầu cá','Nguyên liệu','kg',1,'Dầu cá biển nguyên chất giàu Omega-3, EPA, DHA tăng năng lượng khẩu phần','Bồn chuyên dụng hoặc phuy kín, tránh ánh nắng trực tiếp',180,'Đang kinh doanh'),('HH01000027','Mật rỉ đường','Nguyên liệu','kg',1,'Phụ phẩm mía đường dạng lỏng đậm đặc tạo vị ngọt và tăng độ kết dính viên','Bồn chứa composite hoặc phuy kín, tránh nước mưa',365,'Đang kinh doanh'),('HH01000028','Bột gluten bắp','Nguyên liệu','kg',1,'Protein ngô cô đặc giàu methionine và sắc tố vàng tự nhiên, đạm >= 60%','Kho thoáng khí, trên pallet khô ráo',180,'Đang kinh doanh'),('HH01000029','Khô DDGS','Nguyên liệu','kg',1,'Bã hèm rượu khô sau lên men ngũ cốc giàu đạm, xơ tiêu hóa và nấm men','Kho thông gió tốt, kiểm tra chống tự bốc nóng',180,'Đang kinh doanh'),('HH01000030','Đậu nành nguyên hạt','Nguyên liệu','kg',1,'Hạt đậu nành thô giàu protein và chất béo tự nhiên dùng ép đùn nhiệt','Kho silo khô ráo, kiểm soát độ ẩm <= 13%',180,'Đang kinh doanh'),('HH01000031','Khô đậu tương lên men','Nguyên liệu','kg',1,'Bột đậu nành lên men vi sinh phân cắt kháng dinh dưỡng, đạm tiêu hóa cao','Kho mát sạch, bao bì kín chống ẩm mốc',180,'Đang kinh doanh'),('HH01000032','Bột gluten mì','Nguyên liệu','kg',1,'Đạm lúa mì tinh chế có tính đàn hồi cao, làm chất kết dính thức ăn thủy sản','Kho khô thoáng mát, tránh ẩm ướt',365,'Đang kinh doanh'),('HH01000033','Bột huyết tương','Nguyên liệu','kg',1,'Huyết tương sấy phun giàu kháng thể tự nhiên immunoglobulin cho heo con','Kho mát 18-22°C, bao màng nhôm kín',180,'Đang kinh doanh'),('HH01000034','Bột vỏ tôm','Nguyên liệu','kg',1,'Vỏ phụ phẩm tôm sấy khô giàu chitin, đạm và chất dẫn dụ bắt mồi cho thủy sản','Kho khô thoáng, tránh ẩm thấp',180,'Đang kinh doanh'),('HH01000035','Dầu cám gạo','Nguyên liệu','kg',1,'Dầu thực vật trích ly từ cám gạo giàu gamma-oryzanol và axit béo thiết yếu','Bồn kín hoặc phuy tiêu chuẩn, nhiệt độ thường',240,'Đang kinh doanh'),('HH01000036','Bột đá phosphate','Nguyên liệu','kg',1,'Khoáng phosphate tự nhiên nghiền mịn cung cấp phospho và canxi vô cơ bền vững','Kho khô ráo, kê pallet, tránh dột nước',730,'Đang kinh doanh'),('HH02000001','Thức ăn heo con tập ăn','Thành phẩm','kg',20,'Thức ăn dạng hạt xốp dễ tiêu hóa cho heo con từ 7 ngày tuổi đến cai sữa, bao 20 kg','Kho mát sạch, để trên pallet, tránh ẩm ướt',90,'Đang kinh doanh'),('HH02000002','Thức ăn heo con sau cai sữa','Thành phẩm','kg',25,'Thức ăn hỗn hợp giàu kháng thể và men tiêu hóa cho heo con sau cai sữa, bao 25 kg','Kho thông thoáng, khô ráo, tránh ánh nắng trực tiếp',90,'Đang kinh doanh'),('HH02000003','Thức ăn heo thịt giai đoạn đầu','Thành phẩm','kg',25,'Thức ăn dạng viên cân đối dinh dưỡng giúp heo tăng trưởng khung xương, bao 25 kg','Khô ráo, thoáng mát, xếp tối đa 10 lớp bao',90,'Đang kinh doanh'),('HH02000004','Thức ăn heo thịt giai đoạn cuối','Thành phẩm','kg',25,'Thức ăn dạng viên tăng tỷ lệ nạc và tối ưu hệ số FCR trước xuất chuồng, bao 25 kg','Nơi khô ráo, thoáng mát, chống chuột bọ xâm nhập',90,'Đang kinh doanh'),('HH02000005','Thức ăn heo nái mang thai','Thành phẩm','kg',25,'Thức ăn dạng viên kiểm soát năng lượng duy trì thể trạng nái chửa, bao 25 kg','Khô ráo, thông thoáng, kê cách tường 30cm',90,'Đang kinh doanh'),('HH02000006','Thức ăn heo nái nuôi con','Thành phẩm','kg',25,'Thức ăn giàu năng lượng và protein kích thích tiết sữa nuôi con, bao 25 kg','Kho sạch sẽ, thoáng mát, tránh ẩm mốc',90,'Đang kinh doanh'),('HH02000007','Thức ăn gà thịt giai đoạn đầu','Thành phẩm','kg',25,'Thức ăn dạng mảnh dinh dưỡng cao cho gà con từ 1 đến 21 ngày tuổi, bao 25 kg','Kho khô ráo, thoáng khí, kiểm soát độ ẩm',90,'Đang kinh doanh'),('HH02000008','Thức ăn gà thịt giai đoạn cuối','Thành phẩm','kg',25,'Thức ăn viên tối ưu tăng trọng, tạo màu lông và thịt săn chắc, bao 25 kg','Nơi râm mát, khô thoáng, tránh mưa dột',90,'Đang kinh doanh'),('HH02000009','Thức ăn gà đẻ','Thành phẩm','kg',25,'Thức ăn viên tăng cường canxi và vi khoáng giúp vỏ trứng dày, bao 25 kg','Kho mát mẻ, khô ráo, kiểm soát ẩm <= 75%',90,'Đang kinh doanh'),('HH02000010','Thức ăn vịt thịt','Thành phẩm','kg',25,'Thức ăn viên ép đùn kích thích tiêu hóa tăng trọng nhanh cho vịt thịt, bao 25 kg','Bảo quản nơi khô ráo, bao bì kín chống hút ẩm',90,'Đang kinh doanh'),('HH02000011','Thức ăn vịt đẻ','Thành phẩm','kg',25,'Thức ăn viên kéo dài chu kỳ khai thác và duy trì tỷ lệ đẻ cao, bao 25 kg','Thông thoáng, khô ráo, cách ly động vật hại',90,'Đang kinh doanh'),('HH02000012','Thức ăn bò sữa','Thành phẩm','kg',40,'Thức ăn viên giàu xơ tiêu hóa và khoáng kích thích tuyến sữa cao sản, bao 40 kg','Sạch sẽ, không mùi lạ, bảo quản trên pallet',120,'Đang kinh doanh'),('HH02000013','Thức ăn bò thịt','Thành phẩm','kg',40,'Thức ăn viên vỗ béo tăng cơ bắp nhanh cho bò thịt xuất chuồng, bao 40 kg','Kho khô ráo, sàn kê pallet, thoáng mát',120,'Đang kinh doanh'),('HH02000014','Thức ăn cá tra','Thành phẩm','kg',25,'Thức ăn viên nổi 28% đạm chuyên dụng nuôi cá tra, basa xuất khẩu, bao 25 kg','Thoáng mát, bao xếp gọn gàng trên pallet',90,'Đang kinh doanh'),('HH02000015','Thức ăn cá rô phi','Thành phẩm','kg',25,'Thức ăn viên nổi cân đối đạm và lipid cho cá rô phi, diêu hồng, bao 25 kg','Nơi khô mát, tránh nắng mưa trực tiếp',90,'Đang kinh doanh'),('HH02000016','Thức ăn heo thịt tăng trưởng','Thành phẩm','kg',25,'Thức ăn viên dinh dưỡng cân bằng cho heo thịt giai đoạn phát triển trọng lượng 30-60kg, bao 25 kg','Kho thoáng mát, kê trên pallet gỗ/nhựa',90,'Đang kinh doanh'),('HH02000017','Thức ăn heo nái hậu bị','Thành phẩm','kg',25,'Thức ăn chuyên biệt giúp nái hậu bị phát triển cơ quan sinh sản và thể trạng tốt, bao 25 kg','Nơi khô ráo, thoáng mát, tránh ẩm',90,'Đang kinh doanh'),('HH02000018','Thức ăn heo đực giống','Thành phẩm','kg',25,'Thức ăn bổ sung kẽm hữu cơ và selen nâng cao chất lượng tinh dịch heo đực giống, bao 25 kg','Kho sạch sẽ, thoáng gió, kiểm soát nhiệt độ',90,'Đang kinh doanh'),('HH02000019','Thức ăn gà thịt tăng trưởng','Thành phẩm','kg',25,'Thức ăn viên kích cỡ chuẩn cho gà thịt giai đoạn tăng trọng từ 22 đến 42 ngày tuổi, bao 25 kg','Nơi khô thoáng, chống chuột bọ xâm nhập',90,'Đang kinh doanh'),('HH02000020','Thức ăn gà hậu bị','Thành phẩm','kg',25,'Thức ăn khống chế thể trọng giúp gà hậu bị đồng đều và thành thục sinh dục đúng tuổi, bao 25 kg','Khô ráo, kê pallet cách tường 30cm',90,'Đang kinh doanh'),('HH02000021','Thức ăn gà giống','Thành phẩm','kg',25,'Thức ăn tăng cường vitamin E và khoáng chelate nâng cao tỷ lệ phôi và ấp nở, bao 25 kg','Kho râm mát, khô ráo, bao bì kín',90,'Đang kinh doanh'),('HH02000022','Thức ăn vịt con','Thành phẩm','kg',25,'Thức ăn mảnh nhỏ giàu đạm tiêu hóa cao cho vịt con từ 1 đến 14 ngày tuổi, bao 25 kg','Kho sạch mát, chống ẩm mốc',90,'Đang kinh doanh'),('HH02000023','Thức ăn bò bê','Thành phẩm','kg',40,'Thức ăn hỗn hợp tập ăn kích thích dạ cỏ phát triển sớm cho bê con sau cai sữa, bao 40 kg','Nơi cao ráo, kê pallet, tránh nước dột',120,'Đang kinh doanh'),('HH02000024','Thức ăn tôm thẻ chân trắng','Thành phẩm','kg',20,'Thức ăn viên chìm độ bền nước cao, đạm 38% cho tôm thẻ nuôi thâm canh, bao 20 kg','Kho mát < 25°C, bao bì ép màng chống ẩm',90,'Đang kinh doanh'),('HH02000025','Thức ăn cá rô phi tăng trưởng','Thành phẩm','kg',25,'Thức ăn viên nổi tăng trọng nhanh, giảm mỡ nội tạng cho cá rô phi nuôi thương phẩm, bao 25 kg','Khô ráo, thoáng mát, bao bì kín',90,'Đang kinh doanh'),('HH02000026','Thức ăn heo con cai sữa','Thành phẩm','kg',20,'Thức ăn hạt vi viên giàu đạm huyết tương phòng ngừa tiêu chảy heo con mới tách mẹ, bao 20 kg','Kho mát sạch, phòng chống gặm nhấm',90,'Đang kinh doanh'),('HH02000027','Thức ăn gà thịt siêu trọng','Thành phẩm','kg',25,'Thức ăn viên năng lượng cao rút ngắn thời gian nuôi xuất chuồng cho gà thịt công nghiệp, bao 25 kg','Kho thoáng khí, tránh ẩm',90,'Đang kinh doanh'),('HH02000028','Thức ăn vịt thịt tăng trưởng','Thành phẩm','kg',25,'Thức ăn viên nổi cỡ vừa tối ưu hóa chỉ số FCR cho vịt thịt giai đoạn vỗ béo, bao 25 kg','Nơi khô thoáng, xếp gọn trên pallet',90,'Đang kinh doanh'),('HH02000029','Thức ăn bò sữa tiết sữa','Thành phẩm','kg',40,'Thức ăn viên đậm đặc cân bằng đạm thoát qua dạ cỏ tăng sản lượng sữa hàng ngày, bao 40 kg','Khô thoáng, tránh nắng mưa trực tiếp',120,'Đang kinh doanh'),('HH02000030','Thức ăn tôm thẻ tăng trưởng','Thành phẩm','kg',20,'Thức ăn viên chìm kích thước 1.4-1.8mm giàu phospholipid thúc đẩy tôm lột xác, bao 20 kg','Kho lạnh mát, bảo quản tiêu chuẩn thủy sản',90,'Đang kinh doanh'),('HH03000001','Hỗn hợp sau cân','Bán thành phẩm','kg',1,'Nguyên liệu thô sau cân định lượng mẻ trộn thuộc dây chuyền thức ăn gia súc, gia cầm','Thùng trung gian hoặc silo đệm trong ca làm việc',15,'Đang kinh doanh'),('HH03000002','Hỗn hợp ngũ cốc sau nghiền','Bán thành phẩm','kg',1,'Bắp, tấm, cám sau máy nghiền búa thô thuộc dây chuyền thức ăn gia súc, gia cầm','Silo đệm kín, chống đọng ẩm và bụi mịn',15,'Đang kinh doanh'),('HH03000003','Hỗn hợp đạm sau nghiền','Bán thành phẩm','kg',1,'Khô đậu tương, bột cá, bột thịt nghiền tơi xốp thuộc dây chuyền thức ăn gia súc, gia cầm','Silo trung gian phân xưởng, nhiệt độ bình thường',15,'Đang kinh doanh'),('HH03000004','Hỗn hợp sau phối trộn','Bán thành phẩm','kg',1,'Hỗn hợp nguyên liệu và vi lượng sau máy trộn mẻ trục ngang thuộc dây chuyền thức ăn gia súc, gia cầm','Phễu cấp liệu máy ép viên, chuyển tiếp liên tục',15,'Đang kinh doanh'),('HH03000005','Hỗn hợp premix nền','Bán thành phẩm','kg',1,'Hỗn hợp basemix vi khoáng phối trộn sơ bộ thuộc dây chuyền thức ăn gia súc, gia cầm','Thùng inox hoặc bao kín, kho khô mát tránh biến tính',30,'Đang kinh doanh'),('HH03000006','Hỗn hợp trước ép viên','Bán thành phẩm','kg',1,'Bột phối trộn qua buồng điều hòa nhiệt hơi nước trước ép khuôn thuộc dây chuyền thức ăn gia súc, gia cầm','Buồng nạp máy ép viên, chuyển tiếp tức thời',7,'Đang kinh doanh'),('HH03000007','Thức ăn viên sau ép','Bán thành phẩm','kg',1,'Viên cám ép qua khuôn nén cơ học còn nóng ẩm thuộc dây chuyền thức ăn gia súc, gia cầm','Băng tải chịu nhiệt chuyển tiếp buồng làm mát',7,'Đang kinh doanh'),('HH03000008','Thức ăn viên sau sấy','Bán thành phẩm','kg',1,'Viên cám qua buồng sấy giảm ẩm an toàn thuộc dây chuyền thức ăn gia súc, gia cầm','Chuyền dẫn băng tải sang buồng làm nguội',7,'Đang kinh doanh'),('HH03000009','Thức ăn viên sau làm nguội','Bán thành phẩm','kg',1,'Viên thức ăn hạ nhiệt qua tháp làm mát đứng trước khi đóng bao thuộc dây chuyền thức ăn gia súc, gia cầm','Silo thành phẩm chờ đóng bao, khô thoáng',15,'Đang kinh doanh'),('HH03000010','Hỗn hợp sau định lượng','Bán thành phẩm','kg',1,'Mẻ phối liệu cân tự động độ chính xác cao thuộc dây chuyền thức ăn thủy sản','Thùng cân định lượng tự động trong phân xưởng',15,'Đang kinh doanh'),('HH03000011','Hỗn hợp sau nghiền mịn','Bán thành phẩm','kg',1,'Bột nghiền siêu mịn sàng 0.5mm đạt độ mịn cao thuộc dây chuyền thức ăn thủy sản','Silo đệm khí động học kín chống hút ẩm',15,'Đang kinh doanh'),('HH03000012','Hỗn hợp sau phối trộn','Bán thành phẩm','kg',1,'Hỗn hợp sau máy trộn trục đôi chuyên dụng trước khi ép đùn thuộc dây chuyền thức ăn thủy sản','Phễu trung chuyển nạp máy ép đùn mở rộng',15,'Đang kinh doanh'),('HH03000013','Hỗn hợp trước ép viên','Bán thành phẩm','kg',1,'Bột sau tiền điều nhiệt áp suất hơi nạp đầu ép đùn extruder thuộc dây chuyền thức ăn thủy sản','Phễu cấp liệu liên tục đầu máy ép đùn',7,'Đang kinh doanh'),('HH03000014','Thức ăn viên sau ép','Bán thành phẩm','kg',1,'Viên cám sau công nghệ ép đùn giãn nở cắt khuôn tốc độ cao thuộc dây chuyền thức ăn thủy sản','Hệ thống vận chuyển khí động học sang buồng sấy',7,'Đang kinh doanh'),('HH03000015','Thức ăn viên sau sấy','Bán thành phẩm','kg',1,'Viên cám sau hệ thống sấy tầng sôi đa tầng kiểm soát độ ẩm thuộc dây chuyền thức ăn thủy sản','Băng tải dẫn sang máy phủ áo chân không',7,'Đang kinh doanh'),('HH03000016','Hỗn hợp sau trộn vi lượng','Bán thành phẩm','kg',1,'Hỗn hợp phụ gia, khoáng, enzyme bổ sung chuyên biệt thuộc dây chuyền thức ăn thủy sản','Thùng chứa chuyên dụng phòng pha chế vi lượng',30,'Đang kinh doanh'),('HH03000017','Thức ăn viên sau làm nguội','Bán thành phẩm','kg',1,'Viên cám sau tháp làm mát ngược chiều ổn định cấu trúc viên thuộc dây chuyền thức ăn thủy sản','Phễu trung gian trước công đoạn phủ màng bọc',15,'Đang kinh doanh'),('HH03000018','Thức ăn viên sau phủ áo','Bán thành phẩm','kg',1,'Viên thức ăn sau công nghệ phủ áo chân không dầu cá và chất dẫn dụ thuộc dây chuyền thủy sản','Silo chờ đóng gói bao bì thành phẩm',15,'Đang kinh doanh'),('HH04000001','Bao PP dệt 25 kg','Bao bì','kg',0.12,'Vỏ bao PP dệt tải trọng 25 kg dùng đóng gói thức ăn gia súc gia cầm (vỏ ~0.12 kg/bao)','Kê pallet gọn gàng, tránh ánh nắng và nguồn nhiệt',NULL,'Đang kinh doanh'),('HH04000002','Bao PP dệt 40 kg','Bao bì','kg',0.65,'Vỏ bao PP dệt chịu tải 40 kg đóng gói cám bò và cá tra (định mức ~0.65 kg/đơn vị)','Khô ráo, che chắn bụi bẩn và tia UV',NULL,'Đang kinh doanh'),('HH04000003','Bao BOPP in màng','Bao bì','kg',0.15,'Vỏ bao màng phức hợp BOPP in ống đồng cao cấp chống ẩm (vỏ ~0.15 kg/bao)','Nơi khô ráo, tránh vật sắc nhọn và đè nén quá tải',NULL,'Đang kinh doanh'),('HH04000004','Bao jumbo','Bao bì','kg',2.5,'Bao Jumbo FIBC 4 quai nâng miệng nạp đáy xả tải trọng 1000 kg (vỏ ~2.50 kg/bao)','Xếp ngay ngắn trên kệ, tránh dính dầu mỡ hóa chất',NULL,'Đang kinh doanh'),('HH04000005','Bao PE lót trong','Bao bì','kg',0.05,'Túi nilon PE dẻo dùng lót trong bao 25 kg ngăn ẩm và chống bay mùi (vỏ ~0.05 kg/bao)','Bọc kín, tránh bụi bẩn và nơi có nhiệt độ cao',NULL,'Đang kinh doanh'),('HH04000006','Bao ghép màng nhiều lớp','Bao bì','kg',0.2,'Bao phức hợp màng nhôm giấy nhiều lớp bảo quản premix và phụ gia (vỏ ~0.20 kg/bao)','Khô ráo tuyệt đối, kê trên pallet nhựa',NULL,'Đang kinh doanh'),('HH04000007','Thùng carton 5 lớp nhỏ','Bao bì','kg',0.4,'Thùng carton 5 lớp sóng BC cỡ nhỏ đóng gói hộp phụ gia (vỏ ~0.40 kg/thùng)','Kho khô ráo, che chắn chống ẩm và dột nước',NULL,'Đang kinh doanh'),('HH04000008','Thùng carton 5 lớp vừa','Bao bì','kg',0.65,'Thùng carton 5 lớp sóng cỡ trung đựng chai lọ premix vi lượng (vỏ ~0.65 kg/thùng)','Kho thoáng mát, xếp không quá 5 lớp thùng',NULL,'Đang kinh doanh'),('HH04000009','Thùng carton 5 lớp lớn','Bao bì','kg',0.9,'Thùng carton 5 lớp cỡ lớn chịu lực cao dùng đóng gói tổng hợp (vỏ ~0.90 kg/thùng)','Nơi cao ráo, cách sàn 15cm, PCCC nghiêm ngặt',NULL,'Đang kinh doanh'),('HH04000010','Bao PP dệt 10 kg','Bao bì','kg',0.08,'Vỏ bao PP dệt tải trọng 10 kg dùng đóng gói thức ăn đậm đặc, con giống (vỏ ~0.08 kg/bao)','Xếp gọn gàng trên kệ pallet, tránh xa nguồn nhiệt',NULL,'Đang kinh doanh'),('HH04000011','Bao PP dệt 50 kg','Bao bì','kg',0.18,'Vỏ bao PP dệt khổ lớn chịu tải 50 kg đóng gói nguyên liệu thô và cám bò (vỏ ~0.18 kg/bao)','Kho khô ráo thoáng mát, chống bụi bẩn',NULL,'Đang kinh doanh'),('HH04000012','Bao BOPP ghép màng','Bao bì','kg',0.16,'Vỏ bao phức hợp ghép màng bóng BOPP chất lượng cao chống thẩm thấu (vỏ ~0.16 kg/bao)','Nơi râm mát, tránh ánh nắng chiếu trực tiếp',NULL,'Đang kinh doanh'),('HH04000013','Bao PE lót trong','Bao bì','kg',0.09,'Túi nilon PE lót trong khổ lớn dùng cho bao 40–50 kg ngăn ẩm và chống rò rỉ (vỏ ~0.09 kg/bao)','Bọc kín trong túi bảo hộ, tránh bụi bặm',NULL,'Đang kinh doanh'),('HH04000014','Thùng carton 3 lớp','Bao bì','kg',0.3,'Thùng carton sóng 3 lớp trọng lượng nhẹ dùng đóng gói vật tư phụ gia nhỏ (vỏ ~0.30 kg/thùng)','Kho khô ráo tuyệt đối, kê cao cách mặt sàn',NULL,'Đang kinh doanh'),('HH04000015','Màng PE quấn pallet','Bao bì','kg',3,'Cuộn màng nhựa căng PE dẻo quấn cố định khối hàng pallet chống ẩm bụi (~3.0 kg/cuộn)','Kho râm mát, dựng đứng hoặc xếp ngang giá kệ',NULL,'Đang kinh doanh'),('HH04000016','Bao PP tráng PE','Bao bì','kg',0.22,'Vỏ bao vải PP dệt phủ một lớp tráng keo PE tăng cường chống rách và ẩm (vỏ ~0.22 kg/bao)','Nơi khô thoáng, xếp ngay ngắn trên kệ kho',NULL,'Đang kinh doanh'),('HH04000017','Bao giấy nhiều lớp','Bao bì','kg',0.35,'Bao giấy Kraft tự nhiên 3-4 lớp thân thiện môi trường đóng gói premix (vỏ ~0.35 kg/bao)','Kho khô ráo tuyệt đối, chống ẩm ướt dột nước',NULL,'Đang kinh doanh'),('HH04000018','Chỉ may bao','Bao bì','kg',1,'Chỉ may công nghiệp dùng đóng miệng bao thức ăn chăn nuôi','Nơi khô ráo, sạch sẽ, tránh ẩm và bụi bẩn',NULL,'Đang kinh doanh'),('HH05000001','Premix vitamin heo','Phụ gia','kg',25,'Hỗn hợp vi khoáng và vitamin thiết yếu cho heo các giai đoạn (bao 25 kg)','Kho mát < 25°C, tránh ánh sáng trực tiếp, chống ẩm',180,'Đang kinh doanh'),('HH05000002','Premix vitamin gia cầm','Phụ gia','kg',5,'Hỗn hợp vitamin và khoáng hòa tan chuyên biệt cho gà vịt (thùng 5 kg)','Kho lạnh mát 15-22°C, đậy kín sau khi sử dụng',180,'Đang kinh doanh'),('HH05000003','Premix vitamin thủy sản','Phụ gia','kg',25,'Hỗn hợp vi lượng bền trong nước cho cá tra và tôm (bao 25 kg)','Kho mát, đậy kín bao bì tránh hút ẩm',180,'Đang kinh doanh'),('HH05000004','Lysine','Phụ gia','kg',25,'L-Lysine HCl 98.5% axit amin thiết yếu tổng hợp cân bằng đạm (bao 25 kg)','Râm mát, kín khí, tránh không khí ẩm gây vón',730,'Đang kinh doanh'),('HH05000005','Methionine','Phụ gia','kg',25,'DL-Methionine 99% axit amin gốc lưu huỳnh kích thích tăng trọng (bao 25 kg)','Khô ráo, thoáng khí, nhiệt độ phòng tiêu chuẩn',730,'Đang kinh doanh'),('HH05000006','Enzyme phytase','Phụ gia','kg',25,'Enzyme sinh học giải phóng phospho hữu cơ từ thực vật, tăng hấp thu (bao 25 kg)','Kho mát < 25°C, tránh nhiệt cao làm mất hoạt tính men',365,'Đang kinh doanh'),('HH05000007','Enzyme xylanase','Phụ gia','kg',25,'Enzyme phân giải chất xơ hòa tan giảm độ nhớt đường ruột vật nuôi (bao 25 kg)','Kho khô mát, tránh ẩm ướt và ánh nắng trực tiếp',365,'Đang kinh doanh'),('HH05000008','Probiotic','Phụ gia','kg',25,'Bào tử men vi sinh có ích chịu nhiệt ổn định hệ vi sinh đường ruột (bao 25 kg)','Kho mát < 25°C, bao bì ép kín tránh ẩm mốc',365,'Đang kinh doanh'),('HH05000009','Chất chống oxy hóa','Phụ gia','kg',25,'Hợp chất ngăn ngừa ôi thiu lipid, bảo vệ vitamin và chất béo trong thức ăn (bao 25 kg)','Kho khô ráo, thoáng khí, đậy kín sau mở bao',365,'Đang kinh doanh'),('HH05000010','Threonine','Phụ gia','kg',25,'L-Threonine 98.5% axit amin giới hạn duy trì chức năng niêm mạc ruột (bao 25 kg)','Kho râm mát, thông gió tốt, đậy kín miệng bao',730,'Đang kinh doanh'),('HH05000011','Tryptophan','Phụ gia','kg',25,'L-Tryptophan 98% axit amin thiết yếu kích thích thèm ăn và giảm stress (bao 25 kg)','Kho mát mẻ, tránh ánh nắng chiếu trực tiếp',730,'Đang kinh doanh'),('HH05000012','Choline chloride','Phụ gia','kg',25,'Choline chloride 60% dạng hạt bột hỗ trợ chuyển hóa chất béo tại gan (bao 25 kg)','Khô ráo tuyệt đối, chống hút ẩm vón cục',365,'Đang kinh doanh'),('HH05000013','Vitamin C','Phụ gia','kg',25,'Axit ascorbic dạng bọc chống oxy hóa nâng cao sức đề kháng cho vật nuôi (bao 25 kg)','Kho lạnh mát < 20°C, bao bì tráng bạc cản sáng',365,'Đang kinh doanh'),('HH05000014','Chất hấp phụ độc tố','Phụ gia','kg',25,'Khoáng sét tự nhiên liên kết chọn lọc và đào thải độc tố nấm mốc (bao 25 kg)','Kho khô thoáng, kê pallet cách sàn',730,'Đang kinh doanh'),('HH05000015','Chất chống nấm mốc','Phụ gia','kg',25,'Hợp chất muối propionate ức chế bào tử nấm mốc sinh sôi trong cám (bao 25 kg)','Kho khô ráo, đậy kín sau khi sử dụng',365,'Đang kinh doanh'),('HH05000016','Betaine','Phụ gia','kg',25,'Betaine hydrochloride 98% điều hòa áp suất thẩm thấu và tích lũy nạc (bao 25 kg)','Khô mát, chống hút ẩm cực tốt, bao kín',730,'Đang kinh doanh'),('HH05000017','Axit hữu cơ','Phụ gia','kg',25,'Hỗn hợp axit citric, formic, lactic hạ pH đường tiêu hóa diệt khuẩn hại (bao 25 kg)','Nơi râm mát, thông gió tự nhiên, tránh nắng',365,'Đang kinh doanh'),('HH05000018','Chất tạo màu','Phụ gia','kg',25,'Sắc tố tự nhiên chiết xuất cúc vạn thọ tạo màu vàng lòng đỏ trứng và da gà (bao 25 kg)','Kho mát kín gió, giữ trong bao nhôm kín tránh bay màu',365,'Đang kinh doanh');
/*!40000 ALTER TABLE `hanghoa` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kehoachsanxuat`
--

DROP TABLE IF EXISTS `kehoachsanxuat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kehoachsanxuat` (
  `maKeHoach` varchar(14) NOT NULL,
  `maXuong` varchar(9) NOT NULL,
  `ngayBatDau` date NOT NULL,
  `ngayKetThuc` date NOT NULL,
  `trangThai` varchar(19) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ cấp nguyên liệu',
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maKeHoach`),
  KEY `fk_KeHoachSanXuat_1` (`maXuong`),
  KEY `idx_KHSX_trangThai` (`trangThai`,`ngayBatDau`),
  CONSTRAINT `fk_KeHoachSanXuat_1` FOREIGN KEY (`maXuong`) REFERENCES `xuongsanxuat` (`maXuong`),
  CONSTRAINT `ck_KeHoachSanXuat_1` CHECK (`maKeHoach` regexp '^KHSX[0-9]{10}$'),
  CONSTRAINT `ck_KeHoachSanXuat_2` CHECK (`ngayKetThuc` >= `ngayBatDau`),
  CONSTRAINT `ck_KeHoachSanXuat_3` CHECK (`trangThai` in ('Chờ cấp nguyên liệu','Đang sản xuất','Đã hoàn thành','Đã hủy'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kehoachsanxuat`
--

LOCK TABLES `kehoachsanxuat` WRITE;
/*!40000 ALTER TABLE `kehoachsanxuat` DISABLE KEYS */;
INSERT INTO `kehoachsanxuat` VALUES ('KHSX2607100001','XSX000002','2026-07-10','2026-07-25','Đã hoàn thành','Kế hoạch sản xuất đợt 1 tháng 2026-07'),('KHSX2607200002','XSX000002','2026-07-20','2026-07-28','Đang sản xuất','Kế hoạch sản xuất đợt 2 tháng 2026-07'),('KHSX2608100001','XSX000003','2026-08-10','2026-08-25','Đã hoàn thành','Kế hoạch sản xuất đợt 1 tháng 2026-08'),('KHSX2608200002','XSX000002','2026-08-20','2026-08-28','Đang sản xuất','Kế hoạch sản xuất đợt 2 tháng 2026-08'),('KHSX2609100001','XSX000001','2026-09-10','2026-09-25','Đã hoàn thành','Kế hoạch sản xuất đợt 1 tháng 2026-09'),('KHSX2609200002','XSX000002','2026-09-20','2026-09-28','Đang sản xuất','Kế hoạch sản xuất đợt 2 tháng 2026-09'),('KHSX2610107001','XSX000002','2026-10-10','2026-10-25','Đã hoàn thành','Kế hoạch sản xuất đợt 1 tháng 2026-10'),('KHSX2610207002','XSX000002','2026-10-20','2026-10-28','Đang sản xuất','Kế hoạch sản xuất đợt 2 tháng 2026-10'),('KHSX2611070001','XSX000001','2026-10-24','2026-11-12','Đang sản xuất','Đang cấp nguyên liệu; thực tế có thể vượt kế hoạch'),('KHSX2611070002','XSX000002','2026-10-24','2026-10-24','Đã hoàn thành','Kế hoạch một ngày, ngày kết thúc bằng ngày bắt đầu'),('KHSX2611080001','XSX000001','2026-10-25','2026-11-13','Chờ cấp nguyên liệu','Chờ cấp nguyên liệu'),('KHSX2611080002','XSX000003','2026-10-25','2026-11-12','Đã hủy','Kế hoạch hủy, không phát sinh xuất kho'),('KHSX2611090001','XSX000001','2026-10-26','2026-10-27','Đã hoàn thành','Kế hoạch lịch sử đã kết thúc'),('KHSX2611100001','XSX000003','2026-10-27','2026-11-15','Đã hủy','Kế hoạch bị từ chối do trùng lịch bảo dưỡng định kỳ máy ép viên'),('KHSX2611108001','XSX000003','2026-11-10','2026-11-25','Đã hoàn thành','Kế hoạch sản xuất đợt 1 tháng 2026-11'),('KHSX2611110001','XSX000001','2026-10-27','2026-11-15','Đang sản xuất','Kế hoạch sản xuất thức ăn heo con đang triển khai cấp nguyên liệu'),('KHSX2611120001','XSX000002','2026-10-28','2026-11-18','Chờ cấp nguyên liệu','Kế hoạch sản xuất cám thủy sản chờ duyệt hạn ngạch nguyên liệu'),('KHSX2611208002','XSX000002','2026-11-20','2026-11-28','Đang sản xuất','Kế hoạch sản xuất đợt 2 tháng 2026-11');
/*!40000 ALTER TABLE `kehoachsanxuat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ketquakiemke`
--

DROP TABLE IF EXISTS `ketquakiemke`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ketquakiemke` (
  `maKetQuaKiemKe` varchar(16) NOT NULL,
  `maBienBanKiemKe` varchar(14) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `soLuongSoSach` double NOT NULL,
  `soLuongThucTe` double NOT NULL,
  `chenhLech` double GENERATED ALWAYS AS (`soLuongThucTe` - `soLuongSoSach`) STORED,
  `maNhanVienKiemKe` varchar(8) NOT NULL,
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maKetQuaKiemKe`),
  UNIQUE KEY `uq_KetQuaKiemKe_1` (`maBienBanKiemKe`,`maLoHang`,`maViTri`),
  KEY `fk_KetQuaKiemKe_2` (`maLoHang`),
  KEY `fk_KetQuaKiemKe_3` (`maViTri`),
  KEY `fk_KetQuaKiemKe_4` (`maNhanVienKiemKe`),
  CONSTRAINT `fk_KetQuaKiemKe_1` FOREIGN KEY (`maBienBanKiemKe`) REFERENCES `bienbankiemke` (`maBienBanKiemKe`),
  CONSTRAINT `fk_KetQuaKiemKe_2` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_KetQuaKiemKe_3` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_KetQuaKiemKe_4` FOREIGN KEY (`maNhanVienKiemKe`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_KetQuaKiemKe_1` CHECK (`maKetQuaKiemKe` regexp '^KQKK[0-9]{12}$'),
  CONSTRAINT `ck_KetQuaKiemKe_2` CHECK (`soLuongSoSach` >= 0),
  CONSTRAINT `ck_KetQuaKiemKe_3` CHECK (`soLuongThucTe` >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ketquakiemke`
--

LOCK TABLES `ketquakiemke` WRITE;
/*!40000 ALTER TABLE `ketquakiemke` DISABLE KEYS */;
INSERT INTO `ketquakiemke` VALUES ('KQKK260725000001','BBKK2607250001','LO2607040001','VT010101010001',8600,8600,0,'NV000009','Khớp sổ sách 100%'),('KQKK260725000002','BBKK2607250004','LO2607160090','VT010101010019',400,400,0,'NV000011','Khớp tồn bao thành phẩm'),('KQKK260725000003','BBKK2607250001','LO2607040002','VT010102010002',4950,4950,0,'NV000009','Đếm chuẩn xác không lệch'),('KQKK260725000004','BBKK2607260002','LO2607040001','VT010101010001',8600,8590,-10,'NV000009','Hao hụt tự nhiên do bay hơi ẩm'),('KQKK260725000005','BBKK2607260002','LO2607040001','VT010301010005',100,110,10,'NV000009','Sai sót ghi thẻ kho chuyển ô'),('KQKK260725000006','BBKK2607260002','LO2607040002','VT010102010002',4950,4945,-5,'NV000009','Rơi vãi bốc dỡ'),('KQKK260725000007','BBKK2607270003','LO2607040001','VT010101010001',8590,8605,15,'NV000009','Chưa cập nhật phiếu nhập trả'),('KQKK260825000001','BBKK2608250001','LO2608040001','VT010101010001',8600,8600,0,'NV000009','Khớp sổ sách 100%'),('KQKK260825000002','BBKK2608250004','LO2608160090','VT010102010020',400,400,0,'NV000011','Khớp tồn bao thành phẩm'),('KQKK260825000003','BBKK2608250001','LO2608040002','VT010102010002',4950,4950,0,'NV000009','Đếm chuẩn xác không lệch'),('KQKK260825000004','BBKK2608260002','LO2608040001','VT010101010001',8600,8590,-10,'NV000009','Hao hụt tự nhiên do bay hơi ẩm'),('KQKK260825000005','BBKK2608260002','LO2608040001','VT010301010005',100,110,10,'NV000009','Sai sót ghi thẻ kho chuyển ô'),('KQKK260825000006','BBKK2608260002','LO2608040002','VT010102010002',4950,4945,-5,'NV000009','Rơi vãi bốc dỡ'),('KQKK260825000007','BBKK2608270003','LO2608040001','VT010101010001',8590,8605,15,'NV000009','Chưa cập nhật phiếu nhập trả'),('KQKK260925000001','BBKK2609250001','LO2609040001','VT010101010001',8600,8600,0,'NV000009','Khớp sổ sách 100%'),('KQKK260925000002','BBKK2609250004','LO2609160090','VT010201010021',400,400,0,'NV000011','Khớp tồn bao thành phẩm'),('KQKK260925000003','BBKK2609250001','LO2609040002','VT010102010002',4950,4950,0,'NV000009','Đếm chuẩn xác không lệch'),('KQKK260925000004','BBKK2609260002','LO2609040001','VT010101010001',8600,8590,-10,'NV000009','Hao hụt tự nhiên do bay hơi ẩm'),('KQKK260925000005','BBKK2609260002','LO2609040001','VT010301010005',100,110,10,'NV000009','Sai sót ghi thẻ kho chuyển ô'),('KQKK260925000006','BBKK2609260002','LO2609040002','VT010102010002',4950,4945,-5,'NV000009','Rơi vãi bốc dỡ'),('KQKK260925000007','BBKK2609270003','LO2609040001','VT010101010001',8590,8605,15,'NV000009','Chưa cập nhật phiếu nhập trả'),('KQKK261025007001','BBKK2610257001','LO2610047001','VT010101010001',8500,8500,0,'NV000009','Khớp sổ sách 100%'),('KQKK261025007002','BBKK2610257004','LO2610167090','VT010202010022',400,400,0,'NV000011','Khớp tồn bao thành phẩm'),('KQKK261025007003','BBKK2610257001','LO2610047002','VT010102010002',4950,4950,0,'NV000009','Đếm chuẩn xác không lệch'),('KQKK261025007004','BBKK2610267002','LO2610047001','VT010101010001',8500,8490,-10,'NV000009','Hao hụt tự nhiên do bay hơi ẩm'),('KQKK261025007005','BBKK2610267002','LO2610047001','VT010301010005',100,110,10,'NV000009','Sai sót ghi thẻ kho chuyển ô'),('KQKK261025007006','BBKK2610267002','LO2610047002','VT010102010002',4950,4945,-5,'NV000009','Rơi vãi bốc dỡ'),('KQKK261025007007','BBKK2610277003','LO2610047001','VT010101010001',8490,8505,15,'NV000009','Chưa cập nhật phiếu nhập trả'),('KQKK261109000001','BBKK2611090001','LO2611020001','VT010301010005',3200,3180,-20,'NV000009','Thiếu 20 kg do rơi vãi đã được xác minh'),('KQKK261109000002','BBKK2611090001','LO2611010003','VT010202010004',4500,4510,10,'NV000009','Thừa 10 kg từ cân lại pallet'),('KQKK261109000003','BBKK2611090001','LO2611010001','VT010101010001',7500,7500,0,'NV000009','Đã kiểm đếm đúng bằng sổ sách'),('KQKK261109000004','BBKK2611090002','LO2611020002','VT010202010004',1000,995,-5,'NV000009','Chờ xác minh hao hụt độ ẩm'),('KQKK261109000005','BBKK2611090002','LO2611010001','VT010101010001',7500,7510,10,'NV000009','Có dấu hiệu để nhầm pallet giữa hai ô'),('KQKK261109000006','BBKK2611090002','LO2611030004','VT010201010003',0,0,0,'NV000009','Đã đếm xác nhận 0 kg; không phải chưa đếm'),('KQKK261109000007','BBKK2611090003','LO2611020005','VT010101010043',2500,2510,10,'NV000009','Thừa 10 kg, đang rà soát chứng từ'),('KQKK261109000008','BBKK2611090003','LO2611020006','VT010102010044',400,400,0,'NV000009','Không chênh lệch'),('KQKK261109000009','BBKK2611090004','LO2611050003','VT010102010020',3000,2999,-1,'NV000009','Thiếu 1 kg, cần kiểm tra lại cân'),('KQKK261109000010','BBKK2611090004','LO2611050002','VT010101010019',3200,3180,-20,'NV000009','Thiếu 20 kg do nghi nhầm nhận dạng lô'),('KQKK261109000011','BBKK2611090005','LO2611030001','VT010101010061',120,120,0,'NV000009','Bao bì đúng sổ'),('KQKK261109000012','BBKK2611090005','LO2611030002','VT010102010062',227.5,227.5,0,'NV000009','Thùng carton đúng sổ'),('KQKK261110000001','BBKK2611100001','LO2611010001','VT010102010002',2500,2500,0,'NV000009','Một vị trí đã hoàn thành kiểm đếm'),('KQKK261110000002','BBKK2611100001','LO2611010002','VT010101010001',3000,2980,-20,'NV000009','Thiếu 20 kg nghi vấn thất thoát trong ca trực đêm'),('KQKK261110000003','BBKK2611100001','LO2611010003','VT010201010003',2000,2010,10,'NV000009','Thừa 10 kg do nhà cung cấp đóng dư chưa cập nhật phiếu cân'),('KQKK261111000001','BBKK2611110001','LO2611010001','VT010101010001',7400,7400,0,'NV000009','Khớp số sách'),('KQKK261111000002','BBKK2611110001','LO2611010003','VT010202010004',4460,4450,-10,'NV000009','Thiếu 10 kg hao hụt tự nhiên'),('KQKK261111000003','BBKK2611110004','LO2611010001','VT010102010080',2000,2010,10,'NV000017','Thừa 10 kg do sai sót ghi nhận'),('KQKK261111000004','BBKK2611110002','LO2611050002','VT010101010019',3200,3180,-20,'NV000009','Thiếu 20 kg nghi vấn thất thoát'),('KQKK261111000005','BBKK2611110002','LO2611050003','VT010102010020',3000,3015,15,'NV000009','Thừa 15 kg chưa cập nhật mẻ đóng gói'),('KQKK261111000006','BBKK2611110002','LO2610140044','VT010201010021',2000,2000,0,'NV000009','Khớp số sách'),('KQKK261111000007','BBKK2611110003','LO2611020005','VT010101010043',2500,2500,0,'NV000009','Khớp số sách'),('KQKK261111000008','BBKK2611110003','LO2611020006','VT010102010044',400,395,-5,'NV000009','Thiếu 5 kg bay hơi vi chất'),('KQKK261125008001','BBKK2611258001','LO2611048001','VT010101010001',8500,8500,0,'NV000009','Khớp sổ sách 100%'),('KQKK261125008002','BBKK2611258004','LO2611168090','VT010301010023',400,400,0,'NV000011','Khớp tồn bao thành phẩm'),('KQKK261125008003','BBKK2611258001','LO2611048002','VT010102010002',4950,4950,0,'NV000009','Đếm chuẩn xác không lệch'),('KQKK261125008004','BBKK2611268002','LO2611048001','VT010101010001',8500,8490,-10,'NV000009','Hao hụt tự nhiên do bay hơi ẩm'),('KQKK261125008005','BBKK2611268002','LO2611048001','VT010301010005',100,110,10,'NV000009','Sai sót ghi thẻ kho chuyển ô'),('KQKK261125008006','BBKK2611268002','LO2611048002','VT010102010002',4950,4945,-5,'NV000009','Rơi vãi bốc dỡ'),('KQKK261125008007','BBKK2611278003','LO2611048001','VT010101010001',8490,8505,15,'NV000009','Chưa cập nhật phiếu nhập trả');
/*!40000 ALTER TABLE `ketquakiemke` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `ketquakiemtra`
--

DROP TABLE IF EXISTS `ketquakiemtra`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `ketquakiemtra` (
  `maKetQuaKiemTra` bigint(20) NOT NULL AUTO_INCREMENT,
  `maBienBan` varchar(16) NOT NULL,
  `maTieuChi` varchar(8) NOT NULL,
  `giaTriDoDuoc` double DEFAULT NULL,
  `giaTriDinhTinh` varchar(150) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `danhGia` varchar(15) NOT NULL,
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maKetQuaKiemTra`),
  UNIQUE KEY `uq_KetQuaKiemTra_1` (`maBienBan`,`maTieuChi`),
  KEY `fk_KetQuaKiemTra_2` (`maTieuChi`),
  CONSTRAINT `fk_KetQuaKiemTra_1` FOREIGN KEY (`maBienBan`) REFERENCES `bienbankiemdinhchatluong` (`maBienBan`),
  CONSTRAINT `fk_KetQuaKiemTra_2` FOREIGN KEY (`maTieuChi`) REFERENCES `tieuchikiemtra` (`maTieuChi`),
  CONSTRAINT `ck_KetQuaKiemTra_1` CHECK (`danhGia` in ('Đạt','Không đạt')),
  CONSTRAINT `ck_KetQuaKiemTra_2` CHECK (`giaTriDoDuoc` is not null or `giaTriDinhTinh` is not null and char_length(trim(`giaTriDinhTinh`)) > 0),
  CONSTRAINT `ck_KetQuaKiemTra_3` CHECK (`danhGia` <> 'Không đạt' or `ghiChu` is not null and char_length(trim(`ghiChu`)) > 0)
) ENGINE=InnoDB AUTO_INCREMENT=149 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `ketquakiemtra`
--

LOCK TABLES `ketquakiemtra` WRITE;
/*!40000 ALTER TABLE `ketquakiemtra` DISABLE KEYS */;
INSERT INTO `ketquakiemtra` VALUES (1,'BBKDCL2611010001','TC000001',13.6,NULL,'Đạt','Tiêu chí đánh giá: raw_preliminary'),(2,'BBKDCL2611010002','TC000001',12.5,NULL,'Đạt','Tiêu chí đánh giá: raw_final'),(3,'BBKDCL2611010003','TC000001',11.8,NULL,'Đạt','Tiêu chí đánh giá: rawB_ok'),(4,'BBKDCL2611010004','TC000001',13.2,NULL,'Đạt','Tiêu chí đánh giá: soy_ok'),(5,'BBKDCL2611020001','TC000001',12,NULL,'Đạt','Tiêu chí đánh giá: rice_ok'),(6,'BBKDCL2611020002','TC000001',12.3,NULL,'Đạt','Tiêu chí đánh giá: fish_ok'),(7,'BBKDCL2611020003','TC000001',11.7,NULL,'Đạt','Tiêu chí đánh giá: expired_ok_past'),(8,'BBKDCL2611020004','TC000001',17.3,NULL,'Không đạt','Tiêu chí đánh giá: badQC_fail'),(9,'BBKDCL2611020005','TC000007',2.2,NULL,'Đạt','Tiêu chí đánh giá: premix_ok'),(10,'BBKDCL2611020006','TC000008',1200000,NULL,'Đạt','Tiêu chí đánh giá: enzyme_ok'),(11,'BBKDCL2611020007','TC000007',4.5,NULL,'Đạt','Tiêu chí đánh giá: retest_pending'),(12,'BBKDCL2611030001','TC000009',NULL,'Bao nguyên vẹn, khô sạch','Đạt','Tiêu chí đánh giá: bag_ok'),(13,'BBKDCL2611030002','TC000004',NULL,'Màu sắc đúng mẫu','Đạt','Tiêu chí đánh giá: carton_ok'),(14,'BBKDCL2611030003','TC000001',13,NULL,'Đạt','Tiêu chí đánh giá: soon_ok'),(15,'BBKDCL2611030004','TC000001',12.2,NULL,'Đạt','Tiêu chí đánh giá: consumed_ok'),(16,'BBKDCL2611030005','TC000001',12.5,NULL,'Đạt','Tiêu chí đánh giá: backup_ok'),(17,'BBKDCL2611040001','TC000001',18.2,NULL,'Không đạt','Tiêu chí đánh giá: rejected_fail'),(18,'BBKDCL2611050001','TC000004',NULL,'Mẫu còn chờ đối chiếu','Đạt','Tiêu chí đánh giá: waiting_pending'),(19,'BBKDCL2611050002','TC000006',97.5,NULL,'Đạt','Tiêu chí đánh giá: pig_ok'),(20,'BBKDCL2611050003','TC000006',92.5,NULL,'Đạt','Tiêu chí đánh giá: chicken_ok'),(21,'BBKDCL2611050004','TC000005',NULL,'Không có mùi lạ','Đạt','Tiêu chí đánh giá: semi_ok'),(22,'BBKDCL2611050005','TC000004',NULL,'Bình thường lúc mới nhập','Đạt','Tiêu chí đánh giá: destroy_ok'),(23,'BBKDCL2611060001','TC000006',95,NULL,'Đạt','Tiêu chí đánh giá: pending_putaway_ok'),(24,'BBKDCL2611060002','TC000005',NULL,'Cần kiểm tra thêm','Đạt','Tiêu chí đánh giá: fresh_pending'),(25,'BBKDCL2611010002','TC000002',19.1,NULL,'Đạt','Chỉ có ngưỡng tối thiểu'),(26,'BBKDCL2611010002','TC000003',6.2,'Không phát hiện dấu hiệu bất thường','Đạt','Vừa định lượng vừa định tính'),(27,'BBKDCL2611020004','TC000005',NULL,'Mùi mốc nặng','Không đạt','Mẫu nhiễm mốc'),(28,'BBKDCL2611050002','TC000010',82.3,NULL,'Đạt','Trong khoảng mục tiêu'),(29,'BBKDCL2610050025','TC000001',12.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(30,'BBKDCL2610050026','TC000001',11.8,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(31,'BBKDCL2610060027','TC000001',12,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(32,'BBKDCL2610080028','TC000002',46.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(33,'BBKDCL2610100029','TC000002',36,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(34,'BBKDCL2610100030','TC000002',32.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(35,'BBKDCL2610100031','TC000001',0.1,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(36,'BBKDCL2610100032','TC000001',0.1,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(37,'BBKDCL2610120033','TC000002',61,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(38,'BBKDCL2610120034','TC000002',50.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(39,'BBKDCL2610120035','TC000002',58.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(40,'BBKDCL2610200036','TC000003',0.1,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(41,'BBKDCL2610210037','TC000003',0.1,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(42,'BBKDCL2610210038','TC000003',0.1,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(43,'BBKDCL2610210039','TC000003',0.1,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(44,'BBKDCL2610230040','TC000001',6.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(45,'BBKDCL2610220041','TC000001',8,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(46,'BBKDCL2610220042','TC000001',7.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(47,'BBKDCL2610230043','TC000001',6,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(48,'BBKDCL2610140044','TC000001',11.2,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(49,'BBKDCL2610140045','TC000001',11,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(50,'BBKDCL2610150046','TC000001',11.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(51,'BBKDCL2610150047','TC000001',11.4,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(52,'BBKDCL2610160048','TC000001',11,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(53,'BBKDCL2610160049','TC000001',11.2,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(54,'BBKDCL2610170050','TC000001',11.8,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(55,'BBKDCL2610170051','TC000001',11.6,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(56,'BBKDCL2610180052','TC000001',10.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(57,'BBKDCL2610180053','TC000001',10.8,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(58,'BBKDCL2610190054','TC000001',12,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(59,'BBKDCL2610190055','TC000001',12.2,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(60,'BBKDCL2610190056','TC000001',13,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(61,'BBKDCL2610190057','TC000001',10.5,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(62,'BBKDCL2610190058','TC000001',10.2,NULL,'Đạt','Chỉ tiêu đo kiểm đạt yêu cầu kỹ thuật'),(63,'BBKDCL2610240001','TC000001',13,NULL,'Đạt','Độ ẩm đạt chuẩn 13%'),(64,'BBKDCL2610240002','TC000001',11.2,NULL,'Đạt','Độ ẩm viên đạt 11.2%'),(65,'BBKDCL2610250001','TC000001',12.8,NULL,'Đạt','Độ ẩm sơ bộ 12.8%'),(66,'BBKDCL2610240003','TC000001',15.8,NULL,'Không đạt','Độ ẩm vượt mức tối đa 14%'),(67,'BBKDCL2611060003','TC000001',15.5,NULL,'Không đạt','Độ ẩm vượt ngưỡng cho phép 14.0%'),(68,'BBKDCL2611060004','TC000001',13.5,NULL,'Đạt','Kiểm tra lại đạt yêu cầu độ ẩm'),(69,'BBKDCL2607040001','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(70,'BBKDCL2607040001','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(71,'BBKDCL2607040002','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(72,'BBKDCL2607040002','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(73,'BBKDCL2607070003','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(74,'BBKDCL2607070003','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(75,'BBKDCL2607070004','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(76,'BBKDCL2607070004','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(77,'BBKDCL2607100005','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(78,'BBKDCL2607100005','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(79,'BBKDCL2607130007','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(80,'BBKDCL2607130007','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(81,'BBKDCL2607160090','TC000004',18.5,NULL,'Đạt','Độ bền viên đạt yêu cầu'),(82,'BBKDCL2607160090','TC000005',NULL,'Màu vàng nâu sáng, mùi thơm đặc trưng','Đạt','Cảm quan đạt chuẩn'),(83,'BBKDCL2607160095','TC000003',45,NULL,'Đạt','Đạm đạt chuẩn'),(84,'BBKDCL2607160095','TC000004',18,NULL,'Đạt','Độ sạch đạt chuẩn'),(85,'BBKDCL2608040001','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(86,'BBKDCL2608040001','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(87,'BBKDCL2608040002','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(88,'BBKDCL2608040002','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(89,'BBKDCL2608070003','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(90,'BBKDCL2608070003','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(91,'BBKDCL2608070004','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(92,'BBKDCL2608070004','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(93,'BBKDCL2608100005','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(94,'BBKDCL2608100005','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(95,'BBKDCL2608130007','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(96,'BBKDCL2608130007','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(97,'BBKDCL2608160090','TC000004',18.5,NULL,'Đạt','Độ bền viên đạt yêu cầu'),(98,'BBKDCL2608160090','TC000005',NULL,'Màu vàng nâu sáng, mùi thơm đặc trưng','Đạt','Cảm quan đạt chuẩn'),(99,'BBKDCL2608160095','TC000003',45,NULL,'Đạt','Đạm đạt chuẩn'),(100,'BBKDCL2608160095','TC000004',18,NULL,'Đạt','Độ sạch đạt chuẩn'),(101,'BBKDCL2609040001','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(102,'BBKDCL2609040001','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(103,'BBKDCL2609040002','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(104,'BBKDCL2609040002','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(105,'BBKDCL2609070003','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(106,'BBKDCL2609070003','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(107,'BBKDCL2609070004','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(108,'BBKDCL2609070004','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(109,'BBKDCL2609100005','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(110,'BBKDCL2609100005','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(111,'BBKDCL2609130007','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(112,'BBKDCL2609130007','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(113,'BBKDCL2609160090','TC000004',18.5,NULL,'Đạt','Độ bền viên đạt yêu cầu'),(114,'BBKDCL2609160090','TC000005',NULL,'Màu vàng nâu sáng, mùi thơm đặc trưng','Đạt','Cảm quan đạt chuẩn'),(115,'BBKDCL2609160095','TC000003',45,NULL,'Đạt','Đạm đạt chuẩn'),(116,'BBKDCL2609160095','TC000004',18,NULL,'Đạt','Độ sạch đạt chuẩn'),(117,'BBKDCL2610047001','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(118,'BBKDCL2610047001','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(119,'BBKDCL2610047002','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(120,'BBKDCL2610047002','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(121,'BBKDCL2610077003','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(122,'BBKDCL2610077003','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(123,'BBKDCL2610077004','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(124,'BBKDCL2610077004','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(125,'BBKDCL2610107005','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(126,'BBKDCL2610107005','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(127,'BBKDCL2610137007','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(128,'BBKDCL2610137007','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(129,'BBKDCL2610167090','TC000004',18.5,NULL,'Đạt','Độ bền viên đạt yêu cầu'),(130,'BBKDCL2610167090','TC000005',NULL,'Màu vàng nâu sáng, mùi thơm đặc trưng','Đạt','Cảm quan đạt chuẩn'),(131,'BBKDCL2610167095','TC000003',45,NULL,'Đạt','Đạm đạt chuẩn'),(132,'BBKDCL2610167095','TC000004',18,NULL,'Đạt','Độ sạch đạt chuẩn'),(133,'BBKDCL2611048001','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(134,'BBKDCL2611048001','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(135,'BBKDCL2611048002','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(136,'BBKDCL2611048002','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(137,'BBKDCL2611078003','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(138,'BBKDCL2611078003','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(139,'BBKDCL2611078004','TC000001',11.8,NULL,'Đạt','Độ ẩm đạt chuẩn'),(140,'BBKDCL2611078004','TC000003',46.5,NULL,'Đạt','Hàm lượng đạm cao'),(141,'BBKDCL2611108005','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(142,'BBKDCL2611108005','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(143,'BBKDCL2611138007','TC000001',12.5,NULL,'Đạt','Độ ẩm tiêu chuẩn an toàn'),(144,'BBKDCL2611138007','TC000002',0.8,NULL,'Đạt','Tạp chất trong ngưỡng cho phép'),(145,'BBKDCL2611168090','TC000004',18.5,NULL,'Đạt','Độ bền viên đạt yêu cầu'),(146,'BBKDCL2611168090','TC000005',NULL,'Màu vàng nâu sáng, mùi thơm đặc trưng','Đạt','Cảm quan đạt chuẩn'),(147,'BBKDCL2611168095','TC000003',45,NULL,'Đạt','Đạm đạt chuẩn'),(148,'BBKDCL2611168095','TC000004',18,NULL,'Đạt','Độ sạch đạt chuẩn');
/*!40000 ALTER TABLE `ketquakiemtra` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `kho`
--

DROP TABLE IF EXISTS `kho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `kho` (
  `maKho` varchar(7) NOT NULL,
  `tenKho` varchar(100) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `diaChi` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `loaiKho` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang hoạt động',
  `ngayTao` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`maKho`),
  CONSTRAINT `ck_Kho_1` CHECK (`maKho` regexp '^K(01|02|03|04|05|06)[0-9]{4}$'),
  CONSTRAINT `ck_Kho_2` CHECK (char_length(trim(`tenKho`)) > 0),
  CONSTRAINT `ck_Kho_3` CHECK (`loaiKho` in ('Nguyên liệu','Thành phẩm','Phụ gia','Bao bì','Tổng hợp','Hàng lỗi')),
  CONSTRAINT `ck_Kho_4` CHECK (`trangThai` in ('Đang hoạt động','Đang bảo trì','Đã đóng cửa'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `kho`
--

LOCK TABLES `kho` WRITE;
/*!40000 ALTER TABLE `kho` DISABLE KEYS */;
INSERT INTO `kho` VALUES ('K010001','Kho nguyên liệu','Lô A1-A4, Đường Số 2, KCN Tân Tạo, Q. Bình Tân, TP.HCM','Nguyên liệu','Đang hoạt động','2026-11-17 15:37:51'),('K020001','Kho thành phẩm','Lô B1-B3, Đường Số 2, KCN Tân Tạo, Q. Bình Tân, TP.HCM','Thành phẩm','Đang hoạt động','2026-11-17 15:37:51'),('K030001','Kho phụ gia','Lô C1-C2, Đường Số 3, KCN Tân Tạo, Q. Bình Tân, TP.HCM','Phụ gia','Đang hoạt động','2026-11-17 15:37:51'),('K040001','Kho bao bì','Lô D1, Đường Số 3, KCN Tân Tạo, Q. Bình Tân, TP.HCM','Bao bì','Đang hoạt động','2026-11-17 15:37:51'),('K050001','Trung tâm phân phối','Khu C, Cụm Logistics KCN Đức Hòa 1, H. Đức Hòa, Long An','Tổng hợp','Đang hoạt động','2026-11-17 15:37:51'),('K060001','Kho hàng lỗi','Khu E, Đường Số 3, KCN Tân Tạo, Q. Bình Tân, TP.HCM','Hàng lỗi','Đang hoạt động','2026-11-17 15:37:51');
/*!40000 ALTER TABLE `kho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `khuvuc`
--

DROP TABLE IF EXISTS `khuvuc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `khuvuc` (
  `maKhuVuc` varchar(8) NOT NULL,
  `maKho` varchar(7) NOT NULL,
  `tenKhuVuc` varchar(80) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `loaiKhuVuc` varchar(20) NOT NULL DEFAULT 'Lưu trữ chính',
  `trangThai` varchar(18) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang hoạt động',
  `moTa` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maKhuVuc`),
  KEY `idx_KhuVuc_kho_loai` (`maKho`,`loaiKhuVuc`),
  CONSTRAINT `fk_KhuVuc_1` FOREIGN KEY (`maKho`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `ck_KhuVuc_1` CHECK (`maKhuVuc` regexp '^KV(01|02|03|04|05)[0-9]{4}$'),
  CONSTRAINT `ck_KhuVuc_2` CHECK (char_length(trim(`tenKhuVuc`)) > 0),
  CONSTRAINT `ck_KhuVuc_3` CHECK (`loaiKhuVuc` in ('Lưu trữ chính','Tiếp nhận tạm','Cách ly','Đóng gói','Xuất hàng')),
  CONSTRAINT `ck_KhuVuc_4` CHECK (`trangThai` in ('Đang hoạt động','Đã ngừng hoạt động'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `khuvuc`
--

LOCK TABLES `khuvuc` WRITE;
/*!40000 ALTER TABLE `khuvuc` DISABLE KEYS */;
INSERT INTO `khuvuc` VALUES ('KV010001','K010001','Khu lưu trữ nguyên liệu','Lưu trữ chính','Đang hoạt động','Hệ thống ô kệ lưu trữ nông sản thô'),('KV010002','K020001','Khu lưu trữ thành phẩm','Lưu trữ chính','Đang hoạt động','Kệ lưu trữ thức ăn chăn nuôi đóng bao'),('KV010003','K030001','Khu lưu trữ phụ gia','Lưu trữ chính','Đang hoạt động','Kệ kho mát bảo quản phụ gia và vitamin'),('KV010004','K040001','Khu lưu trữ bao bì','Lưu trữ chính','Đang hoạt động','Kệ lưu trữ vỏ bao PP và thùng carton'),('KV010005','K050001','Khu lưu trữ hàng phân phối','Lưu trữ chính','Đang hoạt động','Kệ hỗn hợp lưu trữ hàng phân phối'),('KV010006','K050001','gtyft','Lưu trữ chính','Đang hoạt động',NULL),('KV020001','K010001','Khu tiếp nhận nguyên liệu','Tiếp nhận tạm','Đang hoạt động','Sàn đệm tiếp nhận xe hàng nguyên liệu'),('KV020002','K020001','Khu tiếp nhận thành phẩm','Tiếp nhận tạm','Đang hoạt động','Sàn tiếp nhận thức ăn ép viên từ xưởng'),('KV020003','K030001','Khu tiếp nhận phụ gia','Tiếp nhận tạm','Đang hoạt động','Sàn tiếp nhận premix và vi lượng'),('KV020004','K040001','Khu tiếp nhận bao bì','Tiếp nhận tạm','Đang hoạt động','Sàn tiếp nhận vỏ bao và chỉ may'),('KV020005','K050001','Khu tiếp nhận hàng phân phối','Tiếp nhận tạm','Đang hoạt động','Sàn tiếp nhận trung chuyển từ nhà máy'),('KV030001','K010001','Khu cách ly nguyên liệu','Cách ly','Đang hoạt động','Khu vực cách ly hàng lỗi nguyên liệu'),('KV030002','K030001','Khu cách ly phụ gia','Cách ly','Đang hoạt động','Khu vực cách ly phụ gia quá hạn ẩm mốc'),('KV030099','K060001','Khu cách ly hàng lỗi','Cách ly','Đang hoạt động','Lưu giữ hàng chờ đánh giá và xử lý'),('KV040001','K020001','Khu đóng gói thành phẩm','Đóng gói','Đang hoạt động','Khu vực may bao và bọc màng pallet'),('KV050001','K020001','Khu tập kết xuất hàng','Xuất hàng','Đang hoạt động','Sàn tập kết cửa xuất hàng thành phẩm'),('KV050002','K040001','Khu tập kết xuất bao bì','Xuất hàng','Đang hoạt động','Sàn xuất cấp vỏ bao cho xưởng sản xuất'),('KV050003','K050001','Khu xuất hàng phân phối','Xuất hàng','Đang hoạt động','Cửa xuất hàng phân phối cho đại lý'),('KV050099','K060001','Khu xuất trả và tiêu hủy','Xuất hàng','Đang hoạt động','Tập kết hàng lỗi chờ xuất trả hoặc tiêu hủy');
/*!40000 ALTER TABLE `khuvuc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `lichsubiendongtonkho`
--

DROP TABLE IF EXISTS `lichsubiendongtonkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lichsubiendongtonkho` (
  `maBienDong` varchar(16) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `loaiGiaoDich` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `soLuongBienDong` double NOT NULL,
  `soLuongTonTruoc` double NOT NULL,
  `soLuongTonSau` double NOT NULL,
  `maChungTuLienQuan` varchar(20) NOT NULL,
  `maNhanVienThucHien` varchar(8) NOT NULL,
  `thoiGianPhatSinh` datetime NOT NULL DEFAULT current_timestamp(),
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maBienDong`),
  KEY `fk_LichSuBienDongTon_3` (`maNhanVienThucHien`),
  KEY `idx_LSBD_lo_tg` (`maLoHang`,`thoiGianPhatSinh`),
  KEY `idx_LSBD_vitri_tg` (`maViTri`,`thoiGianPhatSinh`),
  KEY `idx_LSBD_tg_loai` (`thoiGianPhatSinh`,`loaiGiaoDich`),
  KEY `idx_LSBD_chungTu` (`maChungTuLienQuan`),
  CONSTRAINT `fk_LichSuBienDongTon_1` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_LichSuBienDongTon_2` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_LichSuBienDongTon_3` FOREIGN KEY (`maNhanVienThucHien`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_LichSuBienDongTon_1` CHECK (`maBienDong` regexp '^BDTK[0-9]{12}$'),
  CONSTRAINT `ck_LichSuBienDongTon_3` CHECK (`soLuongBienDong` <> 0),
  CONSTRAINT `ck_LichSuBienDongTon_4` CHECK (`soLuongTonTruoc` >= 0),
  CONSTRAINT `ck_LichSuBienDongTon_5` CHECK (`soLuongTonSau` >= 0),
  CONSTRAINT `ck_LichSuBienDongTon_6` CHECK (char_length(trim(`maChungTuLienQuan`)) > 0),
  CONSTRAINT `ck_LichSuBienDongTon_8` CHECK (abs(`soLuongTonSau` - (`soLuongTonTruoc` + `soLuongBienDong`)) <= 0.000001),
  CONSTRAINT `ck_LichSuBienDongTon_2` CHECK (`loaiGiaoDich` in ('Nhập kho','Xuất kho','Điều chuyển đến','Điều chuyển đi','Điều chỉnh tăng','Điều chỉnh giảm','Hao hụt','NhapKho','XuatKho','DieuChuyenDen','DieuChuyenDi','DieuChinhTang','DieuChinhGiam','HaoHut')),
  CONSTRAINT `ck_LichSuBienDongTon_7` CHECK (`loaiGiaoDich` in ('Nhập kho','Điều chuyển đến','Điều chỉnh tăng','NhapKho','DieuChuyenDen','DieuChinhTang') and `soLuongBienDong` > 0 or `loaiGiaoDich` in ('Xuất kho','Điều chuyển đi','Điều chỉnh giảm','Hao hụt','XuatKho','DieuChuyenDi','DieuChinhGiam','HaoHut') and `soLuongBienDong` < 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lichsubiendongtonkho`
--

LOCK TABLES `lichsubiendongtonkho` WRITE;
/*!40000 ALTER TABLE `lichsubiendongtonkho` DISABLE KEYS */;
INSERT INTO `lichsubiendongtonkho` VALUES ('BDTK260704000001','LO2607040001','VT010101010001','Nhập kho',10000,0,10000,'PNK2607040001','NV000006','2026-07-04 15:00:00','Nhập kho lô LO2607040001'),('BDTK260704000002','LO2607040002','VT010102010002','Nhập kho',5000,0,5000,'PNK2607040001','NV000006','2026-07-04 15:00:00','Nhập kho lô LO2607040002'),('BDTK260707000003','LO2607070003','VT010201010003','Nhập kho',8000,0,8000,'PNK2607070002','NV000006','2026-07-07 15:00:00','Nhập kho lô LO2607070003'),('BDTK260707000004','LO2607070004','VT010202010004','Nhập kho',4000,0,4000,'PNK2607070002','NV000006','2026-07-07 15:00:00','Nhập kho lô LO2607070004'),('BDTK260710000005','LO2607100005','VT010202010046','Nhập kho',5000,0,5000,'PNK2607100003','NV000006','2026-07-10 15:00:00','Nhập kho lô LO2607100005'),('BDTK260713000006','LO2607130007','VT010201010045','Nhập kho',5000,0,5000,'PNK2607130004','NV000006','2026-07-13 15:00:00','Nhập kho lô LO2607130007'),('BDTK260716000007','LO2607160090','VT010101010019','Nhập kho',500,0,500,'PNK2607160090','NV000007','2026-07-16 14:00:00','Nhập thành phẩm từ XSX000002'),('BDTK260718000008','LO2607160090','VT010101010019','Xuất kho',-50,500,450,'PXK2607180001','NV000007','2026-07-18 14:00:00','Xuất bán lô LO2607160090'),('BDTK260718000009','LO2607040001','VT010101010001','Xuất kho',-200,10000,9800,'PXK2607180005','NV000010','2026-07-18 14:00:00','Xuất bán lô LO2607040001'),('BDTK260720000010','LO2607160090','VT010101010019','Xuất kho',-50,450,400,'PXK2607200002','NV000007','2026-07-20 15:00:00','Xuất bán đợt 2 lô LO2607160090'),('BDTK260721000011','LO2607040001','VT010101010001','Xuất kho',-1000,9800,8800,'PXK2607210003','NV000006','2026-07-21 11:00:00','Xuất sản xuất lô LO2607040001'),('BDTK260722000012','LO2607040002','VT010102010002','Xuất kho',-50,5000,4950,'PXK2607220004','NV000006','2026-07-22 16:30:00','Xuất trả NCC lô LO2607040002'),('BDTK260723000013','LO2607040001','VT010101010001','Điều chuyển đi',-100,8800,8700,'PDC2607230001','NV000006','2026-07-23 09:30:00','Chuyển đi ô VT010301010005'),('BDTK260723000014','LO2607040001','VT010301010005','Điều chuyển đến',100,0,100,'PDC2607230001','NV000006','2026-07-23 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK260724000015','LO2607040001','VT010101010001','Điều chuyển đi',-100,8700,8600,'PDC2607240002','NV000006','2026-07-24 09:30:00','Chuyển đi ô VT010302010006'),('BDTK260724000016','LO2607040001','VT010302010006','Điều chuyển đến',100,0,100,'PDC2607240002','NV000006','2026-07-24 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK260725000017','LO2607040001','VT010101010001','Điều chỉnh giảm',-10,8600,8590,'PDCTK2607250001','NV000003','2026-07-25 15:00:00','Giảm hao hụt kiểm kê PDCTK2607250001'),('BDTK260725000018','LO2607040001','VT010301010005','Điều chỉnh tăng',10,100,110,'PDCTK2607250002','NV000003','2026-07-25 15:30:00','Tăng tồn khớp thẻ kho PDCTK2607250002'),('BDTK260726000022','LO2607100005','VT010202010046','Hao hụt',-5,5000,4995,'EX260704','NV000006','2026-07-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 4'),('BDTK260726000026','LO2607040002','VT010102010002','Hao hụt',-5,4945,4940,'EX260708','NV000006','2026-07-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 8'),('BDTK260727000019','LO2607040002','VT010102010002','Hao hụt',-5,4950,4945,'EX260701','NV000006','2026-07-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 1'),('BDTK260727000023','LO2607130007','VT010201010045','Hao hụt',-5,5000,4995,'EX260705','NV000006','2026-07-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 5'),('BDTK260728000020','LO2607070003','VT010201010003','Hao hụt',-5,8000,7995,'EX260702','NV000006','2026-07-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 2'),('BDTK260728000024','LO2607160090','VT010101010019','Hao hụt',-5,400,395,'EX260706','NV000006','2026-07-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 6'),('BDTK260729000021','LO2607070004','VT010202010004','Hao hụt',-5,4000,3995,'EX260703','NV000006','2026-07-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 3'),('BDTK260729000025','LO2607040001','VT010101010001','Hao hụt',-5,8590,8585,'EX260707','NV000006','2026-07-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 7'),('BDTK260804000027','LO2608040001','VT010101010001','Nhập kho',10000,0,10000,'PNK2608040001','NV000006','2026-08-04 15:00:00','Nhập kho lô LO2608040001'),('BDTK260804000028','LO2608040002','VT010102010002','Nhập kho',5000,0,5000,'PNK2608040001','NV000006','2026-08-04 15:00:00','Nhập kho lô LO2608040002'),('BDTK260807000029','LO2608070003','VT010201010003','Nhập kho',8000,0,8000,'PNK2608070002','NV000006','2026-08-07 15:00:00','Nhập kho lô LO2608070003'),('BDTK260807000030','LO2608070004','VT010202010004','Nhập kho',4000,0,4000,'PNK2608070002','NV000006','2026-08-07 15:00:00','Nhập kho lô LO2608070004'),('BDTK260810000031','LO2608100005','VT010202010046','Nhập kho',5000,0,5000,'PNK2608100003','NV000006','2026-08-10 15:00:00','Nhập kho lô LO2608100005'),('BDTK260813000032','LO2608130007','VT010201010045','Nhập kho',5000,0,5000,'PNK2608130004','NV000006','2026-08-13 15:00:00','Nhập kho lô LO2608130007'),('BDTK260816000033','LO2608160090','VT010102010020','Nhập kho',500,0,500,'PNK2608160090','NV000007','2026-08-16 14:00:00','Nhập thành phẩm từ XSX000003'),('BDTK260818000034','LO2608160090','VT010102010020','Xuất kho',-50,500,450,'PXK2608180001','NV000007','2026-08-18 14:00:00','Xuất bán lô LO2608160090'),('BDTK260818000035','LO2608040001','VT010101010001','Xuất kho',-200,10000,9800,'PXK2608180005','NV000010','2026-08-18 14:00:00','Xuất bán lô LO2608040001'),('BDTK260820000036','LO2608160090','VT010102010020','Xuất kho',-50,450,400,'PXK2608200002','NV000007','2026-08-20 15:00:00','Xuất bán đợt 2 lô LO2608160090'),('BDTK260821000037','LO2608040001','VT010101010001','Xuất kho',-1000,9800,8800,'PXK2608210003','NV000006','2026-08-21 11:00:00','Xuất sản xuất lô LO2608040001'),('BDTK260822000038','LO2608040002','VT010102010002','Xuất kho',-50,5000,4950,'PXK2608220004','NV000006','2026-08-22 16:30:00','Xuất trả NCC lô LO2608040002'),('BDTK260823000039','LO2608040001','VT010101010001','Điều chuyển đi',-100,8800,8700,'PDC2608230001','NV000006','2026-08-23 09:30:00','Chuyển đi ô VT010301010005'),('BDTK260823000040','LO2608040001','VT010301010005','Điều chuyển đến',100,0,100,'PDC2608230001','NV000006','2026-08-23 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK260824000041','LO2608040001','VT010101010001','Điều chuyển đi',-100,8700,8600,'PDC2608240002','NV000006','2026-08-24 09:30:00','Chuyển đi ô VT010302010006'),('BDTK260824000042','LO2608040001','VT010302010006','Điều chuyển đến',100,0,100,'PDC2608240002','NV000006','2026-08-24 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK260825000043','LO2608040001','VT010101010001','Điều chỉnh giảm',-10,8600,8590,'PDCTK2608250001','NV000003','2026-08-25 15:00:00','Giảm hao hụt kiểm kê PDCTK2608250001'),('BDTK260825000044','LO2608040001','VT010301010005','Điều chỉnh tăng',10,100,110,'PDCTK2608250002','NV000003','2026-08-25 15:30:00','Tăng tồn khớp thẻ kho PDCTK2608250002'),('BDTK260826000048','LO2608100005','VT010202010046','Hao hụt',-5,5000,4995,'EX260804','NV000006','2026-08-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 4'),('BDTK260826000052','LO2608040002','VT010102010002','Hao hụt',-5,4945,4940,'EX260808','NV000006','2026-08-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 8'),('BDTK260827000045','LO2608040002','VT010102010002','Hao hụt',-5,4950,4945,'EX260801','NV000006','2026-08-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 1'),('BDTK260827000049','LO2608130007','VT010201010045','Hao hụt',-5,5000,4995,'EX260805','NV000006','2026-08-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 5'),('BDTK260828000046','LO2608070003','VT010201010003','Hao hụt',-5,8000,7995,'EX260802','NV000006','2026-08-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 2'),('BDTK260828000050','LO2608160090','VT010102010020','Hao hụt',-5,400,395,'EX260806','NV000006','2026-08-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 6'),('BDTK260829000047','LO2608070004','VT010202010004','Hao hụt',-5,4000,3995,'EX260803','NV000006','2026-08-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 3'),('BDTK260829000051','LO2608040001','VT010101010001','Hao hụt',-5,8590,8585,'EX260807','NV000006','2026-08-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 7'),('BDTK260904000053','LO2609040001','VT010101010001','Nhập kho',10000,0,10000,'PNK2609040001','NV000006','2026-09-04 15:00:00','Nhập kho lô LO2609040001'),('BDTK260904000054','LO2609040002','VT010102010002','Nhập kho',5000,0,5000,'PNK2609040001','NV000006','2026-09-04 15:00:00','Nhập kho lô LO2609040002'),('BDTK260907000055','LO2609070003','VT010201010003','Nhập kho',8000,0,8000,'PNK2609070002','NV000006','2026-09-07 15:00:00','Nhập kho lô LO2609070003'),('BDTK260907000056','LO2609070004','VT010202010004','Nhập kho',4000,0,4000,'PNK2609070002','NV000006','2026-09-07 15:00:00','Nhập kho lô LO2609070004'),('BDTK260910000057','LO2609100005','VT010202010046','Nhập kho',5000,0,5000,'PNK2609100003','NV000006','2026-09-10 15:00:00','Nhập kho lô LO2609100005'),('BDTK260913000058','LO2609130007','VT010201010045','Nhập kho',5000,0,5000,'PNK2609130004','NV000006','2026-09-13 15:00:00','Nhập kho lô LO2609130007'),('BDTK260916000059','LO2609160090','VT010201010021','Nhập kho',500,0,500,'PNK2609160090','NV000007','2026-09-16 14:00:00','Nhập thành phẩm từ XSX000001'),('BDTK260918000060','LO2609160090','VT010201010021','Xuất kho',-50,500,450,'PXK2609180001','NV000007','2026-09-18 14:00:00','Xuất bán lô LO2609160090'),('BDTK260918000061','LO2609040001','VT010101010001','Xuất kho',-200,10000,9800,'PXK2609180005','NV000010','2026-09-18 14:00:00','Xuất bán lô LO2609040001'),('BDTK260920000062','LO2609160090','VT010201010021','Xuất kho',-50,450,400,'PXK2609200002','NV000007','2026-09-20 15:00:00','Xuất bán đợt 2 lô LO2609160090'),('BDTK260921000063','LO2609040001','VT010101010001','Xuất kho',-1000,9800,8800,'PXK2609210003','NV000006','2026-09-21 11:00:00','Xuất sản xuất lô LO2609040001'),('BDTK260922000064','LO2609040002','VT010102010002','Xuất kho',-50,5000,4950,'PXK2609220004','NV000006','2026-09-22 16:30:00','Xuất trả NCC lô LO2609040002'),('BDTK260923000065','LO2609040001','VT010101010001','Điều chuyển đi',-100,8800,8700,'PDC2609230001','NV000006','2026-09-23 09:30:00','Chuyển đi ô VT010301010005'),('BDTK260923000066','LO2609040001','VT010301010005','Điều chuyển đến',100,0,100,'PDC2609230001','NV000006','2026-09-23 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK260924000067','LO2609040001','VT010101010001','Điều chuyển đi',-100,8700,8600,'PDC2609240002','NV000006','2026-09-24 09:30:00','Chuyển đi ô VT010302010006'),('BDTK260924000068','LO2609040001','VT010302010006','Điều chuyển đến',100,0,100,'PDC2609240002','NV000006','2026-09-24 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK260925000069','LO2609040001','VT010101010001','Điều chỉnh giảm',-10,8600,8590,'PDCTK2609250001','NV000003','2026-09-25 15:00:00','Giảm hao hụt kiểm kê PDCTK2609250001'),('BDTK260925000070','LO2609040001','VT010301010005','Điều chỉnh tăng',10,100,110,'PDCTK2609250002','NV000003','2026-09-25 15:30:00','Tăng tồn khớp thẻ kho PDCTK2609250002'),('BDTK260926000074','LO2609100005','VT010202010046','Hao hụt',-5,5000,4995,'EX260904','NV000006','2026-09-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 4'),('BDTK260926000078','LO2609040002','VT010102010002','Hao hụt',-5,4945,4940,'EX260908','NV000006','2026-09-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 8'),('BDTK260927000071','LO2609040002','VT010102010002','Hao hụt',-5,4950,4945,'EX260901','NV000006','2026-09-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 1'),('BDTK260927000075','LO2609130007','VT010201010045','Hao hụt',-5,5000,4995,'EX260905','NV000006','2026-09-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 5'),('BDTK260928000072','LO2609070003','VT010201010003','Hao hụt',-5,8000,7995,'EX260902','NV000006','2026-09-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 2'),('BDTK260928000076','LO2609160090','VT010201010021','Hao hụt',-5,400,395,'EX260906','NV000006','2026-09-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 6'),('BDTK260929000073','LO2609070004','VT010202010004','Hao hụt',-5,4000,3995,'EX260903','NV000006','2026-09-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 3'),('BDTK260929000077','LO2609040001','VT010101010001','Hao hụt',-5,8590,8585,'EX260907','NV000006','2026-09-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 7'),('BDTK261004000079','LO2610047001','VT010101010001','Nhập kho',10000,0,10000,'PNK2610047001','NV000006','2026-10-04 15:00:00','Nhập kho lô LO2610047001'),('BDTK261004000080','LO2610047002','VT010102010002','Nhập kho',5000,0,5000,'PNK2610047001','NV000006','2026-10-04 15:00:00','Nhập kho lô LO2610047002'),('BDTK261005000036','LO2610050024','VT010102010002','Nhập kho',2000,0,2000,'PNK2610050011','NV000006','2026-10-05 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261005000037','LO2610050025','VT010202010004','Nhập kho',2000,0,2000,'PNK2610050011','NV000006','2026-10-05 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261006000038','LO2610060026','VT010102010002','Nhập kho',2000,0,2000,'PNK2610060012','NV000006','2026-10-06 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261007000081','LO2610077003','VT010201010003','Nhập kho',8000,0,8000,'PNK2610077002','NV000006','2026-10-07 15:00:00','Nhập kho lô LO2610077003'),('BDTK261007000082','LO2610077004','VT010202010004','Nhập kho',4000,0,4000,'PNK2610077002','NV000006','2026-10-07 15:00:00','Nhập kho lô LO2610077004'),('BDTK261008000039','LO2610080027','VT010201010003','Nhập kho',3000,0,3000,'PNK2610080013','NV000006','2026-10-08 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261010000040','LO2610100028','VT010201010003','Nhập kho',2000,0,2000,'PNK2610100014','NV000006','2026-10-10 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261010000041','LO2610100029','VT010201010003','Nhập kho',1500,0,1500,'PNK2610100014','NV000006','2026-10-10 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261010000042','LO2610100030','VT010301010005','Nhập kho',2000,0,2000,'PNK2610100014','NV000006','2026-10-10 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261010000043','LO2610100031','VT010301010005','Nhập kho',2000,0,2000,'PNK2610100014','NV000006','2026-10-10 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261010000083','LO2610107005','VT010202010046','Nhập kho',5000,0,5000,'PNK2610107003','NV000006','2026-10-10 15:00:00','Nhập kho lô LO2610107005'),('BDTK261012000044','LO2610120032','VT010302010006','Nhập kho',3000,0,3000,'PNK2610120015','NV000006','2026-10-12 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261012000045','LO2610120033','VT010302010006','Nhập kho',2000,0,2000,'PNK2610120015','NV000006','2026-10-12 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261012000046','LO2610120034','VT010302010006','Nhập kho',1500,0,1500,'PNK2610120015','NV000006','2026-10-12 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261013000084','LO2610137007','VT010201010045','Nhập kho',5000,0,5000,'PNK2610137004','NV000006','2026-10-13 15:00:00','Nhập kho lô LO2610137007'),('BDTK261014000055','LO2610140043','VT010102010020','Nhập kho',1750,0,1750,'PNK2610140022','NV000010','2026-10-14 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261014000056','LO2610140044','VT010201010021','Nhập kho',2000,0,2000,'PNK2610140022','NV000010','2026-10-14 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261015000057','LO2610150045','VT010201010021','Nhập kho',2000,0,2000,'PNK2610150023','NV000010','2026-10-15 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261015000058','LO2610150046','VT010202010022','Nhập kho',2000,0,2000,'PNK2610150023','NV000010','2026-10-15 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261016000059','LO2610160047','VT010202010022','Nhập kho',2000,0,2000,'PNK2610160024','NV000010','2026-10-16 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261016000060','LO2610160048','VT010301010023','Nhập kho',2000,0,2000,'PNK2610160024','NV000010','2026-10-16 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261016000085','LO2610167090','VT010202010022','Nhập kho',500,0,500,'PNK2610167090','NV000007','2026-10-16 14:00:00','Nhập thành phẩm từ XSX000002'),('BDTK261017000061','LO2610170049','VT010301010023','Nhập kho',2000,0,2000,'PNK2610170025','NV000010','2026-10-17 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261017000062','LO2610170050','VT010302010024','Nhập kho',2000,0,2000,'PNK2610170025','NV000010','2026-10-17 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261018000063','LO2610180051','VT010302010024','Nhập kho',1250,0,1250,'PNK2610180026','NV000010','2026-10-18 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261018000064','LO2610180052','VT010302010024','Nhập kho',1250,0,1250,'PNK2610180026','NV000010','2026-10-18 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261018000086','LO2610167090','VT010202010022','Xuất kho',-50,500,450,'PXK2610187001','NV000007','2026-10-18 14:00:00','Xuất bán lô LO2610167090'),('BDTK261018000087','LO2610047001','VT010101010001','Xuất kho',-200,10000,9800,'PXK2610187005','NV000010','2026-10-18 14:00:00','Xuất bán lô LO2610047001'),('BDTK261019000065','LO2610190053','VT010101010079','Nhập kho',3000,0,3000,'PNK2610190027','NV000017','2026-10-19 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261019000066','LO2610190054','VT010102010080','Nhập kho',3000,0,3000,'PNK2610190027','NV000017','2026-10-19 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261019000067','LO2610190055','VT010201010081','Nhập kho',3500,0,3500,'PNK2610190027','NV000017','2026-10-19 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261019000068','LO2610190056','VT010202010082','Nhập kho',3000,0,3000,'PNK2610190027','NV000017','2026-10-19 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261019000069','LO2610190057','VT010301010083','Nhập kho',3000,0,3000,'PNK2610190027','NV000017','2026-10-19 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261020000047','LO2610200035','VT010101010061','Nhập kho',1250,0,1250,'PNK2610200016','NV000012','2026-10-20 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261020000088','LO2610167090','VT010202010022','Xuất kho',-50,450,400,'PXK2610207002','NV000007','2026-10-20 15:00:00','Xuất bán đợt 2 lô LO2610167090'),('BDTK261021000048','LO2610210036','VT010102010062','Nhập kho',1000,0,1000,'PNK2610210017','NV000012','2026-10-21 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261021000049','LO2610210037','VT010201010063','Nhập kho',1000,0,1000,'PNK2610210017','NV000012','2026-10-21 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261021000050','LO2610210038','VT010202010064','Nhập kho',1200,0,1200,'PNK2610210017','NV000012','2026-10-21 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261021000089','LO2610047001','VT010101010001','Xuất kho',-1000,9800,8800,'PXK2610217003','NV000006','2026-10-21 11:00:00','Xuất sản xuất lô LO2610047001'),('BDTK261022000052','LO2610220040','VT010102010044','Nhập kho',2000,0,2000,'PNK2610220019','NV000011','2026-10-22 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261022000053','LO2610220041','VT010201010045','Nhập kho',2000,0,2000,'PNK2610220020','NV000011','2026-10-22 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261022000090','LO2610047002','VT010102010002','Xuất kho',-50,5000,4950,'PXK2610227004','NV000006','2026-10-22 16:30:00','Xuất trả NCC lô LO2610047002'),('BDTK261023000051','LO2610230039','VT010101010043','Nhập kho',1000,0,1000,'PNK2610230018','NV000011','2026-10-23 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261023000054','LO2610230042','VT010202010046','Nhập kho',1500,0,1500,'PNK2610230021','NV000011','2026-10-23 16:00:00','Hoàn tất nhập kho ban đầu, số lượng quy đổi kg'),('BDTK261023000091','LO2610047001','VT010101010001','Điều chuyển đi',-100,8800,8700,'PDC2610237001','NV000006','2026-10-23 09:30:00','Chuyển đi ô VT010301010005'),('BDTK261023000092','LO2610047001','VT010301010005','Điều chuyển đến',100,0,100,'PDC2610237001','NV000006','2026-10-23 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK261024000070','LO2610240001','VT010101010001','Nhập kho',500,0,500,'PNK2610240001','NV000006','2026-10-24 16:00:00','Nhập kho lô cận hạn demo FEFO'),('BDTK261024000071','LO2610240002','VT010101010019','Nhập kho',400,0,400,'PNK2610240002','NV000010','2026-10-24 16:00:00','Nhập kho lô cám heo cận hạn demo FEFO'),('BDTK261024000093','LO2610047001','VT010101010001','Điều chuyển đi',-100,8700,8600,'PDC2610247002','NV000006','2026-10-24 09:30:00','Chuyển đi ô VT010302010006'),('BDTK261024000094','LO2610047001','VT010302010006','Điều chuyển đến',100,0,100,'PDC2610247002','NV000006','2026-10-24 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK261025000095','LO2610047001','VT010101010001','Điều chuyển đi',-100,8600,8500,'PDC2610257003','NV000006','2026-10-25 09:30:00','Chuyển đi ô VT010202010004'),('BDTK261025000096','LO2610047001','VT010202010004','Điều chuyển đến',100,0,100,'PDC2610257003','NV000006','2026-10-25 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK261025000097','LO2610047001','VT010101010001','Điều chỉnh giảm',-10,8500,8490,'PDCTK2610257001','NV000003','2026-10-25 15:00:00','Giảm hao hụt kiểm kê PDCTK2610257001'),('BDTK261025000098','LO2610047001','VT010301010005','Điều chỉnh tăng',10,100,110,'PDCTK2610257002','NV000003','2026-10-25 15:30:00','Tăng tồn khớp thẻ kho PDCTK2610257002'),('BDTK261026000102','LO2610107005','VT010202010046','Hao hụt',-5,5000,4995,'EX261004','NV000006','2026-10-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 4'),('BDTK261027000099','LO2610047002','VT010102010002','Hao hụt',-5,4950,4945,'EX261001','NV000006','2026-10-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 1'),('BDTK261027000103','LO2610137007','VT010201010045','Hao hụt',-5,5000,4995,'EX261005','NV000006','2026-10-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 5'),('BDTK261028000100','LO2610077003','VT010201010003','Hao hụt',-5,8000,7995,'EX261002','NV000006','2026-10-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 2'),('BDTK261028000104','LO2610167090','VT010202010022','Hao hụt',-5,400,395,'EX261006','NV000006','2026-10-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 6'),('BDTK261029000101','LO2610077004','VT010202010004','Hao hụt',-5,4000,3995,'EX261003','NV000006','2026-10-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 3'),('BDTK261101000001','LO2611010001','VT010101010001','Nhập kho',7000,0,7000,'PNK2611010001','NV000006','2026-10-18 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261101000002','LO2611010001','VT010102010002','Nhập kho',5000,0,5000,'PNK2611010001','NV000006','2026-10-18 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261101000003','LO2611010002','VT010201010003','Nhập kho',1000,0,1000,'PNK2611010001','NV000006','2026-10-18 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261101000004','LO2611010003','VT010202010004','Nhập kho',5000,0,5000,'PNK2611010001','NV000006','2026-10-18 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261102000005','LO2611020001','VT010301010005','Nhập kho',3200,0,3200,'PNK2611020001','NV000006','2026-10-19 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261102000006','LO2611020002','VT010202010004','Nhập kho',1000,0,1000,'PNK2611020001','NV000006','2026-10-19 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261102000007','LO2611020003','VT010302010006','Nhập kho',300,0,300,'PNK2611020001','NV000006','2026-10-19 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261102000008','LO2611020005','VT010101010043','Nhập kho',2500,0,2500,'PNK2611020002','NV000011','2026-10-19 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261102000009','LO2611020006','VT010102010044','Nhập kho',400,0,400,'PNK2611020002','NV000011','2026-10-19 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261103000010','LO2611030001','VT010101010061','Nhập kho',120,0,120,'PNK2611030001','NV000012','2026-10-20 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261103000011','LO2611030002','VT010102010062','Nhập kho',260,0,260,'PNK2611030001','NV000012','2026-10-20 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261103000012','LO2611030003','VT010201010003','Nhập kho',500,0,500,'PNK2611030002','NV000006','2026-10-20 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261103000013','LO2611030004','VT010201010003','Nhập kho',250,0,250,'PNK2611030002','NV000006','2026-10-20 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261103000014','LO2611030005','VT010102010080','Nhập kho',2000,0,2000,'PNK2611030003','NV000017','2026-10-20 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261104000105','LO2611048001','VT010101010001','Nhập kho',10000,0,10000,'PNK2611048001','NV000006','2026-11-04 15:00:00','Nhập kho lô LO2611048001'),('BDTK261104000106','LO2611048002','VT010102010002','Nhập kho',5000,0,5000,'PNK2611048001','NV000006','2026-11-04 15:00:00','Nhập kho lô LO2611048002'),('BDTK261105000015','LO2611050002','VT010101010019','Nhập kho',4000,0,4000,'PNK2611050001','NV000010','2026-10-22 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261105000016','LO2611050003','VT010102010020','Nhập kho',3000,0,3000,'PNK2611050001','NV000010','2026-10-22 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261105000017','LO2611050004','VT010101010079','Nhập kho',600,0,600,'PNK2611050002','NV000017','2026-10-22 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261105000018','LO2611050005','VT010101010079','Nhập kho',50,0,50,'PNK2611050002','NV000017','2026-10-22 16:00:00','Hoàn tất nhập kho, số lượng quy đổi kg'),('BDTK261106000019','LO2611010001','VT010102010002','Điều chuyển đi',-2000,5000,3000,'PDC2611060001','NV000008','2026-10-23 09:00:00','Bút toán DieuChuyenDi: rawA/rawB'),('BDTK261106000020','LO2611010001','VT010102010080','Điều chuyển đến',2000,0,2000,'PDC2611060001','NV000008','2026-10-23 09:00:00','Bút toán DieuChuyenDen: rawA/rawBackupA'),('BDTK261106000021','LO2611010001','VT010102010002','Điều chuyển đi',-500,3000,2500,'PDC2611060002','NV000008','2026-10-23 09:00:00','Bút toán DieuChuyenDi: rawA/rawB'),('BDTK261106000022','LO2611010001','VT010101010001','Điều chuyển đến',500,7000,7500,'PDC2611060002','NV000008','2026-10-23 09:00:00','Bút toán DieuChuyenDen: rawA/rawA'),('BDTK261106000023','LO2611020003','VT010302010006','Điều chuyển đi',-300,300,0,'PDC2611060003','NV000008','2026-10-23 09:00:00','Bút toán DieuChuyenDi: expired/rawFloor'),('BDTK261106000024','LO2611020003','VT010000010013','Điều chuyển đến',300,0,300,'PDC2611060003','NV000008','2026-10-23 09:00:00','Bút toán DieuChuyenDen: expired/badA'),('BDTK261106000025','LO2611030004','VT010201010003','Xuất kho',-250,250,0,'PXK2611060001','NV000007','2026-10-23 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261107000026','LO2611030003','VT010201010003','Xuất kho',-500,500,0,'PXK2611070001','NV000007','2026-10-24 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261107000027','LO2611050002','VT010101010019','Xuất kho',-200,4000,3800,'PXK2611070002','NV000010','2026-10-24 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261107000107','LO2611078003','VT010201010003','Nhập kho',8000,0,8000,'PNK2611078002','NV000006','2026-11-07 15:00:00','Nhập kho lô LO2611078003'),('BDTK261107000108','LO2611078004','VT010202010004','Nhập kho',4000,0,4000,'PNK2611078002','NV000006','2026-11-07 15:00:00','Nhập kho lô LO2611078004'),('BDTK261108000028','LO2611030002','VT010102010062','Xuất kho',-32.5,260,227.5,'PXK2611080001','NV000012','2026-10-25 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261108000029','LO2611010002','VT010201010003','Xuất kho',-300,1000,700,'PXK2611080002','NV000007','2026-10-25 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261109000030','LO2611010003','VT010202010004','Xuất kho',-500,5000,4500,'PXK2611090001','NV000007','2026-10-26 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261109000031','LO2611050005','VT010101010079','Xuất kho',-50,50,0,'PXK2611090002','NV000017','2026-10-26 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261109000032','LO2611050002','VT010101010019','Xuất kho',-600,3800,3200,'PXK2611090003','NV000010','2026-10-26 13:00:00','Đã xuất thành công; tồn kho trừ theo KG'),('BDTK261109000033','LO2611020001','VT010301010005','Điều chỉnh giảm',-20,3200,3180,'PDCTK2611090001','NV000003','2026-10-26 18:00:00','Bút toán DieuChinhGiam: rice/rawE'),('BDTK261109000034','LO2611010003','VT010202010004','Điều chỉnh tăng',10,4500,4510,'PDCTK2611090002','NV000003','2026-10-26 18:00:00','Bút toán DieuChinhTang: soy/rawD'),('BDTK261110000001','LO2611010001','VT010101010001','Xuất kho',-100,7500,7400,'PXK2611100001','NV000007','2026-10-27 09:30:00','Xuất bán ngô hạt vàng'),('BDTK261110000002','LO2611010003','VT010202010004','Xuất kho',-50,4510,4460,'PXK2611100001','NV000007','2026-10-27 09:30:00','Xuất bán cám gạo'),('BDTK261110000003','LO2611010001','VT010102010002','Xuất kho',-200,2500,2300,'PXK2611100002','NV000007','2026-10-27 10:45:00','Xuất cấp nguyên liệu SX'),('BDTK261110000004','LO2611020002','VT010202010004','Xuất kho',-50,1000,950,'PXK2611100003','NV000007','2026-10-27 15:30:00','Xuất trả NCC'),('BDTK261110000005','LO2611010003','VT010202010004','Điều chỉnh giảm',-10,4460,4450,'PDCTK2611100001','NV000003','2026-10-27 18:30:00','Điều chỉnh giảm kiểm kê'),('BDTK261110000006','LO2611010001','VT010102010080','Điều chỉnh tăng',10,2000,2010,'PDCTK2611100002','NV000003','2026-10-27 18:30:00','Điều chỉnh tăng kiểm kê'),('BDTK261110000035','LO2611020001','VT010301010005','Hao hụt',-2,3180,3178,'KIEMDINH-HAOHUT-01','NV000009','2026-10-27 08:00:00','Ghi nhận hao hụt phát sinh sau đợt kiểm kê, 2 kg'),('BDTK261110000109','LO2611108005','VT010202010046','Nhập kho',5000,0,5000,'PNK2611108003','NV000006','2026-11-10 15:00:00','Nhập kho lô LO2611108005'),('BDTK261113000110','LO2611138007','VT010201010045','Nhập kho',5000,0,5000,'PNK2611138004','NV000006','2026-11-13 15:00:00','Nhập kho lô LO2611138007'),('BDTK261116000111','LO2611168090','VT010301010023','Nhập kho',500,0,500,'PNK2611168090','NV000007','2026-11-16 14:00:00','Nhập thành phẩm từ XSX000003'),('BDTK261118000112','LO2611168090','VT010301010023','Xuất kho',-50,500,450,'PXK2611188001','NV000007','2026-11-18 14:00:00','Xuất bán lô LO2611168090'),('BDTK261118000113','LO2611048001','VT010101010001','Xuất kho',-200,10000,9800,'PXK2611188005','NV000010','2026-11-18 14:00:00','Xuất bán lô LO2611048001'),('BDTK261120000114','LO2611168090','VT010301010023','Xuất kho',-50,450,400,'PXK2611208002','NV000007','2026-11-20 15:00:00','Xuất bán đợt 2 lô LO2611168090'),('BDTK261121000115','LO2611048001','VT010101010001','Xuất kho',-1000,9800,8800,'PXK2611218003','NV000006','2026-11-21 11:00:00','Xuất sản xuất lô LO2611048001'),('BDTK261122000116','LO2611048002','VT010102010002','Xuất kho',-50,5000,4950,'PXK2611228004','NV000006','2026-11-22 16:30:00','Xuất trả NCC lô LO2611048002'),('BDTK261123000117','LO2611048001','VT010101010001','Điều chuyển đi',-100,8800,8700,'PDC2611238001','NV000006','2026-11-23 09:30:00','Chuyển đi ô VT010301010005'),('BDTK261123000118','LO2611048001','VT010301010005','Điều chuyển đến',100,0,100,'PDC2611238001','NV000006','2026-11-23 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK261123000119','LO2611020001','VT010301010005','Điều chuyển đi',-300,3178,2878,'PDC2611070002','NV000001','2026-11-23 22:30:37','Điều chuyển đến vị trí VT010000010037'),('BDTK261123000120','LO2611020001','VT010000010037','Điều chuyển đến',300,0,300,'PDC2611070002','NV000001','2026-11-23 22:30:37','Điều chuyển từ vị trí VT010301010005'),('BDTK261124000119','LO2611048001','VT010101010001','Điều chuyển đi',-100,8700,8600,'PDC2611248002','NV000006','2026-11-24 09:30:00','Chuyển đi ô VT010302010006'),('BDTK261124000120','LO2611048001','VT010302010006','Điều chuyển đến',100,0,100,'PDC2611248002','NV000006','2026-11-24 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK261124000121','LO2611020003','VT010000010013','Điều chuyển đi',-27,300,273,'PDC2611248003','NV000009','2026-11-24 00:45:09','Điều chuyển đến vị trí VT010301010005'),('BDTK261124000122','LO2611020003','VT010301010005','Điều chuyển đến',27,0,27,'PDC2611248003','NV000009','2026-11-24 00:45:09','Điều chuyển từ vị trí VT010000010013'),('BDTK261124000123','LO2611020003','VT010000010013','Điều chuyển đi',-245,273,28,'PDC2611248003','NV000009','2026-11-24 00:45:27','Điều chuyển đến vị trí VT010301010005'),('BDTK261124000124','LO2611020003','VT010301010005','Điều chuyển đến',245,27,272,'PDC2611248003','NV000009','2026-11-24 00:45:27','Điều chuyển từ vị trí VT010000010013'),('BDTK261124000125','LO2608040001','VT010101010001','Điều chuyển đi',-858,8585,7727,'PDC2611248005','NV000009','2026-11-24 15:30:55','Điều chuyển đến vị trí VT010000020008'),('BDTK261124000126','LO2608040001','VT010000020008','Điều chuyển đến',858,0,858,'PDC2611248005','NV000009','2026-11-24 15:30:55','Điều chuyển từ vị trí VT010101010001'),('BDTK261124000127','LO2608040001','VT010101010001','Điều chuyển đi',-7727,7727,0,'PDC2611248005','NV000009','2026-11-24 15:31:11','Điều chuyển đến vị trí VT010000020008'),('BDTK261124000128','LO2608040001','VT010000020008','Điều chuyển đến',7727,858,8585,'PDC2611248005','NV000009','2026-11-24 15:31:11','Điều chuyển từ vị trí VT010101010001'),('BDTK261125000121','LO2611048001','VT010101010001','Điều chuyển đi',-100,8600,8500,'PDC2611258003','NV000006','2026-11-25 09:30:00','Chuyển đi ô VT010202010004'),('BDTK261125000122','LO2611048001','VT010202010004','Điều chuyển đến',100,0,100,'PDC2611258003','NV000006','2026-11-25 09:30:00','Chuyển đến từ ô VT010101010001'),('BDTK261125000123','LO2611048001','VT010101010001','Điều chỉnh giảm',-10,8500,8490,'PDCTK2611258001','NV000003','2026-11-25 15:00:00','Giảm hao hụt kiểm kê PDCTK2611258001'),('BDTK261125000124','LO2611048001','VT010301010005','Điều chỉnh tăng',10,100,110,'PDCTK2611258002','NV000003','2026-11-25 15:30:00','Tăng tồn khớp thẻ kho PDCTK2611258002'),('BDTK261126000128','LO2611108005','VT010202010046','Hao hụt',-5,5000,4995,'EX261104','NV000006','2026-11-26 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 4'),('BDTK261127000125','LO2611048002','VT010102010002','Hao hụt',-5,4950,4945,'EX261101','NV000006','2026-11-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 1'),('BDTK261127000129','LO2611138007','VT010201010045','Hao hụt',-5,5000,4995,'EX261105','NV000006','2026-11-27 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 5'),('BDTK261128000126','LO2611078003','VT010201010003','Hao hụt',-5,8000,7995,'EX261102','NV000006','2026-11-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 2'),('BDTK261128000130','LO2611168090','VT010301010023','Hao hụt',-5,400,395,'EX261106','NV000006','2026-11-28 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 6'),('BDTK261129000127','LO2611078004','VT010202010004','Hao hụt',-5,4000,3995,'EX261103','NV000006','2026-11-29 17:00:00','Ghi nhận hao hụt định mức lưu kho đợt 3');
/*!40000 ALTER TABLE `lichsubiendongtonkho` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_LSBD_no_update`
BEFORE UPDATE ON `LichSuBienDongTonKho`
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'LichSuBienDongTonKho chi cho phep INSERT, cam UPDATE';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_general_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'NO_ZERO_IN_DATE,NO_ZERO_DATE,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`localhost`*/ /*!50003 TRIGGER `trg_LSBD_no_delete`
BEFORE DELETE ON `LichSuBienDongTonKho`
FOR EACH ROW
BEGIN
  SIGNAL SQLSTATE '45000'
    SET MESSAGE_TEXT = 'LichSuBienDongTonKho chi cho phep INSERT, cam DELETE';
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `lohang`
--

DROP TABLE IF EXISTS `lohang`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `lohang` (
  `maLoHang` varchar(12) NOT NULL,
  `maHangHoa` varchar(10) NOT NULL,
  `maPhieuTiepNhan` varchar(13) DEFAULT NULL,
  `soLoNhaCungCap` varchar(50) DEFAULT NULL,
  `ngaySanXuat` date NOT NULL,
  `ngayHetHan` date NOT NULL,
  `soLuongBanDau` double NOT NULL,
  `trangThaiQC` varchar(21) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ kiểm tra',
  `trangThaiVongDoi` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đã tạo',
  `ngayTao` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`maLoHang`),
  KEY `fk_LoHang_2` (`maPhieuTiepNhan`),
  KEY `idx_LoHang_FEFO` (`maHangHoa`,`trangThaiQC`,`ngayHetHan`),
  KEY `idx_LoHang_hetHan` (`ngayHetHan`,`trangThaiVongDoi`),
  CONSTRAINT `fk_LoHang_1` FOREIGN KEY (`maHangHoa`) REFERENCES `hanghoa` (`maHangHoa`),
  CONSTRAINT `fk_LoHang_2` FOREIGN KEY (`maPhieuTiepNhan`) REFERENCES `phieutiepnhan` (`maPhieuTiepNhan`),
  CONSTRAINT `ck_LoHang_1` CHECK (`maLoHang` regexp '^LO[0-9]{10}$'),
  CONSTRAINT `ck_LoHang_2` CHECK (`ngayHetHan` >= `ngaySanXuat`),
  CONSTRAINT `ck_LoHang_3` CHECK (`soLuongBanDau` > 0),
  CONSTRAINT `ck_LoHang_4` CHECK (`trangThaiQC` in ('Chờ kiểm tra','Đã đạt chuẩn','Đã kiểm tra không đạt','Chờ tái kiểm','Chờ kiểm định','Đạt','Không đạt')),
  CONSTRAINT `ck_LoHang_5` CHECK (`trangThaiVongDoi` in ('Đã tạo','Mới tạo','Đang lưu kho','Sắp hết hạn','Hết hạn','Đang cách ly','Đã xuất hết','Đã thanh lý','Đã tiêu hủy'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `lohang`
--

LOCK TABLES `lohang` WRITE;
/*!40000 ALTER TABLE `lohang` DISABLE KEYS */;
INSERT INTO `lohang` VALUES ('LO2607040001','HH01000001','PTN2607040001','LOT-2607-01','2026-07-01','2027-01-01',10000,'Đã đạt chuẩn','Đang lưu kho','2026-07-04 09:00:00'),('LO2607040002','HH01000002','PTN2607040001','LOT-2607-02','2026-07-01','2027-01-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-07-04 09:00:00'),('LO2607070003','HH01000003','PTN2607070002','LOT-2607-03','2026-07-01','2027-01-01',8000,'Đã đạt chuẩn','Đang lưu kho','2026-07-07 09:00:00'),('LO2607070004','HH01000004','PTN2607070002','LOT-2607-04','2026-07-01','2027-01-01',4000,'Đã đạt chuẩn','Đang lưu kho','2026-07-07 09:00:00'),('LO2607100005','HH05000004','PTN2607100003','LOT-2607-01','2026-07-01','2027-01-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-07-10 09:00:00'),('LO2607130007','HH05000001','PTN2607130004','LOT-2607-01','2026-07-01','2027-01-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-07-13 09:00:00'),('LO2607160090','HH02000001','PTN2607160090','LOT-WS-2607','2026-07-15','2027-01-15',500,'Đã đạt chuẩn','Đang lưu kho','2026-07-16 08:30:00'),('LO2608040001','HH01000001','PTN2608040001','LOT-2608-01','2026-08-01','2027-02-01',10000,'Đã đạt chuẩn','Đang lưu kho','2026-08-04 09:00:00'),('LO2608040002','HH01000002','PTN2608040001','LOT-2608-02','2026-08-01','2027-02-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-08-04 09:00:00'),('LO2608070003','HH01000003','PTN2608070002','LOT-2608-03','2026-08-01','2027-02-01',8000,'Đã đạt chuẩn','Đang lưu kho','2026-08-07 09:00:00'),('LO2608070004','HH01000004','PTN2608070002','LOT-2608-04','2026-08-01','2027-02-01',4000,'Đã đạt chuẩn','Đang lưu kho','2026-08-07 09:00:00'),('LO2608100005','HH05000004','PTN2608100003','LOT-2608-01','2026-08-01','2027-02-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-08-10 09:00:00'),('LO2608130007','HH05000001','PTN2608130004','LOT-2608-01','2026-08-01','2027-02-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-08-13 09:00:00'),('LO2608160090','HH02000002','PTN2608160090','LOT-WS-2608','2026-08-15','2027-02-15',500,'Đã đạt chuẩn','Đang lưu kho','2026-08-16 08:30:00'),('LO2609040001','HH01000001','PTN2609040001','LOT-2609-01','2026-09-01','2027-03-01',10000,'Đã đạt chuẩn','Đang lưu kho','2026-09-04 09:00:00'),('LO2609040002','HH01000002','PTN2609040001','LOT-2609-02','2026-09-01','2027-03-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-09-04 09:00:00'),('LO2609070003','HH01000003','PTN2609070002','LOT-2609-03','2026-09-01','2027-03-01',8000,'Đã đạt chuẩn','Đang lưu kho','2026-09-07 09:00:00'),('LO2609070004','HH01000004','PTN2609070002','LOT-2609-04','2026-09-01','2027-03-01',4000,'Đã đạt chuẩn','Đang lưu kho','2026-09-07 09:00:00'),('LO2609100005','HH05000004','PTN2609100003','LOT-2609-01','2026-09-01','2027-03-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-09-10 09:00:00'),('LO2609130007','HH05000001','PTN2609130004','LOT-2609-01','2026-09-01','2027-03-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-09-13 09:00:00'),('LO2609160090','HH02000003','PTN2609160090','LOT-WS-2609','2026-09-15','2027-03-15',500,'Đã đạt chuẩn','Đang lưu kho','2026-09-16 08:30:00'),('LO2610047001','HH01000001','PTN2610047001','LOT-2610-01','2026-10-01','2027-04-01',10000,'Đã đạt chuẩn','Đang lưu kho','2026-10-04 09:00:00'),('LO2610047002','HH01000002','PTN2610047001','LOT-2610-02','2026-10-01','2027-04-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-10-04 09:00:00'),('LO2610050024','HH01000005','PTN2610050012','SAN-2610-01','2026-09-20','2027-03-20',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-05 09:00:00'),('LO2610050025','HH01000015','PTN2610050012','BAP-2610-01','2026-09-22','2027-03-22',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-05 09:00:00'),('LO2610060026','HH01000006','PTN2610060013','BOTSAN-2610-01','2026-09-25','2027-03-25',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-06 09:00:00'),('LO2610077003','HH01000003','PTN2610077002','LOT-2610-03','2026-10-01','2027-04-01',8000,'Đã đạt chuẩn','Đang lưu kho','2026-10-07 09:00:00'),('LO2610077004','HH01000004','PTN2610077002','LOT-2610-04','2026-10-01','2027-04-01',4000,'Đã đạt chuẩn','Đang lưu kho','2026-10-07 09:00:00'),('LO2610080027','HH01000007','PTN2610080014','DAUTUONG-2610-01','2026-09-26','2027-03-26',3000,'Đã đạt chuẩn','Đang lưu kho','2026-10-08 09:00:00'),('LO2610100028','HH01000008','PTN2610100015','CAIDAU-2610-01','2026-09-28','2027-03-28',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-10 09:00:00'),('LO2610100029','HH01000009','PTN2610100015','HUONGDUONG-2610-01','2026-09-28','2027-03-28',1500,'Đã đạt chuẩn','Đang lưu kho','2026-10-10 09:00:00'),('LO2610100030','HH01000013','PTN2610100015','DAUNANH-2610-01','2026-09-29','2027-03-29',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-10 09:00:00'),('LO2610100031','HH01000014','PTN2610100015','DAUCO-2610-01','2026-09-29','2027-03-29',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-10 09:00:00'),('LO2610107005','HH05000004','PTN2610107003','LOT-2610-01','2026-10-01','2027-04-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-10-10 09:00:00'),('LO2610120032','HH01000010','PTN2610120016','BOTCA-2610-01','2026-09-30','2027-01-30',3000,'Đã đạt chuẩn','Đang lưu kho','2026-10-12 09:00:00'),('LO2610120033','HH01000011','PTN2610120016','THITXUONG-2610-01','2026-09-30','2027-01-30',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-12 09:00:00'),('LO2610120034','HH01000012','PTN2610120016','GIACAM-2610-01','2026-09-30','2027-01-30',1500,'Đã đạt chuẩn','Đang lưu kho','2026-10-12 09:00:00'),('LO2610137007','HH05000001','PTN2610137004','LOT-2610-01','2026-10-01','2027-04-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-10-13 09:00:00'),('LO2610140043','HH02000003','PTN2610140023',NULL,'2026-10-12','2027-01-10',1750,'Đã đạt chuẩn','Đang lưu kho','2026-10-14 09:00:00'),('LO2610140044','HH02000004','PTN2610140023',NULL,'2026-10-12','2027-01-10',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-14 09:00:00'),('LO2610150045','HH02000007','PTN2610150024',NULL,'2026-10-13','2027-01-11',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-15 09:00:00'),('LO2610150046','HH02000008','PTN2610150024',NULL,'2026-10-13','2027-01-11',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-15 09:00:00'),('LO2610160047','HH02000009','PTN2610160025',NULL,'2026-10-14','2027-01-12',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-16 09:00:00'),('LO2610160048','HH02000010','PTN2610160025',NULL,'2026-10-14','2027-01-12',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-16 09:00:00'),('LO2610167090','HH02000004','PTN2610167090','LOT-WS-2610','2026-10-15','2027-04-15',500,'Đã đạt chuẩn','Đang lưu kho','2026-10-16 08:30:00'),('LO2610170049','HH02000012','PTN2610170026',NULL,'2026-10-15','2027-01-13',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-17 09:00:00'),('LO2610170050','HH02000013','PTN2610170026',NULL,'2026-10-15','2027-01-13',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-17 09:00:00'),('LO2610180051','HH02000014','PTN2610180027',NULL,'2026-10-16','2027-01-14',1250,'Đã đạt chuẩn','Đang lưu kho','2026-10-18 09:00:00'),('LO2610180052','HH02000015','PTN2610180027',NULL,'2026-10-16','2027-01-14',1250,'Đã đạt chuẩn','Đang lưu kho','2026-10-18 09:00:00'),('LO2610190053','HH03000002','PTN2610190028',NULL,'2026-10-18','2026-11-17',3000,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 09:00:00'),('LO2610190054','HH03000004','PTN2610190028',NULL,'2026-10-18','2026-11-17',3000,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 09:00:00'),('LO2610190055','HH03000007','PTN2610190028',NULL,'2026-10-18','2026-11-17',3500,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 09:00:00'),('LO2610190056','HH03000008','PTN2610190028',NULL,'2026-10-18','2026-11-17',3000,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 09:00:00'),('LO2610190057','HH03000009','PTN2610190028',NULL,'2026-10-18','2026-11-17',3000,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 09:00:00'),('LO2610200035','HH04000004','PTN2610200017','JUMBO-2610-01','2026-10-15','2028-10-15',1250,'Đã đạt chuẩn','Đang lưu kho','2026-10-20 09:00:00'),('LO2610210036','HH04000005','PTN2610210018','PE25-2610-01','2026-10-16','2028-10-16',1000,'Đã đạt chuẩn','Đang lưu kho','2026-10-21 09:00:00'),('LO2610210037','HH04000007','PTN2610210018','CARTON-2610-01','2026-10-16','2028-10-16',1000,'Đã đạt chuẩn','Đang lưu kho','2026-10-21 09:00:00'),('LO2610210038','HH04000018','PTN2610210018','CHIMAY-2610-01','2026-10-16','2028-10-16',1200,'Đã đạt chuẩn','Đang lưu kho','2026-10-21 09:00:00'),('LO2610220040','HH05000004','PTN2610220020','LYS-2610-01','2026-10-18','2027-04-18',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-22 09:00:00'),('LO2610220041','HH05000005','PTN2610220021','MET-2610-01','2026-10-18','2027-04-18',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-22 09:00:00'),('LO2610230039','HH05000003','PTN2610230019','PREMIX-TS-2610','2026-10-19','2027-04-19',1000,'Đã đạt chuẩn','Đang lưu kho','2026-10-23 09:00:00'),('LO2610230042','HH05000006','PTN2610230022','PHYTASE-2610-01','2026-10-19','2027-04-19',1500,'Đã đạt chuẩn','Đang lưu kho','2026-10-23 09:00:00'),('LO2610240001','HH01000001','PTN2610240001','NGO-FEFO-2610','2026-06-01','2026-11-28',500,'Đã đạt chuẩn','Sắp hết hạn','2026-10-24 09:00:00'),('LO2610240002','HH02000001','PTN2610240002',NULL,'2026-08-05','2026-12-05',400,'Đã đạt chuẩn','Sắp hết hạn','2026-10-24 09:00:00'),('LO2610240003','HH01000002','PTN2610240003','CAM-REJECT-01','2026-09-20','2027-01-20',500,'Đã kiểm tra không đạt','Đang cách ly','2026-10-24 09:00:00'),('LO2610250001','HH01000001','PTN2610250001','NGO-CHOQC-01','2026-09-25','2027-03-25',1000,'Chờ kiểm tra','Đã tạo','2026-10-25 09:00:00'),('LO2611010001','HH01000001','PTN2611010001','NGO-2611-A','2026-10-01','2027-04-01',12000,'Đã đạt chuẩn','Đang lưu kho','2026-10-18 10:00:00'),('LO2611010002','HH01000001','PTN2611010001','NGO-2611-B','2026-09-01','2026-12-15',1000,'Đã đạt chuẩn','Đang lưu kho','2026-10-18 10:00:00'),('LO2611010003','HH01000002','PTN2611010001','DAU-2611-A','2026-10-15','2027-04-15',5000,'Đã đạt chuẩn','Đang lưu kho','2026-10-18 10:00:00'),('LO2611020001','HH01000003','PTN2611020001','GAO-2611-A','2026-10-20','2027-01-20',3200,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 10:00:00'),('LO2611020002','HH01000004','PTN2611020001','BOTCA-2611-A','2026-10-25','2027-01-25',1000,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 10:00:00'),('LO2611020003','HH01000001','PTN2611020001','NGO-HSD-CU','2026-07-01','2026-10-20',300,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 10:00:00'),('LO2611020004','HH01000002','PTN2611020001','DAU-KHONGDAT','2026-09-03','2027-01-03',250,'Đã kiểm tra không đạt','Đã tạo','2026-10-19 10:00:00'),('LO2611020005','HH05000001','PTN2611020002','PREMIX-2611-A','2026-10-20','2027-04-20',2500,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 10:00:00'),('LO2611020006','HH05000002','PTN2611020002','MEN-2611-A','2026-10-18','2027-02-18',400,'Đã đạt chuẩn','Đang lưu kho','2026-10-19 10:00:00'),('LO2611020007','HH05000003','PTN2611020002','CHONGMOC-TAIKIEM','2026-10-18','2027-01-18',120,'Chờ kiểm tra','Đã tạo','2026-10-19 10:00:00'),('LO2611030001','HH04000001','PTN2611030001','BAO-2611-A','2026-10-25','2028-01-25',120,'Đã đạt chuẩn','Đang lưu kho','2026-10-20 10:00:00'),('LO2611030002','HH04000002','PTN2611030001','THUNG-2611-A','2026-10-25','2028-01-25',260,'Đã đạt chuẩn','Đang lưu kho','2026-10-20 10:00:00'),('LO2611030003','HH01000001','PTN2611030002','NGO-2611-CANHAN','2026-09-15','2026-11-17',500,'Đã đạt chuẩn','Đã xuất hết','2026-10-20 10:00:00'),('LO2611030004','HH01000001','PTN2611030002','NGO-2611-XUATHET','2026-10-15','2026-11-11',250,'Đã đạt chuẩn','Đã xuất hết','2026-10-20 10:00:00'),('LO2611030005','HH01000001','PTN2611030002','NGO-2611-DUPHONG','2026-10-16','2027-03-16',2000,'Đã đạt chuẩn','Đang lưu kho','2026-10-20 10:00:00'),('LO2611040001','HH01000002','PTN2611040001','DAU-LOI-2611','2026-10-10','2027-04-10',300,'Đã kiểm tra không đạt','Đã xuất hết','2026-10-21 10:00:00'),('LO2611048001','HH01000001','PTN2611048001','LOT-2611-01','2026-11-01','2027-05-01',10000,'Đã đạt chuẩn','Đang lưu kho','2026-11-04 09:00:00'),('LO2611048002','HH01000002','PTN2611048001','LOT-2611-02','2026-11-01','2027-05-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-11-04 09:00:00'),('LO2611050001','HH01000003','PTN2611050001','GAO-CHO-CAN','2026-10-19','2027-02-19',480,'Chờ kiểm tra','Đã tạo','2026-10-22 10:00:00'),('LO2611050002','HH02000001','PTN2611050002',NULL,'2026-10-21','2027-02-04',4000,'Đã đạt chuẩn','Đang lưu kho','2026-10-22 10:00:00'),('LO2611050003','HH02000002','PTN2611050002',NULL,'2026-10-21','2027-03-04',3000,'Đã đạt chuẩn','Đang lưu kho','2026-10-22 10:00:00'),('LO2611050004','HH03000001','PTN2611050003',NULL,'2026-10-22','2026-12-05',600,'Đã đạt chuẩn','Đang lưu kho','2026-10-22 10:00:00'),('LO2611050005','HH03000001','PTN2611050003',NULL,'2026-10-22','2026-12-05',50,'Đã đạt chuẩn','Đã tiêu hủy','2026-10-22 10:00:00'),('LO2611060001','HH02000001','PTN2611050002',NULL,'2026-10-22','2027-02-05',100,'Đã đạt chuẩn','Đã tạo','2026-10-23 10:00:00'),('LO2611060002','HH01000004','PTN2611050001',NULL,'2026-10-19','2027-01-19',125,'Chờ kiểm tra','Đã tạo','2026-10-23 10:00:00'),('LO2611078003','HH01000003','PTN2611078002','LOT-2611-03','2026-11-01','2027-05-01',8000,'Đã đạt chuẩn','Đang lưu kho','2026-11-07 09:00:00'),('LO2611078004','HH01000004','PTN2611078002','LOT-2611-04','2026-11-01','2027-05-01',4000,'Đã đạt chuẩn','Đang lưu kho','2026-11-07 09:00:00'),('LO2611108005','HH05000004','PTN2611108003','LOT-2611-01','2026-11-01','2027-05-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-11-10 09:00:00'),('LO2611138007','HH05000001','PTN2611138004','LOT-2611-01','2026-11-01','2027-05-01',5000,'Đã đạt chuẩn','Đang lưu kho','2026-11-13 09:00:00'),('LO2611168090','HH02000005','PTN2611168090','LOT-WS-2611','2026-11-15','2027-05-15',500,'Đã đạt chuẩn','Đang lưu kho','2026-11-16 08:30:00');
/*!40000 ALTER TABLE `lohang` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `luukho`
--

DROP TABLE IF EXISTS `luukho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `luukho` (
  `maLuuKho` bigint(20) NOT NULL AUTO_INCREMENT,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `maPhieuNhapKho` varchar(13) DEFAULT NULL,
  `soLuongPhanBo` double NOT NULL,
  `maNhanVienThucHien` varchar(8) NOT NULL,
  `thoiDiemPhanBo` datetime NOT NULL DEFAULT current_timestamp(),
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maLuuKho`),
  KEY `fk_LuuKho_3` (`maPhieuNhapKho`),
  KEY `fk_LuuKho_4` (`maNhanVienThucHien`),
  KEY `idx_LuuKho_lo_tg` (`maLoHang`,`thoiDiemPhanBo`),
  KEY `idx_LuuKho_vitri` (`maViTri`),
  CONSTRAINT `fk_LuuKho_1` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_LuuKho_2` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_LuuKho_3` FOREIGN KEY (`maPhieuNhapKho`) REFERENCES `phieunhapkho` (`maPhieuNhapKho`),
  CONSTRAINT `fk_LuuKho_4` FOREIGN KEY (`maNhanVienThucHien`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_LuuKho_1` CHECK (`soLuongPhanBo` > 0)
) ENGINE=InnoDB AUTO_INCREMENT=2 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `luukho`
--

LOCK TABLES `luukho` WRITE;
/*!40000 ALTER TABLE `luukho` DISABLE KEYS */;
/*!40000 ALTER TABLE `luukho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `nhacungcap`
--

DROP TABLE IF EXISTS `nhacungcap`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nhacungcap` (
  `maNCC` varchar(9) NOT NULL,
  `tenNCC` varchar(150) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `diaChi` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `soDienThoai` varchar(15) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `maSoThue` varchar(14) DEFAULT NULL,
  `trangThai` varchar(18) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang giao dịch',
  PRIMARY KEY (`maNCC`),
  CONSTRAINT `ck_NhaCungCap_1` CHECK (`maNCC` regexp '^NCC[0-9]{6}$'),
  CONSTRAINT `ck_NhaCungCap_2` CHECK (char_length(trim(`tenNCC`)) > 0),
  CONSTRAINT `ck_NhaCungCap_3` CHECK (`maSoThue` is null or `maSoThue` regexp '^([0-9]{10}|[0-9]{10}-[0-9]{3})$'),
  CONSTRAINT `ck_NhaCungCap_4` CHECK (`trangThai` in ('Đang giao dịch','Đã ngừng giao dịch'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nhacungcap`
--

LOCK TABLES `nhacungcap` WRITE;
/*!40000 ALTER TABLE `nhacungcap` DISABLE KEYS */;
INSERT INTO `nhacungcap` VALUES ('NCC000001','Công ty TNHH Cargill Việt Nam','Lô 29, KCN Biên Hòa 2, Phường Long Bình Tân, TP. Biên Hòa, Tỉnh Đồng Nai','02513836525','cargill_vietnam@cargill.com','3600233178','Đang giao dịch'),('NCC000002','Công ty TNHH Olam Global Agri Việt Nam','CCN Kiến Thành, Ấp 3, Xã Long Cang, Huyện Cần Đước, Tỉnh Long An','02723726768',NULL,'1101991479','Đang giao dịch'),('NCC000003','Công ty TNHH Thương mại và Chế biến Louis Dreyfus Company Việt Nam','Lô A11, KCN Trà Đa, Xã Trà Đa, TP. Pleiku, Tỉnh Gia Lai','02693735118',NULL,'5900424466','Đang giao dịch'),('NCC000004','Công ty TNHH Wilmar Marketing CLV','Tầng 10, Tòa nhà CornerStone, 16 Phan Chu Trinh, Quận Hoàn Kiếm, TP. Hà Nội','02437669726','info-clv@wilmar.com.vn','0104128741','Đang giao dịch'),('NCC000005','Công ty TNHH Nutreco International (Trouw Nutrition Việt Nam)','Tầng 6, Alpha Tower, 151-153 Nguyễn Đình Chiểu, Phường Võ Thị Sáu, Quận 3, TP.HCM','02835262313','trouwnutritionvn@nutreco.com','0302283675','Đang giao dịch'),('NCC000006','Công ty TNHH Alltech Việt Nam','Lô 246/2, Đường 12, KCN Amata, Phường Long Bình, TP. Biên Hòa, Tỉnh Đồng Nai','02513936521','vietnam@alltech.com','3600840221','Đang giao dịch'),('NCC000007','Công ty TNHH Evonik Việt Nam','Lầu 17, Vincom Center, 72 Lê Thánh Tôn, Phường Bến Nghé, Quận 1, TP.HCM','02835285631',NULL,'0312135210','Đang giao dịch'),('NCC000008','Công ty TNHH BASF Việt Nam','Tầng 23, Deutsches Haus, 33 Lê Duẩn, Phường Bến Nghé, Quận 1, TP.HCM','02838243833',NULL,'3700238204','Đang giao dịch'),('NCC000009','Công ty TNHH Brenntag Việt Nam','120 Hoàng Hoa Thám, Phường 7, Quận Bình Thạnh, TP.HCM','02839975050','info-vietnam@brenntag-asia.com','0310474190','Đang giao dịch'),('NCC000010','Công ty TNHH Bao bì Hương Sen','Lô B2, KCN Nguyễn Đức Cảnh, Phường Tiền Phong, TP. Thái Bình, Tỉnh Thái Bình','02273847367','contact@huongsenpackaging.com','1000341403','Đang giao dịch'),('NCC000011','Công ty TNHH Thương mại và Dịch vụ Hiếu Linh (PP Woven Bag Vietnam)','Km 14, Quốc Lộ 1A, Xã Ngọc Hồi, Huyện Thanh Trì, TP. Hà Nội','0868883517','info@ppwovenbagsvietnam.com','0101745577','Đang giao dịch'),('NCC000012','Công ty Cổ phần Nhựa Tân Đại Hưng','414 Lầu 5, Đường Lũy Bán Bích, Phường Hòa Thạnh, Quận Tân Phú, TP.HCM','02839737277','tandaihung@tandaihungplastic.com','0302760102','Đang giao dịch');
/*!40000 ALTER TABLE `nhacungcap` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `nhanvien`
--

DROP TABLE IF EXISTS `nhanvien`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `nhanvien` (
  `maNhanVien` varchar(8) NOT NULL,
  `hoTen` varchar(60) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `soDienThoai` varchar(15) NOT NULL,
  `email` varchar(100) DEFAULT NULL,
  `chucVu` varchar(50) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `vaiTro` varchar(20) NOT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang làm việc',
  `ngayTao` datetime NOT NULL DEFAULT current_timestamp(),
  `maKho` varchar(7) DEFAULT NULL,
  PRIMARY KEY (`maNhanVien`),
  UNIQUE KEY `uq_NhanVien_1` (`soDienThoai`),
  UNIQUE KEY `uq_NhanVien_2` (`email`),
  KEY `fk_NhanVien_1` (`maKho`),
  KEY `idx_NhanVien_vaiTro` (`vaiTro`,`trangThai`),
  CONSTRAINT `fk_NhanVien_1` FOREIGN KEY (`maKho`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `ck_NhanVien_1` CHECK (`maNhanVien` regexp '^NV[0-9]{6}$'),
  CONSTRAINT `ck_NhanVien_2` CHECK (char_length(trim(`hoTen`)) > 0),
  CONSTRAINT `ck_NhanVien_3` CHECK (`vaiTro` in ('Quản trị viên','Ban giám đốc','Quản lý kho','Nhân viên kho','Nhân viên QC')),
  CONSTRAINT `ck_NhanVien_4` CHECK (`trangThai` in ('Đang làm việc','Đã nghỉ việc','Đang tạm nghỉ')),
  CONSTRAINT `ck_NhanVien_5` CHECK (`vaiTro` in ('Quản lý kho','Nhân viên kho') and `maKho` is not null or `vaiTro` not in ('Quản lý kho','Nhân viên kho') and `maKho` is null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `nhanvien`
--

LOCK TABLES `nhanvien` WRITE;
/*!40000 ALTER TABLE `nhanvien` DISABLE KEYS */;
INSERT INTO `nhanvien` VALUES ('NV000001','Nguyễn Hoàng Minh','0910000001','minh.nguyen@feedwms.vn','Quản trị hệ thống','Quản trị viên','Đang làm việc','2026-11-17 15:37:51',NULL),('NV000002','Trần Quốc Huy','0910000002','huy.tran@feedwms.vn','Giám đốc','Ban giám đốc','Đang làm việc','2026-11-17 15:37:51',NULL),('NV000003','Lê Thị Thanh Mai','0910000003','mai.le@feedwms.vn','Quản lý vận hành','Ban giám đốc','Đang làm việc','2026-11-17 15:37:51',NULL),('NV000004','Phạm Văn Tuấn','0910000004','tuan.pham@feedwms.vn','Quản lý kho nguyên liệu','Quản lý kho','Đang làm việc','2026-11-17 15:37:51','K010001'),('NV000005','Nguyễn Thành Đạt','0910000005','dat.nguyen@feedwms.vn','Quản lý kho thành phẩm','Quản lý kho','Đang làm việc','2026-11-17 15:37:51','K020001'),('NV000006','Trần Minh Đức','0910000006','duc.tran@feedwms.vn','Quản lý kho phụ gia','Quản lý kho','Đang làm việc','2026-11-17 15:37:51','K030001'),('NV000007','Lê Văn Phúc','0910000007','phuc.le@feedwms.vn','Quản lý kho bao bì','Quản lý kho','Đang làm việc','2026-11-17 15:37:51','K040001'),('NV000008','Võ Thanh Tùng','0910000008','tung.vo@feedwms.vn','Quản lý trung tâm phân phối','Quản lý kho','Đang làm việc','2026-11-17 15:37:51','K050001'),('NV000009','Nguyễn Văn Nam','0910000009','nam.nguyen@feedwms.vn','Nhân viên tiếp nhận nguyên liệu','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K010001'),('NV000010','Trần Quốc Bảo','0910000010','bao.tran@feedwms.vn','Nhân viên lưu trữ nguyên liệu','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K010001'),('NV000011','Lê Minh Khang','0910000011','khang.le@feedwms.vn','Nhân viên nhập kho thành phẩm','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K020001'),('NV000012','Phạm Quốc Anh','0910000012','anh.pham@feedwms.vn','Nhân viên xuất kho thành phẩm','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K020001'),('NV000013','Nguyễn Đức Thịnh','0910000013','thinh.nguyen@feedwms.vn','Nhân viên kho phụ gia','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K030001'),('NV000014','Trần Văn Long','0910000014','long.tran@feedwms.vn','Nhân viên kho phụ gia','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K030001'),('NV000015','Lê Quốc Cường','0910000015','cuong.le@feedwms.vn','Nhân viên kho bao bì','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K040001'),('NV000016','Nguyễn Thành Công','0910000016','cong.nguyen@feedwms.vn','Nhân viên kho bao bì','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K040001'),('NV000017','Phạm Minh Quân','0910000017','quan.pham@feedwms.vn','Nhân viên điều phối phân phối','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K050001'),('NV000018','Nguyễn Thị Thu Hà','0910000018','ha.nguyen@feedwms.vn','Nhân viên QC nguyên liệu','Nhân viên QC','Đang làm việc','2026-11-17 15:37:51',NULL),('NV000019','Trần Thị Ngọc Anh','0910000019','anh.tran@feedwms.vn','Nhân viên QC thành phẩm','Nhân viên QC','Đang làm việc','2026-11-17 15:37:51',NULL),('NV000020','Lê Hoàng Phương','0910000020','phuong.le@feedwms.vn','Nhân viên QC phụ gia','Nhân viên QC','Đang làm việc','2026-11-17 15:37:51',NULL),('NV000021','Nguyễn Hải Nam','0988999901','nam.kho.loi@example.com','Quản lý kho hàng lỗi','Quản lý kho','Đang làm việc','2026-11-17 15:37:51','K060001'),('NV000022','Trần Thị Hạnh','0988999902','hanh.kho.loi@example.com','Nhân viên xử lý hàng lỗi','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K060001'),('NV000023','Lê Quang Huy','0988999903','huy.kho.loi@example.com','Nhân viên xuất hàng lỗi','Nhân viên kho','Đang làm việc','2026-11-17 15:37:51','K060001');
/*!40000 ALTER TABLE `nhanvien` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phamvikiemke`
--

DROP TABLE IF EXISTS `phamvikiemke`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phamvikiemke` (
  `maPhamVi` bigint(20) NOT NULL AUTO_INCREMENT,
  `maBienBanKiemKe` varchar(14) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `trangThaiKiemTra` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chưa kiểm tra',
  `maNhanVienKiemTra` varchar(8) DEFAULT NULL,
  `thoiDiemKiemTra` datetime DEFAULT NULL,
  PRIMARY KEY (`maPhamVi`),
  UNIQUE KEY `uq_PhamViKiemKe_1` (`maBienBanKiemKe`,`maViTri`),
  KEY `fk_PhamViKiemKe_2` (`maViTri`),
  KEY `fk_PhamViKiemKe_3` (`maNhanVienKiemTra`),
  KEY `idx_PhamViKiemKe_trangThai` (`maBienBanKiemKe`,`trangThaiKiemTra`),
  CONSTRAINT `fk_PhamViKiemKe_1` FOREIGN KEY (`maBienBanKiemKe`) REFERENCES `bienbankiemke` (`maBienBanKiemKe`),
  CONSTRAINT `fk_PhamViKiemKe_2` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_PhamViKiemKe_3` FOREIGN KEY (`maNhanVienKiemTra`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_PhamViKiemKe_1` CHECK (`trangThaiKiemTra` in ('Chưa kiểm tra','Đã kiểm tra')),
  CONSTRAINT `ck_PhamViKiemKe_2` CHECK (`trangThaiKiemTra` = 'Chưa kiểm tra' and `maNhanVienKiemTra` is null and `thoiDiemKiemTra` is null or `trangThaiKiemTra` = 'Đã kiểm tra' and `maNhanVienKiemTra` is not null and `thoiDiemKiemTra` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phamvikiemke`
--

LOCK TABLES `phamvikiemke` WRITE;
/*!40000 ALTER TABLE `phamvikiemke` DISABLE KEYS */;
/*!40000 ALTER TABLE `phamvikiemke` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phancongkho`
--

DROP TABLE IF EXISTS `phancongkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phancongkho` (
  `maPhanCong` bigint(20) NOT NULL AUTO_INCREMENT,
  `maNhanVien` varchar(8) NOT NULL,
  `maKho` varchar(7) NOT NULL,
  `tuNgay` date DEFAULT NULL,
  `denNgay` date DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang hiệu lực',
  `ngayTao` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`maPhanCong`),
  UNIQUE KEY `uq_PhanCongKho_1` (`maNhanVien`,`maKho`),
  KEY `idx_PhanCongKho_kho` (`maKho`,`trangThai`),
  KEY `idx_PhanCongKho_nv` (`maNhanVien`,`trangThai`),
  CONSTRAINT `fk_PhanCongKho_1` FOREIGN KEY (`maNhanVien`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhanCongKho_2` FOREIGN KEY (`maKho`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `ck_PhanCongKho_1` CHECK (`trangThai` in ('Đang hiệu lực','Đã kết thúc')),
  CONSTRAINT `ck_PhanCongKho_2` CHECK (`denNgay` is null or `tuNgay` is null or `denNgay` >= `tuNgay`)
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phancongkho`
--

LOCK TABLES `phancongkho` WRITE;
/*!40000 ALTER TABLE `phancongkho` DISABLE KEYS */;
INSERT INTO `phancongkho` VALUES (1,'NV000018','K010001',NULL,NULL,'Đang hiệu lực','2026-11-30 23:19:34'),(2,'NV000018','K050001',NULL,NULL,'Đang hiệu lực','2026-11-30 23:19:34'),(3,'NV000019','K020001',NULL,NULL,'Đang hiệu lực','2026-11-30 23:19:34'),(4,'NV000020','K030001',NULL,NULL,'Đang hiệu lực','2026-11-30 23:19:34'),(5,'NV000020','K050001',NULL,NULL,'Đang hiệu lực','2026-11-30 23:19:34'),(6,'NV000020','K040001',NULL,NULL,'Đang hiệu lực','2026-11-30 23:19:34');
/*!40000 ALTER TABLE `phancongkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieudieuchinhtonkho`
--

DROP TABLE IF EXISTS `phieudieuchinhtonkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieudieuchinhtonkho` (
  `maPhieuDieuChinh` varchar(15) NOT NULL,
  `maPhuongAn` varchar(14) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `loaiDieuChinh` varchar(5) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `soLuongDieuChinh` double NOT NULL,
  `maNhanVienThiHanh` varchar(8) NOT NULL,
  `ngayThiHanh` datetime NOT NULL DEFAULT current_timestamp(),
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đã thi hành',
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maPhieuDieuChinh`),
  KEY `fk_PhieuDieuChinhTon_1` (`maPhuongAn`),
  KEY `fk_PhieuDieuChinhTon_2` (`maLoHang`),
  KEY `fk_PhieuDieuChinhTon_3` (`maViTri`),
  KEY `fk_PhieuDieuChinhTon_4` (`maNhanVienThiHanh`),
  CONSTRAINT `fk_PhieuDieuChinhTon_1` FOREIGN KEY (`maPhuongAn`) REFERENCES `phuonganxuly` (`maPhuongAn`),
  CONSTRAINT `fk_PhieuDieuChinhTon_2` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_PhieuDieuChinhTon_3` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_PhieuDieuChinhTon_4` FOREIGN KEY (`maNhanVienThiHanh`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_PhieuDieuChinhTon_1` CHECK (`maPhieuDieuChinh` regexp '^PDCTK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuDieuChinhTon_3` CHECK (`soLuongDieuChinh` > 0),
  CONSTRAINT `ck_PhieuDieuChinhTon_2` CHECK (`loaiDieuChinh` in ('Tăng','Giảm','Tang','Giam')),
  CONSTRAINT `ck_PhieuDieuChinhTon_4` CHECK (`trangThai` in ('Đã thi hành','Đã hủy','Hoàn tất'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieudieuchinhtonkho`
--

LOCK TABLES `phieudieuchinhtonkho` WRITE;
/*!40000 ALTER TABLE `phieudieuchinhtonkho` DISABLE KEYS */;
INSERT INTO `phieudieuchinhtonkho` VALUES ('PDCTK2607250001','PAXL2607250001','LO2607040001','VT010101010001','Giảm',10,'NV000003','2026-07-25 15:00:00','Đã thi hành','Điều chỉnh giảm hao hụt định mức'),('PDCTK2607250002','PAXL2607250002','LO2607040001','VT010301010005','Tăng',10,'NV000003','2026-07-25 15:30:00','Đã thi hành','Điều chỉnh tăng khớp pallet'),('PDCTK2608250001','PAXL2608250001','LO2608040001','VT010101010001','Giảm',10,'NV000003','2026-08-25 15:00:00','Đã thi hành','Điều chỉnh giảm hao hụt định mức'),('PDCTK2608250002','PAXL2608250002','LO2608040001','VT010301010005','Tăng',10,'NV000003','2026-08-25 15:30:00','Đã thi hành','Điều chỉnh tăng khớp pallet'),('PDCTK2609250001','PAXL2609250001','LO2609040001','VT010101010001','Giảm',10,'NV000003','2026-09-25 15:00:00','Đã thi hành','Điều chỉnh giảm hao hụt định mức'),('PDCTK2609250002','PAXL2609250002','LO2609040001','VT010301010005','Tăng',10,'NV000003','2026-09-25 15:30:00','Đã thi hành','Điều chỉnh tăng khớp pallet'),('PDCTK2610257001','PAXL2610257001','LO2610047001','VT010101010001','Giảm',10,'NV000003','2026-10-25 15:00:00','Đã thi hành','Điều chỉnh giảm hao hụt định mức'),('PDCTK2610257002','PAXL2610257002','LO2610047001','VT010301010005','Tăng',10,'NV000003','2026-10-25 15:30:00','Đã thi hành','Điều chỉnh tăng khớp pallet'),('PDCTK2611090001','PAXL2611090001','LO2611020001','VT010301010005','Giảm',20,'NV000003','2026-10-26 18:00:00','Đã thi hành','Phiếu điều chỉnh riceDecrease; chỉ DaThiHanh ghi sổ'),('PDCTK2611090002','PAXL2611090002','LO2611010003','VT010202010004','Tăng',10,'NV000003','2026-10-26 18:00:00','Đã thi hành','Phiếu điều chỉnh soyIncrease; chỉ DaThiHanh ghi sổ'),('PDCTK2611090003','PAXL2611090009','LO2611020005','VT010101010043','Giảm',1,'NV000003','2026-10-26 18:00:00','Đã hủy','Phiếu điều chỉnh canceledAdjust; chỉ DaThiHanh ghi sổ'),('PDCTK2611090004','PAXL2611090004','LO2611010001','VT010101010001','Tăng',10,'NV000003','2026-10-26 18:00:00','Đã hủy','Phiếu điều chỉnh tăng bị hủy do phương án xử lý bị từ chối'),('PDCTK2611100001','PAXL2611100004','LO2611010003','VT010202010004','Giảm',10,'NV000003','2026-10-27 18:30:00','Đã thi hành','Điều chỉnh giảm 10 kg cám gạo theo BBKK2611110001'),('PDCTK2611100002','PAXL2611100005','LO2611010001','VT010102010080','Tăng',10,'NV000003','2026-10-27 18:30:00','Đã thi hành','Điều chỉnh tăng 10 kg ngô hạt theo BBKK2611110004'),('PDCTK2611100003','PAXL2611100002','LO2611020003','VT010000010013','Giảm',15,'NV000003','2026-10-27 17:30:00','Đã hủy','Hủy phiếu điều chỉnh giảm do PAXL2611100002 bị từ chối phê duyệt'),('PDCTK2611258001','PAXL2611258001','LO2611048001','VT010101010001','Giảm',10,'NV000003','2026-11-25 15:00:00','Đã thi hành','Điều chỉnh giảm hao hụt định mức'),('PDCTK2611258002','PAXL2611258002','LO2611048001','VT010301010005','Tăng',10,'NV000003','2026-11-25 15:30:00','Đã thi hành','Điều chỉnh tăng khớp pallet');
/*!40000 ALTER TABLE `phieudieuchinhtonkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieudieuchuyen`
--

DROP TABLE IF EXISTS `phieudieuchuyen`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieudieuchuyen` (
  `maPhieuDieuChuyen` varchar(13) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTriNguon` varchar(14) NOT NULL,
  `maViTriDich` varchar(14) NOT NULL,
  `soLuongDuKien` double NOT NULL,
  `soLuongThucChuyen` double DEFAULT NULL,
  `maNhanVienYeuCau` varchar(8) NOT NULL,
  `maNhanVienThucHien` varchar(8) DEFAULT NULL,
  `maNhanVienDuyet` varchar(8) DEFAULT NULL,
  `ngayYeuCau` datetime NOT NULL DEFAULT current_timestamp(),
  `ngayDuyet` datetime DEFAULT NULL,
  `ngayHoanTat` datetime DEFAULT NULL,
  `trangThai` varchar(20) NOT NULL DEFAULT 'Chờ điều chuyển',
  `lyDoDieuChuyen` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `lyDoTuChoi` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maPhieuDieuChuyen`),
  KEY `fk_PhieuDieuChuyen_1` (`maLoHang`),
  KEY `fk_PhieuDieuChuyen_2` (`maViTriNguon`),
  KEY `fk_PhieuDieuChuyen_3` (`maViTriDich`),
  KEY `fk_PhieuDieuChuyen_4` (`maNhanVienYeuCau`),
  KEY `fk_PhieuDieuChuyen_5` (`maNhanVienThucHien`),
  KEY `idx_PDC_trangThai` (`trangThai`,`ngayYeuCau`),
  KEY `fk_PhieuDieuChuyen_6` (`maNhanVienDuyet`),
  CONSTRAINT `fk_PhieuDieuChuyen_1` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_PhieuDieuChuyen_2` FOREIGN KEY (`maViTriNguon`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_PhieuDieuChuyen_3` FOREIGN KEY (`maViTriDich`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_PhieuDieuChuyen_4` FOREIGN KEY (`maNhanVienYeuCau`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhieuDieuChuyen_5` FOREIGN KEY (`maNhanVienThucHien`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhieuDieuChuyen_6` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_PhieuDieuChuyen_1` CHECK (`maPhieuDieuChuyen` regexp '^PDC[0-9]{10}$'),
  CONSTRAINT `ck_PhieuDieuChuyen_2` CHECK (`soLuongDuKien` > 0),
  CONSTRAINT `ck_PhieuDieuChuyen_3` CHECK (`soLuongThucChuyen` >= 0),
  CONSTRAINT `ck_PhieuDieuChuyen_5` CHECK (char_length(trim(`lyDoDieuChuyen`)) > 0),
  CONSTRAINT `ck_PhieuDieuChuyen_6` CHECK (`maViTriNguon` <> `maViTriDich`),
  CONSTRAINT `ck_PhieuDieuChuyen_7` CHECK (`ngayHoanTat` is null or `ngayHoanTat` >= `ngayYeuCau`),
  CONSTRAINT `ck_PhieuDieuChuyen_9` CHECK (`soLuongThucChuyen` is null or `soLuongThucChuyen` <= `soLuongDuKien`),
  CONSTRAINT `ck_PhieuDieuChuyen_4` CHECK (`trangThai` in ('Chờ duyệt','Đã duyệt','Đã từ chối','Chờ điều chuyển','Đang thực hiện','Đã hoàn tất','Đã hủy','Chờ xử lý','Đang xử lý','Hoàn tất')),
  CONSTRAINT `ck_PhieuDieuChuyen_8` CHECK (`trangThai` not in ('Đã hoàn tất','Hoàn tất') or `soLuongThucChuyen` is not null and `soLuongThucChuyen` > 0 and `maNhanVienThucHien` is not null and `ngayHoanTat` is not null),
  CONSTRAINT `ck_PhieuDieuChuyen_10` CHECK (`ngayDuyet` is null or `ngayDuyet` >= `ngayYeuCau`),
  CONSTRAINT `ck_PhieuDieuChuyen_11` CHECK (`trangThai` not in ('Đã duyệt','Đã từ chối') or `maNhanVienDuyet` is not null and `ngayDuyet` is not null),
  CONSTRAINT `ck_PhieuDieuChuyen_12` CHECK (`trangThai` <> 'Đã từ chối' or `lyDoTuChoi` is not null and char_length(trim(`lyDoTuChoi`)) > 0),
  CONSTRAINT `ck_PhieuDieuChuyen_13` CHECK (`maNhanVienDuyet` is null or `maNhanVienDuyet` <> `maNhanVienYeuCau`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieudieuchuyen`
--

LOCK TABLES `phieudieuchuyen` WRITE;
/*!40000 ALTER TABLE `phieudieuchuyen` DISABLE KEYS */;
INSERT INTO `phieudieuchuyen` VALUES ('PDC2607230001','LO2607040001','VT010101010001','VT010301010005',100,100,'NV000003','NV000006',NULL,'2026-07-23 08:00:00',NULL,'2026-07-23 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 1',NULL),('PDC2607240002','LO2607040001','VT010101010001','VT010302010006',100,100,'NV000003','NV000006',NULL,'2026-07-24 08:00:00',NULL,'2026-07-24 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 2',NULL),('PDC2608230001','LO2608040001','VT010101010001','VT010301010005',100,100,'NV000003','NV000006',NULL,'2026-08-23 08:00:00',NULL,'2026-08-23 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 1',NULL),('PDC2608240002','LO2608040001','VT010101010001','VT010302010006',100,100,'NV000003','NV000006',NULL,'2026-08-24 08:00:00',NULL,'2026-08-24 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 2',NULL),('PDC2609230001','LO2609040001','VT010101010001','VT010301010005',100,100,'NV000003','NV000006',NULL,'2026-09-23 08:00:00',NULL,'2026-09-23 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 1',NULL),('PDC2609240002','LO2609040001','VT010101010001','VT010302010006',100,100,'NV000003','NV000006',NULL,'2026-09-24 08:00:00',NULL,'2026-09-24 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 2',NULL),('PDC2610237001','LO2610047001','VT010101010001','VT010301010005',100,100,'NV000003','NV000006',NULL,'2026-10-23 08:00:00',NULL,'2026-10-23 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 1',NULL),('PDC2610247002','LO2610047001','VT010101010001','VT010302010006',100,100,'NV000003','NV000006',NULL,'2026-10-24 08:00:00',NULL,'2026-10-24 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 2',NULL),('PDC2610257003','LO2610047001','VT010101010001','VT010202010004',100,100,'NV000003','NV000006',NULL,'2026-10-25 08:00:00',NULL,'2026-10-25 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 3',NULL),('PDC2611060001','LO2611010001','VT010102010002','VT010102010080',2000,2000,'NV000003','NV000008',NULL,'2026-10-23 07:30:00',NULL,'2026-10-23 09:00:00','Đã hoàn tất','Giải tỏa kho nguyên liệu chính qua kho dự phòng',NULL),('PDC2611060002','LO2611010001','VT010102010002','VT010101010001',600,500,'NV000003','NV000008',NULL,'2026-10-23 07:30:00',NULL,'2026-10-23 09:00:00','Đã hoàn tất','Chỉ chuyển thực tế 500/600 kg theo xác nhận',NULL),('PDC2611060003','LO2611020003','VT010302010006','VT010000010013',300,300,'NV000003','NV000008',NULL,'2026-10-23 07:30:00',NULL,'2026-10-23 09:00:00','Đã hoàn tất','Chuyển lô hết hạn vào khu hàng lỗi',NULL),('PDC2611070001','LO2611010001','VT010101010001','VT010000010037',200,80,'NV000003','NV000008',NULL,'2026-10-24 07:30:00',NULL,NULL,'Đang thực hiện','Đang di dời, chưa xác nhận hoàn tất nên chưa ghi sổ',NULL),('PDC2611070002','LO2611020001','VT010301010005','VT010000010037',300,300,'NV000003','NV000001',NULL,'2026-10-24 07:30:00',NULL,'2026-11-23 22:30:37','Đã hoàn tất','Đã lập kế hoạch, chờ nhân viên thực hiện',NULL),('PDC2611070003','LO2611010003','VT010202010004','VT010301010005',100,NULL,'NV000003',NULL,NULL,'2026-10-24 07:30:00',NULL,NULL,'Đã hủy','Hủy do thay đổi yêu cầu sản xuất',NULL),('PDC2611238001','LO2611048001','VT010101010001','VT010301010005',100,100,'NV000003','NV000006',NULL,'2026-11-23 08:00:00',NULL,'2026-11-23 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 1',NULL),('PDC2611248002','LO2611048001','VT010101010001','VT010302010006',100,100,'NV000003','NV000006',NULL,'2026-11-24 08:00:00',NULL,'2026-11-24 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 2',NULL),('PDC2611248003','LO2611020003','VT010000010013','VT010301010005',272,272,'NV000009','NV000009','NV000004','2026-11-24 00:40:12','2026-11-24 00:44:35','2026-11-24 00:45:27','Đã hoàn tất','re',NULL),('PDC2611248004','LO2610240001','VT010101010001','VT010000030009',500,NULL,'NV000009',NULL,NULL,'2026-11-24 01:38:24',NULL,NULL,'Đã hủy','fr',NULL),('PDC2611248005','LO2608040001','VT010101010001','VT010000020008',8585,8585,'NV000009','NV000009','NV000004','2026-11-24 15:29:56','2026-11-24 15:30:29','2026-11-24 15:31:11','Đã hoàn tất','ef',NULL),('PDC2611258003','LO2611048001','VT010101010001','VT010202010004',100,100,'NV000003','NV000006',NULL,'2026-11-25 08:00:00',NULL,'2026-11-25 09:30:00','Đã hoàn tất','Điều chuyển sắp xếp lại kho 3',NULL);
/*!40000 ALTER TABLE `phieudieuchuyen` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieugiaoncc`
--

DROP TABLE IF EXISTS `phieugiaoncc`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieugiaoncc` (
  `maPhieuGiao` varchar(12) NOT NULL,
  `maNCC` varchar(9) NOT NULL,
  `maKhoNhan` varchar(7) DEFAULT NULL,
  `soHoaDonNCC` varchar(30) DEFAULT NULL,
  `ngayGiao` date NOT NULL,
  `nguoiGiao` varchar(60) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `soBienSoXe` varchar(15) DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ tiếp nhận',
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `ngayTao` datetime NOT NULL DEFAULT current_timestamp(),
  PRIMARY KEY (`maPhieuGiao`),
  KEY `fk_PhieuGiaoNCC_1` (`maNCC`),
  KEY `idx_PhieuGiao_ngay` (`ngayGiao`,`trangThai`),
  KEY `idx_PhieuGiaoNCC_kho` (`maKhoNhan`,`trangThai`),
  CONSTRAINT `fk_PhieuGiaoNCC_1` FOREIGN KEY (`maNCC`) REFERENCES `nhacungcap` (`maNCC`),
  CONSTRAINT `fk_PhieuGiaoNCC_2` FOREIGN KEY (`maKhoNhan`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `ck_PhieuGiaoNCC_1` CHECK (`maPhieuGiao` regexp '^PG[0-9]{10}$'),
  CONSTRAINT `ck_PhieuGiaoNCC_2` CHECK (`trangThai` in ('Chờ tiếp nhận','Đang tiếp nhận','Đã tiếp nhận','Đã từ chối','Đã hủy'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieugiaoncc`
--

LOCK TABLES `phieugiaoncc` WRITE;
/*!40000 ALTER TABLE `phieugiaoncc` DISABLE KEYS */;
INSERT INTO `phieugiaoncc` VALUES ('PG2607040001','NCC000001','K010001','HD-2607-01','2026-07-04','Tài xế NCC000001','60C-110.21','Đã tiếp nhận','Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil','2026-07-04 07:30:00'),('PG2607070002','NCC000002','K010001','HD-2607-02','2026-07-07','Tài xế NCC000002','60C-120.21','Đã tiếp nhận','Giao Bột mì lúa mì và Bột cá biển 60% đạm','2026-07-07 07:30:00'),('PG2607100003','NCC000003','K030001','HD-2607-03','2026-07-10','Tài xế NCC000003','60C-130.21','Đã tiếp nhận','Giao L-Lysine HCL 98.5% và DL-Methionine 99%','2026-07-10 07:30:00'),('PG2607130004','NCC000004','K030001','HD-2607-04','2026-07-13','Tài xế NCC000004','60C-140.21','Đã tiếp nhận','Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg','2026-07-13 07:30:00'),('PG2608040001','NCC000003','K010001','HD-2608-01','2026-08-04','Tài xế NCC000003','60C-110.22','Đã tiếp nhận','Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil','2026-08-04 07:30:00'),('PG2608070002','NCC000004','K010001','HD-2608-02','2026-08-07','Tài xế NCC000004','60C-120.22','Đã tiếp nhận','Giao Bột mì lúa mì và Bột cá biển 60% đạm','2026-08-07 07:30:00'),('PG2608100003','NCC000005','K030001','HD-2608-03','2026-08-10','Tài xế NCC000005','60C-130.22','Đã tiếp nhận','Giao L-Lysine HCL 98.5% và DL-Methionine 99%','2026-08-10 07:30:00'),('PG2608130004','NCC000006','K030001','HD-2608-04','2026-08-13','Tài xế NCC000006','60C-140.22','Đã tiếp nhận','Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg','2026-08-13 07:30:00'),('PG2609040001','NCC000005','K010001','HD-2609-01','2026-09-04','Tài xế NCC000005','60C-110.23','Đã tiếp nhận','Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil','2026-09-04 07:30:00'),('PG2609070002','NCC000006','K010001','HD-2609-02','2026-09-07','Tài xế NCC000006','60C-120.23','Đã tiếp nhận','Giao Bột mì lúa mì và Bột cá biển 60% đạm','2026-09-07 07:30:00'),('PG2609100003','NCC000007','K030001','HD-2609-03','2026-09-10','Tài xế NCC000007','60C-130.23','Đã tiếp nhận','Giao L-Lysine HCL 98.5% và DL-Methionine 99%','2026-09-10 07:30:00'),('PG2609130004','NCC000008','K030001','HD-2609-04','2026-09-13','Tài xế NCC000008','60C-140.23','Đã tiếp nhận','Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg','2026-09-13 07:30:00'),('PG2610047001','NCC000007','K010001','HD-2610-01','2026-10-04','Tài xế NCC000007','60C-110.24','Đã tiếp nhận','Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil','2026-10-04 07:30:00'),('PG2610050010','NCC000001','K030001','HD-PG2610050010','2026-10-05','Tài xế giao hàng','29C-10011','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-05 07:30:00'),('PG2610060011','NCC000002','K030001','HD-PG2610060011','2026-10-06','Tài xế giao hàng','29C-10012','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-06 07:30:00'),('PG2610077002','NCC000008','K010001','HD-2610-02','2026-10-07','Tài xế NCC000008','60C-120.24','Đã tiếp nhận','Giao Bột mì lúa mì và Bột cá biển 60% đạm','2026-10-07 07:30:00'),('PG2610080012','NCC000003','K030001','HD-PG2610080012','2026-10-08','Tài xế giao hàng','29C-10013','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-08 07:30:00'),('PG2610100013','NCC000004','K030001','HD-PG2610100013','2026-10-10','Tài xế giao hàng','29C-10014','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-10 07:30:00'),('PG2610107003','NCC000009','K030001','HD-2610-03','2026-10-10','Tài xế NCC000009','60C-130.24','Đã tiếp nhận','Giao L-Lysine HCL 98.5% và DL-Methionine 99%','2026-10-10 07:30:00'),('PG2610120014','NCC000005','K030001','HD-PG2610120014','2026-10-12','Tài xế giao hàng','29C-10015','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-12 07:30:00'),('PG2610137004','NCC000010','K030001','HD-2610-04','2026-10-13','Tài xế NCC000010','60C-140.24','Đã tiếp nhận','Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg','2026-10-13 07:30:00'),('PG2610200015','NCC000011','K030001','HD-PG2610200015','2026-10-20','Tài xế giao hàng','29C-10016','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-20 07:30:00'),('PG2610210016','NCC000012','K030001','HD-PG2610210016','2026-10-21','Tài xế giao hàng','29C-10017','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-21 07:30:00'),('PG2610220018','NCC000007','K030001','HD-PG2610220018','2026-10-22','Tài xế giao hàng','29C-10019','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-22 07:30:00'),('PG2610220019','NCC000008','K030001','HD-PG2610220019','2026-10-22','Tài xế giao hàng','29C-10020','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-22 07:30:00'),('PG2610230017','NCC000009','K030001','HD-PG2610230017','2026-10-23','Tài xế giao hàng','29C-10018','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-23 07:30:00'),('PG2610230020','NCC000010','K030001','HD-PG2610230020','2026-10-23','Tài xế giao hàng','29C-10021','Đã tiếp nhận','Giao hàng theo hợp đồng nguyên liệu/vật tư','2026-10-23 07:30:00'),('PG2610240001','NCC000001','K010001','HD-FEFO-01','2026-10-24','Tài xế Cargill','29C-88881','Đã tiếp nhận','Giao hàng lô ngô hạn ngắn phục vụ demo FEFO','2026-10-24 07:30:00'),('PG2610240002','NCC000002','K010001','HD-REJECT-01','2026-10-24','Tài xế giao hàng','29C-99902','Đã từ chối','Từ chối nhận hàng do không đạt tiêu chuẩn an toàn','2026-10-24 08:00:00'),('PG2610250001','NCC000001','K010001','HD-CHOQC-01','2026-10-25','Tài xế giao hàng','29C-99901','Đang tiếp nhận','Xe hàng vừa tới cổng, chờ phòng Lab phân tích','2026-10-25 08:00:00'),('PG2611010001','NCC000001','K010001','HD-RAWMAIN-2026','2026-10-18','Tài xế giao rawMain','60C-123.45','Đã tiếp nhận','Giao ngô hạt và khô đậu tương - đã nhận','2026-10-18 07:30:00'),('PG2611020001','NCC000002','K010001','HD-RAWEXTRA-2026','2026-10-19','Tài xế giao rawExtra','60C-123.45','Đã tiếp nhận','Giao cám gạo, bột cá và lô gần hết hạn','2026-10-19 07:30:00'),('PG2611020002','NCC000003','K030001','HD-ADDITIVE-2026','2026-10-19','Tài xế giao additive','60C-123.45','Đã tiếp nhận','Giao phụ gia, có lô chờ tái kiểm','2026-10-19 07:30:00'),('PG2611030001','NCC000004','K040001','HD-PACKAGING-2026','2026-10-20','Tài xế giao packaging','60C-123.45','Đã tiếp nhận','Giao bao và thùng carton','2026-10-20 07:30:00'),('PG2611030002','NCC000001','K010001','HD-NEWRAW-2026','2026-10-20','Tài xế giao newRaw','60C-123.45','Đã tiếp nhận','Giao nguyên liệu có nhiều lô cùng SKU','2026-10-20 07:30:00'),('PG2611040001','NCC000005','K010001','HD-REJECTED-2026','2026-10-21','Tài xế giao rejected','60C-123.45','Đã từ chối','Không nhận lô kém chất lượng','2026-10-21 07:30:00'),('PG2611048001','NCC000009','K010001','HD-2611-01','2026-11-04','Tài xế NCC000009','60C-110.25','Đã tiếp nhận','Giao Ngô hạt vàng Mỹ và Khô đậu nành Brazil','2026-11-04 07:30:00'),('PG2611050001','NCC000006','K010001','HD-PARTIAL-2026','2026-10-22','Tài xế giao partial','60C-123.45','Đang tiếp nhận','Đang cân đo thực nhận từng phần','2026-10-22 07:30:00'),('PG2611060001','NCC000006','K010001','HD-WAITING-2026','2026-10-23','Tài xế giao waiting','60C-123.45','Chờ tiếp nhận','Xe đang xếp lịch vào cửa nhận','2026-10-23 07:30:00'),('PG2611060002','NCC000005',NULL,NULL,'2026-10-23','Tài xế giao canceled','60C-123.45','Đã hủy','Nhà cung cấp hủy chuyến','2026-10-23 07:30:00'),('PG2611078002','NCC000010','K010001','HD-2611-02','2026-11-07','Tài xế NCC000010','60C-120.25','Đã tiếp nhận','Giao Bột mì lúa mì và Bột cá biển 60% đạm','2026-11-07 07:30:00'),('PG2611108003','NCC000011','K030001','HD-2611-03','2026-11-10','Tài xế NCC000011','60C-130.25','Đã tiếp nhận','Giao L-Lysine HCL 98.5% và DL-Methionine 99%','2026-11-10 07:30:00'),('PG2611138004','NCC000012','K030001','HD-2611-04','2026-11-13','Tài xế NCC000012','60C-140.25','Đã tiếp nhận','Giao Bao PP dệt 25kg trắng và Bao PP tráng màng 50kg','2026-11-13 07:30:00');
/*!40000 ALTER TABLE `phieugiaoncc` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieunhapkho`
--

DROP TABLE IF EXISTS `phieunhapkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieunhapkho` (
  `maPhieuNhapKho` varchar(13) NOT NULL,
  `maYeuCauNhap` varchar(14) NOT NULL,
  `maKho` varchar(7) NOT NULL,
  `maNhanVienThuKho` varchar(8) NOT NULL,
  `ngayNhapKho` datetime DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang xếp kệ',
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maPhieuNhapKho`),
  KEY `fk_PhieuNhapKho_1` (`maYeuCauNhap`),
  KEY `fk_PhieuNhapKho_2` (`maKho`),
  KEY `fk_PhieuNhapKho_3` (`maNhanVienThuKho`),
  KEY `idx_PNK_ngay` (`ngayNhapKho`,`trangThai`),
  CONSTRAINT `fk_PhieuNhapKho_1` FOREIGN KEY (`maYeuCauNhap`) REFERENCES `phieuyeucaunhapkho` (`maYeuCauNhap`),
  CONSTRAINT `fk_PhieuNhapKho_2` FOREIGN KEY (`maKho`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `fk_PhieuNhapKho_3` FOREIGN KEY (`maNhanVienThuKho`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_PhieuNhapKho_1` CHECK (`maPhieuNhapKho` regexp '^PNK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuNhapKho_2` CHECK (`trangThai` in ('Đang xếp kệ','Đã nhập kho','Đã hủy')),
  CONSTRAINT `ck_PhieuNhapKho_3` CHECK (`trangThai` = 'Đã nhập kho' and `ngayNhapKho` is not null or `trangThai` in ('Đang xếp kệ','Đang xếp kệ','Đã hủy','Đã hủy') and `ngayNhapKho` is null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieunhapkho`
--

LOCK TABLES `phieunhapkho` WRITE;
/*!40000 ALTER TABLE `phieunhapkho` DISABLE KEYS */;
INSERT INTO `phieunhapkho` VALUES ('PNK2607040001','YCNK2607040001','K010001','NV000009','2026-07-04 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000001'),('PNK2607070002','YCNK2607070002','K010001','NV000009','2026-07-07 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000002'),('PNK2607100003','YCNK2607100003','K030001','NV000013','2026-07-10 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000003'),('PNK2607130004','YCNK2607130004','K030001','NV000013','2026-07-13 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000004'),('PNK2607160090','YCNK2607160090','K020001','NV000011','2026-07-16 14:00:00','Đã nhập kho','Nhập kho thành phẩm hoàn tất'),('PNK2608040001','YCNK2608040001','K010001','NV000009','2026-08-04 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000003'),('PNK2608070002','YCNK2608070002','K010001','NV000009','2026-08-07 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000004'),('PNK2608100003','YCNK2608100003','K030001','NV000013','2026-08-10 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000005'),('PNK2608130004','YCNK2608130004','K030001','NV000013','2026-08-13 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000006'),('PNK2608160090','YCNK2608160090','K020001','NV000011','2026-08-16 14:00:00','Đã nhập kho','Nhập kho thành phẩm hoàn tất'),('PNK2609040001','YCNK2609040001','K010001','NV000009','2026-09-04 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000005'),('PNK2609070002','YCNK2609070002','K010001','NV000009','2026-09-07 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000006'),('PNK2609100003','YCNK2609100003','K030001','NV000013','2026-09-10 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000007'),('PNK2609130004','YCNK2609130004','K030001','NV000013','2026-09-13 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000008'),('PNK2609160090','YCNK2609160090','K020001','NV000011','2026-09-16 14:00:00','Đã nhập kho','Nhập kho thành phẩm hoàn tất'),('PNK2610047001','YCNK2610047001','K010001','NV000009','2026-10-04 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000007'),('PNK2610050011','YCNK2610050011','K010001','NV000009','2026-10-05 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610060012','YCNK2610060012','K010001','NV000009','2026-10-06 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610077002','YCNK2610077002','K010001','NV000009','2026-10-07 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000008'),('PNK2610080013','YCNK2610080013','K010001','NV000009','2026-10-08 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610100014','YCNK2610100014','K010001','NV000009','2026-10-10 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610107003','YCNK2610107003','K030001','NV000013','2026-10-10 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000009'),('PNK2610120015','YCNK2610120015','K010001','NV000009','2026-10-12 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610137004','YCNK2610137004','K030001','NV000013','2026-10-13 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000010'),('PNK2610140022','YCNK2610140022','K020001','NV000011','2026-10-14 16:00:00','Đã nhập kho','Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),('PNK2610150023','YCNK2610150023','K020001','NV000011','2026-10-15 16:00:00','Đã nhập kho','Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),('PNK2610160024','YCNK2610160024','K020001','NV000011','2026-10-16 16:00:00','Đã nhập kho','Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),('PNK2610167090','YCNK2610167090','K020001','NV000011','2026-10-16 14:00:00','Đã nhập kho','Nhập kho thành phẩm hoàn tất'),('PNK2610170025','YCNK2610170025','K020001','NV000011','2026-10-17 16:00:00','Đã nhập kho','Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),('PNK2610180026','YCNK2610180026','K020001','NV000011','2026-10-18 16:00:00','Đã nhập kho','Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),('PNK2610190027','YCNK2610190027','K050001','NV000017','2026-10-19 16:00:00','Đã nhập kho','Hoàn tất xếp mẻ sản xuất vào kệ lưu trữ'),('PNK2610200016','YCNK2610200016','K040001','NV000015','2026-10-20 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610210017','YCNK2610210017','K040001','NV000015','2026-10-21 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610220019','YCNK2610220019','K030001','NV000013','2026-10-22 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610220020','YCNK2610220020','K030001','NV000013','2026-10-22 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610230018','YCNK2610230018','K030001','NV000013','2026-10-23 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610230021','YCNK2610230021','K030001','NV000013','2026-10-23 16:00:00','Đã nhập kho','Hoàn tất xếp hàng vào kệ lưu trữ'),('PNK2610240001','YCNK2610240001','K010001','NV000009','2026-10-24 16:00:00','Đã nhập kho','Nhập kho lô ngô cận hạn'),('PNK2610240002','YCNK2610240002','K020001','NV000011','2026-10-24 16:00:00','Đã nhập kho','Nhập kho cám heo con cận hạn'),('PNK2611010001','YCNK2611010001','K010001','NV000009','2026-10-18 16:00:00','Đã nhập kho','Ngô nhập 2 vị trí, khô đậu 1 vị trí'),('PNK2611020001','YCNK2611020001','K010001','NV000009','2026-10-19 16:00:00','Đã nhập kho','3 mặt hàng nhập, lô không đạt bị loại'),('PNK2611020002','YCNK2611020002','K030001','NV000013','2026-10-19 16:00:00','Đã nhập kho','Lô premix/men đạt chuẩn'),('PNK2611030001','YCNK2611030001','K040001','NV000015','2026-10-20 16:00:00','Đã nhập kho','Đổi 1000 bao thành 120 kg, 400 thùng thành 260 kg'),('PNK2611030002','YCNK2611030002','K010001','NV000009','2026-10-20 16:00:00','Đã nhập kho','Nhập hai lô ngô, một lô sát hạn và một lô sẽ hết tồn'),('PNK2611030003','YCNK2611030002','K050001','NV000017','2026-10-20 16:00:00','Đã nhập kho','Cùng yêu cầu nhập nhiều lô ngô hạt'),('PNK2611048001','YCNK2611048001','K010001','NV000009','2026-11-04 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000009'),('PNK2611050001','YCNK2611050001','K020001','NV000011','2026-10-22 16:00:00','Đã nhập kho','Thành phẩm theo bao'),('PNK2611050002','YCNK2611050002','K050001','NV000017','2026-10-22 16:00:00','Đã nhập kho','Bán thành phẩm, một lô sẽ xử lý tiêu hủy'),('PNK2611060001','YCNK2611060001','K020001','NV000011',NULL,'Đang xếp kệ','Chưa hoàn tất, không tạo biến động tồn'),('PNK2611060002','YCNK2611060003','K050001','NV000017',NULL,'Đã hủy','Phiếu hủy, không có dòng nhập/biến động'),('PNK2611078002','YCNK2611078002','K010001','NV000009','2026-11-07 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000010'),('PNK2611108003','YCNK2611108003','K030001','NV000013','2026-11-10 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000011'),('PNK2611138004','YCNK2611138004','K030001','NV000013','2026-11-13 15:00:00','Đã nhập kho','Đã nhập đủ hàng từ NCC000012'),('PNK2611168090','YCNK2611168090','K020001','NV000011','2026-11-16 14:00:00','Đã nhập kho','Nhập kho thành phẩm hoàn tất'),('PNK2611169901','YCNK2611169901','K060001','NV000021',NULL,'Đang xếp kệ','Phiếu mẫu đang chờ, không tăng tồn kho');
/*!40000 ALTER TABLE `phieunhapkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieutiepnhan`
--

DROP TABLE IF EXISTS `phieutiepnhan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieutiepnhan` (
  `maPhieuTiepNhan` varchar(13) NOT NULL,
  `maPhieuGiao` varchar(12) DEFAULT NULL,
  `maXuong` varchar(9) DEFAULT NULL,
  `maViTriTam` varchar(14) NOT NULL,
  `maNhanVienTiepNhan` varchar(8) NOT NULL,
  `ngayTiepNhan` datetime NOT NULL DEFAULT current_timestamp(),
  `trangThai` varchar(20) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ kiểm định',
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maPhieuTiepNhan`),
  KEY `fk_PhieuTiepNhan_1` (`maPhieuGiao`),
  KEY `fk_PhieuTiepNhan_2` (`maXuong`),
  KEY `fk_PhieuTiepNhan_3` (`maViTriTam`),
  KEY `fk_PhieuTiepNhan_4` (`maNhanVienTiepNhan`),
  KEY `idx_PTN_trangThai` (`trangThai`,`ngayTiepNhan`),
  CONSTRAINT `fk_PhieuTiepNhan_1` FOREIGN KEY (`maPhieuGiao`) REFERENCES `phieugiaoncc` (`maPhieuGiao`),
  CONSTRAINT `fk_PhieuTiepNhan_2` FOREIGN KEY (`maXuong`) REFERENCES `xuongsanxuat` (`maXuong`),
  CONSTRAINT `fk_PhieuTiepNhan_3` FOREIGN KEY (`maViTriTam`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `fk_PhieuTiepNhan_4` FOREIGN KEY (`maNhanVienTiepNhan`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_PhieuTiepNhan_1` CHECK (`maPhieuTiepNhan` regexp '^PTN[0-9]{10}$'),
  CONSTRAINT `ck_PhieuTiepNhan_2` CHECK (`trangThai` in ('Chờ kiểm định','Đang kiểm định','Đã kiểm định','Đã từ chối tiếp nhận','Đã hủy')),
  CONSTRAINT `ck_PhieuTiepNhan_3` CHECK (`maPhieuGiao` is not null and `maXuong` is null or `maPhieuGiao` is null and `maXuong` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieutiepnhan`
--

LOCK TABLES `phieutiepnhan` WRITE;
/*!40000 ALTER TABLE `phieutiepnhan` DISABLE KEYS */;
INSERT INTO `phieutiepnhan` VALUES ('PTN2607040001','PG2607040001',NULL,'VT010000010007','NV000009','2026-07-04 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000001'),('PTN2607070002','PG2607070002',NULL,'VT010000020008','NV000009','2026-07-07 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000002'),('PTN2607100003','PG2607100003',NULL,'VT010000010049','NV000013','2026-07-10 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000003'),('PTN2607130004','PG2607130004',NULL,'VT010000010049','NV000013','2026-07-13 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000004'),('PTN2607160090',NULL,'XSX000002','VT010000010025','NV000011','2026-07-16 08:00:00','Đã kiểm định','Tiếp nhận thành phẩm từ XSX000002'),('PTN2608040001','PG2608040001',NULL,'VT010000010007','NV000009','2026-08-04 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000003'),('PTN2608070002','PG2608070002',NULL,'VT010000020008','NV000009','2026-08-07 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000004'),('PTN2608100003','PG2608100003',NULL,'VT010000010049','NV000013','2026-08-10 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000005'),('PTN2608130004','PG2608130004',NULL,'VT010000010049','NV000013','2026-08-13 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000006'),('PTN2608160090',NULL,'XSX000003','VT010000010025','NV000011','2026-08-16 08:00:00','Đã kiểm định','Tiếp nhận thành phẩm từ XSX000003'),('PTN2609040001','PG2609040001',NULL,'VT010000010007','NV000009','2026-09-04 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000005'),('PTN2609070002','PG2609070002',NULL,'VT010000020008','NV000009','2026-09-07 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000006'),('PTN2609100003','PG2609100003',NULL,'VT010000010049','NV000013','2026-09-10 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000007'),('PTN2609130004','PG2609130004',NULL,'VT010000010049','NV000013','2026-09-13 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000008'),('PTN2609160090',NULL,'XSX000001','VT010000010025','NV000011','2026-09-16 08:00:00','Đã kiểm định','Tiếp nhận thành phẩm từ XSX000001'),('PTN2610047001','PG2610047001',NULL,'VT010000010007','NV000009','2026-10-04 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000007'),('PTN2610050012','PG2610050010',NULL,'VT010000010049','NV000013','2026-10-05 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610060013','PG2610060011',NULL,'VT010000010049','NV000013','2026-10-06 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610077002','PG2610077002',NULL,'VT010000020008','NV000009','2026-10-07 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000008'),('PTN2610080014','PG2610080012',NULL,'VT010000010049','NV000013','2026-10-08 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610100015','PG2610100013',NULL,'VT010000010049','NV000013','2026-10-10 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610107003','PG2610107003',NULL,'VT010000010049','NV000013','2026-10-10 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000009'),('PTN2610120016','PG2610120014',NULL,'VT010000010049','NV000013','2026-10-12 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610137004','PG2610137004',NULL,'VT010000010049','NV000013','2026-10-13 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000010'),('PTN2610140023',NULL,'XSX000001','VT010000010085','NV000017','2026-10-14 08:30:00','Đã kiểm định','Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),('PTN2610150024',NULL,'XSX000001','VT010000010085','NV000017','2026-10-15 08:30:00','Đã kiểm định','Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),('PTN2610160025',NULL,'XSX000001','VT010000010085','NV000017','2026-10-16 08:30:00','Đã kiểm định','Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),('PTN2610167090',NULL,'XSX000002','VT010000010025','NV000011','2026-10-16 08:00:00','Đã kiểm định','Tiếp nhận thành phẩm từ XSX000002'),('PTN2610170026',NULL,'XSX000001','VT010000010085','NV000017','2026-10-17 08:30:00','Đã kiểm định','Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),('PTN2610180027',NULL,'XSX000002','VT010000010085','NV000017','2026-10-18 08:30:00','Đã kiểm định','Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),('PTN2610190028',NULL,'XSX000001','VT010000010085','NV000017','2026-10-19 08:30:00','Đã kiểm định','Tiếp nhận thành phẩm/bán thành phẩm từ xưởng sản xuất'),('PTN2610200017','PG2610200015',NULL,'VT010000010049','NV000013','2026-10-20 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610210018','PG2610210016',NULL,'VT010000010049','NV000013','2026-10-21 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610220020','PG2610220018',NULL,'VT010000010049','NV000013','2026-10-22 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610220021','PG2610220019',NULL,'VT010000010049','NV000013','2026-10-22 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610230019','PG2610230017',NULL,'VT010000010049','NV000013','2026-10-23 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610230022','PG2610230020',NULL,'VT010000010049','NV000013','2026-10-23 08:30:00','Đã kiểm định','Đã hạ tải tại sàn đệm tiếp nhận, chờ kiểm định KCS'),('PTN2610240001','PG2610240001',NULL,'VT010000010007','NV000009','2026-10-24 08:30:00','Đã kiểm định','Tiếp nhận lô ngô cận hạn, ưu tiên xuất sớm theo FEFO'),('PTN2610240002',NULL,'XSX000001','VT010000010025','NV000011','2026-10-24 08:30:00','Đã kiểm định','Tiếp nhận mẻ cám heo con cận hạn demo FEFO'),('PTN2610240003','PG2610240002',NULL,'VT010000010007','NV000009','2026-10-24 08:30:00','Đã từ chối tiếp nhận','Đã lập biên bản không đạt chất lượng KCS'),('PTN2610250001','PG2610250001',NULL,'VT010000010007','NV000009','2026-10-25 08:30:00','Đang kiểm định','Hàng nằm tại sàn đệm tiếp nhận, chưa nhập kho'),('PTN2611010001','PG2611010001',NULL,'VT010000010007','NV000009','2026-10-18 09:30:00','Đã kiểm định','Tiếp nhận thử nghiệm: fromRawMain'),('PTN2611020001','PG2611020001',NULL,'VT010000010007','NV000009','2026-10-19 09:30:00','Đã kiểm định','Tiếp nhận thử nghiệm: fromRawExtra'),('PTN2611020002','PG2611020002',NULL,'VT010000010049','NV000013','2026-10-19 09:30:00','Đã kiểm định','Tiếp nhận thử nghiệm: fromAdditive'),('PTN2611030001','PG2611030001',NULL,'VT010000010067','NV000015','2026-10-20 09:30:00','Đã kiểm định','Tiếp nhận thử nghiệm: fromPackaging'),('PTN2611030002','PG2611030002',NULL,'VT010000010007','NV000009','2026-10-20 09:30:00','Đã kiểm định','Tiếp nhận thử nghiệm: fromNewRaw'),('PTN2611040001','PG2611040001',NULL,'VT010000010007','NV000009','2026-10-21 09:30:00','Đã từ chối tiếp nhận','Tiếp nhận thử nghiệm: fromRejected'),('PTN2611048001','PG2611048001',NULL,'VT010000010007','NV000009','2026-11-04 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000009'),('PTN2611050001','PG2611050001',NULL,'VT010000010007','NV000009','2026-10-22 09:30:00','Đang kiểm định','Tiếp nhận thử nghiệm: fromPartial'),('PTN2611050002',NULL,'XSX000001','VT010000010025','NV000011','2026-10-22 09:30:00','Đã kiểm định','Tiếp nhận thử nghiệm: fromFactory1'),('PTN2611050003',NULL,'XSX000002','VT010000010025','NV000011','2026-10-22 09:30:00','Đã kiểm định','Tiếp nhận thử nghiệm: fromFactory2'),('PTN2611060001','PG2611060001',NULL,'VT010000010007','NV000009','2026-10-23 09:30:00','Chờ kiểm định','Tiếp nhận thử nghiệm: fromWaiting'),('PTN2611060002',NULL,'XSX000003','VT010000010025','NV000011','2026-10-23 09:30:00','Đã hủy','Tiếp nhận thử nghiệm: factoryCanceled'),('PTN2611078002','PG2611078002',NULL,'VT010000020008','NV000009','2026-11-07 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000010'),('PTN2611108003','PG2611108003',NULL,'VT010000010049','NV000013','2026-11-10 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000011'),('PTN2611138004','PG2611138004',NULL,'VT010000010049','NV000013','2026-11-13 08:30:00','Đã kiểm định','Tiếp nhận hàng từ NCC000012'),('PTN2611168090',NULL,'XSX000003','VT010000010025','NV000011','2026-11-16 08:00:00','Đã kiểm định','Tiếp nhận thành phẩm từ XSX000003');
/*!40000 ALTER TABLE `phieutiepnhan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieuxuatkho`
--

DROP TABLE IF EXISTS `phieuxuatkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieuxuatkho` (
  `maPhieuXuat` varchar(13) NOT NULL,
  `maYeuCauXuat` varchar(14) NOT NULL,
  `maKho` varchar(7) NOT NULL,
  `maNhanVienThuKho` varchar(8) NOT NULL,
  `maNhanVienDuyet` varchar(8) DEFAULT NULL,
  `ngayXuatKho` datetime DEFAULT NULL,
  `ngayDuyet` datetime DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang bốc hàng',
  `ghiChu` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maPhieuXuat`),
  KEY `fk_PhieuXuatKho_1` (`maYeuCauXuat`),
  KEY `fk_PhieuXuatKho_2` (`maKho`),
  KEY `fk_PhieuXuatKho_3` (`maNhanVienThuKho`),
  KEY `idx_PXK_ngay` (`ngayXuatKho`,`trangThai`),
  KEY `fk_PhieuXuatKho_4` (`maNhanVienDuyet`),
  CONSTRAINT `fk_PhieuXuatKho_1` FOREIGN KEY (`maYeuCauXuat`) REFERENCES `phieuyeucauxuatkho` (`maYeuCauXuat`),
  CONSTRAINT `fk_PhieuXuatKho_2` FOREIGN KEY (`maKho`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `fk_PhieuXuatKho_3` FOREIGN KEY (`maNhanVienThuKho`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhieuXuatKho_4` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_PhieuXuatKho_1` CHECK (`maPhieuXuat` regexp '^PXK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuXuatKho_2` CHECK (`trangThai` in ('Chờ duyệt','Đang bốc hàng','Đã xuất kho','Đã hủy')),
  CONSTRAINT `ck_PhieuXuatKho_3` CHECK (`trangThai` = 'Đã xuất kho' and `ngayXuatKho` is not null or `trangThai` in ('Chờ duyệt','Đang bốc hàng','Đã hủy') and `ngayXuatKho` is null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieuxuatkho`
--

LOCK TABLES `phieuxuatkho` WRITE;
/*!40000 ALTER TABLE `phieuxuatkho` DISABLE KEYS */;
INSERT INTO `phieuxuatkho` VALUES ('PXK2607180001','YCXK2607180001','K020001','NV000012',NULL,'2026-07-18 14:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng thành phẩm cho khách'),('PXK2607180005','YCXK2607180001','K010001','NV000010',NULL,'2026-07-18 14:00:00',NULL,'Đã xuất kho','Xuất bán ngô hạt vàng tại Kho K01'),('PXK2607200002','YCXK2607200002','K020001','NV000012',NULL,'2026-07-20 15:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng đợt 2'),('PXK2607210003','YCXK2607210003','K010001','NV000010',NULL,'2026-07-21 11:00:00',NULL,'Đã xuất kho','Cấp nguyên liệu sang phân xưởng'),('PXK2607220004','YCXK2607220004','K010001','NV000010',NULL,'2026-07-22 16:30:00',NULL,'Đã xuất kho','Xuất trả hàng lỗi cho nhà cung cấp'),('PXK2608180001','YCXK2608180001','K020001','NV000012',NULL,'2026-08-18 14:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng thành phẩm cho khách'),('PXK2608180005','YCXK2608180001','K010001','NV000010',NULL,'2026-08-18 14:00:00',NULL,'Đã xuất kho','Xuất bán ngô hạt vàng tại Kho K01'),('PXK2608200002','YCXK2608200002','K020001','NV000012',NULL,'2026-08-20 15:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng đợt 2'),('PXK2608210003','YCXK2608210003','K010001','NV000010',NULL,'2026-08-21 11:00:00',NULL,'Đã xuất kho','Cấp nguyên liệu sang phân xưởng'),('PXK2608220004','YCXK2608220004','K010001','NV000010',NULL,'2026-08-22 16:30:00',NULL,'Đã xuất kho','Xuất trả hàng lỗi cho nhà cung cấp'),('PXK2609180001','YCXK2609180001','K020001','NV000012',NULL,'2026-09-18 14:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng thành phẩm cho khách'),('PXK2609180005','YCXK2609180001','K010001','NV000010',NULL,'2026-09-18 14:00:00',NULL,'Đã xuất kho','Xuất bán ngô hạt vàng tại Kho K01'),('PXK2609200002','YCXK2609200002','K020001','NV000012',NULL,'2026-09-20 15:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng đợt 2'),('PXK2609210003','YCXK2609210003','K010001','NV000010',NULL,'2026-09-21 11:00:00',NULL,'Đã xuất kho','Cấp nguyên liệu sang phân xưởng'),('PXK2609220004','YCXK2609220004','K010001','NV000010',NULL,'2026-09-22 16:30:00',NULL,'Đã xuất kho','Xuất trả hàng lỗi cho nhà cung cấp'),('PXK2610187001','YCXK2610187001','K020001','NV000012',NULL,'2026-10-18 14:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng thành phẩm cho khách'),('PXK2610187005','YCXK2610187001','K010001','NV000010',NULL,'2026-10-18 14:00:00',NULL,'Đã xuất kho','Xuất bán ngô hạt vàng tại Kho K01'),('PXK2610207002','YCXK2610207002','K020001','NV000012',NULL,'2026-10-20 15:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng đợt 2'),('PXK2610217003','YCXK2610217003','K010001','NV000010',NULL,'2026-10-21 11:00:00',NULL,'Đã xuất kho','Cấp nguyên liệu sang phân xưởng'),('PXK2610227004','YCXK2610227004','K010001','NV000010',NULL,'2026-10-22 16:30:00',NULL,'Đã xuất kho','Xuất trả hàng lỗi cho nhà cung cấp'),('PXK2611060001','YCXK2611060001','K010001','NV000010',NULL,'2026-10-23 13:00:00',NULL,'Đã xuất kho','Lô đã xuất hết 250 kg'),('PXK2611070001','YCXK2611070001','K010001','NV000010',NULL,'2026-10-24 13:00:00',NULL,'Đã xuất kho','FEFO - chọn lô sắp hết hạn'),('PXK2611070002','YCXK2611070002','K020001','NV000012',NULL,'2026-10-24 13:00:00',NULL,'Đã xuất kho','Đã giao 10/40 bao, còn yêu cầu bổ sung'),('PXK2611080001','YCXK2611080009','K040001','NV000016',NULL,'2026-10-25 13:00:00',NULL,'Đã xuất kho','Xuất 50 thùng bằng 32.5 kg'),('PXK2611080002','YCXK2611080007','K010001','NV000010',NULL,'2026-10-25 13:00:00',NULL,'Đã xuất kho','Cấp nguyên liệu cho kế hoạch sản xuất'),('PXK2611090001','YCXK2611090001','K010001','NV000010',NULL,'2026-10-26 13:00:00',NULL,'Đã xuất kho','Trả lại NCC 10 bao, có biên bản trả'),('PXK2611090002','YCXK2611090003','K050001','NV000017',NULL,'2026-10-26 13:00:00',NULL,'Đã xuất kho','Xuất hủy hết lô bán thành phẩm lỗi'),('PXK2611090003','YCXK2611090005','K020001','NV000012',NULL,'2026-10-26 13:00:00',NULL,'Đã xuất kho','Bán 30 bao thức ăn heo'),('PXK2611090004','YCXK2611080001','K020001','NV000012',NULL,NULL,NULL,'Đang bốc hàng','Có dòng bốc xếp nhưng chưa trừ tồn'),('PXK2611090005','YCXK2611080005','K020001','NV000012',NULL,NULL,NULL,'Đã hủy','Hủy trước khi ghi nhận hàng xuất'),('PXK2611100001','YCXK2611100001','K010001','NV000010',NULL,'2026-10-27 09:30:00',NULL,'Đã xuất kho','Xuất bán 2 mặt hàng ngô và cám'),('PXK2611100002','YCXK2611100002','K010001','NV000010',NULL,'2026-10-27 10:45:00',NULL,'Đã xuất kho','Xuất cấp nguyên liệu cho KHSX2611110001'),('PXK2611100003','YCXK2611100003','K010001','NV000010',NULL,'2026-10-27 15:30:00',NULL,'Đã xuất kho','Xuất trả nhà cung cấp theo BBTH'),('PXK2611169901','YCXK2611169901','K060001','NV000023',NULL,NULL,NULL,'Đang bốc hàng','Phiếu mẫu chưa xuất kho, không giảm tồn kho'),('PXK2611188001','YCXK2611188001','K020001','NV000012',NULL,'2026-11-18 14:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng thành phẩm cho khách'),('PXK2611188005','YCXK2611188001','K010001','NV000010',NULL,'2026-11-18 14:00:00',NULL,'Đã xuất kho','Xuất bán ngô hạt vàng tại Kho K01'),('PXK2611208002','YCXK2611208002','K020001','NV000012',NULL,'2026-11-20 15:00:00',NULL,'Đã xuất kho','Xuất kho giao hàng đợt 2'),('PXK2611218003','YCXK2611218003','K010001','NV000010',NULL,'2026-11-21 11:00:00',NULL,'Đã xuất kho','Cấp nguyên liệu sang phân xưởng'),('PXK2611228004','YCXK2611228004','K010001','NV000010',NULL,'2026-11-22 16:30:00',NULL,'Đã xuất kho','Xuất trả hàng lỗi cho nhà cung cấp');
/*!40000 ALTER TABLE `phieuxuatkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieuyeucaunhapkho`
--

DROP TABLE IF EXISTS `phieuyeucaunhapkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieuyeucaunhapkho` (
  `maYeuCauNhap` varchar(14) NOT NULL,
  `nguonNhap` varchar(20) NOT NULL,
  `maPhieuGiao` varchar(12) DEFAULT NULL,
  `maXuong` varchar(9) DEFAULT NULL,
  `maKhoNhan` varchar(7) DEFAULT NULL,
  `maNhanVienLap` varchar(8) NOT NULL,
  `ngayYeuCau` datetime NOT NULL DEFAULT current_timestamp(),
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ xử lý',
  `lyDoNhap` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maYeuCauNhap`),
  KEY `fk_PhieuYeuCauNhapKh_1` (`maPhieuGiao`),
  KEY `fk_PhieuYeuCauNhapKh_2` (`maXuong`),
  KEY `fk_PhieuYeuCauNhapKh_3` (`maNhanVienLap`),
  KEY `idx_PYCNK_trangThai` (`trangThai`,`ngayYeuCau`),
  KEY `idx_PYCNK_khonhan` (`maKhoNhan`,`trangThai`),
  CONSTRAINT `fk_PhieuYeuCauNhapKh_1` FOREIGN KEY (`maPhieuGiao`) REFERENCES `phieugiaoncc` (`maPhieuGiao`),
  CONSTRAINT `fk_PhieuYeuCauNhapKh_2` FOREIGN KEY (`maXuong`) REFERENCES `xuongsanxuat` (`maXuong`),
  CONSTRAINT `fk_PhieuYeuCauNhapKh_3` FOREIGN KEY (`maNhanVienLap`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhieuYeuCauNhapKh_4` FOREIGN KEY (`maKhoNhan`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_1` CHECK (`maYeuCauNhap` regexp '^YCNK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_2` CHECK (`nguonNhap` in ('Nhà cung cấp','Xưởng sản xuất')),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_3` CHECK (`trangThai` in ('Chờ xử lý','Đang nhập kho','Đã hoàn tất','Đã hủy')),
  CONSTRAINT `ck_PhieuYeuCauNhapKh_4` CHECK (`nguonNhap` = 'Nhà cung cấp' and `maPhieuGiao` is not null and `maXuong` is null or `nguonNhap` = 'Xưởng sản xuất' and `maPhieuGiao` is null and `maXuong` is not null)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieuyeucaunhapkho`
--

LOCK TABLES `phieuyeucaunhapkho` WRITE;
/*!40000 ALTER TABLE `phieuyeucaunhapkho` DISABLE KEYS */;
INSERT INTO `phieuyeucaunhapkho` VALUES ('YCNK2607040001','Nhà cung cấp','PG2607040001',NULL,'K010001','NV000006','2026-07-04 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000001'),('YCNK2607070002','Nhà cung cấp','PG2607070002',NULL,'K010001','NV000006','2026-07-07 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000002'),('YCNK2607100003','Nhà cung cấp','PG2607100003',NULL,'K030001','NV000006','2026-07-10 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000003'),('YCNK2607130004','Nhà cung cấp','PG2607130004',NULL,'K030001','NV000006','2026-07-13 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000004'),('YCNK2607160090','Xưởng sản xuất',NULL,'XSX000002','K020001','NV000007','2026-07-16 11:00:00','Đã hoàn tất','Nhập kho thành phẩm hoàn thiện từ XSX000002'),('YCNK2608040001','Nhà cung cấp','PG2608040001',NULL,'K010001','NV000006','2026-08-04 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000003'),('YCNK2608070002','Nhà cung cấp','PG2608070002',NULL,'K010001','NV000006','2026-08-07 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000004'),('YCNK2608100003','Nhà cung cấp','PG2608100003',NULL,'K030001','NV000006','2026-08-10 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000005'),('YCNK2608130004','Nhà cung cấp','PG2608130004',NULL,'K030001','NV000006','2026-08-13 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000006'),('YCNK2608160090','Xưởng sản xuất',NULL,'XSX000003','K020001','NV000007','2026-08-16 11:00:00','Đã hoàn tất','Nhập kho thành phẩm hoàn thiện từ XSX000003'),('YCNK2609040001','Nhà cung cấp','PG2609040001',NULL,'K010001','NV000006','2026-09-04 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000005'),('YCNK2609070002','Nhà cung cấp','PG2609070002',NULL,'K010001','NV000006','2026-09-07 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000006'),('YCNK2609100003','Nhà cung cấp','PG2609100003',NULL,'K030001','NV000006','2026-09-10 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000007'),('YCNK2609130004','Nhà cung cấp','PG2609130004',NULL,'K030001','NV000006','2026-09-13 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000008'),('YCNK2609160090','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000007','2026-09-16 11:00:00','Đã hoàn tất','Nhập kho thành phẩm hoàn thiện từ XSX000001'),('YCNK2610047001','Nhà cung cấp','PG2610047001',NULL,'K010001','NV000006','2026-10-04 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000007'),('YCNK2610050011','Nhà cung cấp','PG2610050010',NULL,'K010001','NV000003','2026-10-05 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610060012','Nhà cung cấp','PG2610060011',NULL,'K010001','NV000003','2026-10-06 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610077002','Nhà cung cấp','PG2610077002',NULL,'K010001','NV000006','2026-10-07 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000008'),('YCNK2610080013','Nhà cung cấp','PG2610080012',NULL,'K010001','NV000003','2026-10-08 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610100014','Nhà cung cấp','PG2610100013',NULL,'K010001','NV000003','2026-10-10 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610107003','Nhà cung cấp','PG2610107003',NULL,'K030001','NV000006','2026-10-10 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000009'),('YCNK2610120015','Nhà cung cấp','PG2610120014',NULL,'K010001','NV000003','2026-10-12 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610137004','Nhà cung cấp','PG2610137004',NULL,'K030001','NV000006','2026-10-13 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000010'),('YCNK2610140022','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000003','2026-10-14 14:00:00','Đã hoàn tất','Đề xuất nhập kho mẻ sản xuất hoàn thành'),('YCNK2610150023','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000003','2026-10-15 14:00:00','Đã hoàn tất','Đề xuất nhập kho mẻ sản xuất hoàn thành'),('YCNK2610160024','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000003','2026-10-16 14:00:00','Đã hoàn tất','Đề xuất nhập kho mẻ sản xuất hoàn thành'),('YCNK2610167090','Xưởng sản xuất',NULL,'XSX000002','K020001','NV000007','2026-10-16 11:00:00','Đã hoàn tất','Nhập kho thành phẩm hoàn thiện từ XSX000002'),('YCNK2610170025','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000003','2026-10-17 14:00:00','Đã hoàn tất','Đề xuất nhập kho mẻ sản xuất hoàn thành'),('YCNK2610180026','Xưởng sản xuất',NULL,'XSX000002','K020001','NV000003','2026-10-18 14:00:00','Đã hoàn tất','Đề xuất nhập kho mẻ sản xuất hoàn thành'),('YCNK2610190027','Xưởng sản xuất',NULL,'XSX000001',NULL,'NV000003','2026-10-19 14:00:00','Đã hoàn tất','Đề xuất nhập kho mẻ sản xuất hoàn thành'),('YCNK2610200016','Nhà cung cấp','PG2610200015',NULL,'K040001','NV000003','2026-10-20 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610210017','Nhà cung cấp','PG2610210016',NULL,'K040001','NV000003','2026-10-21 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610220019','Nhà cung cấp','PG2610220018',NULL,'K030001','NV000003','2026-10-22 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610220020','Nhà cung cấp','PG2610220019',NULL,'K030001','NV000003','2026-10-22 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610230018','Nhà cung cấp','PG2610230017',NULL,'K030001','NV000003','2026-10-23 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610230021','Nhà cung cấp','PG2610230020',NULL,'K030001','NV000003','2026-10-23 14:00:00','Đã hoàn tất','Đề xuất nhập kho sau khi đạt kiểm định chất lượng'),('YCNK2610240001','Nhà cung cấp','PG2610240001',NULL,'K010001','NV000003','2026-10-24 14:00:00','Đã hoàn tất','Yêu cầu nhập lô cận hạn'),('YCNK2610240002','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000003','2026-10-24 14:00:00','Đã hoàn tất','Yêu cầu nhập lô cám heo cận hạn'),('YCNK2611010001','Nhà cung cấp','PG2611010001',NULL,'K010001','NV000006','2026-10-18 15:00:00','Đã hoàn tất','Nhập đủ ngô và khô đậu đạt chuẩn'),('YCNK2611020001','Nhà cung cấp','PG2611020001',NULL,'K010001','NV000006','2026-10-19 15:00:00','Đã hoàn tất','Nhập hàng đạt; loại lô không đạt khỏi kế hoạch'),('YCNK2611020002','Nhà cung cấp','PG2611020002',NULL,'K030001','NV000006','2026-10-19 15:00:00','Đã hoàn tất','Chỉ nhập các lô phụ gia đã đạt'),('YCNK2611030001','Nhà cung cấp','PG2611030001',NULL,'K040001','NV000006','2026-10-20 15:00:00','Đã hoàn tất','Nhập bao bì'),('YCNK2611030002','Nhà cung cấp','PG2611030002',NULL,'K010001','NV000006','2026-10-20 15:00:00','Đã hoàn tất','Nhập nhiều lô cùng mặt hàng, tách hai kho'),('YCNK2611048001','Nhà cung cấp','PG2611048001',NULL,'K010001','NV000006','2026-11-04 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000009'),('YCNK2611050001','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000006','2026-10-22 15:00:00','Đã hoàn tất','Nhập thành phẩm từ xưởng ép viên'),('YCNK2611050002','Xưởng sản xuất',NULL,'XSX000002',NULL,'NV000006','2026-10-22 15:00:00','Đã hoàn tất','Nhập bán thành phẩm và lô sẽ tiêu hủy'),('YCNK2611060001','Xưởng sản xuất',NULL,'XSX000001','K020001','NV000006','2026-10-23 15:00:00','Đang nhập kho','Lô đã đạt QC, đang chờ xếp kệ'),('YCNK2611060002','Nhà cung cấp','PG2611050001',NULL,'K010001','NV000006','2026-10-23 15:00:00','Chờ xử lý','Chờ đủ cân đo và kết luận QC'),('YCNK2611060003','Xưởng sản xuất',NULL,'XSX000003',NULL,'NV000006','2026-10-23 15:00:00','Đã hủy','Xưởng hủy kế hoạch nhập'),('YCNK2611060004','Nhà cung cấp','PG2611040001',NULL,'K010001','NV000007','2026-10-26 09:00:00','Đã hủy','Từ chối yêu cầu do chất lượng lô hàng NCC không đạt chuẩn'),('YCNK2611060005','Xưởng sản xuất',NULL,'XSX000002',NULL,'NV000007','2026-10-26 10:00:00','Chờ xử lý','Yêu cầu nhập kho thành phẩm từ Xưởng 2 chờ thủ kho xác nhận'),('YCNK2611078002','Nhà cung cấp','PG2611078002',NULL,'K010001','NV000006','2026-11-07 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000010'),('YCNK2611108003','Nhà cung cấp','PG2611108003',NULL,'K030001','NV000006','2026-11-10 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000011'),('YCNK2611138004','Nhà cung cấp','PG2611138004',NULL,'K030001','NV000006','2026-11-13 13:00:00','Đã hoàn tất','Nhập kho hàng đạt chuẩn từ NCC000012'),('YCNK2611168090','Xưởng sản xuất',NULL,'XSX000003','K020001','NV000007','2026-11-16 11:00:00','Đã hoàn tất','Nhập kho thành phẩm hoàn thiện từ XSX000003'),('YCNK2611169901','Xưởng sản xuất',NULL,'XSX000001',NULL,'NV000021','2026-11-16 08:00:00','Chờ xử lý','Minh họa yêu cầu tiếp nhận hàng lỗi, chưa nhập tồn');
/*!40000 ALTER TABLE `phieuyeucaunhapkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phieuyeucauxuatkho`
--

DROP TABLE IF EXISTS `phieuyeucauxuatkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phieuyeucauxuatkho` (
  `maYeuCauXuat` varchar(14) NOT NULL,
  `loaiYeuCauXuat` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `maDonHang` varchar(12) DEFAULT NULL,
  `maKeHoach` varchar(14) DEFAULT NULL,
  `maNhanVienLap` varchar(8) NOT NULL,
  `maKho` varchar(7) DEFAULT NULL,
  `maNhanVienDuyet` varchar(8) DEFAULT NULL,
  `ngayYeuCau` datetime NOT NULL DEFAULT current_timestamp(),
  `ngayDuyet` datetime DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chờ duyệt',
  `lyDoXuat` varchar(200) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `lyDoTuChoi` varchar(200) DEFAULT NULL,
  PRIMARY KEY (`maYeuCauXuat`),
  KEY `fk_PhieuYeuCauXuatKh_1` (`maDonHang`),
  KEY `fk_PhieuYeuCauXuatKh_2` (`maKeHoach`),
  KEY `fk_PhieuYeuCauXuatKh_3` (`maNhanVienLap`),
  KEY `fk_PhieuYeuCauXuatKh_4` (`maNhanVienDuyet`),
  KEY `idx_PYCXK_trangThai` (`trangThai`,`ngayYeuCau`),
  KEY `idx_PYCXK_kho_tt` (`maKho`,`trangThai`,`ngayYeuCau`),
  CONSTRAINT `fk_PhieuYeuCauXuatKh_1` FOREIGN KEY (`maDonHang`) REFERENCES `donhang` (`maDonHang`),
  CONSTRAINT `fk_PhieuYeuCauXuatKh_2` FOREIGN KEY (`maKeHoach`) REFERENCES `kehoachsanxuat` (`maKeHoach`),
  CONSTRAINT `fk_PhieuYeuCauXuatKh_3` FOREIGN KEY (`maNhanVienLap`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhieuYeuCauXuatKh_4` FOREIGN KEY (`maNhanVienDuyet`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhieuYeuCauXuatKh_5` FOREIGN KEY (`maKho`) REFERENCES `kho` (`maKho`),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_1` CHECK (`maYeuCauXuat` regexp '^YCXK[0-9]{10}$'),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_2` CHECK (`loaiYeuCauXuat` in ('Xuất bán','Xuất sản xuất','Xuất trả NCC','Xuất hủy')),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_3` CHECK (`trangThai` in ('Chờ duyệt','Đã duyệt','Đã từ chối','Đang giữ chỗ','Đang xuất','Đã xuất kho','Đã hủy')),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_4` CHECK (`loaiYeuCauXuat` = 'Xuất bán' and `maDonHang` is not null and `maKeHoach` is null or `loaiYeuCauXuat` = 'Xuất sản xuất' and `maDonHang` is null and `maKeHoach` is not null or `loaiYeuCauXuat` in ('Xuất trả NCC','Xuất hủy') and `maDonHang` is null and `maKeHoach` is null),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_5` CHECK (`ngayDuyet` is null or `ngayDuyet` >= `ngayYeuCau`),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_6` CHECK (`trangThai` in ('Chờ duyệt','Đã hủy') or `maNhanVienDuyet` is not null and `ngayDuyet` is not null),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_7` CHECK (`loaiYeuCauXuat` not in ('Xuất trả NCC','Xuất hủy') or `lyDoXuat` is not null and char_length(trim(`lyDoXuat`)) > 0),
  CONSTRAINT `ck_PhieuYeuCauXuatKh_8` CHECK (`trangThai` <> 'Đã từ chối' or `lyDoTuChoi` is not null and char_length(trim(`lyDoTuChoi`)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phieuyeucauxuatkho`
--

LOCK TABLES `phieuyeucauxuatkho` WRITE;
/*!40000 ALTER TABLE `phieuyeucauxuatkho` DISABLE KEYS */;
INSERT INTO `phieuyeucauxuatkho` VALUES ('YCXK2607180001','Xuất bán','DH2607180001',NULL,'NV000007',NULL,'NV000003','2026-07-18 09:00:00','2026-07-18 10:00:00','Đã xuất kho','Xuất bán thành phẩm theo đơn hàng',NULL),('YCXK2607200002','Xuất bán','DH2607200002',NULL,'NV000007','K020001','NV000003','2026-07-20 09:00:00','2026-07-20 10:00:00','Đã xuất kho','Xuất bán đợt 2',NULL),('YCXK2607210003','Xuất sản xuất',NULL,'KHSX2607100001','NV000006','K010001','NV000003','2026-07-21 08:30:00','2026-07-21 09:30:00','Đã xuất kho','Cấp phát nguyên liệu cho xưởng sản xuất',NULL),('YCXK2607220004','Xuất trả NCC',NULL,NULL,'NV000006','K010001','NV000003','2026-07-22 14:00:00','2026-07-22 15:00:00','Đã xuất kho','Xuất trả nguyên liệu ẩm mốc cho NCC',NULL),('YCXK2607230005','Xuất bán','DH2607240004',NULL,'NV000007','K020001',NULL,'2026-07-23 16:00:00',NULL,'Chờ duyệt','Chờ phê duyệt xuất bán',NULL),('YCXK2608180001','Xuất bán','DH2608180001',NULL,'NV000007',NULL,'NV000003','2026-08-18 09:00:00','2026-08-18 10:00:00','Đã xuất kho','Xuất bán thành phẩm theo đơn hàng',NULL),('YCXK2608200002','Xuất bán','DH2608200002',NULL,'NV000007','K020001','NV000003','2026-08-20 09:00:00','2026-08-20 10:00:00','Đã xuất kho','Xuất bán đợt 2',NULL),('YCXK2608210003','Xuất sản xuất',NULL,'KHSX2608100001','NV000006','K010001','NV000003','2026-08-21 08:30:00','2026-08-21 09:30:00','Đã xuất kho','Cấp phát nguyên liệu cho xưởng sản xuất',NULL),('YCXK2608220004','Xuất trả NCC',NULL,NULL,'NV000006','K010001','NV000003','2026-08-22 14:00:00','2026-08-22 15:00:00','Đã xuất kho','Xuất trả nguyên liệu ẩm mốc cho NCC',NULL),('YCXK2608230005','Xuất bán','DH2608240004',NULL,'NV000007','K020001',NULL,'2026-08-23 16:00:00',NULL,'Chờ duyệt','Chờ phê duyệt xuất bán',NULL),('YCXK2609180001','Xuất bán','DH2609180001',NULL,'NV000007',NULL,'NV000003','2026-09-18 09:00:00','2026-09-18 10:00:00','Đã xuất kho','Xuất bán thành phẩm theo đơn hàng',NULL),('YCXK2609200002','Xuất bán','DH2609200002',NULL,'NV000007','K020001','NV000003','2026-09-20 09:00:00','2026-09-20 10:00:00','Đã xuất kho','Xuất bán đợt 2',NULL),('YCXK2609210003','Xuất sản xuất',NULL,'KHSX2609100001','NV000006','K010001','NV000003','2026-09-21 08:30:00','2026-09-21 09:30:00','Đã xuất kho','Cấp phát nguyên liệu cho xưởng sản xuất',NULL),('YCXK2609220004','Xuất trả NCC',NULL,NULL,'NV000006','K010001','NV000003','2026-09-22 14:00:00','2026-09-22 15:00:00','Đã xuất kho','Xuất trả nguyên liệu ẩm mốc cho NCC',NULL),('YCXK2609230005','Xuất bán','DH2609240004',NULL,'NV000007','K020001',NULL,'2026-09-23 16:00:00',NULL,'Chờ duyệt','Chờ phê duyệt xuất bán',NULL),('YCXK2610187001','Xuất bán','DH2610187001',NULL,'NV000007',NULL,'NV000003','2026-10-18 09:00:00','2026-10-18 10:00:00','Đã xuất kho','Xuất bán thành phẩm theo đơn hàng',NULL),('YCXK2610207002','Xuất bán','DH2610207002',NULL,'NV000007','K020001','NV000003','2026-10-20 09:00:00','2026-10-20 10:00:00','Đã xuất kho','Xuất bán đợt 2',NULL),('YCXK2610217003','Xuất sản xuất',NULL,'KHSX2610107001','NV000006','K010001','NV000003','2026-10-21 08:30:00','2026-10-21 09:30:00','Đã xuất kho','Cấp phát nguyên liệu cho xưởng sản xuất',NULL),('YCXK2610227004','Xuất trả NCC',NULL,NULL,'NV000006','K010001','NV000003','2026-10-22 14:00:00','2026-10-22 15:00:00','Đã xuất kho','Xuất trả nguyên liệu ẩm mốc cho NCC',NULL),('YCXK2610237005','Xuất bán','DH2610247004',NULL,'NV000007','K020001',NULL,'2026-10-23 16:00:00',NULL,'Chờ duyệt','Chờ phê duyệt xuất bán',NULL),('YCXK2611060001','Xuất bán','DH2611060001',NULL,'NV000007','K010001','NV000003','2026-10-23 08:00:00','2026-10-23 09:00:00','Đã xuất kho','Luồng kiểm thử allConsumed',NULL),('YCXK2611070001','Xuất bán','DH2611070001',NULL,'NV000007','K010001','NV000003','2026-10-24 08:00:00','2026-10-24 09:00:00','Đã xuất kho','Luồng kiểm thử fefo',NULL),('YCXK2611070002','Xuất bán','DH2611070002',NULL,'NV000007','K020001','NV000003','2026-10-24 08:00:00','2026-10-24 09:00:00','Đã xuất kho','Luồng kiểm thử partialSale',NULL),('YCXK2611080001','Xuất bán','DH2611070002',NULL,'NV000007','K020001','NV000003','2026-10-25 08:00:00','2026-10-25 09:00:00','Đang xuất','Luồng kiểm thử loading',NULL),('YCXK2611080002','Xuất bán','DH2611070003',NULL,'NV000007','K020001','NV000003','2026-10-25 08:00:00','2026-10-25 09:00:00','Đang xuất','Luồng kiểm thử reservedChicken',NULL),('YCXK2611080003','Xuất bán','DH2611080003',NULL,'NV000007',NULL,NULL,'2026-10-25 08:00:00',NULL,'Chờ duyệt','Luồng kiểm thử waitingApproval',NULL),('YCXK2611080004','Xuất bán','DH2611080004',NULL,'NV000007',NULL,'NV000003','2026-10-25 08:00:00','2026-10-25 09:00:00','Đã từ chối','Xuất bán theo đơn hàng','Hàng chờ bổ sung hồ sơ khách'),('YCXK2611080005','Xuất bán','DH2611070004',NULL,'NV000007','K020001',NULL,'2026-10-25 08:00:00',NULL,'Đã hủy','Luồng kiểm thử canceledOut',NULL),('YCXK2611080006','Xuất bán','DH2611080001',NULL,'NV000007','K010001','NV000003','2026-10-25 08:00:00','2026-10-25 09:00:00','Đang xuất','Luồng kiểm thử reservedRaw',NULL),('YCXK2611080007','Xuất sản xuất',NULL,'KHSX2611070001','NV000007','K010001','NV000003','2026-10-25 08:00:00','2026-10-25 09:00:00','Đã xuất kho','Luồng kiểm thử productionOut',NULL),('YCXK2611080008','Xuất sản xuất',NULL,'KHSX2611080001','NV000007',NULL,'NV000003','2026-10-25 08:00:00','2026-10-25 09:00:00','Đã xuất kho','Luồng kiểm thử productionApproved',NULL),('YCXK2611080009','Xuất bán','DH2611070005',NULL,'NV000007','K040001','NV000003','2026-10-25 08:00:00','2026-10-25 09:00:00','Đã xuất kho','Luồng kiểm thử cartonSale',NULL),('YCXK2611090001','Xuất trả NCC',NULL,NULL,'NV000007','K010001','NV000003','2026-10-26 08:00:00','2026-10-26 09:00:00','Đã xuất kho','Trả 10 bao khô đậu có sai quy cách',NULL),('YCXK2611090002','Xuất trả NCC',NULL,NULL,'NV000007',NULL,NULL,'2026-10-26 08:00:00',NULL,'Chờ duyệt','Đề xuất trả nhà cung cấp, chờ ký',NULL),('YCXK2611090003','Xuất hủy',NULL,NULL,'NV000007','K050001','NV000003','2026-10-26 08:00:00','2026-10-26 09:00:00','Đã xuất kho','Tiêu hủy bán thành phẩm không thể phục hồi',NULL),('YCXK2611090004','Xuất hủy',NULL,NULL,'NV000007',NULL,'NV000003','2026-10-26 08:00:00','2026-10-26 09:00:00','Đã từ chối','Tiêu hủy bán thành phẩm không đạt chất lượng','Hồ sơ tiêu hủy chưa được phê duyệt'),('YCXK2611090005','Xuất bán','DH2611080002',NULL,'NV000007','K020001','NV000003','2026-10-26 08:00:00','2026-10-26 09:00:00','Đã xuất kho','Luồng kiểm thử pigSale',NULL),('YCXK2611090006','Xuất bán','DH2611090001',NULL,'NV000007',NULL,'NV000003','2026-10-26 08:00:00','2026-10-26 09:00:00','Đã xuất kho','Luồng kiểm thử extraApproved',NULL),('YCXK2611100001','Xuất bán','DH2611080001',NULL,'NV000007','K010001','NV000003','2026-10-27 08:00:00','2026-10-27 08:30:00','Đã xuất kho','Xuất bán nhiều mặt hàng theo đơn hàng',NULL),('YCXK2611100002','Xuất sản xuất',NULL,'KHSX2611110001','NV000007','K010001','NV000003','2026-10-27 10:00:00','2026-10-27 10:15:00','Đã xuất kho','Cấp ngô hạt đợt 1 cho xưởng ép viên KHSX2611110001',NULL),('YCXK2611100003','Xuất trả NCC',NULL,NULL,'NV000007','K010001','NV000003','2026-10-27 14:00:00','2026-10-27 14:30:00','Đã xuất kho','Xuất trả nhà cung cấp hàng lỗi bao bì theo biên bản trả hàng',NULL),('YCXK2611100004','Xuất sản xuất',NULL,'KHSX2611120001','NV000007',NULL,NULL,'2026-10-27 16:00:00',NULL,'Chờ duyệt','Đề nghị cấp nguyên liệu đợt đầu cho KHSX2611120001',NULL),('YCXK2611169901','Xuất hủy',NULL,NULL,'NV000022','K060001','NV000003','2026-11-16 08:30:00','2026-11-16 09:00:00','Đã duyệt','Yêu cầu minh họa xuất hủy hàng lỗi',NULL),('YCXK2611188001','Xuất bán','DH2611188001',NULL,'NV000007',NULL,'NV000003','2026-11-18 09:00:00','2026-11-18 10:00:00','Đã xuất kho','Xuất bán thành phẩm theo đơn hàng',NULL),('YCXK2611208002','Xuất bán','DH2611208002',NULL,'NV000007','K020001','NV000003','2026-11-20 09:00:00','2026-11-20 10:00:00','Đã xuất kho','Xuất bán đợt 2',NULL),('YCXK2611218003','Xuất sản xuất',NULL,'KHSX2611108001','NV000006','K010001','NV000003','2026-11-21 08:30:00','2026-11-21 09:30:00','Đã xuất kho','Cấp phát nguyên liệu cho xưởng sản xuất',NULL),('YCXK2611228004','Xuất trả NCC',NULL,NULL,'NV000006','K010001','NV000003','2026-11-22 14:00:00','2026-11-22 15:00:00','Đã xuất kho','Xuất trả nguyên liệu ẩm mốc cho NCC',NULL),('YCXK2611238005','Xuất bán','DH2611248004',NULL,'NV000007','K020001',NULL,'2026-11-23 16:00:00',NULL,'Chờ duyệt','Chờ phê duyệt xuất bán',NULL);
/*!40000 ALTER TABLE `phieuyeucauxuatkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `phuonganxuly`
--

DROP TABLE IF EXISTS `phuonganxuly`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `phuonganxuly` (
  `maPhuongAn` varchar(14) NOT NULL,
  `maChenhLech` varchar(16) DEFAULT NULL,
  `maHangBatThuong` varchar(13) DEFAULT NULL,
  `bienPhapXuLy` varchar(23) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `moTa` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `maNhanVienDeXuat` varchar(8) NOT NULL,
  `maNhanVienPheDuyet` varchar(8) DEFAULT NULL,
  `ngayDeXuat` datetime NOT NULL DEFAULT current_timestamp(),
  `ngayPheDuyet` datetime DEFAULT NULL,
  `trangThai` varchar(20) NOT NULL DEFAULT 'Chờ xử lý',
  `yKienPheDuyet` varchar(255) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maPhuongAn`),
  KEY `fk_PhuongAnXuLy_1` (`maChenhLech`),
  KEY `fk_PhuongAnXuLy_2` (`maHangBatThuong`),
  KEY `fk_PhuongAnXuLy_3` (`maNhanVienDeXuat`),
  KEY `fk_PhuongAnXuLy_4` (`maNhanVienPheDuyet`),
  KEY `idx_PAXL_trangThai` (`trangThai`,`ngayDeXuat`),
  CONSTRAINT `fk_PhuongAnXuLy_1` FOREIGN KEY (`maChenhLech`) REFERENCES `chenhlechkiemke` (`maChenhLech`),
  CONSTRAINT `fk_PhuongAnXuLy_2` FOREIGN KEY (`maHangBatThuong`) REFERENCES `hangbatthuong` (`maHangBatThuong`),
  CONSTRAINT `fk_PhuongAnXuLy_3` FOREIGN KEY (`maNhanVienDeXuat`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `fk_PhuongAnXuLy_4` FOREIGN KEY (`maNhanVienPheDuyet`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_PhuongAnXuLy_1` CHECK (`maPhuongAn` regexp '^PAXL[0-9]{10}$'),
  CONSTRAINT `ck_PhuongAnXuLy_4` CHECK (`maChenhLech` is not null and `maHangBatThuong` is null or `maChenhLech` is null and `maHangBatThuong` is not null),
  CONSTRAINT `ck_PhuongAnXuLy_5` CHECK (`ngayPheDuyet` is null or `ngayPheDuyet` >= `ngayDeXuat`),
  CONSTRAINT `ck_PhuongAnXuLy_2` CHECK (`bienPhapXuLy` in ('Điều chỉnh sổ sách tăng','Điều chỉnh sổ sách giảm','Ghi nhận hao hụt','Xuất trả nhà cung cấp','Tiêu hủy','Hạ cấp chất lượng','DieuChinhSoSachTang','DieuChinhSoSachGiam','GhiNhanHaoHut','XuatTraNhaCungCap','TieuHuy','HaCapChatLuong')),
  CONSTRAINT `ck_PhuongAnXuLy_3` CHECK (`trangThai` in ('Chờ phê duyệt','Đã phê duyệt','Đã từ chối','Đã thi hành','Đã hủy','Chờ xử lý','Đang xử lý','Hoàn tất','Từ chối')),
  CONSTRAINT `ck_PhuongAnXuLy_6` CHECK (`trangThai` in ('Chờ phê duyệt','Chờ xử lý') and `maNhanVienPheDuyet` is null and `ngayPheDuyet` is null or `trangThai` in ('Đã phê duyệt','Đã thi hành','Đã từ chối','Đã hủy','Đang xử lý','Hoàn tất','Từ chối') and `maNhanVienPheDuyet` is not null and `ngayPheDuyet` is not null),
  CONSTRAINT `ck_PhuongAnXuLy_7` CHECK (`trangThai` not in ('Đã từ chối','Từ chối') or `yKienPheDuyet` is not null and char_length(trim(`yKienPheDuyet`)) > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `phuonganxuly`
--

LOCK TABLES `phuonganxuly` WRITE;
/*!40000 ALTER TABLE `phuonganxuly` DISABLE KEYS */;
INSERT INTO `phuonganxuly` VALUES ('PAXL2607250001','CLKK260725000001',NULL,'Điều chỉnh sổ sách giảm',NULL,'NV000003','NV000002','2026-07-25 13:00:00','2026-07-25 14:00:00','Đã thi hành','Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),('PAXL2607250002','CLKK260725000002',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-07-25 13:30:00','2026-07-25 14:30:00','Đã thi hành','Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),('PAXL2607260003',NULL,'HBT2607260001','Xuất trả nhà cung cấp',NULL,'NV000003','NV000002','2026-07-26 14:00:00','2026-07-26 15:00:00','Đã thi hành','Đồng ý xuất trả nhà cung cấp thu hồi'),('PAXL2608250001','CLKK260825000001',NULL,'Điều chỉnh sổ sách giảm',NULL,'NV000003','NV000002','2026-08-25 13:00:00','2026-08-25 14:00:00','Đã thi hành','Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),('PAXL2608250002','CLKK260825000002',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-08-25 13:30:00','2026-08-25 14:30:00','Đã thi hành','Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),('PAXL2608260003',NULL,'HBT2608260001','Xuất trả nhà cung cấp',NULL,'NV000003','NV000002','2026-08-26 14:00:00','2026-08-26 15:00:00','Đã thi hành','Đồng ý xuất trả nhà cung cấp thu hồi'),('PAXL2609250001','CLKK260925000001',NULL,'Điều chỉnh sổ sách giảm',NULL,'NV000003','NV000002','2026-09-25 13:00:00','2026-09-25 14:00:00','Đã thi hành','Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),('PAXL2609250002','CLKK260925000002',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-09-25 13:30:00','2026-09-25 14:30:00','Đã thi hành','Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),('PAXL2609260003',NULL,'HBT2609260001','Xuất trả nhà cung cấp',NULL,'NV000003','NV000002','2026-09-26 14:00:00','2026-09-26 15:00:00','Đã thi hành','Đồng ý xuất trả nhà cung cấp thu hồi'),('PAXL2609260004',NULL,'HBT2609260002','Tiêu hủy',NULL,'NV000003','NV000002','2026-09-26 15:30:00','2026-09-26 16:30:00','Đã thi hành','Tiêu hủy theo quy trình an toàn sinh học'),('PAXL2610257001','CLKK261025007001',NULL,'Điều chỉnh sổ sách giảm',NULL,'NV000003','NV000002','2026-10-25 13:00:00','2026-10-25 14:00:00','Đã thi hành','Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),('PAXL2610257002','CLKK261025007002',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-10-25 13:30:00','2026-10-25 14:30:00','Đã thi hành','Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),('PAXL2610267003',NULL,'HBT2610267001','Xuất trả nhà cung cấp',NULL,'NV000003','NV000002','2026-10-26 14:00:00','2026-10-26 15:00:00','Đã thi hành','Đồng ý xuất trả nhà cung cấp thu hồi'),('PAXL2610267004',NULL,'HBT2610267002','Tiêu hủy',NULL,'NV000003','NV000002','2026-10-26 15:30:00','2026-10-26 16:30:00','Đã thi hành','Tiêu hủy theo quy trình an toàn sinh học'),('PAXL2611090001','CLKK261109000001',NULL,'Điều chỉnh sổ sách giảm',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã thi hành','Duyệt điều chỉnh giảm 20 kg'),('PAXL2611090002','CLKK261109000002',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã thi hành','Duyệt điều chỉnh tăng 10 kg'),('PAXL2611090003','CLKK261109000004',NULL,'Ghi nhận hao hụt',NULL,'NV000003',NULL,'2026-10-26 16:30:00',NULL,'Chờ phê duyệt',NULL),('PAXL2611090004','CLKK261109000005',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã từ chối','Không đủ bằng chứng điều chỉnh tăng'),('PAXL2611090005',NULL,'HBT2611090003','Hạ cấp chất lượng',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã phê duyệt','Ý kiến duyệt phương án reclassify'),('PAXL2611090006',NULL,'HBT2611090001','Tiêu hủy',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã thi hành','Xuất hủy đã được xác nhận và ghi sổ'),('PAXL2611090007',NULL,'HBT2611090002','Xuất trả nhà cung cấp',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã thi hành','Trả 10 bao cho NCC, có chứng từ xuất'),('PAXL2611090008',NULL,'HBT2611080001','Xuất trả nhà cung cấp',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã phê duyệt','Đang chờ NCC nhận hàng'),('PAXL2611090009',NULL,'HBT2611080007','Hạ cấp chất lượng',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã từ chối','Cần xác minh lại nhãn'),('PAXL2611090010',NULL,'HBT2611080002','Tiêu hủy',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã phê duyệt','Đã duyệt nhưng chưa có phiếu xuất hủy'),('PAXL2611090011',NULL,'HBT2611080004','Ghi nhận hao hụt',NULL,'NV000003',NULL,'2026-10-26 16:30:00',NULL,'Chờ phê duyệt',NULL),('PAXL2611090012',NULL,'HBT2611080001','Hạ cấp chất lượng',NULL,'NV000003',NULL,'2026-10-26 16:30:00',NULL,'Chờ phê duyệt',NULL),('PAXL2611090013','CLKK261109000009',NULL,'Ghi nhận hao hụt',NULL,'NV000003','NV000002','2026-10-26 16:30:00','2026-10-26 17:00:00','Đã phê duyệt','Cần xác nhận trước khi điều chỉnh tồn'),('PAXL2611100001',NULL,'HBT2611100001','Tiêu hủy',NULL,'NV000003','NV000002','2026-10-27 14:00:00','2026-10-27 14:30:00','Đã phê duyệt','Đã duyệt phương án tiêu hủy, chờ quyết định hội đồng'),('PAXL2611100002',NULL,'HBT2611100002','Tiêu hủy',NULL,'NV000003','NV000002','2026-10-27 14:00:00','2026-10-27 14:30:00','Đã từ chối','Chưa kiểm kê đối chiếu trước khi tiêu hủy'),('PAXL2611100003',NULL,'HBT2611100003','Xuất trả nhà cung cấp',NULL,'NV000003',NULL,'2026-10-27 14:00:00',NULL,'Chờ phê duyệt',NULL),('PAXL2611100004','CLKK261111000001',NULL,'Điều chỉnh sổ sách giảm',NULL,'NV000003','NV000002','2026-10-27 17:30:00','2026-10-27 18:00:00','Đã thi hành','Đã duyệt điều chỉnh giảm sổ sách theo kết quả kiểm kê'),('PAXL2611100005','CLKK261111000002',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-10-27 17:30:00','2026-10-27 18:00:00','Đã thi hành','Đã duyệt điều chỉnh tăng sổ sách theo kết quả kiểm kê'),('PAXL2611258001','CLKK261125008001',NULL,'Điều chỉnh sổ sách giảm',NULL,'NV000003','NV000002','2026-11-25 13:00:00','2026-11-25 14:00:00','Đã thi hành','Duyệt điều chỉnh giảm theo tỷ lệ hao hụt định mức'),('PAXL2611258002','CLKK261125008002',NULL,'Điều chỉnh sổ sách tăng',NULL,'NV000003','NV000002','2026-11-25 13:30:00','2026-11-25 14:30:00','Đã thi hành','Duyệt điều chỉnh tăng khớp thẻ kho thực tế'),('PAXL2611268003',NULL,'HBT2611268001','Xuất trả nhà cung cấp',NULL,'NV000003','NV000002','2026-11-26 14:00:00','2026-11-26 15:00:00','Đã thi hành','Đồng ý xuất trả nhà cung cấp thu hồi'),('PAXL2611268004',NULL,'HBT2611268002','Tiêu hủy',NULL,'NV000003','NV000002','2026-11-26 15:30:00','2026-11-26 16:30:00','Đã thi hành','Tiêu hủy theo quy trình an toàn sinh học');
/*!40000 ALTER TABLE `phuonganxuly` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `snapshottonkhokiemke`
--

DROP TABLE IF EXISTS `snapshottonkhokiemke`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `snapshottonkhokiemke` (
  `maSnapshot` bigint(20) NOT NULL AUTO_INCREMENT,
  `maBienBanKiemKe` varchar(14) NOT NULL,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `soLuongTon` double NOT NULL,
  `soLuongDaGiu` double NOT NULL DEFAULT 0,
  PRIMARY KEY (`maSnapshot`),
  UNIQUE KEY `uq_SnapshotTonKhoKiemKe_1` (`maBienBanKiemKe`,`maLoHang`,`maViTri`),
  KEY `fk_SnapshotTonKhoKiemKe_2` (`maLoHang`),
  KEY `fk_SnapshotTonKhoKiemKe_3` (`maViTri`),
  CONSTRAINT `fk_SnapshotTonKhoKiemKe_1` FOREIGN KEY (`maBienBanKiemKe`) REFERENCES `bienbankiemke` (`maBienBanKiemKe`),
  CONSTRAINT `fk_SnapshotTonKhoKiemKe_2` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_SnapshotTonKhoKiemKe_3` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `ck_SnapshotTonKhoKiemKe_1` CHECK (`soLuongTon` >= 0),
  CONSTRAINT `ck_SnapshotTonKhoKiemKe_2` CHECK (`soLuongDaGiu` >= 0 and `soLuongDaGiu` <= `soLuongTon`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `snapshottonkhokiemke`
--

LOCK TABLES `snapshottonkhokiemke` WRITE;
/*!40000 ALTER TABLE `snapshottonkhokiemke` DISABLE KEYS */;
/*!40000 ALTER TABLE `snapshottonkhokiemke` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `taikhoan`
--

DROP TABLE IF EXISTS `taikhoan`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `taikhoan` (
  `maTaiKhoan` varchar(8) NOT NULL,
  `tenDangNhap` varchar(50) NOT NULL,
  `matKhau` varchar(255) NOT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang hoạt động',
  `ngayTao` datetime NOT NULL DEFAULT current_timestamp(),
  `lanDangNhapCuoi` datetime DEFAULT NULL,
  `maNhanVien` varchar(8) NOT NULL,
  PRIMARY KEY (`maTaiKhoan`),
  UNIQUE KEY `uq_TaiKhoan_1` (`tenDangNhap`),
  UNIQUE KEY `uq_TaiKhoan_2` (`maNhanVien`),
  CONSTRAINT `fk_TaiKhoan_1` FOREIGN KEY (`maNhanVien`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_TaiKhoan_1` CHECK (`maTaiKhoan` regexp '^TK[0-9]{6}$'),
  CONSTRAINT `ck_TaiKhoan_2` CHECK (char_length(trim(`tenDangNhap`)) > 0),
  CONSTRAINT `ck_TaiKhoan_3` CHECK (`trangThai` in ('Chờ kích hoạt','Đang hoạt động','Đã khóa'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `taikhoan`
--

LOCK TABLES `taikhoan` WRITE;
/*!40000 ALTER TABLE `taikhoan` DISABLE KEYS */;
INSERT INTO `taikhoan` VALUES ('TK000001','admin','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-12-01 00:31:47','NV000001'),('TK000002','giamdoc','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-11-21 22:19:48','NV000002'),('TK000003','qlvanhanh','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-11-30 23:57:27','NV000003'),('TK000004','qlkho01','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-12-01 00:32:34','NV000004'),('TK000005','qlkho02','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:00:00','NV000005'),('TK000006','qlkho03','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-11-23 22:33:22','NV000006'),('TK000007','qlkho04','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:20:00','NV000007'),('TK000008','qlkho05','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:30:00','NV000008'),('TK000009','kho01_nv01','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-12-01 00:31:06','NV000009'),('TK000010','kho01_nv02','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 07:35:00','NV000010'),('TK000011','kho02_nv01','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 07:40:00','NV000011'),('TK000012','kho02_nv02','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 07:45:00','NV000012'),('TK000013','kho03_nv01','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 07:50:00','NV000013'),('TK000014','kho03_nv02','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 07:55:00','NV000014'),('TK000015','kho04_nv01','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:00:00','NV000015'),('TK000016','kho04_nv02','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:05:00','NV000016'),('TK000017','kho05_nv01','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:10:00','NV000017'),('TK000018','qc01','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-11-21 22:21:13','NV000018'),('TK000019','qc02','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:20:00','NV000019'),('TK000020','qc03','$2y$10$rAJQxbIlVUP.hPRgpbIdTOCXDi50qsXB9FD4kjH1BVDNlgh0J61JO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:25:00','NV000020'),('TK000021','qlkho06','$2y$12$gwuQDCe98cHrZimAxCgF4.XvW8EfFdopcMFEqNeBLaBFeObGMf9h6','Đang hoạt động','2026-11-17 15:37:51','2026-11-21 22:22:20','NV000021'),('TK000022','kho06_nv01','$2y$12$7SIV2bxE0OWDFhCEU4G0oeFDg51f1/qcQ7nfiLXv/kw3g22vvHKiO','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:22:00','NV000022'),('TK000023','kho06_nv02','$2y$12$NPzg.HweFeO5kp.06Oqk8uf04yqBA5hljS02OeP3lEKGotKhi28Fi','Đang hoạt động','2026-11-17 15:37:51','2026-10-27 08:40:00','NV000023');
/*!40000 ALTER TABLE `taikhoan` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `thongbao`
--

DROP TABLE IF EXISTS `thongbao`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `thongbao` (
  `maThongBao` bigint(20) NOT NULL AUTO_INCREMENT,
  `maNhanVien` varchar(8) NOT NULL COMMENT 'Người nhận',
  `tieuDe` varchar(150) NOT NULL,
  `noiDung` varchar(500) DEFAULT NULL,
  `duongDan` varchar(255) DEFAULT NULL COMMENT 'Route đích (xem routes/web.php), có thể kèm tham số',
  `loai` varchar(20) NOT NULL DEFAULT 'info',
  `daDoc` tinyint(1) NOT NULL DEFAULT 0,
  `thoiDiemTao` datetime NOT NULL DEFAULT current_timestamp(),
  `thoiDiemDoc` datetime DEFAULT NULL,
  PRIMARY KEY (`maThongBao`),
  KEY `idx_ThongBao_nguoiNhan` (`maNhanVien`,`daDoc`,`thoiDiemTao`),
  CONSTRAINT `fk_ThongBao_1` FOREIGN KEY (`maNhanVien`) REFERENCES `nhanvien` (`maNhanVien`),
  CONSTRAINT `ck_ThongBao_1` CHECK (`loai` in ('info','success','warning','danger'))
) ENGINE=InnoDB AUTO_INCREMENT=26 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `thongbao`
--

LOCK TABLES `thongbao` WRITE;
/*!40000 ALTER TABLE `thongbao` DISABLE KEYS */;
INSERT INTO `thongbao` VALUES (1,'NV000001','Chào mừng đến với FeedWare','Bạn đang dùng tài khoản ADMIN.','dashboard','success',1,'2026-11-17 15:36:16','2026-11-17 15:39:29'),(2,'NV000002','Báo cáo tồn kho đã sẵn sàng','Xem báo cáo tồn kho mới nhất.','bao-cao','info',1,'2026-11-17 14:38:16','2026-11-17 15:40:57'),(3,'NV000004','Có lô hàng chờ xác nhận kết quả kiểm tra','Lô hàng đã có kết quả kiểm tra chất lượng.','chat-luong/confirm-result','warning',1,'2026-11-17 15:33:16','2026-11-17 15:40:33'),(4,'NV000004','Yêu cầu xuất kho chờ phê duyệt','Có yêu cầu xuất kho mới cần bạn duyệt.','xuat-kho/yeu-cau/approve','info',1,'2026-11-17 14:58:16','2026-11-17 15:40:30'),(5,'NV000009','Có phiếu giao hàng chờ tiếp nhận','Nhà cung cấp đã gửi phiếu giao hàng mới.','tiep-nhan','info',0,'2026-11-17 15:28:16',NULL),(6,'NV000009','Yêu cầu xuất kho đã được duyệt','Bạn có thể lập phiếu xuất kho.','xuat-kho/phieu-xuat','success',1,'2026-11-16 15:38:16','2026-11-16 19:38:16'),(7,'NV000018','Có lô hàng cần kiểm tra chất lượng','Vui lòng ghi nhận kết quả kiểm tra.','chat-luong','warning',0,'2026-11-17 15:23:16',NULL),(8,'NV000003','Phiếu điều chuyển đã hoàn tất','Phiếu PDC2611070002 đã hoàn tất: 300,00 kg từ Kệ 03 - Tầng 01 - Ô 01 đến Sàn - Ô 01.','dieu-chuyen/detail?id=PDC2611070002','success',0,'2026-11-23 22:30:37',NULL),(13,'NV000004','Phiếu điều chuyển chờ duyệt','Nhân viên Nguyễn Văn Nam lập phiếu PDC2611248003 điều chuyển 272,00 kg lô LO2611020003 từ Sàn - Ô 01 đến Kệ 03 - Tầng 01 - Ô 01.','dieu-chuyen/detail?id=PDC2611248003','warning',1,'2026-11-24 00:40:12','2026-11-24 00:43:22'),(14,'NV000009','Cập nhật phiếu điều chuyển PDC2611248003','Phiếu điều chuyển đã được phê duyệt.','dieu-chuyen/detail?id=PDC2611248003','success',0,'2026-11-24 00:44:35',NULL),(15,'NV000009','Phiếu điều chuyển đã chuyển một phần','Phiếu PDC2611248003 đã chuyển 27,00 kg, còn 245,00 kg cần điều chuyển.','dieu-chuyen/detail?id=PDC2611248003','info',0,'2026-11-24 00:45:09',NULL),(16,'NV000004','Phiếu điều chuyển đã chuyển một phần','Phiếu PDC2611248003 đã chuyển 27,00 kg, còn 245,00 kg cần điều chuyển.','dieu-chuyen/detail?id=PDC2611248003','info',0,'2026-11-24 00:45:09',NULL),(17,'NV000009','Phiếu điều chuyển đã hoàn tất','Phiếu PDC2611248003 đã hoàn tất: 272,00 kg từ Sàn - Ô 01 đến Kệ 03 - Tầng 01 - Ô 01.','dieu-chuyen/detail?id=PDC2611248003','success',1,'2026-11-24 00:45:27','2026-11-24 15:30:01'),(18,'NV000004','Phiếu điều chuyển đã hoàn tất','Phiếu PDC2611248003 đã hoàn tất: 272,00 kg từ Sàn - Ô 01 đến Kệ 03 - Tầng 01 - Ô 01.','dieu-chuyen/detail?id=PDC2611248003','success',0,'2026-11-24 00:45:27',NULL),(19,'NV000004','Phiếu điều chuyển chờ duyệt','Nhân viên Nguyễn Văn Nam lập phiếu PDC2611248004 điều chuyển 500,00 kg lô LO2610240001 từ Kệ 01 - Tầng 01 - Ô 01 đến Sàn - Ô 03.','dieu-chuyen/detail?id=PDC2611248004','warning',0,'2026-11-24 01:38:24',NULL),(20,'NV000004','Phiếu điều chuyển chờ duyệt','Nhân viên Nguyễn Văn Nam lập phiếu PDC2611248005 điều chuyển 8.585,00 kg lô LO2608040001 từ Kệ 01 - Tầng 01 - Ô 01 đến Sàn - Ô 02.','dieu-chuyen/detail?id=PDC2611248005','warning',1,'2026-11-24 15:29:56','2026-11-24 15:30:22'),(21,'NV000009','Cập nhật phiếu điều chuyển PDC2611248005','Phiếu điều chuyển đã được phê duyệt.','dieu-chuyen/detail?id=PDC2611248005','success',1,'2026-11-24 15:30:29','2026-11-24 15:30:47'),(22,'NV000009','Phiếu điều chuyển đã chuyển một phần','Phiếu PDC2611248005 đã chuyển 858,00 kg, còn 7.727,00 kg cần điều chuyển.','dieu-chuyen/detail?id=PDC2611248005','info',0,'2026-11-24 15:30:55',NULL),(23,'NV000004','Phiếu điều chuyển đã chuyển một phần','Phiếu PDC2611248005 đã chuyển 858,00 kg, còn 7.727,00 kg cần điều chuyển.','dieu-chuyen/detail?id=PDC2611248005','info',0,'2026-11-24 15:30:55',NULL),(24,'NV000009','Phiếu điều chuyển đã hoàn tất','Phiếu PDC2611248005 đã hoàn tất: 8.585,00 kg từ Kệ 01 - Tầng 01 - Ô 01 đến Sàn - Ô 02.','dieu-chuyen/detail?id=PDC2611248005','success',1,'2026-11-24 15:31:11','2026-11-24 15:31:33'),(25,'NV000004','Phiếu điều chuyển đã hoàn tất','Phiếu PDC2611248005 đã hoàn tất: 8.585,00 kg từ Kệ 01 - Tầng 01 - Ô 01 đến Sàn - Ô 02.','dieu-chuyen/detail?id=PDC2611248005','success',0,'2026-11-24 15:31:11',NULL);
/*!40000 ALTER TABLE `thongbao` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tieuchikiemtra`
--

DROP TABLE IF EXISTS `tieuchikiemtra`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tieuchikiemtra` (
  `maTieuChi` varchar(8) NOT NULL,
  `tenTieuChi` varchar(100) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `loaiHangHoa` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Chung',
  `donViDo` varchar(20) NOT NULL,
  `giaTriToiThieu` double DEFAULT NULL,
  `giaTriToiDa` double DEFAULT NULL,
  `phuongPhapKiemTra` varchar(120) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  PRIMARY KEY (`maTieuChi`),
  CONSTRAINT `ck_TieuChiKiemTra_1` CHECK (`maTieuChi` regexp '^TC[0-9]{6}$'),
  CONSTRAINT `ck_TieuChiKiemTra_2` CHECK (char_length(trim(`tenTieuChi`)) > 0),
  CONSTRAINT `ck_TieuChiKiemTra_4` CHECK (char_length(trim(`donViDo`)) > 0),
  CONSTRAINT `ck_TieuChiKiemTra_5` CHECK (`giaTriToiThieu` is null or `giaTriToiDa` is null or `giaTriToiThieu` <= `giaTriToiDa`),
  CONSTRAINT `ck_TieuChiKiemTra_3` CHECK (`loaiHangHoa` in ('Nguyên liệu','Thành phẩm','Phụ gia','Bao bì','Bán thành phẩm','Chung'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tieuchikiemtra`
--

LOCK TABLES `tieuchikiemtra` WRITE;
/*!40000 ALTER TABLE `tieuchikiemtra` DISABLE KEYS */;
INSERT INTO `tieuchikiemtra` VALUES ('TC000001','Độ ẩm nguyên liệu','Nguyên liệu','%',0,14,'Sấy kiểm tra'),('TC000002','Protein thô','Nguyên liệu','%',18,NULL,'Phân tích nhanh'),('TC000003','Độc tố aflatoxin','Chung','ppb',NULL,20,'Sắc ký'),('TC000004','Cảm quan màu sắc','Chung','dinh_tinh',NULL,NULL,'Quan sát'),('TC000005','Mùi lạ hoặc mốc','Chung','dinh_tinh',NULL,NULL,'Đánh giá cảm quan'),('TC000006','Độ đồng đều phối trộn','Thành phẩm','%',90,100,'Lấy mẫu nhiều điểm'),('TC000007','Tạp chất phụ gia','Phụ gia','ppm',NULL,5,'Phân tích'),('TC000008','Hoạt tính men','Phụ gia','CFU/g',1000000,NULL,'Nuôi cấy'),('TC000009','Độ nguyên vẹn bao bì','Chung','dinh_tinh',NULL,NULL,'Quan sát bao bì'),('TC000010','Độ mịn phối trộn','Thành phẩm','%',75,95,'Phân tích cỡ hạt'),('TC900101','Kích thước và in ấn đúng mẫu','Bao bì','Định tính',NULL,NULL,'Đối chiếu mẫu duyệt'),('TC900102','Độ bền đường may/ghép mí','Bao bì','Định tính',NULL,NULL,'Kiểm tra bằng tay, thử tải'),('TC900103','Màu sắc, độ đồng nhất lô','Bao bì','Định tính',NULL,NULL,'Quan sát, so mẫu'),('TC900104','Số lượng/đóng gói đủ theo chứng từ','Bao bì','Định tính',NULL,NULL,'Đếm, đối chiếu chứng từ'),('TC900201','Độ ẩm','Bán thành phẩm','%',0,14,'Sấy 105°C'),('TC900202','Độ mịn','Bán thành phẩm','%',90,100,'Sàng tiêu chuẩn'),('TC900203','Cảm quan màu, mùi','Bán thành phẩm','Định tính',NULL,NULL,'Quan sát, ngửi'),('TC900204','Tạp chất lạ','Bán thành phẩm','Định tính',NULL,NULL,'Quan sát, sàng');
/*!40000 ALTER TABLE `tieuchikiemtra` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tonkho`
--

DROP TABLE IF EXISTS `tonkho`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `tonkho` (
  `maTonKho` bigint(20) NOT NULL AUTO_INCREMENT,
  `maLoHang` varchar(12) NOT NULL,
  `maViTri` varchar(14) NOT NULL,
  `soLuongTon` double NOT NULL DEFAULT 0,
  `soLuongDaGiu` double NOT NULL DEFAULT 0,
  `soLuongCachLy` double NOT NULL DEFAULT 0,
  `ngayCapNhatCuoi` datetime NOT NULL DEFAULT current_timestamp() ON UPDATE current_timestamp(),
  PRIMARY KEY (`maTonKho`),
  UNIQUE KEY `uq_TonKho_1` (`maLoHang`,`maViTri`),
  KEY `idx_TonKho_vitri` (`maViTri`,`soLuongTon`),
  CONSTRAINT `fk_TonKho_1` FOREIGN KEY (`maLoHang`) REFERENCES `lohang` (`maLoHang`),
  CONSTRAINT `fk_TonKho_2` FOREIGN KEY (`maViTri`) REFERENCES `vitriluutru` (`maViTri`),
  CONSTRAINT `ck_TonKho_1` CHECK (`soLuongTon` >= 0),
  CONSTRAINT `ck_TonKho_2` CHECK (`soLuongDaGiu` >= 0),
  CONSTRAINT `ck_TonKho_3` CHECK (`soLuongDaGiu` <= `soLuongTon`),
  CONSTRAINT `ck_TonKho_4` CHECK (`soLuongCachLy` >= 0 and `soLuongTon` >= `soLuongCachLy`)
) ENGINE=InnoDB AUTO_INCREMENT=109 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tonkho`
--

LOCK TABLES `tonkho` WRITE;
/*!40000 ALTER TABLE `tonkho` DISABLE KEYS */;
INSERT INTO `tonkho` VALUES (1,'LO2611010001','VT010101010001',7400,0,100,'2026-11-30 23:00:05'),(2,'LO2611010001','VT010102010080',2010,0,0,'2026-10-27 09:00:00'),(3,'LO2611010001','VT010102010002',2300,0,0,'2026-10-27 09:00:00'),(4,'LO2611010002','VT010201010003',700,0,0,'2026-11-30 22:59:27'),(5,'LO2611010003','VT010202010004',4450,0,0,'2026-10-27 09:00:00'),(6,'LO2611020001','VT010301010005',2878,0,35,'2026-11-30 23:42:56'),(7,'LO2611020002','VT010202010004',950,0,50,'2026-11-30 23:00:05'),(8,'LO2611020003','VT010000010013',28,0,28,'2026-11-30 23:00:05'),(9,'LO2611020003','VT010302010006',0,0,0,'2026-10-27 09:00:00'),(10,'LO2611020005','VT010101010043',2500,0,18,'2026-11-30 23:00:05'),(11,'LO2611020006','VT010102010044',400,0,0,'2026-10-27 09:00:00'),(12,'LO2611030001','VT010101010061',120,0,0,'2026-10-27 09:00:00'),(13,'LO2611030002','VT010102010062',227.5,0,0,'2026-10-27 09:00:00'),(14,'LO2611030003','VT010201010003',0,0,0,'2026-10-27 09:00:00'),(15,'LO2611030004','VT010201010003',0,0,0,'2026-10-27 09:00:00'),(16,'LO2611030005','VT010102010080',2000,0,0,'2026-10-27 09:00:00'),(17,'LO2611050002','VT010101010019',3200,0,0,'2026-11-30 22:59:27'),(18,'LO2611050003','VT010102010020',3000,0,0,'2026-11-30 22:59:27'),(19,'LO2611050004','VT010101010079',600,0,0,'2026-10-27 09:00:00'),(20,'LO2611050005','VT010101010079',0,0,0,'2026-10-27 09:00:00'),(21,'LO2610050024','VT010102010002',2000,0,0,'2026-10-05 16:00:00'),(22,'LO2610050025','VT010202010004',2000,0,0,'2026-10-05 16:00:00'),(23,'LO2610060026','VT010102010002',2000,0,0,'2026-10-06 16:00:00'),(24,'LO2610080027','VT010201010003',3000,0,0,'2026-10-08 16:00:00'),(25,'LO2610100028','VT010201010003',2000,0,0,'2026-10-10 16:00:00'),(26,'LO2610100029','VT010201010003',1500,0,0,'2026-10-10 16:00:00'),(27,'LO2610100030','VT010301010005',2000,0,0,'2026-10-10 16:00:00'),(28,'LO2610100031','VT010301010005',2000,0,0,'2026-10-10 16:00:00'),(29,'LO2610120032','VT010302010006',3000,0,0,'2026-10-12 16:00:00'),(30,'LO2610120033','VT010302010006',2000,0,0,'2026-10-12 16:00:00'),(31,'LO2610120034','VT010302010006',1500,0,0,'2026-10-12 16:00:00'),(32,'LO2610200035','VT010101010061',1250,0,0,'2026-10-20 16:00:00'),(33,'LO2610210036','VT010102010062',1000,0,0,'2026-10-21 16:00:00'),(34,'LO2610210037','VT010201010063',1000,0,0,'2026-10-21 16:00:00'),(35,'LO2610210038','VT010202010064',1200,0,0,'2026-10-21 16:00:00'),(36,'LO2610230039','VT010101010043',1000,0,0,'2026-10-23 16:00:00'),(37,'LO2610220040','VT010102010044',2000,0,0,'2026-10-22 16:00:00'),(38,'LO2610220041','VT010201010045',2000,0,0,'2026-10-22 16:00:00'),(39,'LO2610230042','VT010202010046',1500,0,0,'2026-10-23 16:00:00'),(40,'LO2610140043','VT010102010020',1750,0,0,'2026-10-14 16:00:00'),(41,'LO2610140044','VT010201010021',2000,0,0,'2026-10-14 16:00:00'),(42,'LO2610150045','VT010201010021',2000,0,0,'2026-10-15 16:00:00'),(43,'LO2610150046','VT010202010022',2000,0,0,'2026-10-15 16:00:00'),(44,'LO2610160047','VT010202010022',2000,0,0,'2026-10-16 16:00:00'),(45,'LO2610160048','VT010301010023',2000,0,0,'2026-10-16 16:00:00'),(46,'LO2610170049','VT010301010023',2000,0,0,'2026-10-17 16:00:00'),(47,'LO2610170050','VT010302010024',2000,0,0,'2026-10-17 16:00:00'),(48,'LO2610180051','VT010302010024',1250,0,0,'2026-10-18 16:00:00'),(49,'LO2610180052','VT010302010024',1250,0,0,'2026-10-18 16:00:00'),(50,'LO2610190053','VT010101010079',3000,0,0,'2026-10-19 16:00:00'),(51,'LO2610190054','VT010102010080',3000,0,0,'2026-10-19 16:00:00'),(52,'LO2610190055','VT010201010081',3500,0,0,'2026-10-19 16:00:00'),(53,'LO2610190056','VT010202010082',3000,0,0,'2026-10-19 16:00:00'),(54,'LO2610190057','VT010301010083',3000,0,0,'2026-10-19 16:00:00'),(55,'LO2610240001','VT010101010001',500,0,0,'2026-10-24 16:00:00'),(56,'LO2610240002','VT010101010019',400,0,0,'2026-10-24 16:00:00'),(57,'LO2607040001','VT010101010001',8585,0,20,'2026-11-30 23:00:05'),(58,'LO2607040002','VT010102010002',4940,0,15,'2026-11-30 23:00:05'),(59,'LO2607070003','VT010201010003',7995,0,0,'2026-07-28 17:00:00'),(60,'LO2607070004','VT010202010004',3995,0,0,'2026-07-29 17:00:00'),(61,'LO2607100005','VT010202010046',4995,0,0,'2026-07-26 17:00:00'),(62,'LO2607130007','VT010201010045',4995,0,0,'2026-07-27 17:00:00'),(63,'LO2607160090','VT010101010019',395,0,10,'2026-11-30 23:00:05'),(64,'LO2607040001','VT010301010005',110,0,0,'2026-07-25 15:30:00'),(65,'LO2607040001','VT010302010006',100,0,0,'2026-07-24 09:30:00'),(66,'LO2608040001','VT010101010001',0,0,0,'2026-11-30 23:00:05'),(67,'LO2608040002','VT010102010002',4940,0,15,'2026-11-30 23:00:05'),(68,'LO2608070003','VT010201010003',7995,0,0,'2026-08-28 17:00:00'),(69,'LO2608070004','VT010202010004',3995,0,0,'2026-08-29 17:00:00'),(70,'LO2608100005','VT010202010046',4995,0,0,'2026-08-26 17:00:00'),(71,'LO2608130007','VT010201010045',4995,0,0,'2026-08-27 17:00:00'),(72,'LO2608160090','VT010102010020',395,0,10,'2026-11-30 23:00:05'),(73,'LO2608040001','VT010301010005',110,0,0,'2026-08-25 15:30:00'),(74,'LO2608040001','VT010302010006',100,0,0,'2026-08-24 09:30:00'),(75,'LO2609040001','VT010101010001',8585,0,20,'2026-11-30 23:00:05'),(76,'LO2609040002','VT010102010002',4940,0,15,'2026-11-30 23:00:05'),(77,'LO2609070003','VT010201010003',7995,0,0,'2026-09-28 17:00:00'),(78,'LO2609070004','VT010202010004',3995,0,0,'2026-09-29 17:00:00'),(79,'LO2609100005','VT010202010046',4995,0,0,'2026-09-26 17:00:00'),(80,'LO2609130007','VT010201010045',4995,0,0,'2026-09-27 17:00:00'),(81,'LO2609160090','VT010201010021',395,0,10,'2026-11-30 23:00:05'),(82,'LO2609040001','VT010301010005',110,0,0,'2026-09-25 15:30:00'),(83,'LO2609040001','VT010302010006',100,0,0,'2026-09-24 09:30:00'),(84,'LO2610047001','VT010101010001',8490,0,20,'2026-11-30 23:00:05'),(85,'LO2610047002','VT010102010002',4945,0,15,'2026-11-30 23:00:05'),(86,'LO2610077003','VT010201010003',7995,0,0,'2026-10-28 17:00:00'),(87,'LO2610077004','VT010202010004',3995,0,0,'2026-10-29 17:00:00'),(88,'LO2610107005','VT010202010046',4995,0,0,'2026-10-26 17:00:00'),(89,'LO2610137007','VT010201010045',4995,0,0,'2026-10-27 17:00:00'),(90,'LO2610167090','VT010202010022',395,0,10,'2026-11-30 23:00:05'),(91,'LO2610047001','VT010301010005',110,0,0,'2026-10-25 15:30:00'),(92,'LO2610047001','VT010302010006',100,0,0,'2026-10-24 09:30:00'),(93,'LO2610047001','VT010202010004',100,0,0,'2026-10-25 09:30:00'),(94,'LO2611048001','VT010101010001',8490,0,20,'2026-11-30 23:00:05'),(95,'LO2611048002','VT010102010002',4945,0,15,'2026-11-30 23:00:05'),(96,'LO2611078003','VT010201010003',7995,0,0,'2026-11-28 17:00:00'),(97,'LO2611078004','VT010202010004',3995,0,0,'2026-11-29 17:00:00'),(98,'LO2611108005','VT010202010046',4995,0,0,'2026-11-26 17:00:00'),(99,'LO2611138007','VT010201010045',4995,0,0,'2026-11-27 17:00:00'),(100,'LO2611168090','VT010301010023',395,0,10,'2026-11-30 23:00:05'),(101,'LO2611048001','VT010301010005',110,0,0,'2026-11-25 15:30:00'),(102,'LO2611048001','VT010302010006',100,0,0,'2026-11-24 09:30:00'),(103,'LO2611048001','VT010202010004',100,0,0,'2026-11-25 09:30:00'),(106,'LO2611020003','VT010301010005',272,0,0,'2026-11-24 00:45:27'),(107,'LO2608040001','VT010000020008',8585,0,0,'2026-11-24 15:31:11'),(108,'LO2611020001','VT010000010037',300,0,0,'2026-11-30 23:42:56');
/*!40000 ALTER TABLE `tonkho` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `vitriluutru`
--

DROP TABLE IF EXISTS `vitriluutru`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `vitriluutru` (
  `maViTri` varchar(14) NOT NULL,
  `tenViTri` varchar(60) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `maKhuVuc` varchar(8) NOT NULL,
  `day` varchar(2) NOT NULL,
  `ke` varchar(2) NOT NULL,
  `tang` varchar(2) NOT NULL,
  `o` varchar(2) NOT NULL,
  `sucChuaToiDa` double NOT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang để trống',
  PRIMARY KEY (`maViTri`),
  UNIQUE KEY `uq_ViTriLuuTru_1` (`maKhuVuc`,`day`,`ke`,`tang`,`o`),
  KEY `idx_ViTri_trangThai` (`trangThai`),
  CONSTRAINT `fk_ViTriLuuTru_1` FOREIGN KEY (`maKhuVuc`) REFERENCES `khuvuc` (`maKhuVuc`),
  CONSTRAINT `ck_ViTriLuuTru_1` CHECK (`maViTri` regexp '^VT[0-9]{12}$'),
  CONSTRAINT `ck_ViTriLuuTru_2` CHECK (char_length(trim(`tenViTri`)) > 0),
  CONSTRAINT `ck_ViTriLuuTru_3` CHECK (`day` regexp '^[0-9]{2}$'),
  CONSTRAINT `ck_ViTriLuuTru_4` CHECK (`ke` regexp '^[0-9]{2}$'),
  CONSTRAINT `ck_ViTriLuuTru_5` CHECK (`ke` = '00' and `tang` = '00' or `ke` <> '00' and `tang` in ('01','02')),
  CONSTRAINT `ck_ViTriLuuTru_6` CHECK (`o` regexp '^[0-9]{2}$'),
  CONSTRAINT `ck_ViTriLuuTru_7` CHECK (`sucChuaToiDa` > 0),
  CONSTRAINT `ck_ViTriLuuTru_8` CHECK (`trangThai` in ('Đang để trống','Đang chứa hàng','Đã lấp đầy','Đang bảo trì','Đã khóa')),
  CONSTRAINT `ck_ViTriLuuTru_9` CHECK (`ke` = '00' and `tang` = '00' or `ke` <> '00' and `tang` in ('01','02'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `vitriluutru`
--

LOCK TABLES `vitriluutru` WRITE;
/*!40000 ALTER TABLE `vitriluutru` DISABLE KEYS */;
INSERT INTO `vitriluutru` VALUES ('VT010000010007','Sàn - Ô 01','KV020001','01','00','00','01',10000,'Đang chứa hàng'),('VT010000010013','Sàn - Ô 01','KV030001','01','00','00','01',2000,'Đang chứa hàng'),('VT010000010025','Sàn - Ô 01','KV020002','01','00','00','01',8000,'Đang để trống'),('VT010000010031','Sàn - Ô 01','KV040001','01','00','00','01',2000,'Đang để trống'),('VT010000010037','Sàn - Ô 01','KV050001','01','00','00','01',8000,'Đang chứa hàng'),('VT010000010049','Sàn - Ô 01','KV020003','01','00','00','01',2000,'Đang để trống'),('VT010000010055','Sàn - Ô 01','KV030002','01','00','00','01',1000,'Đang để trống'),('VT010000010067','Sàn - Ô 01','KV020004','01','00','00','01',3000,'Đang để trống'),('VT010000010073','Sàn - Ô 01','KV050002','01','00','00','01',3000,'Đang để trống'),('VT010000010085','Sàn - Ô 01','KV020005','01','00','00','01',15000,'Đang để trống'),('VT010000010091','Sàn - Ô 01','KV050003','01','00','00','01',12000,'Đang để trống'),('VT010000020008','Sàn - Ô 02','KV020001','01','00','00','02',10000,'Đang chứa hàng'),('VT010000020014','Sàn - Ô 02','KV030001','01','00','00','02',2000,'Đang để trống'),('VT010000020026','Sàn - Ô 02','KV020002','01','00','00','02',8000,'Đang để trống'),('VT010000020032','Sàn - Ô 02','KV040001','01','00','00','02',2000,'Đang để trống'),('VT010000020038','Sàn - Ô 02','KV050001','01','00','00','02',8000,'Đang để trống'),('VT010000020050','Sàn - Ô 02','KV020003','01','00','00','02',2000,'Đang để trống'),('VT010000020056','Sàn - Ô 02','KV030002','01','00','00','02',1000,'Đang để trống'),('VT010000020068','Sàn - Ô 02','KV020004','01','00','00','02',3000,'Đang để trống'),('VT010000020074','Sàn - Ô 02','KV050002','01','00','00','02',3000,'Đang để trống'),('VT010000020086','Sàn - Ô 02','KV020005','01','00','00','02',15000,'Đang để trống'),('VT010000020092','Sàn - Ô 02','KV050003','01','00','00','02',12000,'Đang để trống'),('VT010000030009','Sàn - Ô 03','KV020001','01','00','00','03',10000,'Đang để trống'),('VT010000030015','Sàn - Ô 03','KV030001','01','00','00','03',2000,'Đang để trống'),('VT010000030027','Sàn - Ô 03','KV020002','01','00','00','03',8000,'Đang để trống'),('VT010000030033','Sàn - Ô 03','KV040001','01','00','00','03',2000,'Đang để trống'),('VT010000030039','Sàn - Ô 03','KV050001','01','00','00','03',8000,'Đang để trống'),('VT010000030051','Sàn - Ô 03','KV020003','01','00','00','03',2000,'Đang để trống'),('VT010000030057','Sàn - Ô 03','KV030002','01','00','00','03',1000,'Đang để trống'),('VT010000030069','Sàn - Ô 03','KV020004','01','00','00','03',3000,'Đang để trống'),('VT010000030075','Sàn - Ô 03','KV050002','01','00','00','03',3000,'Đang để trống'),('VT010000030087','Sàn - Ô 03','KV020005','01','00','00','03',15000,'Đang để trống'),('VT010000030093','Sàn - Ô 03','KV050003','01','00','00','03',12000,'Đang để trống'),('VT010000040010','Sàn - Ô 04','KV020001','01','00','00','04',10000,'Đang để trống'),('VT010000040016','Sàn - Ô 04','KV030001','01','00','00','04',2000,'Đang để trống'),('VT010000040028','Sàn - Ô 04','KV020002','01','00','00','04',8000,'Đang để trống'),('VT010000040034','Sàn - Ô 04','KV040001','01','00','00','04',2000,'Đang để trống'),('VT010000040040','Sàn - Ô 04','KV050001','01','00','00','04',8000,'Đang để trống'),('VT010000040052','Sàn - Ô 04','KV020003','01','00','00','04',2000,'Đang để trống'),('VT010000040058','Sàn - Ô 04','KV030002','01','00','00','04',1000,'Đang để trống'),('VT010000040070','Sàn - Ô 04','KV020004','01','00','00','04',3000,'Đang để trống'),('VT010000040076','Sàn - Ô 04','KV050002','01','00','00','04',3000,'Đang để trống'),('VT010000040088','Sàn - Ô 04','KV020005','01','00','00','04',15000,'Đang để trống'),('VT010000040094','Sàn - Ô 04','KV050003','01','00','00','04',12000,'Đang để trống'),('VT010000050011','Sàn - Ô 05','KV020001','01','00','00','05',10000,'Đang để trống'),('VT010000050017','Sàn - Ô 05','KV030001','01','00','00','05',2000,'Đang để trống'),('VT010000050029','Sàn - Ô 05','KV020002','01','00','00','05',8000,'Đang để trống'),('VT010000050035','Sàn - Ô 05','KV040001','01','00','00','05',2000,'Đang để trống'),('VT010000050041','Sàn - Ô 05','KV050001','01','00','00','05',8000,'Đang để trống'),('VT010000050053','Sàn - Ô 05','KV020003','01','00','00','05',2000,'Đang để trống'),('VT010000050059','Sàn - Ô 05','KV030002','01','00','00','05',1000,'Đang để trống'),('VT010000050071','Sàn - Ô 05','KV020004','01','00','00','05',3000,'Đang để trống'),('VT010000050077','Sàn - Ô 05','KV050002','01','00','00','05',3000,'Đang để trống'),('VT010000050089','Sàn - Ô 05','KV020005','01','00','00','05',15000,'Đang để trống'),('VT010000050095','Sàn - Ô 05','KV050003','01','00','00','05',12000,'Đang để trống'),('VT010000060012','Sàn - Ô 06','KV020001','01','00','00','06',10000,'Đang để trống'),('VT010000060018','Sàn - Ô 06','KV030001','01','00','00','06',2000,'Đang để trống'),('VT010000060030','Sàn - Ô 06','KV020002','01','00','00','06',8000,'Đang để trống'),('VT010000060036','Sàn - Ô 06','KV040001','01','00','00','06',2000,'Đang để trống'),('VT010000060042','Sàn - Ô 06','KV050001','01','00','00','06',8000,'Đang để trống'),('VT010000060054','Sàn - Ô 06','KV020003','01','00','00','06',2000,'Đang để trống'),('VT010000060060','Sàn - Ô 06','KV030002','01','00','00','06',1000,'Đang để trống'),('VT010000060072','Sàn - Ô 06','KV020004','01','00','00','06',3000,'Đang để trống'),('VT010000060078','Sàn - Ô 06','KV050002','01','00','00','06',3000,'Đang để trống'),('VT010000060090','Sàn - Ô 06','KV020005','01','00','00','06',15000,'Đang để trống'),('VT010000060096','Sàn - Ô 06','KV050003','01','00','00','06',12000,'Đang để trống'),('VT010101010001','Kệ 01 - Tầng 01 - Ô 01','KV010001','01','01','01','01',52000,'Đang chứa hàng'),('VT010101010019','Kệ 01 - Tầng 01 - Ô 01','KV010002','01','01','01','01',5000,'Đang chứa hàng'),('VT010101010043','Kệ 01 - Tầng 01 - Ô 01','KV010003','01','01','01','01',4000,'Đang chứa hàng'),('VT010101010061','Kệ 01 - Tầng 01 - Ô 01','KV010004','01','01','01','01',2000,'Đang chứa hàng'),('VT010101010079','Kệ 01 - Tầng 01 - Ô 01','KV010005','01','01','01','01',8000,'Đang chứa hàng'),('VT010102010002','Kệ 01 - Tầng 02 - Ô 01','KV010001','01','01','02','01',32000,'Đang chứa hàng'),('VT010102010020','Kệ 01 - Tầng 02 - Ô 01','KV010002','01','01','02','01',6000,'Đang chứa hàng'),('VT010102010044','Kệ 01 - Tầng 02 - Ô 01','KV010003','01','01','02','01',4000,'Đang chứa hàng'),('VT010102010062','Kệ 01 - Tầng 02 - Ô 01','KV010004','01','01','02','01',2000,'Đang chứa hàng'),('VT010102010080','Kệ 01 - Tầng 02 - Ô 01','KV010005','01','01','02','01',8000,'Đang chứa hàng'),('VT010201010003','Kệ 02 - Tầng 01 - Ô 01','KV010001','01','02','01','01',48000,'Đang chứa hàng'),('VT010201010021','Kệ 02 - Tầng 01 - Ô 01','KV010002','01','02','01','01',5000,'Đang chứa hàng'),('VT010201010045','Kệ 02 - Tầng 01 - Ô 01','KV010003','01','02','01','01',27000,'Đang chứa hàng'),('VT010201010063','Kệ 02 - Tầng 01 - Ô 01','KV010004','01','02','01','01',2000,'Đang chứa hàng'),('VT010201010081','Kệ 02 - Tầng 01 - Ô 01','KV010005','01','02','01','01',8000,'Đang chứa hàng'),('VT010202010004','Kệ 02 - Tầng 02 - Ô 01','KV010001','01','02','02','01',28000,'Đang chứa hàng'),('VT010202010022','Kệ 02 - Tầng 02 - Ô 01','KV010002','01','02','02','01',5000,'Đang chứa hàng'),('VT010202010046','Kệ 02 - Tầng 02 - Ô 01','KV010003','01','02','02','01',27000,'Đang chứa hàng'),('VT010202010064','Kệ 02 - Tầng 02 - Ô 01','KV010004','01','02','02','01',2000,'Đang chứa hàng'),('VT010202010082','Kệ 02 - Tầng 02 - Ô 01','KV010005','01','02','02','01',8000,'Đang chứa hàng'),('VT010301010005','Kệ 03 - Tầng 01 - Ô 01','KV010001','01','03','01','01',8000,'Đã lấp đầy'),('VT010301010023','Kệ 03 - Tầng 01 - Ô 01','KV010002','01','03','01','01',5000,'Đang chứa hàng'),('VT010301010047','Kệ 03 - Tầng 01 - Ô 01','KV010003','01','03','01','01',4000,'Đang để trống'),('VT010301010065','Kệ 03 - Tầng 01 - Ô 01','KV010004','01','03','01','01',2000,'Đang để trống'),('VT010301010083','Kệ 03 - Tầng 01 - Ô 01','KV010005','01','03','01','01',8000,'Đang chứa hàng'),('VT010302010006','Kệ 03 - Tầng 02 - Ô 01','KV010001','01','03','02','01',8000,'Đang chứa hàng'),('VT010302010024','Kệ 03 - Tầng 02 - Ô 01','KV010002','01','03','02','01',5000,'Đang chứa hàng'),('VT010302010048','Kệ 03 - Tầng 02 - Ô 01','KV010003','01','03','02','01',4000,'Đang để trống'),('VT010302010066','Kệ 03 - Tầng 02 - Ô 01','KV010004','01','03','02','01',2000,'Đang để trống'),('VT010302010084','Kệ 03 - Tầng 02 - Ô 01','KV010005','01','03','02','01',8000,'Đang để trống'),('VT060000010001','Ô sàn cách ly hàng lỗi 01','KV030099','06','00','00','01',3000,'Đang để trống'),('VT060000020002','Ô sàn xuất hàng lỗi 02','KV050099','06','00','00','02',3000,'Đang để trống'),('VT220202010097','Kệ 01 - Tầng 03 - Ô 06','KV010006','22','02','02','01',20000,'Đang để trống');
/*!40000 ALTER TABLE `vitriluutru` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `xuongsanxuat`
--

DROP TABLE IF EXISTS `xuongsanxuat`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!40101 SET character_set_client = utf8 */;
CREATE TABLE `xuongsanxuat` (
  `maXuong` varchar(9) NOT NULL,
  `tenXuong` varchar(80) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL,
  `diaDiem` varchar(150) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `nguoiPhuTrach` varchar(60) CHARACTER SET utf8 COLLATE utf8_general_ci DEFAULT NULL,
  `soDienThoai` varchar(15) DEFAULT NULL,
  `trangThai` varchar(15) CHARACTER SET utf8 COLLATE utf8_general_ci NOT NULL DEFAULT 'Đang hoạt động',
  PRIMARY KEY (`maXuong`),
  CONSTRAINT `ck_XuongSanXuat_1` CHECK (`maXuong` regexp '^XSX[0-9]{6}$'),
  CONSTRAINT `ck_XuongSanXuat_2` CHECK (char_length(trim(`tenXuong`)) > 0),
  CONSTRAINT `ck_XuongSanXuat_3` CHECK (`trangThai` in ('Đang hoạt động','Đang tạm dừng'))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `xuongsanxuat`
--

LOCK TABLES `xuongsanxuat` WRITE;
/*!40000 ALTER TABLE `xuongsanxuat` DISABLE KEYS */;
INSERT INTO `xuongsanxuat` VALUES ('XSX000001','Nhà máy De Heus Bình Dương','Lô G_2_CN, KCN Mỹ Phước, Phường Mỹ Phước, TP. Bến Cát, Tỉnh Bình Dương',NULL,'02743558380','Đang hoạt động'),('XSX000002','Nhà máy De Heus Đồng Nai','Lô F1, F2, F7, F8, KCN Dầu Giây, Xã Dầu Giây, Huyện Thống Nhất, Tỉnh Đồng Nai',NULL,'02513772159','Đang hoạt động'),('XSX000003','Nhà máy De Heus Premix Đồng Nai','Đường số 4, KCN Sông Mây, Xã Bình Minh, Huyện Trảng Bom, Tỉnh Đồng Nai',NULL,'02513772300','Đang hoạt động');
/*!40000 ALTER TABLE `xuongsanxuat` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'feed_wms'
--
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-12-01  1:05:25
