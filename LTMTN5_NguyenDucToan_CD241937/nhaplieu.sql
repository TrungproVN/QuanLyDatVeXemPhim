-- SQL Server. Chạy toàn bộ file trong SSMS.
IF DB_ID('nhaplieu') IS NULL CREATE DATABASE nhaplieu;
GO
USE nhaplieu;
GO

CREATE TABLE ThamSo (            -- NFR08: tham số nghiệp vụ cấu hình trong CSDL
    TenThamSo NVARCHAR(50) PRIMARY KEY,
    GiaTri    INT NOT NULL
);
INSERT INTO ThamSo VALUES (N'PhutDonPhong', 20), (N'PhutGiuGhe', 7);

CREATE TABLE Phim (
    MaPhim     VARCHAR(10)   PRIMARY KEY,
    TenPhim    NVARCHAR(200) NOT NULL,
    ThoiLuong  INT           NOT NULL CHECK (ThoiLuong > 0),
    TheLoai    NVARCHAR(100) NOT NULL,
    DoTuoi     VARCHAR(5)    NOT NULL CHECK (DoTuoi IN ('P','K','T13','T16','T18')),
    DinhDang   VARCHAR(10)   NOT NULL DEFAULT '2D' CHECK (DinhDang IN ('2D','3D','IMAX')),
    NgonNgu    NVARCHAR(30)  NULL,
    TrangThai  NVARCHAR(20)  NOT NULL DEFAULT N'Đang chiếu'
);

CREATE TABLE PhongChieu (
    MaPhong  VARCHAR(5)    PRIMARY KEY,
    TenPhong NVARCHAR(50)  NOT NULL,
    SoGhe    INT           NOT NULL CHECK (SoGhe > 0)
);
INSERT INTO PhongChieu VALUES
 ('P1',N'Phòng 1',80),('P2',N'Phòng 2',80),('P3',N'Phòng 3',80),
 ('P4',N'Phòng 4',80),('P5',N'Phòng 5',80),('P6',N'Phòng 6',80),
 ('P7',N'Phòng 7',80),('P8',N'Phòng 8',80),('P9',N'Phòng 9',80);

CREATE TABLE SuatChieu (
    MaSuat      INT IDENTITY(1,1) PRIMARY KEY,
    MaPhim      VARCHAR(10)  NOT NULL REFERENCES Phim(MaPhim),
    MaPhong     VARCHAR(5)   NOT NULL REFERENCES PhongChieu(MaPhong),
    GioBatDau   DATETIME2(0) NOT NULL,
    GioKetThuc  DATETIME2(0) NOT NULL,
    CONSTRAINT CK_Suat_Gio CHECK (GioKetThuc > GioBatDau)
);
CREATE INDEX IX_Suat_Phong_Gio ON SuatChieu(MaPhong, GioBatDau);

CREATE TABLE Combo (
    MaCombo     VARCHAR(10)   PRIMARY KEY,
    TenCombo    NVARCHAR(100) NOT NULL,
    DonGia      DECIMAL(12,0) NOT NULL CHECK (DonGia >= 0),
    SoLuongTon  INT           NOT NULL DEFAULT 0 CHECK (SoLuongTon >= 0),
    TonToiThieu INT           NOT NULL DEFAULT 10
);

CREATE TABLE NhatKyNhapLieu (     -- NFR06: truy vết thao tác nhập liệu
    Id              INT IDENTITY(1,1) PRIMARY KEY,
    LoaiDuLieu      NVARCHAR(30)  NOT NULL,
    TenFile         NVARCHAR(260) NULL,
    SoDongThanhCong INT NOT NULL,
    SoDongLoi       INT NOT NULL,
    NguoiThucHien   NVARCHAR(100) NOT NULL,
    ThoiGian        DATETIME2(0)  NOT NULL DEFAULT SYSDATETIME()
);
GO

-- Thêm phim Marvel
INSERT INTO Phim (MaPhim, TenPhim, ThoiLuong, TheLoai, DoTuoi)
SELECT v.* FROM (VALUES
    ('MV01', N'Iron Man',                  126, N'Hành động', 'T13'),
    ('MV02', N'The Avengers',              143, N'Hành động', 'T13'),
    ('MV03', N'Doctor Strange',            115, N'Giả tưởng', 'T13'),
    ('MV04', N'Black Panther',             134, N'Phiêu lưu', 'T13'),
    ('MV05', N'Avengers: Infinity War',    149, N'Hành động', 'T13'),
    ('MV06', N'Avengers: Endgame',         181, N'Hành động', 'T13'),
    ('MV07', N'Spider-Man: No Way Home',   148, N'Phiêu lưu', 'T13'),
    ('MV08', N'Deadpool & Wolverine',      128, N'Hành động', 'T18')
) v(Ma, Ten, Phut, Loai, Tuoi)
WHERE NOT EXISTS (SELECT 1 FROM Phim p WHERE p.MaPhim = v.Ma);
GO
