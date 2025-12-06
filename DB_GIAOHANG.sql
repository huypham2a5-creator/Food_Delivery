--DROP TABLE DANHGIA
--DROP TABLE THANHTOAN
--DROP TABLE CT_DONHANG
--DROP TABLE DONHANG
--DROP TABLE KHUYENMAI
--DROP TABLE MONAN
--DROP TABLE DANHMUC
--DROP TABLE NHAHANG
--DROP TABLE KHACHHANG
--DROP TABLE ROLE

--CREATE DATABASE QL_GIAOHANG
--USE QL_GIAOHANG
--GO

/*Tạo bảng*/
CREATE TABLE ROLE
(
	ROLE_ID VARCHAR(20) NOT NULL,
	ROLE_NAME NVARCHAR(50)
)
CREATE TABLE KHACHHANG(
	KHACHHANG_ID VARCHAR(20) NOT NULL,
	HOTEN NVARCHAR(50),
	DIACHI NVARCHAR(100),
	EMAIL VARCHAR(50),
	SDT VARCHAR(15),
	MATKHAU VARCHAR(255),
	CREATE_AT DATETIME,
	ROLE_ID VARCHAR(20)
)
CREATE TABLE NHAHANG(
	NHAHANG_ID VARCHAR(20) NOT NULL,
	TEN NVARCHAR(100),
	DIACHI NVARCHAR(100),
	EMAIL VARCHAR(50),
	SDT VARCHAR(15),
	GIO_MO TIME,
	GIO_DONG TIME,
	TRANGTHAI NVARCHAR(20)
)
CREATE TABLE DANHMUC(
	DANHMUC_ID VARCHAR(20) NOT NULL,
	TENDM NVARCHAR(50),
	MOTA NVARCHAR(200),
	NHAHANG_ID VARCHAR(20) NOT NULL
)
CREATE TABLE MONAN
(
	MONAN_ID VARCHAR(20) NOT NULL,
	TENMON NVARCHAR(50),
	GIA BIGINT,
	SOLUONG INT,
	MOTA NVARCHAR(200),
	TRANGTHAI NVARCHAR(50),
	URL VARCHAR(200),
	DANHMUC_ID VARCHAR(20) NOT NULL,
)
CREATE TABLE KHUYENMAI(
	KHUYENMAI_ID VARCHAR(20) NOT NULL,
	TENKM NVARCHAR(50),
	PT_GIAM INT,
	NGAY_BD DATETIME,
	NGAY_KT DATETIME
)
CREATE TABLE DONHANG
(
	DONHANG_ID VARCHAR(20) NOT NULL,
	NGAY_TAO DATETIME,
	PHI_GIAO BIGINT,
	TONG_TIEN BIGINT,
	TRANGTHAI NVARCHAR(50),
	KHACHHANG_ID VARCHAR(20) NOT NULL,
	NHAHANG_ID VARCHAR(20) NOT NULL,
	KHUYENMAI_ID VARCHAR(20)
)
CREATE TABLE CT_DONHANG(
	DONHANG_ID VARCHAR(20) NOT NULL,
	MONAN_ID VARCHAR(20) NOT NULL,
	SOLUONG INT,
	DONGIA BIGINT,
	GHICHU NVARCHAR(100)
)
CREATE TABLE THANHTOAN(
	THANHTOAN_ID VARCHAR(20) NOT NULL,
	DONHANG_ID VARCHAR(20) NOT NULL,
	PHUONGTHUC NVARCHAR(50),
	SOTIEN BIGINT,
	NGAY_TT DATETIME,
	TRANGTHAI NVARCHAR(50)
)
CREATE TABLE DANHGIA(
	DANHGIA_ID VARCHAR(20) NOT NULL,
	DONHANG_ID VARCHAR(20) NOT NULL,
	RATING DECIMAL(3,2),
	NOIDUNG NVARCHAR(100),
	NGAYDG DATETIME
)
/*********************************************Tạo ràng buộc**********************************************************/
ALTER TABLE ROLE
ADD Constraint PK_R PRIMARY KEY (ROLE_ID),
	CONSTRAINT UQ_ROLE_NAME UNIQUE (ROLE_NAME);

ALTER TABLE KHACHHANG
ADD Constraint PK_KH PRIMARY KEY (KHACHHANG_ID),
	Constraint FK_KH FOREIGN KEY (ROLE_ID) REFERENCES ROLE (ROLE_ID),
	CONSTRAINT UQ_KHACHHANG_EMAIL UNIQUE (EMAIL),
    CONSTRAINT CK_KHACHHANG_SDT CHECK (SDT LIKE '[0-9]%'),
    CONSTRAINT CK_KHACHHANG_MK CHECK (LEN(MATKHAU) >= 6),
    CONSTRAINT DF_KHACHHANG_CREATED DEFAULT GETDATE() FOR CREATE_AT;

ALTER TABLE NHAHANG
ADD Constraint PK_NH PRIMARY KEY (NHAHANG_ID),
	CONSTRAINT CK_NHAHANG_GIO CHECK (GIO_MO < GIO_DONG),
    CONSTRAINT UQ_NHAHANG_EMAIL UNIQUE (EMAIL),
    CONSTRAINT DF_NHAHANG_TRANGTHAI DEFAULT N'Mở' FOR TRANGTHAI,
	CONSTRAINT chk_NH_trangthai CHECK(TRANGTHAI IN(N'Đóng',N'Mở'));

ALTER TABLE DANHMUC
ADD Constraint PK_DM PRIMARY KEY (DANHMUC_ID),
	Constraint FK_DM_NH FOREIGN KEY (NHAHANG_ID) REFERENCES NHAHANG (NHAHANG_ID),
	CONSTRAINT UQ_DANHMUC_TEN_NHAHANG UNIQUE (TENDM, NHAHANG_ID);
	
ALTER TABLE MONAN
ADD CONSTRAINT PK_MONAN PRIMARY KEY (MONAN_ID),
	CONSTRAINT FK_MONAN_DM FOREIGN KEY (DANHMUC_ID) REFERENCES DANHMUC (DANHMUC_ID),
	CONSTRAINT CK_MONAN_GIA CHECK (GIA > 0),
    CONSTRAINT UQ_MONAN_TEN_DANHMUC UNIQUE (TENMON, DANHMUC_ID),
    CONSTRAINT DF_MONAN_TRANGTHAI DEFAULT N'Còn' FOR TRANGTHAI,
	CONSTRAINT chk_MA_trangthai CHECK(TRANGTHAI IN(N'Còn',N'Hết'));

ALTER TABLE KHUYENMAI
ADD CONSTRAINT PK_KM PRIMARY KEY (KHUYENMAI_ID),
	CONSTRAINT CK_KM_PHANTRAM CHECK (PT_GIAM BETWEEN 0 AND 100),
    CONSTRAINT CK_KM_NGAY CHECK (NGAY_BD <= NGAY_KT),
    CONSTRAINT UQ_KM_TEN UNIQUE (TENKM);

ALTER TABLE DONHANG
ADD CONSTRAINT PK_DH PRIMARY KEY (DONHANG_ID),
	CONSTRAINT FK_DH_KH FOREIGN KEY (KHACHHANG_ID) REFERENCES KHACHHANG (KHACHHANG_ID),
	CONSTRAINT FK_DH_NH FOREIGN KEY (NHAHANG_ID) REFERENCES NHAHANG (NHAHANG_ID),
	CONSTRAINT FK_DH_KM FOREIGN KEY (KHUYENMAI_ID) REFERENCES KHUYENMAI (KHUYENMAI_ID),
	CONSTRAINT CK_DONHANG_TIEN CHECK (TONG_TIEN >= 0),
    CONSTRAINT CK_DONHANG_PHI CHECK (PHI_GIAO >= 0),
    CONSTRAINT DF_DONHANG_NGAYTAO DEFAULT GETDATE() FOR NGAY_TAO,
	CONSTRAINT CK_DONHANG_TRANGTHAI CHECK (TRANGTHAI IN (N'Chờ xác nhận', N'Đã xác nhận', N'Đang giao', N'Đã giao', N'Đã hủy'));

ALTER TABLE CT_DONHANG
ADD CONSTRAINT PK_CT PRIMARY KEY (DONHANG_ID, MONAN_ID),
	CONSTRAINT FK_CT_DH FOREIGN KEY (DONHANG_ID) REFERENCES DONHANG (DONHANG_ID),
	CONSTRAINT FK_CT_MONAN FOREIGN KEY (MONAN_ID) REFERENCES MONAN (MONAN_ID),
	CONSTRAINT CK_CT_SOLUONG CHECK (SOLUONG > 0),
    CONSTRAINT CK_CT_DONGIA CHECK (DONGIA >= 0),
    CONSTRAINT UQ_CT_DON_MON UNIQUE (DONHANG_ID, MONAN_ID);

ALTER TABLE THANHTOAN
ADD CONSTRAINT PK_TT PRIMARY KEY (THANHTOAN_ID),
	CONSTRAINT FK_TT_DH FOREIGN KEY (DONHANG_ID) REFERENCES DONHANG (DONHANG_ID),
	CONSTRAINT CK_THANHTOAN_TIEN CHECK (SOTIEN >= 0),
    CONSTRAINT UQ_THANHTOAN_DONHANG UNIQUE (DONHANG_ID),
    CONSTRAINT DF_THANHTOAN_TRANGTHAI DEFAULT N'Chờ xử lý' FOR TRANGTHAI,
	CONSTRAINT CK_TT_TRANGTHAI CHECK (TRANGTHAI IN (N'Chờ xử lý', N'Đã thanh toán',N'Đã Hủy'));

ALTER TABLE DANHGIA
ADD CONSTRAINT PK_DG PRIMARY KEY (DANHGIA_ID),
	CONSTRAINT FK_DG_DH FOREIGN KEY (DONHANG_ID) REFERENCES DONHANG (DONHANG_ID),
	CONSTRAINT CK_DANHGIA_RATING CHECK (RATING BETWEEN 1 AND 5),
    CONSTRAINT UQ_DANHGIA_DONHANG UNIQUE (DONHANG_ID),
    CONSTRAINT DF_DANHGIA_NGAY DEFAULT GETDATE() FOR NGAYDG;

--ALTER TABLE DANHGIA
--DROP CONSTRAINT CK_DANHGIA_RATING;


Select * from ROLE
Select * from KHACHHANG
Select * from NHAHANG
Select * from DANHMUC
Select * from MONAN
Select * from KHUYENMAI
Select * from DONHANG
Select * from CT_DONHANG
Select * from THANHTOAN
Select * from DANHGIA

---------------Thêm dữ liệu----------------------------
insert into role
values('R001',N'Người dùng'),('R002',N'Nhà hàng'),('R003',N'Quản trị viên'),('R005',N'Giao hàng')

INSERT INTO KHACHHANG (KHACHHANG_ID, HOTEN, DIACHI, EMAIL, SDT, MATKHAU, CREATE_AT, ROLE_ID)
VALUES
('KH001', N'Nguyễn Văn A', N'Hà Nội', 'a@gmail.com', '0909000001', '12345677', DEFAULT, 'R001'),
('KH002', N'Trần Thị B', N'Hồ Chí Minh', 'b@gmail.com', '0909230001', '1234345345', DEFAULT, 'R003'),
('KH003', N'Lê Văn C', N'Đà Nẵng', 'c@gmail.com', '0909000003', '23235325', DEFAULT, 'R002'),
('KH004', N'Phạm Thị D', N'Hồ Chí Minh', 'd@gmail.com', '0909000004', '23434456', DEFAULT, 'R005'),
('KH005', N'Trần Văn E', N'Cần Thơ', 'e@gmail.com', '0909000005', '534634777', DEFAULT, 'R001');

INSERT INTO NHAHANG 
(NHAHANG_ID, TEN, SDT, EMAIL, GIO_MO, GIO_DONG, DIACHI, TRANGTHAI)
VALUES
('NH001', N'Nhà hàng Phở Việt', '0908123456', 'pho@gmail.com', '06:00', '22:00', N'Hà Nội', N'Mở'),
('NH002', N'Lẩu Thái 123', '0908123234', 'lau@gmail.com', '10:00', '23:00', N'Hồ Chí Minh', N'Mở'),
('NH003', N'Pizza Home', '0945633456', 'pizz@gmail.com', '09:00', '21:00', N'Đà Nẵng', N'Mở'),
('NH004', N'Bún Chả Hà Nội', '0908176456', 'bun@gmail.com', '07:30', '21:00', N'Hà Nội', N'Mở'),
('NH005', N'Cơm Tấm 68', '0908112256', 'com@gmail.com', '08:00', '22:00', N'Cần Thơ', N'Mở');

INSERT INTO DANHMUC 
(DANHMUC_ID, TENDM, MOTA, NHAHANG_ID)
VALUES
('DM001', N'Món chính', N'Các món ăn chính trong bữa ăn', 'NH001'),
('DM002', N'Món khai vị', N'Món ăn nhẹ trước bữa chính', 'NH001'),
('DM003', N'Món nướng', N'Món nướng than và điện', 'NH002'),
('DM004', N'Đồ uống', N'Nước ngọt, bia, trà đá...', 'NH002'),
('DM005', N'Tráng miệng', N'Bánh, kem, chè các loại', 'NH003');

INSERT INTO MONAN 
(MONAN_ID, TENMON, GIA, SOLUONG, TRANGTHAI, URL, MOTA, DANHMUC_ID)
VALUES
('M001', N'Phở bò đặc biệt', 45000, 12, N'Còn', 'h1.jpg', N'Phở bò tái gầu gân', 'DM001'),
('M002', N'Gỏi cuốn tôm thịt', 32000, 10, N'Còn', 'h2.jpg', N'Món khai vị nhẹ', 'DM002'),
('M003', N'Lẩu thái hải sản', 150000, 2, N'Còn', 'h3.jpg', N'Lẩu cay chua đúng vị', 'DM003'),
('M004', N'Pizza hải sản', 100000, 5, N'Còn', 'h4.jpg', N'Pizza phô mai và hải sản tươi', 'DM004'),
('M005', N'Chè khúc bạch', 30000, 8, N'Còn', 'h5.jpg', N'Món tráng miệng mát lạnh', 'DM005');

INSERT INTO KHUYENMAI 
(KHUYENMAI_ID, TENKM, PT_GIAM, NGAY_BD, NGAY_KT)
VALUES
('KM001', N'Giảm 10% đầu tuần', 10, '2025-09-01', '2025-12-31'),
('KM002', N'Giảm 20% khách mới', 20, '2025-10-01', '2025-10-11'),
('KM003', N'Giảm 15% hóa đơn trên 500k', 15, '2025-10-05', '2025-11-05'),
('KM004', N'Giảm 15% cuối tuần', 15, '2025-10-01', '2025-12-01'),
('KM005', N'Giảm 5% cuối tuần', 5, '2025-10-01', '2025-12-31');

INSERT INTO DONHANG 
(DONHANG_ID, NGAY_TAO, PHI_GIAO, TONG_TIEN, TRANGTHAI, KHACHHANG_ID, NHAHANG_ID, KHUYENMAI_ID)
VALUES
('DH001', GETDATE(), 15000, 120000, N'Chờ xác nhận', 'KH002', 'NH005', 'KM002'),
('DH002', GETDATE(), 20000, 250000, N'Đã xác nhận', 'KH001', 'NH004', NULL),
('DH003', GETDATE(), 10000, 50000, N'Đang giao', 'KH003', 'NH001', 'KM004'),
('DH004', GETDATE(), 0, 950000, N'Đã giao', 'KH005', 'NH003', 'KM005'),
('DH005', GETDATE(), 5000, 75000, N'Đã hủy', 'KH004', 'NH002', NULL);

INSERT INTO CT_DONHANG
(DONHANG_ID, MONAN_ID, SOLUONG, DONGIA, GHICHU)
VALUES
('DH002', 'M003', 1, 150000, N'Không hành'),
('DH002', 'M004', 1, 100000, N'Không cay'),
('DH001', 'M005', 4, 120000, NULL),
('DH005', 'M001', 1, 45000, NULL),
('DH005', 'M005', 1, 30000, NULL),
('DH003', 'M001', 1, 45000, N'Giao nóng'),
('DH003', 'M003', 1, 150000, N'Lẩu cay vừa');

INSERT INTO THANHTOAN (THANHTOAN_ID, DONHANG_ID, SOTIEN, TRANGTHAI, NGAY_TT)
VALUES
('TT001', 'DH002', 270000, N'Đã thanh toán', GETDATE()),
('TT002', 'DH003', 60000, N'Đã thanh toán', GETDATE()),
('TT003', 'DH005', 80000, N'Đã Hủy', NULL),
('TT004', 'DH001', 135000, N'Đã thanh toán', GETDATE()),
('TT005', 'DH004', 950000, N'Chờ xử lý', GETDATE());

INSERT INTO DANHGIA (DANHGIA_ID, DONHANG_ID, RATING, NOIDUNG, NGAYDG)
VALUES
('DG001', 'DH002', 5, N'Rất ngon và phục vụ tốt', GETDATE()),
('DG002', 'DH001', 4, N'Rất ngon và phục vụ tốt', GETDATE()),
('DG003', 'DH003', 4, N'Giao hơi chậm', GETDATE()),
('DG004', 'DH005', NULL, N'Hủy đơn vì giao sai món', GETDATE()),
('DG005', 'DH004', 5, N'Rất ngon và phục vụ tốt', GETDATE());

--DELETE FROM DANHGIA
--WHERE DANHGIA_ID = 'DG001';

--------------------------------------------TRIGGER--------------------------------------------------------

--1/ Cập nhật tổng tiền đơn hàng khi thêm món mới 

GO
CREATE TRIGGER trg_CapNhatTongTienDonHang
ON CT_DONHANG
AFTER INSERT, UPDATE, DELETE
AS
BEGIN
    IF EXISTS (SELECT * FROM inserted)
    BEGIN
        UPDATE DH
        SET TONG_TIEN = (
            SELECT SUM(CT.SOLUONG * CT.DONGIA)
            FROM CT_DONHANG CT
            WHERE CT.DONHANG_ID = DH.DONHANG_ID
        )
        FROM DONHANG DH
        INNER JOIN inserted I ON DH.DONHANG_ID = I.DONHANG_ID;
    END
    IF EXISTS (SELECT * FROM deleted) AND NOT EXISTS (SELECT * FROM inserted)
    BEGIN
        UPDATE DH
        SET TONG_TIEN = (
            SELECT ISNULL(SUM(CT.SOLUONG * CT.DONGIA), 0) 
            FROM CT_DONHANG CT
            WHERE CT.DONHANG_ID = DH.DONHANG_ID
        )
        FROM DONHANG DH
        INNER JOIN deleted D ON DH.DONHANG_ID = D.DONHANG_ID;
    END
END;
GO
-------------------Kiểm thử
INSERT INTO CT_DONHANG (DONHANG_ID, MONAN_ID, SOLUONG, DONGIA, GHICHU)
VALUES ('DH001','M002', 1, 25000, N'Thêm rau');
SELECT DONHANG_ID, TONG_TIEN FROM DONHANG WHERE DONHANG_ID = 'DH001';

--/2 Cập nhật trạng thái của mã khuyến mãi
GO
ALTER TABLE KHUYENMAI
ADD TRANGTHAI NVARCHAR(20);
GO
CREATE TRIGGER TRG_KHUYENMAI_TRANGTHAI
ON KHUYENMAI
AFTER INSERT, UPDATE
AS
BEGIN
    UPDATE KHUYENMAI
    SET TRANGTHAI = CASE 
        WHEN GETDATE() BETWEEN NGAY_BD AND NGAY_KT THEN N'Còn hạn'
        ELSE N'Hết hạn'
    END
    WHERE KHUYENMAI_ID IN (SELECT KHUYENMAI_ID FROM inserted);
END;
GO
-------------Kiểm thử
INSERT INTO KHUYENMAI (KHUYENMAI_ID, TENKM, PT_GIAM, NGAY_BD, NGAY_KT)
VALUES ('KM006', N'Giảm 30% Halloween', 30, '2025-10-25', '2025-11-05');

INSERT INTO KHUYENMAI (KHUYENMAI_ID, TENKM, PT_GIAM, NGAY_BD, NGAY_KT)
VALUES ('KM007', N'Giảm 50% khai trương', 50, '2025-01-01', '2025-03-01');

select* from KHUYENMAI

--3/Cập nhật số lượng món còn sau khi đặt hàng

GO
CREATE TRIGGER TRG_UpdateSoLuongMonAn
ON CT_DONHANG
AFTER INSERT
AS
BEGIN
    UPDATE M
    SET M.SOLUONG = M.SOLUONG - I.SOLUONG
    FROM MONAN M
    INNER JOIN INSERTED I ON M.MONAN_ID = I.MONAN_ID
END;
GO

--Kiểm thử
INSERT INTO CT_DONHANG (DONHANG_ID, MONAN_ID, SOLUONG, DONGIA)
VALUES ('DH002', 'M001', 2, 45000);
SELECT * from monan

--4/Kiểm tra đánh giá hợp lệ
GO
CREATE TRIGGER trg_KiemTraHopLeDanhGia
ON DANHGIA
FOR INSERT, UPDATE
AS
BEGIN
    IF EXISTS (
        SELECT 1 FROM INSERTED WHERE RATING < 0 OR RATING > 5
    )
    BEGIN
        RAISERROR (N'Điểm đánh giá phải nằm trong khoảng từ 0 đến 5.', 16, 1);
        ROLLBACK TRANSACTION;
        RETURN;
    END
END;
GO

--TEST
INSERT INTO DANHGIA (DANHGIA_ID,RATING, NOIDUNG, DONHANG_ID) VALUES ('DG010',4, N'Ngon và sạch','DH001');
INSERT INTO DANHGIA (DANHGIA_ID ,RATING, NOIDUNG, DONHANG_ID) VALUES ('DG001',7, N'Quá tuyệt!','DH002'); -- test lỗi

--------------------------------------------FUNTION--------------------------------------------------------

--1/ Tính tiền của đơn sau khi dùng mã giảm giá 
GO
CREATE FUNCTION dbo.TinhSoTienSauGiamGia
(
    @TongTien BIGINT,
    @KhuyenMaiID Varchar(20)
)
RETURNS BIGINT
AS
BEGIN
    DECLARE @SoTienSauGiam BIGINT = @TongTien;
    DECLARE @PhanTramGiam DECIMAL(5, 2);
    DECLARE @TrangThai NVARCHAR(50);
    DECLARE @NgayHienTai DATE = GETDATE();

    SELECT
        @PhanTramGiam = PT_GIAM,
        @TrangThai = TRANGTHAI
    FROM KHUYENMAI
    WHERE KHUYENMAI_ID = @KhuyenMaiID
      AND NGAY_BD <= @NgayHienTai
      AND NGAY_KT >= @NgayHienTai
      AND TRANGTHAI = N'Còn hạn';
    IF @PhanTramGiam IS NOT NULL
    BEGIN
        DECLARE @SoTienGiam BIGINT = CAST(@TongTien * @PhanTramGiam / 100.0 AS BIGINT);
        SET @SoTienSauGiam = @TongTien - @SoTienGiam;
    END

    RETURN @SoTienSauGiam;
END;
GO
----------------Kiểm thử 
--Dùng mã khuyến mãi KM006 cho hóa đơn 120000
SELECT dbo.TinhSoTienSauGiamGia(120000, 'KM006') AS TienSauGiam;

--2/Tính tổng số món trong đơn hàng

GO
CREATE FUNCTION FN_TongSoMon (@DONHANG_ID NVARCHAR(20))
RETURNS INT
AS
BEGIN
    DECLARE @Tong INT
    SELECT @Tong = SUM(SOLUONG)
    FROM CT_DONHANG
    WHERE DONHANG_ID = @DONHANG_ID
    RETURN @Tong
END;
GO
--Kiểm thử 
SELECT dbo.FN_TongSoMon('DH001') AS TongSoMon;
GO

--3/Tính trung bình đánh giá của 1 món ăn

GO
CREATE FUNCTION fn_TinhTrungBinhDanhGia (@MonAnID Varchar(20))
RETURNS DECIMAL(3,2)
AS
BEGIN
    DECLARE @TB DECIMAL(3,2);
    SELECT @TB = AVG(CAST(RATING AS DECIMAL(3,2)))
    FROM DANHGIA DG
    JOIN DONHANG DH ON DG.DONHANG_ID = DH.DONHANG_ID
    JOIN CT_DONHANG CT ON DH.DONHANG_ID = CT.DONHANG_ID
    WHERE CT.MONAN_ID = @MonAnID;
    RETURN ISNULL(@TB, 0);
END;
GO
--TEST
SELECT dbo.fn_TinhTrungBinhDanhGia('M005') AS TB_DanhGia;
GO
select * from DANHGIA

--4/ Tính tổng tiền đã chi tiêu của 1 khách hàng
GO
CREATE FUNCTION dbo.FN_TongTienDaChi (@KHACHHANG_ID VARCHAR(20))
RETURNS BIGINT
AS
BEGIN
    DECLARE @TongTien BIGINT;

    SELECT @TongTien = ISNULL(SUM(TONG_TIEN),0)
    FROM DONHANG
    WHERE KHACHHANG_ID = @KHACHHANG_ID
      AND TRANGTHAI = N'Đã giao'; -- chỉ tính các đơn đã giao (hoàn thành)

    RETURN @TongTien;
END;
GO

-- Kiểm thử
SELECT dbo.FN_TongTienDaChi('KH005') AS TongTienDaChi;
GO

-----------------------------------Thủ tục thường trú - Stored Procedure-------------------------------

--1/Hiển thị toàn bộ danh sách khách hàng
CREATE PROCEDURE sp_HienThiTatCaKhachHang
AS
BEGIN
    SELECT
        KH.KHACHHANG_ID,
        KH.HOTEN,
        KH.EMAIL,
        KH.SDT,
        KH.DIACHI,
        KH.CREATE_AT,
        R.ROLE_NAME
    FROM KHACHHANG KH
    INNER JOIN ROLE R ON KH.ROLE_ID = R.ROLE_ID
    WHERE R.ROLE_ID = 'R001' -- Giả định ROLE_ID 1 là Khách hàng
    ORDER BY KH.KHACHHANG_ID DESC;
END;
EXEC sp_HienThiTatCaKhachHang;


--2/Tìm đơn hảng theo mã khách hàng 

GO
CREATE PROCEDURE SP_TimDonHangTheoKhachHang
    @KHACHHANG_ID varchar(20)
AS
BEGIN
    SELECT D.DONHANG_ID, D.NGAY_TAO, D.TONG_TIEN, D.TRANGTHAI, N.TEN AS NHAHANG
    FROM DONHANG D
    INNER JOIN NHAHANG N ON D.NHAHANG_ID = N.NHAHANG_ID
    WHERE D.KHACHHANG_ID = @KHACHHANG_ID
END;
GO

--Kiểm thử 
EXEC SP_TimDonHangTheoKhachHang 'KH002';
GO

--3/ Tạo đơn hàng mơi
GO
CREATE PROCEDURE usp_TaoDonMoi
    @DONHANG_ID    VARCHAR(20),
    @KHACHHANG_ID  VARCHAR(20),
    @NHAHANG_ID    VARCHAR(20),
    @TONG_TIEN     BIGINT,
    @KHUYENMAI_ID  VARCHAR(20) = NULL
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO DONHANG (DONHANG_ID, NGAY_TAO, PHI_GIAO, TONG_TIEN, TRANGTHAI, KHACHHANG_ID, NHAHANG_ID, KHUYENMAI_ID)
    VALUES (@DONHANG_ID, GETDATE(), 15000, @TONG_TIEN, N'Chờ xác nhận', @KHACHHANG_ID, @NHAHANG_ID, @KHUYENMAI_ID);

    PRINT N'Đã tạo đơn hàng mới thành công: ' + @DONHANG_ID;
END;
GO

--Kiểm thử
EXEC usp_TaoDonMoi  @DONHANG_ID='DH012', @KHACHHANG_ID = 'KH001', @NHAHANG_ID = 'NH004',@TONG_TIEN = 120000;
GO

--4/ Cập nhật trạng thái món theo tồn kho
GO
CREATE OR ALTER PROCEDURE SP_CapNhatTrangThaiMonAn
AS
BEGIN
    UPDATE MONAN
    SET TRANGTHAI = CASE 
                        WHEN SOLUONG = 0 THEN N'Hết'
                        ELSE N'Còn'
                    END
    WHERE SOLUONG >= 0;

    PRINT N'Đã cập nhật trạng thái món ăn dựa trên số lượng còn.';
END;
GO

-- Kiểm thử
EXEC SP_CapNhatTrangThaiMonAn;
SELECT * FROM MONAN;
-----------------------------------Con trỏ duyệt dữ liệu - Cursor -------------------------------

--1/Duyệt các đơn hàng chưa xử lý
GO
DECLARE @DonHangID varchar(20);
DECLARE @KhachHangTen NVARCHAR(150);
DECLARE @NgayTaoDon DATETIME;
DECLARE @TrangThaiDon NVARCHAR(100);

DECLARE DonHangChuaXuLy_Cursor CURSOR FOR
SELECT
    DH.DONHANG_ID,
    KH.HOTEN,
    DH.NGAY_TAO,
    DH.TRANGTHAI
FROM DONHANG DH
INNER JOIN KHACHHANG KH ON DH.KHACHHANG_ID = KH.KHACHHANG_ID
WHERE DH.TRANGTHAI = N'Chờ xác nhận'; -- Giả định trạng thái 'CHỜ XÁC NHẬN' là chưa xử lý

-- Mở con trỏ
OPEN DonHangChuaXuLy_Cursor;
FETCH NEXT FROM DonHangChuaXuLy_Cursor INTO @DonHangID, @KhachHangTen, @NgayTaoDon, @TrangThaiDon;
WHILE @@FETCH_STATUS = 0
BEGIN
    PRINT N'Mã đơn hàng: ' + CAST(@DonHangID AS NVARCHAR) + N' | Khách hàng: ' +
	@KhachHangTen + N' | Ngày tạo: ' + CONVERT(NVARCHAR, @NgayTaoDon, 120);
    FETCH NEXT FROM DonHangChuaXuLy_Cursor INTO @DonHangID, @KhachHangTen, @NgayTaoDon, @TrangThaiDon;
END;

CLOSE DonHangChuaXuLy_Cursor;
DEALLOCATE DonHangChuaXuLy_Cursor;
GO

--2/Giảm 5% giá các món

GO
DECLARE @MONAN_ID VARCHAR(20), @GIA BIGINT;

DECLARE MonCursor CURSOR FOR
SELECT MONAN_ID, GIA FROM MONAN WHERE TRANGTHAI = N'Còn';

OPEN MonCursor;
FETCH NEXT FROM MonCursor INTO @MONAN_ID, @GIA;

WHILE @@FETCH_STATUS = 0
BEGIN
    UPDATE MONAN
    SET GIA = @GIA * 0.95
    WHERE MONAN_ID = @MONAN_ID;

    FETCH NEXT FROM MonCursor INTO @MONAN_ID, @GIA;
END;

CLOSE MonCursor;
DEALLOCATE MonCursor;

GO

--Kiểm thử
SELECT * FROM MONAN

--3/Duyệt các mã khuyến mãi đã hết hạn
DECLARE @MaKM VARCHAR(20), 
        @NgayKT DATE,
        @TrangThai NVARCHAR(50);

DECLARE km_cursor CURSOR FOR
SELECT KHUYENMAI_ID, NGAY_KT, TRANGTHAI
FROM KHUYENMAI;

OPEN km_cursor;
FETCH NEXT FROM km_cursor INTO @MaKM, @NgayKT, @TrangThai;

WHILE @@FETCH_STATUS = 0
BEGIN
    -- Nếu ngày kết thúc nhỏ hơn hôm nay
    -- và trạng thái hiện tại là 'Còn hạn' hoặc NULL
    IF (@NgayKT < GETDATE()) AND 
       (@TrangThai IS NULL OR @TrangThai = N'Còn hạn')
    BEGIN
        UPDATE KHUYENMAI
        SET TRANGTHAI = N'Hết hạn'
        WHERE KHUYENMAI_ID = @MaKM;

        PRINT N'Đã cập nhật khuyến mãi ' + @MaKM + N' sang trạng thái Hết hạn.';
    END
    FETCH NEXT FROM km_cursor INTO @MaKM, @NgayKT, @TrangThai;
END
CLOSE km_cursor;
DEALLOCATE km_cursor;
GO
--4/In các mã giảm giá đã hết hạn
DECLARE @MaKM VARCHAR(20), @NgayKT DATE;
DECLARE km_cursor CURSOR FOR
SELECT KHUYENMAI_ID, NGAY_KT 
FROM KHUYENMAI
OPEN km_cursor;
FETCH NEXT FROM km_cursor INTO @MaKM, @NgayKT;

WHILE @@FETCH_STATUS = 0
BEGIN
    IF @NgayKT < GETDATE()
    BEGIN
        PRINT N'Khuyến mãi đã hết hạn: ' + @MaKM;
    END
    FETCH NEXT FROM km_cursor INTO @MaKM, @NgayKT;
END

CLOSE km_cursor;
DEALLOCATE km_cursor;

--5/ Duyệt tất cả đơn đang giao, in chi tiết món
GO
DECLARE @DonHangID VARCHAR(20), @KhachHang NVARCHAR(50), @MonAn NVARCHAR(50), @SoLuong INT;

DECLARE DonDangGiao_Cursor CURSOR FOR
SELECT DH.DONHANG_ID, KH.HOTEN, M.TENMON, CT.SOLUONG
FROM DONHANG DH
JOIN KHACHHANG KH ON DH.KHACHHANG_ID = KH.KHACHHANG_ID
JOIN CT_DONHANG CT ON DH.DONHANG_ID = CT.DONHANG_ID
JOIN MONAN M ON CT.MONAN_ID = M.MONAN_ID
WHERE DH.TRANGTHAI = N'Đang giao';

OPEN DonDangGiao_Cursor;
FETCH NEXT FROM DonDangGiao_Cursor INTO @DonHangID, @KhachHang, @MonAn, @SoLuong;

WHILE @@FETCH_STATUS = 0
BEGIN
    SELECT @DonHangID AS DonHangID, @KhachHang AS KhachHang, @MonAn AS MonAn, @SoLuong AS SoLuong;
    FETCH NEXT FROM DonDangGiao_Cursor INTO @DonHangID, @KhachHang, @MonAn, @SoLuong;
END;

CLOSE DonDangGiao_Cursor;
DEALLOCATE DonDangGiao_Cursor;

SELECT DH.DONHANG_ID, KH.HOTEN, M.TENMON, CT.SOLUONG
FROM DONHANG DH
JOIN KHACHHANG KH ON DH.KHACHHANG_ID = KH.KHACHHANG_ID
JOIN CT_DONHANG CT ON DH.DONHANG_ID = CT.DONHANG_ID
JOIN MONAN M ON CT.MONAN_ID = M.MONAN_ID
WHERE DH.TRANGTHAI = N'Đang giao';

select *from DONHANG
----------------------------------Giao dịch xử lý dữ liệu - Transaction--------------------------------

--1/Duyệt các đơn hàng chưa xử lý

CREATE TABLE LOG_TRANGTHAI_DONHANG (
    LOG_ID INT IDENTITY(1,1) PRIMARY KEY,
    DONHANG_ID VARCHAR(20) NOT NULL,
    TRANGTHAI_CU NVARCHAR(100),
    TRANGTHAI_MOI NVARCHAR(100) NOT NULL,
    NGAY_CAPNHAT DATETIME DEFAULT GETDATE(),
    GHICHU NVARCHAR(200) NULL
);
GO
CREATE OR ALTER PROCEDURE sp_CapNhatTrangThaiThanhToan
    @DonHangID VARCHAR(20),
    @TrangThaiThanhToanMoi NVARCHAR(50), 
    @TrangThaiDonHangMoi NVARCHAR(100) = NULL 
AS
BEGIN
    BEGIN TRANSACTION;

    BEGIN TRY         -- Cập nhật bảng THANHTOAN
        UPDATE THANHTOAN
        SET TRANGTHAI = @TrangThaiThanhToanMoi,
            NGAY_TT = CASE 
                          WHEN @TrangThaiThanhToanMoi = N'THANH_CONG' THEN GETDATE() 
                          ELSE NGAY_TT 
                      END
        WHERE DONHANG_ID = @DonHangID;
        IF @@ROWCOUNT = 0
        BEGIN
            RAISERROR(N'Không tìm thấy thông tin thanh toán cho Đơn hàng ID %s.', 16, 1, @DonHangID);
        END
        IF @TrangThaiDonHangMoi IS NOT NULL         -- Nếu có truyền trạng thái đơn hàng mới
        BEGIN
            DECLARE @TrangThaiCu NVARCHAR(100);
            SELECT @TrangThaiCu = TRANGTHAI             -- Lấy trạng thái cũ để ghi log
            FROM DONHANG 
            WHERE DONHANG_ID = @DonHangID;
            UPDATE DONHANG            -- Cập nhật trạng thái đơn hàng
            SET TRANGTHAI = @TrangThaiDonHangMoi
            WHERE DONHANG_ID = @DonHangID;
            INSERT INTO LOG_TRANGTHAI_DONHANG (DONHANG_ID, TRANGTHAI_CU, TRANGTHAI_MOI, GHICHU)  -- Ghi log lại
            VALUES (@DonHangID, @TrangThaiCu, @TrangThaiDonHangMoi, N'Cập nhật thông qua sp_CapNhatTrangThaiThanhToan');
        END
        COMMIT TRANSACTION;
        SELECT N'Cập nhật trạng thái thanh toán và đơn hàng thành công.' AS KetQua;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        THROW;
        RETURN;
    END CATCH
END;
GO

--Kiểm thử
EXEC sp_CapNhatTrangThaiThanhToan 'DH001', N'THANH_CONG',N'Chờ xác nhận';
SELECT * FROM LOG_TRANGTHAI_DONHANG;
GO

--2/Cập nhật thông tin khi hủy đơn hàng

GO
IF OBJECT_ID('LOG_DONHANG', 'U') IS NULL
BEGIN
    CREATE TABLE LOG_DONHANG (
        LOG_ID INT IDENTITY PRIMARY KEY,
        DONHANG_ID NVARCHAR(20),
        NGAY_THAYDOI DATETIME DEFAULT GETDATE(),
        HANHDONG NVARCHAR(50),
        GHICHU NVARCHAR(200)
    );
END
GO
CREATE OR ALTER PROCEDURE SP_HuyDonHang
    @DONHANG_ID NVARCHAR(20),
    @GhiChu NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;

    BEGIN TRY        -- Kiểm tra đơn hàng có tồn tại không
        IF NOT EXISTS (SELECT 1 FROM DONHANG WHERE DONHANG_ID = @DONHANG_ID)
        BEGIN
            RAISERROR(N'Không tìm thấy đơn hàng có mã %s.', 16, 1, @DONHANG_ID);
            ROLLBACK TRANSACTION;
            RETURN;
        END        -- Cập nhật trạng thái đơn hàng
        UPDATE DONHANG
        SET TRANGTHAI = N'ĐÃ HỦY'
        WHERE DONHANG_ID = @DONHANG_ID;
        UPDATE M                  -- Hoàn lại số lượng món ăn
        SET M.SOLUONG = M.SOLUONG + C.SOLUONG
        FROM MONAN M
        INNER JOIN CT_DONHANG C ON M.MONAN_ID = C.MONAN_ID
        WHERE C.DONHANG_ID = @DONHANG_ID;
        INSERT INTO LOG_DONHANG (DONHANG_ID, HANHDONG, GHICHU)       -- Ghi log
        VALUES (@DONHANG_ID, N'HỦY ĐƠN HÀNG', ISNULL(@GhiChu, N'Khách hàng hủy đơn hàng'));
        COMMIT TRANSACTION;
        PRINT N'Đơn hàng ' + @DONHANG_ID + N' đã được hủy thành công và hoàn lại số lượng món.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        PRINT N'Lỗi khi hủy đơn hàng: ' + @ErrorMessage;
    END CATCH
END;
GO
--Kiểm thử
EXEC SP_HuyDonHang 'DH001', N'Hủy do khách hàng đổi ý';
SELECT DONHANG_ID, TRANGTHAI FROM DONHANG WHERE DONHANG_ID = 'DH001';
SELECT MONAN_ID, TENMON, SOLUONG FROM MONAN;
SELECT * FROM LOG_DONHANG WHERE DONHANG_ID = 'DH001';

--3/ Ghị lại lịch sử trạng thái thanh toán 
IF OBJECT_ID('LOG_THANHTOAN', 'U') IS NOT NULL
    DROP TABLE LOG_THANHTOAN;
GO
CREATE TABLE LOG_THANHTOAN (
    LOG_ID INT IDENTITY PRIMARY KEY,
    THANHTOAN_ID VARCHAR(20),
    TRANGTHAI_CU NVARCHAR(50),
    TRANGTHAI_MOI NVARCHAR(50),
    NGAY_THAYDOI DATETIME DEFAULT GETDATE(),
    HANHDONG NVARCHAR(50),
    GHICHU NVARCHAR(200)
);
GO
CREATE PROCEDURE SP_CapNhatThanhToan
    @THANHTOAN_ID VARCHAR(20),
    @GhiChu NVARCHAR(200) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    BEGIN TRANSACTION;
    BEGIN TRY        -- Kiểm tra thanh toán tồn tại không
        IF NOT EXISTS (SELECT 1 FROM THANHTOAN WHERE THANHTOAN_ID = @THANHTOAN_ID)
        BEGIN
            RAISERROR(N'Không tìm thấy thanh toán có mã %s.', 16, 1, @THANHTOAN_ID);
            ROLLBACK TRANSACTION;
            RETURN;
        END
        DECLARE @TrangThaiCu NVARCHAR(50);
        DECLARE @TrangThaiMoi NVARCHAR(50) = N'Đã thanh toán';        -- Lấy trạng thái cũ
        SELECT @TrangThaiCu = TRANGTHAI
        FROM THANHTOAN
        WHERE THANHTOAN_ID = @THANHTOAN_ID;        -- Cập nhật thanh toán
        UPDATE THANHTOAN
        SET TRANGTHAI = @TrangThaiMoi,
            NGAY_TT = GETDATE()
        WHERE THANHTOAN_ID = @THANHTOAN_ID;        -- Ghi log trạng thái cũ và mới
        INSERT INTO LOG_THANHTOAN (THANHTOAN_ID, TRANGTHAI_CU, TRANGTHAI_MOI, HANHDONG, GHICHU)
        VALUES (@THANHTOAN_ID, @TrangThaiCu, @TrangThaiMoi, N'CẬP NHẬT TRẠNG THÁI HOÀN TẤT', ISNULL(@GhiChu, N'Thanh toán hoàn tất'));
        COMMIT TRANSACTION;
        PRINT N'Thanh toán ' + @THANHTOAN_ID + N' đã được cập nhật thành công.';
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        DECLARE @ErrorMessage NVARCHAR(4000) = ERROR_MESSAGE();
        PRINT N'Lỗi khi cập nhật thanh toán: ' + @ErrorMessage;
    END CATCH
END;
GO

----------------------Kiểm thử
EXEC SP_CapNhatThanhToan @THANHTOAN_ID = 'TT005', @GhiChu = N'Thanh toán qua cổng X';

SELECT * FROM LOG_THANHTOAN ORDER BY NGAY_THAYDOI DESC;

drop PROCEDURE SP_CapNhatThanhToan

--4/
IF OBJECT_ID('LOG_DONHANG', 'U') IS NULL
BEGIN
    CREATE TABLE LOG_DONHANG (
        LOG_ID INT IDENTITY PRIMARY KEY,
        DONHANG_ID NVARCHAR(20),
        NGAY_THAYDOI DATETIME DEFAULT GETDATE(),
        HANHDONG NVARCHAR(50),
        GHICHU NVARCHAR(200)
    );
END;
GO
GO
CREATE PROCEDURE SP_HuyMotMonTrongDon
    @DONHANG_ID VARCHAR(20),
    @MONAN_ID VARCHAR(20),
    @SoLuongHuy INT,
    @GhiChu NVARCHAR(200) = NULL
AS
BEGIN
    BEGIN TRANSACTION;
    BEGIN TRY        -- Kiểm tra món trong đơn có đủ số lượng
        DECLARE @SoLuongTrongDon INT;
        SELECT @SoLuongTrongDon = SOLUONG
        FROM CT_DONHANG
        WHERE DONHANG_ID = @DONHANG_ID AND MONAN_ID = @MONAN_ID;
        IF @SoLuongTrongDon IS NULL
        BEGIN
            RAISERROR(N'Món không tồn tại trong đơn hàng.',16,1);
            ROLLBACK TRANSACTION;
            RETURN;
        END
        IF @SoLuongHuy > @SoLuongTrongDon
        BEGIN
            RAISERROR(N'Số lượng hủy lớn hơn số lượng hiện có.',16,1);
            ROLLBACK TRANSACTION;
            RETURN;
        END
        UPDATE CT_DONHANG        -- Trừ số lượng món trong CT_DONHANG
        SET SOLUONG = SOLUONG - @SoLuongHuy
        WHERE DONHANG_ID = @DONHANG_ID AND MONAN_ID = @MONAN_ID;
        UPDATE MONAN        -- Hoàn lại số lượng món trong MONAN
        SET SOLUONG = SOLUONG + @SoLuongHuy
        WHERE MONAN_ID = @MONAN_ID;
        DELETE FROM CT_DONHANG        -- Nếu món đã hết trong đơn, xóa chi tiết
        WHERE DONHANG_ID = @DONHANG_ID AND MONAN_ID = @MONAN_ID AND SOLUONG = 0;
        INSERT INTO LOG_DONHANG (DONHANG_ID, HANHDONG, GHICHU)        -- Ghi log vào bảng riêng (có thể dùng bảng LOG_DONHANG)
        VALUES (@DONHANG_ID, N'HỦY MÓN', ISNULL(@GhiChu, N'Hủy ' + CAST(@SoLuongHuy AS NVARCHAR) + N' món ' + @MONAN_ID));
        COMMIT TRANSACTION;
        PRINT N'Đã hủy món ' + @MONAN_ID + N' trong đơn ' + @DONHANG_ID;
    END TRY
    BEGIN CATCH
        IF @@TRANCOUNT > 0
            ROLLBACK TRANSACTION;
        DECLARE @Error NVARCHAR(4000) = ERROR_MESSAGE();
        PRINT N'Lỗi: ' + @Error;
    END CATCH
END;
GO

-- Kiểm thử
EXEC SP_HuyMotMonTrongDon 'DH001','M005',1,N'Hủy 1 món gỏi cuốn';
SELECT * FROM CT_DONHANG WHERE DONHANG_ID = 'DH001';
SELECT * FROM MONAN WHERE MONAN_ID = 'M003';
SELECT * FROM LOG_DONHANG;

--------------------------------------------------------------------------------------------------------------------------------------

-- TẠO LOGIN
USE QL_GIAOHANG;
GO
CREATE LOGIN Login_KhachHang WITH PASSWORD='KH@123', CHECK_POLICY=ON;
CREATE LOGIN Login_NhaHang  WITH PASSWORD='NH@123', CHECK_POLICY=ON;
CREATE LOGIN Login_QuanTri  WITH PASSWORD='QT@123', CHECK_POLICY=ON;
CREATE LOGIN Login_GiaoHang WITH PASSWORD='GH@123', CHECK_POLICY=ON;
GO

USE QL_GIAOHANG;
GO
-- TẠO User
CREATE USER User_KhachHang FOR LOGIN Login_KhachHang;
CREATE USER User_NhaHang   FOR LOGIN Login_NhaHang;
CREATE USER User_QuanTri   FOR LOGIN Login_QuanTri;
CREATE USER User_GiaoHang  FOR LOGIN Login_GiaoHang;
GO


  --- PHÂN QUYỀN CHO KHÁCH HÀNG--
  USE QL_GIAOHANG;
GO
  --- Chỉ xem và tạo đơn hàng, thanh toán--

-- Các bảng được xem
GRANT SELECT ON ROLE      TO User_KhachHang;
GRANT SELECT ON KHACHHANG TO User_KhachHang;
GRANT SELECT ON NHAHANG   TO User_KhachHang;
GRANT SELECT ON DANHMUC   TO User_KhachHang;
GRANT SELECT ON MONAN     TO User_KhachHang;
GRANT SELECT ON KHUYENMAI TO User_KhachHang;

-- Được tạo đơn hàng + chi tiết
GRANT SELECT, INSERT ON DONHANG    TO User_KhachHang;
GRANT SELECT, INSERT ON CT_DONHANG TO User_KhachHang;

-- Thanh toán
GRANT SELECT, INSERT ON THANHTOAN TO User_KhachHang;

-- Đánh giá
GRANT SELECT, INSERT ON DANHGIA TO User_KhachHang;


--- PHÂN QUYỀN CHO NHÀ HÀNG

---Quản lý danh mục, món ăn, xem đơn hàng
-- Xem thông tin khách
GRANT SELECT ON KHACHHANG TO User_NhaHang;

-- Quản lý danh mục
GRANT SELECT, INSERT, UPDATE ON DANHMUC TO User_NhaHang;

-- Quản lý món ăn
GRANT SELECT, INSERT, UPDATE ON MONAN TO User_NhaHang;

-- Xem đơn hàng đặt tại nhà hàng
GRANT SELECT ON DONHANG    TO User_NhaHang;
GRANT SELECT ON CT_DONHANG TO User_NhaHang;

-- Xem thanh toán
GRANT SELECT ON THANHTOAN TO User_NhaHang;

-- Xem đánh giá
GRANT SELECT ON DANHGIA TO User_NhaHang;

-- PHÂN QUYỀN CHO GIAO HÀNG
---Chỉ xem đơn hàng, khách hàng, nhà hàng
-- Xem đơn hàng
GRANT SELECT ON DONHANG    TO User_GiaoHang;
GRANT SELECT ON CT_DONHANG TO User_GiaoHang;

-- Xem thông tin khách + nhà hàng
GRANT SELECT ON KHACHHANG TO User_GiaoHang;
GRANT SELECT ON NHAHANG   TO User_GiaoHang;

-- Xem thanh toán
GRANT SELECT ON THANHTOAN TO User_GiaoHang;
 ---QUẢN TRỊ VIÊN — FULL QUYỀN

ALTER ROLE db_owner ADD MEMBER User_QuanTri;
--- KIỂM TRA LOGIN, USER, QUYỀN
-- Login
SELECT name, type_desc, create_date
FROM sys.server_principals
WHERE name LIKE 'Login_%';

-- User trong database
SELECT name, type_desc, create_date
FROM sys.database_principals
WHERE name LIKE 'User_%';

-- Kiểm tra role-member
SELECT dp1.name AS RoleName, dp2.name AS UserName
FROM sys.database_role_members drm
JOIN sys.database_principals dp1 ON drm.role_principal_id = dp1.principal_id
JOIN sys.database_principals dp2 ON drm.member_principal_id = dp2.principal_id;


--- XÓA LOGIN VÀ USER
USE QL_GIAOHANG;
GO
DROP USER IF EXISTS User_KhachHang;
DROP USER IF EXISTS User_NhaHang;
DROP USER IF EXISTS User_QuanTri;
DROP USER IF EXISTS User_GiaoHang;
GO

USE master;
GO

IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_KhachHang')
    DROP LOGIN Login_KhachHang;

IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_NhaHang')
    DROP LOGIN Login_NhaHang;

IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_QuanTri')
    DROP LOGIN Login_QuanTri;

IF EXISTS (SELECT * FROM sys.server_principals WHERE name = 'Login_GiaoHang')
    DROP LOGIN Login_GiaoHang;
GO
--------------------------------------------------------------------------------------------------------

--- Tạo ROLE
USE QL_GIAOHANG;
GO
CREATE ROLE role_admin;       
CREATE ROLE role_nhahang;      
CREATE ROLE role_khachhang;    
CREATE ROLE role_giaohang;

------------------------------------------------------------
-- Cấp quyền cho từng ROLE
USE QL_GIAOHANG;
GO
-- ADMIN: toàn quyền trên tất cả bảng
GRANT SELECT, INSERT, UPDATE, DELETE ON KHACHHANG  TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON NHAHANG    TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON DANHMUC    TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON MONAN      TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON KHUYENMAI  TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON DONHANG    TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON CT_DONHANG TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON THANHTOAN  TO role_admin;
GRANT SELECT, INSERT, UPDATE, DELETE ON DANHGIA    TO role_admin;

ALTER ROLE db_owner ADD MEMBER role_admin;

--------------------- KHÁCH HÀNG

-- Xem thông tin
GRANT SELECT ON KHACHHANG TO role_khachhang;
GRANT SELECT ON NHAHANG   TO role_khachhang;
GRANT SELECT ON DANHMUC   TO role_khachhang;
GRANT SELECT ON MONAN     TO role_khachhang;
GRANT SELECT ON KHUYENMAI TO role_khachhang;
-- Tạo đơn hàng
GRANT SELECT, INSERT ON DONHANG    TO role_khachhang;
GRANT SELECT, INSERT ON CT_DONHANG TO role_khachhang;
-- Thanh toán
GRANT SELECT, INSERT ON THANHTOAN TO role_khachhang;
-- Đánh giá
GRANT SELECT, INSERT ON DANHGIA   TO role_khachhang;

------------------ NHÀ HÀNG

-- Xem khách hàng
GRANT SELECT ON KHACHHANG TO role_nhahang;
-- Quản lý danh mục
GRANT SELECT, INSERT, UPDATE ON DANHMUC TO role_nhahang;
-- Quản lý món ăn
GRANT SELECT, INSERT, UPDATE ON MONAN TO role_nhahang;
-- Xem đơn hàng & chi tiết
GRANT SELECT ON DONHANG    TO role_nhahang;
GRANT SELECT ON CT_DONHANG TO role_nhahang;
-- Xem thanh toán
GRANT SELECT ON THANHTOAN TO role_nhahang;
-- Xem đánh giá
GRANT SELECT ON DANHGIA   TO role_nhahang;

--------------------- GIAO HÀNG
-- Xem đơn hàng & chi tiết
GRANT SELECT ON DONHANG    TO role_giaohang;
GRANT SELECT ON CT_DONHANG TO role_giaohang;
-- Xem khách hàng + nhà hàng
GRANT SELECT ON KHACHHANG TO role_giaohang;
GRANT SELECT ON NHAHANG   TO role_giaohang;
-- Xem thanh toán
GRANT SELECT ON THANHTOAN TO role_giaohang;

---------------------------GÁN USER VÀO ROLE
USE QL_GIAOHANG;
GO
ALTER ROLE role_khachhang ADD MEMBER User_KhachHang;
ALTER ROLE role_nhahang   ADD MEMBER User_NhaHang;
ALTER ROLE role_giaohang  ADD MEMBER User_GiaoHang;
ALTER ROLE role_admin     ADD MEMBER User_QuanTri;

--------------------------------------------------------------Lịch trình sao lưu dữ liệu
--Lưu vào thư mục: D:\SQL_BACKUP\QL_GIAOHANG\FULL\

--FULL BACKUP – Thứ 2 (22:00) + Chủ Nhật (23:59)
BACKUP DATABASE QL_GIAOHANG
TO DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\FULL\MON_SUN.bak'
WITH INIT, COMPRESSION, CHECKSUM, STATS = 5;

--DIFFERENTIAL BACKUP – 02:00 (Thứ 3 → CN)
BACKUP DATABASE QL_GIAOHANG
TO DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\DIFF\TUE_TO_SUN.bak'
WITH DIFFERENTIAL, INIT, COMPRESSION, CHECKSUM, STATS = 5;

--LOG BACKUP – mỗi 1 giờ
BACKUP LOG QL_GIAOHANG
TO DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\LOG\LOGBK_HOUR.trn'
WITH INIT, COMPRESSION, CHECKSUM, STATS = 5;

--PHỤC HỒI SAO LƯU

--TAIL-LOG-BACKUP
USE master;
BACKUP LOG QL_GIAOHANG
TO DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\LOG\TAIL_LOG.trn'
WITH NORECOVERY, CHECKSUM, STATS = 5;
GO

--PHỤC HỒI THEO CHUỖI

--PHỤC HỒI FULL BACKUP
RESTORE DATABASE QL_GIAOHANG
FROM DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\FULL\ MON_SUN.bak'
WITH NORECOVERY, REPLACE;
GO

--PHỤC HỒI DIFF BACKUP
RESTORE DATABASE QL_GIAOHANG
FROM DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\DIFF\ TUE_TO_SUN.bak'
WITH NORECOVERY;
GO

--PHỤC HỒI TOÀN BỘ LOG BACKUP

-- LOG BACKUP 1
RESTORE LOG QL_GIAOHANG
FROM DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\LOG\ LOGBK_HOUR.trn'
WITH FILE= 1, NORECOVERY;
GO


-- LOG BACKUP 2
RESTORE LOG QL_GIAOHANG
FROM DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\LOG\ LOGBK_HOUR.trn'
WITH FILE= 2, NORECOVERY;
GO



--TAIL-LOG
RESTORE LOG QL_GIAOHANG
FROM DISK = 'D:\SQL_BACKUP\QL_GIAOHANG\LOG\TAIL_LOG.trn'
WITH STOPAT = '2025-11-20T17:29:59', 
RECOVERY;
GO


--MỞ CSDL SỬ DỤNG
RESTORE DATABASE QL_GIAOHANG WITH RECOVERY;
GO


--KIỂM TRA DỮ LIỆU THEO NGÀY
SELECT TOP 10 *
FROM DONHANG
ORDER BY NGAY_TAO DESC;


--XEM LẠI CHUỖI BACKUP
SELECT database_name, type AS LoaiBackup, backup_start_date, physical_device_name
FROM msdb.dbo.backupset bs
JOIN msdb.dbo.backupmediafamily mf ON bs.media_set_id = mf.media_set_id
WHERE database_name = 'QL_GIAOHANG'
ORDER BY backup_start_date DESC;


