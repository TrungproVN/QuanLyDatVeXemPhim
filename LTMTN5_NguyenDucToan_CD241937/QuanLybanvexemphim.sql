
CREATE DATABASE BanVeXemPhim;
GO
USE BanVeXemPhim;
GO


CREATE TABLE RAP (
    ma_rap   INT  PRIMARY KEY,
    ten_rap  NVARCHAR(100) NOT NULL,
    dia_chi  NVARCHAR(255)
);

CREATE TABLE PHONG (
    ma_phong   INT  PRIMARY KEY,
    ma_rap     INT NOT NULL,
    ten_phong  NVARCHAR(50) NOT NULL,
    loai_phong NVARCHAR(30),            -- 2D, 3D, IMAX...
    CONSTRAINT FK_PHONG_RAP FOREIGN KEY (ma_rap) REFERENCES RAP(ma_rap)
);

CREATE TABLE GHE (
    ma_ghe    INT  PRIMARY KEY,
    ma_phong  INT NOT NULL,
    hang      CHAR(1) NOT NULL,         -- A, B, C...
    so        INT NOT NULL,
    loai_ghe  NVARCHAR(20) DEFAULT N'Thường',  -- Thường, VIP, Đôi
    CONSTRAINT FK_GHE_PHONG FOREIGN KEY (ma_phong) REFERENCES PHONG(ma_phong),
    CONSTRAINT UQ_GHE UNIQUE (ma_phong, hang, so)
);

CREATE TABLE PHIM (
    ma_phim    INT  PRIMARY KEY,
    ten_phim   NVARCHAR(200) NOT NULL,
    the_loai   NVARCHAR(100),
    thoi_luong INT CHECK (thoi_luong > 0),   -- phút
    do_tuoi    INT DEFAULT 0                 -- P, 13, 16, 18...
);

CREATE TABLE SUAT_CHIEU (
    ma_suat    INT  PRIMARY KEY,
    ma_phim    INT NOT NULL,
    ma_phong   INT NOT NULL,
    bat_dau    DATETIME NOT NULL,
    gia_co_ban DECIMAL(12,2) NOT NULL CHECK (gia_co_ban >= 0),
    CONSTRAINT FK_SC_PHIM  FOREIGN KEY (ma_phim)  REFERENCES PHIM(ma_phim),
    CONSTRAINT FK_SC_PHONG FOREIGN KEY (ma_phong) REFERENCES PHONG(ma_phong)
);

CREATE TABLE KHACH_HANG (
    ma_kh         INT  PRIMARY KEY,
    ho_ten        NVARCHAR(100) NOT NULL,
    email         VARCHAR(100) UNIQUE,
    so_dt         VARCHAR(15),
    diem_tich_luy INT DEFAULT 0
);

CREATE TABLE NHAN_VIEN (
    ma_nv     INT  PRIMARY KEY,
    ho_ten    NVARCHAR(100) NOT NULL,
    tai_khoan VARCHAR(50) NOT NULL UNIQUE,
    vai_tro   NVARCHAR(30)              -- Quản lý, Thu ngân...
);

CREATE TABLE KHUYEN_MAI (
    ma_km          INT  PRIMARY KEY,
    ma_code        VARCHAR(30) NOT NULL UNIQUE,
    phan_tram_giam DECIMAL(5,2) CHECK (phan_tram_giam BETWEEN 0 AND 100),
    ngay_het_han   DATE
);

CREATE TABLE COMBO (
    ma_cb  INT  PRIMARY KEY,
    ten_cb NVARCHAR(100) NOT NULL,
    gia    DECIMAL(12,2) NOT NULL CHECK (gia >= 0)
);


CREATE TABLE DAT_VE (
    ma_dat_ve  INT  PRIMARY KEY,
    ma_kh      INT NULL,
    ma_nv      INT NULL,                
    ma_suat    INT NOT NULL,
    ma_km      INT NULL,
    ngay_dat   DATETIME NOT NULL DEFAULT GETDATE(),
    trang_thai NVARCHAR(30) NOT NULL DEFAULT N'Chờ thanh toán',
    tong_tien  DECIMAL(12,2) DEFAULT 0,
    CONSTRAINT FK_DV_KH   FOREIGN KEY (ma_kh)   REFERENCES KHACH_HANG(ma_kh),
    CONSTRAINT FK_DV_NV   FOREIGN KEY (ma_nv)   REFERENCES NHAN_VIEN(ma_nv),
    CONSTRAINT FK_DV_SC   FOREIGN KEY (ma_suat) REFERENCES SUAT_CHIEU(ma_suat),
    CONSTRAINT FK_DV_KM   FOREIGN KEY (ma_km)   REFERENCES KHUYEN_MAI(ma_km)
);

CREATE TABLE VE (
    ma_ve     INT  PRIMARY KEY,
    ma_dat_ve INT NOT NULL,
    ma_ghe    INT NOT NULL,
    gia_ve    DECIMAL(12,2) NOT NULL CHECK (gia_ve >= 0),
    ma_qr     VARCHAR(100) UNIQUE,
    CONSTRAINT FK_VE_DV  FOREIGN KEY (ma_dat_ve) REFERENCES DAT_VE(ma_dat_ve),
    CONSTRAINT FK_VE_GHE FOREIGN KEY (ma_ghe)    REFERENCES GHE(ma_ghe)
);

CREATE TABLE CHI_TIET_COMBO (
    ma_dat_ve INT NOT NULL,
    ma_cb     INT NOT NULL,
    so_luong  INT NOT NULL CHECK (so_luong > 0),
    CONSTRAINT PK_CTCB PRIMARY KEY (ma_dat_ve, ma_cb),
    CONSTRAINT FK_CTCB_DV FOREIGN KEY (ma_dat_ve) REFERENCES DAT_VE(ma_dat_ve),
    CONSTRAINT FK_CTCB_CB FOREIGN KEY (ma_cb)     REFERENCES COMBO(ma_cb)
);

CREATE TABLE THANH_TOAN (
    ma_tt      INT  PRIMARY KEY,
    ma_dat_ve  INT NOT NULL,
    phuong_thuc NVARCHAR(30) NOT NULL,   -- Tiền mặt, Thẻ, Momo...
    so_tien    DECIMAL(12,2) NOT NULL CHECK (so_tien >= 0),
    trang_thai NVARCHAR(30) NOT NULL DEFAULT N'Thành công',
    CONSTRAINT FK_TT_DV FOREIGN KEY (ma_dat_ve) REFERENCES DAT_VE(ma_dat_ve)
);



