/* =====================================================
   CƠ SỞ DỮ LIỆU WEBSITE BÁN VÉ XE KHÁCH (SQL Server 2017+)
   Phân hệ: Admin + Khách hàng
   Trang: Trang chủ (sidebar, lịch trình), Lịch trình, Liên hệ,
          Tra cứu vé, Đăng ký, Đăng nhập
   Văn bản tiếng Việt dùng NVARCHAR; mã kỹ thuật (mã vé, biển số...) dùng VARCHAR
   ===================================================== */
IF DB_ID(N'ban_ve_xe_khach') IS NULL
    CREATE DATABASE ban_ve_xe_khach COLLATE Vietnamese_CI_AS;
GO
USE ban_ve_xe_khach;
GO

/* 1. NGƯỜI DÙNG (đăng ký / đăng nhập, phân quyền admin - khách hàng) */
CREATE TABLE nguoi_dung (
    ma_nguoi_dung       INT IDENTITY(1,1) PRIMARY KEY,
    ho_ten              NVARCHAR(100) NOT NULL,
    email               VARCHAR(150)  NOT NULL UNIQUE,
    so_dien_thoai       VARCHAR(15)   NOT NULL UNIQUE,
    mat_khau            VARCHAR(255)  NOT NULL,          -- lưu mã băm, không lưu mật khẩu thô
    vai_tro             VARCHAR(20)   NOT NULL DEFAULT 'khach_hang'
                        CONSTRAINT ck_nd_vai_tro CHECK (vai_tro IN ('admin','khach_hang')),
    trang_thai          VARCHAR(20)   NOT NULL DEFAULT 'hoat_dong'
                        CONSTRAINT ck_nd_trang_thai CHECK (trang_thai IN ('hoat_dong','khoa')),
    lan_dang_nhap_cuoi  DATETIME NULL,
    ngay_tao            DATETIME NOT NULL DEFAULT GETDATE()
);

/* 2. MENU SIDEBAR TRANG CHỦ (admin quản lý được) */
CREATE TABLE menu_sidebar (
    ma_menu     INT IDENTITY(1,1) PRIMARY KEY,
    tieu_de     NVARCHAR(100) NOT NULL,
    duong_dan   VARCHAR(255)  NOT NULL,
    bieu_tuong  VARCHAR(50)   NULL,
    thu_tu      INT NOT NULL DEFAULT 0,
    hien_thi    BIT NOT NULL DEFAULT 1
);

/* 3. BẾN XE */
CREATE TABLE ben_xe (
    ma_ben_xe   INT IDENTITY(1,1) PRIMARY KEY,
    ten_ben_xe  NVARCHAR(150) NOT NULL,
    tinh_thanh  NVARCHAR(100) NOT NULL,
    dia_chi     NVARCHAR(255) NULL
);

/* 4. TUYẾN XE */
CREATE TABLE tuyen_xe (
    ma_tuyen          INT IDENTITY(1,1) PRIMARY KEY,
    ben_di            INT NOT NULL REFERENCES ben_xe(ma_ben_xe),
    ben_den           INT NOT NULL REFERENCES ben_xe(ma_ben_xe),
    khoang_cach_km    DECIMAL(7,1) NULL,
    thoi_gian_du_kien TIME NULL,
    trang_thai        BIT NOT NULL DEFAULT 1,
    CONSTRAINT ck_tuyen_khac_ben CHECK (ben_di <> ben_den),
    CONSTRAINT uq_tuyen UNIQUE (ben_di, ben_den)
);

/* 5. LOẠI XE */
CREATE TABLE loai_xe (
    ma_loai_xe  INT IDENTITY(1,1) PRIMARY KEY,
    ten_loai    NVARCHAR(100) NOT NULL,                  -- Giường nằm 40, Limousine 22...
    so_cho      INT NOT NULL CHECK (so_cho > 0),
    tien_nghi   NVARCHAR(255) NULL
);

/* 6. XE */
CREATE TABLE xe (
    ma_xe       INT IDENTITY(1,1) PRIMARY KEY,
    bien_so     VARCHAR(20) NOT NULL UNIQUE,
    ma_loai_xe  INT NOT NULL REFERENCES loai_xe(ma_loai_xe),
    tai_xe      NVARCHAR(100) NULL,
    trang_thai  VARCHAR(20) NOT NULL DEFAULT 'san_sang'
                CONSTRAINT ck_xe_trang_thai CHECK (trang_thai IN ('san_sang','bao_tri','ngung'))
);

/* 7. GHẾ (sơ đồ ghế theo loại xe) */
CREATE TABLE ghe (
    ma_ghe      INT IDENTITY(1,1) PRIMARY KEY,
    ma_loai_xe  INT NOT NULL REFERENCES loai_xe(ma_loai_xe),
    so_ghe      VARCHAR(10) NOT NULL,                    -- A01, B05...
    tang        TINYINT NOT NULL DEFAULT 1,
    CONSTRAINT uq_ghe UNIQUE (ma_loai_xe, so_ghe)
);

/* 8. CHUYẾN XE = LỊCH TRÌNH (hiển thị ở trang chủ / Lịch trình) */
CREATE TABLE chuyen_xe (
    ma_chuyen        INT IDENTITY(1,1) PRIMARY KEY,
    ma_tuyen         INT NOT NULL REFERENCES tuyen_xe(ma_tuyen),
    ma_xe            INT NOT NULL REFERENCES xe(ma_xe),
    gio_khoi_hanh    DATETIME NOT NULL,
    gio_den_du_kien  DATETIME NULL,
    gia_ve           DECIMAL(12,0) NOT NULL CHECK (gia_ve >= 0),
    trang_thai       VARCHAR(20) NOT NULL DEFAULT 'mo_ban'
                     CONSTRAINT ck_chuyen_trang_thai CHECK (trang_thai IN ('mo_ban','het_cho','da_chay','huy'))
);
CREATE INDEX idx_tim_chuyen ON chuyen_xe (ma_tuyen, gio_khoi_hanh);

/* 9. ĐẶT VÉ (mã vé dùng để tra cứu) */
CREATE TABLE dat_ve (
    ma_dat_ve      INT IDENTITY(1,1) PRIMARY KEY,
    ma_ve          VARCHAR(12) NOT NULL UNIQUE,          -- vd: VX2026A1B2
    ma_chuyen      INT NOT NULL REFERENCES chuyen_xe(ma_chuyen),
    ma_nguoi_dung  INT NULL REFERENCES nguoi_dung(ma_nguoi_dung) ON DELETE SET NULL,  -- NULL nếu khách không đăng nhập
    ten_khach      NVARCHAR(100) NOT NULL,
    sdt_khach      VARCHAR(15)   NOT NULL,
    email_khach    VARCHAR(150)  NULL,
    tong_tien      DECIMAL(12,0) NOT NULL,
    trang_thai     VARCHAR(20) NOT NULL DEFAULT 'cho_thanh_toan'
                   CONSTRAINT ck_dv_trang_thai CHECK (trang_thai IN ('cho_thanh_toan','da_thanh_toan','da_huy')),
    ngay_dat       DATETIME NOT NULL DEFAULT GETDATE()
);
CREATE INDEX idx_tra_cuu ON dat_ve (ma_ve, sdt_khach);

/* 10. CHI TIẾT VÉ (mỗi ghế một dòng, chống đặt trùng ghế) */
CREATE TABLE chi_tiet_ve (
    ma_chi_tiet INT IDENTITY(1,1) PRIMARY KEY,
    ma_dat_ve   INT NOT NULL REFERENCES dat_ve(ma_dat_ve) ON DELETE CASCADE,
    ma_chuyen   INT NOT NULL REFERENCES chuyen_xe(ma_chuyen),
    ma_ghe      INT NOT NULL REFERENCES ghe(ma_ghe),
    gia         DECIMAL(12,0) NOT NULL,
    CONSTRAINT uq_ghe_chuyen UNIQUE (ma_chuyen, ma_ghe)  -- một ghế chỉ bán một lần trên mỗi chuyến
);

/* 11. THANH TOÁN */
CREATE TABLE thanh_toan (
    ma_thanh_toan    INT IDENTITY(1,1) PRIMARY KEY,
    ma_dat_ve        INT NOT NULL REFERENCES dat_ve(ma_dat_ve),
    phuong_thuc      VARCHAR(20) NOT NULL
                     CONSTRAINT ck_tt_phuong_thuc CHECK (phuong_thuc IN ('tien_mat','chuyen_khoan','momo','vnpay')),
    so_tien          DECIMAL(12,0) NOT NULL,
    ma_giao_dich     VARCHAR(100) NULL,
    trang_thai       VARCHAR(20) NOT NULL DEFAULT 'cho_xu_ly'
                     CONSTRAINT ck_tt_trang_thai CHECK (trang_thai IN ('thanh_cong','that_bai','cho_xu_ly')),
    ngay_thanh_toan  DATETIME NULL
);

/* 12. LIÊN HỆ (form trang Liên hệ, admin phản hồi) */
CREATE TABLE lien_he (
    ma_lien_he      INT IDENTITY(1,1) PRIMARY KEY,
    ma_nguoi_dung   INT NULL REFERENCES nguoi_dung(ma_nguoi_dung) ON DELETE SET NULL,
    ho_ten          NVARCHAR(100) NOT NULL,
    email           VARCHAR(150)  NOT NULL,
    so_dien_thoai   VARCHAR(15)   NULL,
    tieu_de         NVARCHAR(200) NOT NULL,
    noi_dung        NVARCHAR(MAX) NOT NULL,
    trang_thai      VARCHAR(20) NOT NULL DEFAULT 'moi'
                    CONSTRAINT ck_lh_trang_thai CHECK (trang_thai IN ('moi','dang_xu_ly','da_phan_hoi')),
    phan_hoi        NVARCHAR(MAX) NULL,
    admin_phan_hoi  INT NULL REFERENCES nguoi_dung(ma_nguoi_dung),   -- không đặt SET NULL để tránh lỗi multiple cascade paths
    ngay_gui        DATETIME NOT NULL DEFAULT GETDATE(),
    ngay_phan_hoi   DATETIME NULL
);

/* 13. THÔNG TIN NHÀ XE (hiển thị ở trang Liên hệ / footer) */
CREATE TABLE thong_tin_nha_xe (
    ma_cau_hinh   INT IDENTITY(1,1) PRIMARY KEY,
    ten_nha_xe    NVARCHAR(150) NOT NULL,
    hotline       VARCHAR(20)   NULL,
    email         VARCHAR(150)  NULL,
    dia_chi       NVARCHAR(255) NULL,
    gio_lam_viec  NVARCHAR(100) NULL,
    ban_do_url    VARCHAR(500)  NULL
);
GO

/* =====================================================
   DỮ LIỆU MẪU
   ===================================================== */
INSERT INTO nguoi_dung (ho_ten, email, so_dien_thoai, mat_khau, vai_tro) VALUES
 (N'Quản trị viên', 'admin@vexe.vn', '0900000001', 'THAY_BANG_MA_BAM', 'admin'),
 (N'Nguyễn Văn A',  'a@gmail.com',   '0900000002', 'THAY_BANG_MA_BAM', 'khach_hang');

INSERT INTO menu_sidebar (tieu_de, duong_dan, bieu_tuong, thu_tu) VALUES
 (N'Trang chủ',  '/trangchu.aspx',  'home',      1),
 (N'Lịch trình', '/LichTrinh.aspx', 'calendar',  2),
 (N'Tra cứu vé', '/TraCuuVe.aspx',  'search',    3),
 (N'Liên hệ',    '/LienHe.aspx',    'phone',     4),
 (N'Đăng nhập',  '/DangNhap.aspx',  'login',     5),
 (N'Đăng ký',    '/DangKy.aspx',    'user-plus', 6);

INSERT INTO ben_xe (ten_ben_xe, tinh_thanh) VALUES
 (N'Bến xe Miền Đông',    N'TP. Hồ Chí Minh'),
 (N'Bến xe Buôn Ma Thuột', N'Buôn Ma Thuột'),
 (N'Bến xe Đà Nẵng',      N'Đà Nẵng');

INSERT INTO tuyen_xe (ben_di, ben_den, khoang_cach_km, thoi_gian_du_kien) VALUES
 (1, 2, 350, '08:00:00'),
 (2, 3, 400, '09:00:00'),
 (3, 1, 960, '16:00:00');

INSERT INTO loai_xe (ten_loai, so_cho, tien_nghi) VALUES
 (N'Giường nằm 40', 40, N'Điều hòa, wifi, chăn gối'),
 (N'Limousine 22',  22, N'Ghế massage, nước uống');

INSERT INTO xe (bien_so, ma_loai_xe, tai_xe) VALUES
 ('47B-123.45', 1, N'Trần Văn B'),
 ('47B-678.90', 2, N'Lê Văn C');

INSERT INTO ghe (ma_loai_xe, so_ghe) VALUES
 (1,'A01'),(1,'A02'),(1,'A03'),(1,'A04'),(1,'A05'),(1,'A06');

DECLARE @homnay DATETIME = CAST(CAST(GETDATE() AS DATE) AS DATETIME);
INSERT INTO chuyen_xe (ma_tuyen, ma_xe, gio_khoi_hanh, gio_den_du_kien, gia_ve) VALUES
 (1, 1, DATEADD(HOUR, 20, @homnay),     DATEADD(HOUR, 28, @homnay),     350000),
 (1, 2, DATEADD(HOUR, 22, @homnay),     DATEADD(HOUR, 30, @homnay),     420000),
 (3, 1, DATEADD(HOUR, 42, @homnay),     DATEADD(HOUR, 58, @homnay),     550000);

-- Vé mẫu để thử trang Tra cứu vé: mã VX2026A1B2, số điện thoại 0900000002
INSERT INTO dat_ve (ma_ve, ma_chuyen, ma_nguoi_dung, ten_khach, sdt_khach, tong_tien, trang_thai)
 VALUES ('VX2026A1B2', 1, 2, N'Nguyễn Văn A', '0900000002', 700000, 'da_thanh_toan');
INSERT INTO chi_tiet_ve (ma_dat_ve, ma_chuyen, ma_ghe, gia) VALUES
 (1, 1, 5, 350000),
 (1, 1, 6, 350000);

INSERT INTO thong_tin_nha_xe (ten_nha_xe, hotline, email, dia_chi, gio_lam_viec) VALUES
 (N'VéXeKhách', '19000000', 'hotro@vexekhach.vn', N'123 Đường ABC, TP. Hồ Chí Minh', N'06:00 – 22:00 mỗi ngày');
GO

/* =====================================================
   STORED PROCEDURE CHO CÁC TRANG
   Tên cột trả về khớp với các trang .aspx đã tạo
   ===================================================== */

/* Trang chủ / Lịch trình: tìm chuyến theo điểm đi, điểm đến (tỉnh/thành), ngày */
CREATE PROCEDURE sp_TimChuyen
    @DiemDi  NVARCHAR(100) = NULL,
    @DiemDen NVARCHAR(100) = NULL,
    @Ngay    DATE = NULL
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  c.ma_chuyen       AS MaChuyen,
            b1.tinh_thanh     AS DiemDi,
            b2.tinh_thanh     AS DiemDen,
            c.gio_khoi_hanh   AS GioKhoiHanh,
            c.gio_den_du_kien AS GioDen,
            l.ten_loai        AS LoaiXe,
            c.gia_ve          AS GiaVe,
            l.so_cho - (SELECT COUNT(*) FROM chi_tiet_ve ct WHERE ct.ma_chuyen = c.ma_chuyen) AS ChoTrong
    FROM chuyen_xe c
    JOIN tuyen_xe t  ON t.ma_tuyen = c.ma_tuyen
    JOIN ben_xe b1   ON b1.ma_ben_xe = t.ben_di
    JOIN ben_xe b2   ON b2.ma_ben_xe = t.ben_den
    JOIN xe x        ON x.ma_xe = c.ma_xe
    JOIN loai_xe l   ON l.ma_loai_xe = x.ma_loai_xe
    WHERE c.trang_thai = 'mo_ban'
      AND (@DiemDi  IS NULL OR @DiemDi  = N'' OR b1.tinh_thanh = @DiemDi)
      AND (@DiemDen IS NULL OR @DiemDen = N'' OR b2.tinh_thanh = @DiemDen)
      AND (@Ngay    IS NULL OR CAST(c.gio_khoi_hanh AS DATE) = @Ngay)
    ORDER BY c.gio_khoi_hanh;
END;
GO

/* Tra cứu vé: mã vé + số điện thoại */
CREATE PROCEDURE sp_TraCuuVe
    @MaVe VARCHAR(12),
    @Sdt  VARCHAR(15)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT  d.ma_ve          AS MaVe,
            d.ten_khach      AS TenKhach,
            d.trang_thai     AS TrangThai,
            d.tong_tien      AS TongTien,
            c.gio_khoi_hanh  AS GioKhoiHanh,
            x.bien_so        AS BienSo,
            b1.tinh_thanh + N' → ' + b2.tinh_thanh AS Tuyen,
            (SELECT STRING_AGG(g.so_ghe, N', ')
               FROM chi_tiet_ve ct JOIN ghe g ON g.ma_ghe = ct.ma_ghe
              WHERE ct.ma_dat_ve = d.ma_dat_ve) AS Ghe
    FROM dat_ve d
    JOIN chuyen_xe c ON c.ma_chuyen = d.ma_chuyen
    JOIN xe x        ON x.ma_xe = c.ma_xe
    JOIN tuyen_xe t  ON t.ma_tuyen = c.ma_tuyen
    JOIN ben_xe b1   ON b1.ma_ben_xe = t.ben_di
    JOIN ben_xe b2   ON b2.ma_ben_xe = t.ben_den
    WHERE d.ma_ve = @MaVe AND d.sdt_khach = @Sdt;
END;
GO

/* Đăng nhập: lấy người dùng theo email, so khớp mã băm ở tầng ứng dụng */
CREATE PROCEDURE sp_LayNguoiDungTheoEmail
    @Email VARCHAR(150)
AS
BEGIN
    SET NOCOUNT ON;
    SELECT ma_nguoi_dung, ho_ten, mat_khau, vai_tro
    FROM nguoi_dung
    WHERE email = @Email AND trang_thai = 'hoat_dong';
END;
GO

/* Liên hệ: lưu tin nhắn khách gửi */
CREATE PROCEDURE sp_GuiLienHe
    @HoTen NVARCHAR(100), @Email VARCHAR(150), @Sdt VARCHAR(15) = NULL,
    @TieuDe NVARCHAR(200), @NoiDung NVARCHAR(MAX), @MaNguoiDung INT = NULL
AS
BEGIN
    SET NOCOUNT ON;
    INSERT INTO lien_he (ma_nguoi_dung, ho_ten, email, so_dien_thoai, tieu_de, noi_dung)
    VALUES (@MaNguoiDung, @HoTen, @Email, @Sdt, @TieuDe, @NoiDung);
END;
GO

-- Thử nhanh:
-- EXEC sp_TimChuyen @DiemDi = N'TP. Hồ Chí Minh', @DiemDen = N'Buôn Ma Thuột', @Ngay = NULL;
-- EXEC sp_TraCuuVe 'VX2026A1B2', '0900000002';

/* =====================================================
   BỔ SUNG ĐĂNG KÝ (chạy sau ban_ve_xe_khach_sqlserver.sql)
   Tài khoản đăng ký từ website luôn là khách hàng; tài khoản admin tạo thủ công trong CSDL.
   ===================================================== */
USE ban_ve_xe_khach;
GO

CREATE PROCEDURE sp_DangKy
    @HoTen        NVARCHAR(100),
    @Email        VARCHAR(150),
    @Sdt          VARCHAR(15),
    @MatKhau      VARCHAR(255),         
    @MaNguoiDung  INT OUTPUT
AS
BEGIN
    SET NOCOUNT ON;

    IF EXISTS (SELECT 1 FROM nguoi_dung WHERE email = @Email)
        THROW 50011, N'Email này đã được đăng ký.', 1;

    IF EXISTS (SELECT 1 FROM nguoi_dung WHERE so_dien_thoai = @Sdt)
        THROW 50012, N'Số điện thoại này đã được đăng ký.', 1;

    INSERT INTO nguoi_dung (ho_ten, email, so_dien_thoai, mat_khau, vai_tro)
    VALUES (@HoTen, @Email, @Sdt, @MatKhau, 'khach_hang');

    SET @MaNguoiDung = SCOPE_IDENTITY();
END;
GO
