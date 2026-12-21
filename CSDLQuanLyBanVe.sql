CREATE DATABASE QuanLyBanVeXemPhim;
GO
USE QuanLyBanVeXemPhim;
GO

CREATE TABLE RAP (
    MaRap  INT IDENTITY(1,1) PRIMARY KEY,
    TenRap NVARCHAR(100) NOT NULL,
    DiaChi NVARCHAR(200) NOT NULL
);

CREATE TABLE PHONG (
    MaPhong   INT IDENTITY(1,1) PRIMARY KEY,
    MaRap     INT          NOT NULL REFERENCES RAP(MaRap),
    TenPhong  NVARCHAR(50) NOT NULL,
    LoaiPhong NVARCHAR(30) NOT NULL DEFAULT N'2D',
    CONSTRAINT UQ_PHONG UNIQUE (MaRap, TenPhong)
);

CREATE TABLE GHE (
    MaGhe     INT IDENTITY(1,1) PRIMARY KEY,
    MaPhong   INT         NOT NULL REFERENCES PHONG(MaPhong),
    Hang      NVARCHAR(5) NOT NULL,
    So        INT         NOT NULL,
    LoaiGhe   NVARCHAR(30) NOT NULL DEFAULT N'Thường'
              CHECK (LoaiGhe IN (N'Thường', N'VIP', N'Sweetbox')),
    TrangThai NVARCHAR(20) NOT NULL DEFAULT N'Hoạt động',
    CONSTRAINT UQ_GHE UNIQUE (MaPhong, Hang, So)
);

-- Phụ thu theo loại ghế (biểu mẫu BM02)
CREATE TABLE BANG_GIA_GHE (
    LoaiGhe NVARCHAR(30) PRIMARY KEY,
    PhuThu  DECIMAL(10,2) NOT NULL CHECK (PhuThu >= 0)
);

CREATE TABLE PHIM (
    MaPhim    INT IDENTITY(1,1) PRIMARY KEY,
    TenPhim   NVARCHAR(150) NOT NULL,
    TheLoai   NVARCHAR(50)  NOT NULL,
    ThoiLuong INT           NOT NULL CHECK (ThoiLuong > 0),
    DoTuoi    NVARCHAR(5)   NOT NULL CHECK (DoTuoi IN (N'P', N'K', N'T13', N'T16', N'T18')),
    NgonNgu   NVARCHAR(30)  NULL,
    DinhDang  NVARCHAR(10)  NOT NULL DEFAULT N'2D',
    TrangThai NVARCHAR(20)  NOT NULL DEFAULT N'Đang chiếu'
);

CREATE TABLE SUAT_CHIEU (
    MaSuat    INT IDENTITY(1,1) PRIMARY KEY,
    MaPhim    INT           NOT NULL REFERENCES PHIM(MaPhim),
    MaPhong   INT           NOT NULL REFERENCES PHONG(MaPhong),
    BatDau    DATETIME      NOT NULL,
    KetThuc   DATETIME      NOT NULL,
    GiaCoBan  DECIMAL(10,2) NOT NULL CHECK (GiaCoBan >= 0),
    CHECK (KetThuc > BatDau)
);

CREATE TABLE KHACH_HANG (
    MaKH        INT IDENTITY(1,1) PRIMARY KEY,
    HoTen       NVARCHAR(100) NOT NULL,
    Email       VARCHAR(100)  NOT NULL UNIQUE,
    SoDT        VARCHAR(15)   NULL,
    DiemTichLuy INT           NOT NULL DEFAULT 0
);

CREATE TABLE NHAN_VIEN (
    MaNV     INT IDENTITY(1,1) PRIMARY KEY,
    HoTen    NVARCHAR(100) NOT NULL,
    TaiKhoan VARCHAR(50)   NOT NULL UNIQUE,
    MatKhau  VARCHAR(50)   NOT NULL,
    VaiTro   NVARCHAR(20)  NOT NULL CHECK (VaiTro IN (N'Nhân viên', N'Quản lý', N'Admin'))
);

CREATE TABLE KHUYEN_MAI (
    MaKM        INT IDENTITY(1,1) PRIMARY KEY,
    MaCode      VARCHAR(30)  NOT NULL UNIQUE,
    PhanTramGiam DECIMAL(5,2) NOT NULL CHECK (PhanTramGiam > 0 AND PhanTramGiam <= 100),
    NgayBatDau  DATE NOT NULL,
    NgayHetHan  DATE NOT NULL,
    CHECK (NgayHetHan >= NgayBatDau)
);

CREATE TABLE COMBO (
    MaCB        INT IDENTITY(1,1) PRIMARY KEY,
    TenCB       NVARCHAR(100) NOT NULL UNIQUE,
    Gia         DECIMAL(10,2) NOT NULL CHECK (Gia > 0),
    SoLuongTon  INT NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0)
);

-- MaSuat để NULL khi chỉ bán bắp nước (F10)
CREATE TABLE DAT_VE (
    MaDatVe   INT IDENTITY(1,1) PRIMARY KEY,
    MaCode    VARCHAR(16)   NOT NULL UNIQUE,
    MaKH      INT           NULL REFERENCES KHACH_HANG(MaKH),
    MaNV      INT           NULL REFERENCES NHAN_VIEN(MaNV),
    MaSuat    INT           NULL REFERENCES SUAT_CHIEU(MaSuat),
    MaKM      INT           NULL REFERENCES KHUYEN_MAI(MaKM),
    NgayDat   DATETIME      NOT NULL DEFAULT GETDATE(),
    GiuDen    DATETIME      NULL,
    TrangThai NVARCHAR(20)  NOT NULL DEFAULT N'Đã thanh toán',
    TongTien  DECIMAL(12,2) NOT NULL
);

CREATE TABLE VE (
    MaVe      INT IDENTITY(1,1) PRIMARY KEY,
    MaDatVe   INT           NOT NULL REFERENCES DAT_VE(MaDatVe),
    MaSuat    INT           NOT NULL REFERENCES SUAT_CHIEU(MaSuat),
    MaGhe     INT           NOT NULL REFERENCES GHE(MaGhe),
    GiaVe     DECIMAL(10,2) NOT NULL,
    MaQR      VARCHAR(100)  NOT NULL UNIQUE,
    TrangThai NVARCHAR(20)  NOT NULL DEFAULT N'Đã thanh toán'
);
-- Mỗi ghế chỉ bán một lần trong một suất (trừ vé đã hủy)
CREATE UNIQUE INDEX UX_VE_SUAT_GHE ON VE(MaSuat, MaGhe) WHERE TrangThai <> N'Đã hủy';

CREATE TABLE CHI_TIET_COMBO (
    MaDatVe INT NOT NULL REFERENCES DAT_VE(MaDatVe),
    MaCB    INT NOT NULL REFERENCES COMBO(MaCB),
    SoLuong INT NOT NULL CHECK (SoLuong > 0),
    DonGia  DECIMAL(10,2) NOT NULL,      -- giá tại thời điểm bán
    PRIMARY KEY (MaDatVe, MaCB)
);

CREATE TABLE THANH_TOAN (
    MaTT      INT IDENTITY(1,1) PRIMARY KEY,
    MaDatVe   INT           NOT NULL REFERENCES DAT_VE(MaDatVe),
    PhuongThuc NVARCHAR(30) NOT NULL,
    SoTien    DECIMAL(12,2) NOT NULL,
    TrangThai NVARCHAR(20)  NOT NULL
);

CREATE TABLE NHAT_KY (
    MaNK     INT IDENTITY(1,1) PRIMARY KEY,
    MaNV     INT NULL,
    HanhDong NVARCHAR(200) NOT NULL,
    ThoiGian DATETIME NOT NULL DEFAULT GETDATE()
);
GO

-- ===== Dữ liệu mẫu =====
INSERT INTO RAP VALUES (N'Beta Xuân Thủy', N'Xuân Thủy, Cầu Giấy, Hà Nội');
INSERT INTO PHONG (MaRap, TenPhong, LoaiPhong) VALUES (1, N'P1', N'2D'), (1, N'P3', N'2D'), (1, N'P9', N'3D');
INSERT INTO BANG_GIA_GHE VALUES (N'Thường', 0), (N'VIP', 15000), (N'Sweetbox', 65000);

-- Phòng P3: hàng A-C thường, D-G VIP (10 ghế/hàng), H sweetbox (10 ghế)
DECLARE @h NVARCHAR(5), @s INT;
DECLARE hangs CURSOR FOR SELECT value FROM (VALUES (N'A'),(N'B'),(N'C'),(N'D'),(N'E'),(N'F'),(N'G'),(N'H')) v(value);
OPEN hangs; FETCH NEXT FROM hangs INTO @h;
WHILE @@FETCH_STATUS = 0
BEGIN
    SET @s = 1;
    WHILE @s <= 10
    BEGIN
        INSERT INTO GHE (MaPhong, Hang, So, LoaiGhe)
        VALUES (2, @h, @s, CASE WHEN @h IN (N'A',N'B',N'C') THEN N'Thường' WHEN @h = N'H' THEN N'Sweetbox' ELSE N'VIP' END);
        SET @s += 1;
    END
    FETCH NEXT FROM hangs INTO @h;
END
CLOSE hangs; DEALLOCATE hangs;
GO

INSERT INTO PHIM (TenPhim, TheLoai, ThoiLuong, DoTuoi, NgonNgu, DinhDang) VALUES
 (N'Thám Tử Lừng Danh Conan', N'Hoạt hình', 110, N'P', N'Lồng tiếng', N'2D'),
 (N'Doraemon Movie 45', N'Hoạt hình', 105, N'P', N'Lồng tiếng', N'2D'),
 (N'Phi Vụ Động Trời 2', N'Hoạt hình', 115, N'P', N'Lồng tiếng', N'2D');

INSERT INTO SUAT_CHIEU (MaPhim, MaPhong, BatDau, KetThuc, GiaCoBan) VALUES
 (1, 2, '2026-12-27 16:45', DATEADD(MINUTE, 110, '2026-12-27 16:45'), 80000),
 (2, 2, '2026-12-27 19:30', DATEADD(MINUTE, 105, '2026-12-27 19:30'), 80000);

INSERT INTO COMBO (TenCB, Gia, SoLuongTon) VALUES (N'Beta Combo 69oz', 89000, 100), (N'Bắp lớn', 59000, 100);
INSERT INTO KHUYEN_MAI (MaCode, PhanTramGiam, NgayBatDau, NgayHetHan) VALUES ('HSSV10', 10, '2026-01-01', '2026-12-31');

INSERT INTO NHAN_VIEN (HoTen, TaiKhoan, MatKhau, VaiTro) VALUES
 (N'Trần Thị Bình', 'binh', '123456', N'Nhân viên'),
 (N'Nguyễn Văn An', 'an',   '123456', N'Quản lý');
GO
