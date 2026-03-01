-- ============================================
-- 📦 BÀI 0: THIẾT LẬP DATABASE MẪU
-- ============================================
-- Chạy file này đầu tiên để tạo database và dữ liệu mẫu
-- cho toàn bộ các bài học tiếp theo.

-- 🔹 Bước 1: Tạo database (chạy trong psql hoặc pgAdmin)
-- Lưu ý: Không thể chạy CREATE DATABASE trong transaction block
-- Hãy chạy lệnh này riêng:
CREATE DATABASE learn_sql;

-- 🔹 Bước 2: Kết nối vào database learn_sql rồi chạy các lệnh bên dưới
-- Trong psql: \c learn_sql

-- ============================================
-- TẠO CÁC BẢNG
-- ============================================

-- Bảng phòng ban
CREATE TABLE phong_ban (
    id SERIAL PRIMARY KEY,
    ten_phong VARCHAR(100) NOT NULL,
    mo_ta TEXT,
    ngay_thanh_lap DATE DEFAULT CURRENT_DATE
);

-- Bảng nhân viên
CREATE TABLE nhan_vien (
    id SERIAL PRIMARY KEY,
    ho_ten VARCHAR(100) NOT NULL,
    email VARCHAR(150) UNIQUE,
    so_dien_thoai VARCHAR(20),
    ngay_sinh DATE,
    gioi_tinh VARCHAR(10) CHECK (gioi_tinh IN ('Nam', 'Nữ', 'Khác')),
    luong DECIMAL(12, 2) DEFAULT 0,
    ngay_vao_lam DATE NOT NULL,
    phong_ban_id INTEGER REFERENCES phong_ban(id),
    chuc_vu VARCHAR(50) DEFAULT 'Nhân viên',
    trang_thai VARCHAR(20) DEFAULT 'Đang làm'
);

-- Bảng dự án
CREATE TABLE du_an (
    id SERIAL PRIMARY KEY,
    ten_du_an VARCHAR(200) NOT NULL,
    mo_ta TEXT,
    ngay_bat_dau DATE,
    ngay_ket_thuc DATE,
    ngan_sach DECIMAL(15, 2),
    trang_thai VARCHAR(30) DEFAULT 'Đang thực hiện'
);

-- Bảng phân công (nhân viên - dự án, quan hệ nhiều-nhiều)
CREATE TABLE phan_cong (
    id SERIAL PRIMARY KEY,
    nhan_vien_id INTEGER REFERENCES nhan_vien(id),
    du_an_id INTEGER REFERENCES du_an(id),
    vai_tro VARCHAR(50),
    ngay_phan_cong DATE DEFAULT CURRENT_DATE,
    UNIQUE(nhan_vien_id, du_an_id)
);

-- Bảng sản phẩm (dùng cho bài tập thêm)
CREATE TABLE san_pham (
    id SERIAL PRIMARY KEY,
    ten_sp VARCHAR(200) NOT NULL,
    danh_muc VARCHAR(100),
    gia DECIMAL(12, 2) NOT NULL CHECK (gia >= 0),
    so_luong_ton INTEGER DEFAULT 0,
    ngay_tao DATE DEFAULT CURRENT_DATE
);

-- Bảng đơn hàng
CREATE TABLE don_hang (
    id SERIAL PRIMARY KEY,
    nhan_vien_id INTEGER REFERENCES nhan_vien(id),
    ngay_dat DATE DEFAULT CURRENT_DATE,
    tong_tien DECIMAL(15, 2) DEFAULT 0,
    trang_thai VARCHAR(30) DEFAULT 'Chờ xử lý'
);

-- Bảng chi tiết đơn hàng
CREATE TABLE chi_tiet_don_hang (
    id SERIAL PRIMARY KEY,
    don_hang_id INTEGER REFERENCES don_hang(id),
    san_pham_id INTEGER REFERENCES san_pham(id),
    so_luong INTEGER NOT NULL CHECK (so_luong > 0),
    don_gia DECIMAL(12, 2) NOT NULL
);

-- ============================================
-- THÊM DỮ LIỆU MẪU
-- ============================================

-- Phòng ban
INSERT INTO phong_ban (ten_phong, mo_ta, ngay_thanh_lap) VALUES
('Kỹ thuật', 'Phòng phát triển phần mềm', '2020-01-15'),
('Kinh doanh', 'Phòng bán hàng và marketing', '2020-01-15'),
('Nhân sự', 'Quản lý nhân sự và tuyển dụng', '2020-03-01'),
('Tài chính', 'Quản lý tài chính và kế toán', '2020-03-01'),
('Thiết kế', 'Phòng thiết kế UI/UX', '2021-06-01');

-- Nhân viên
INSERT INTO nhan_vien (ho_ten, email, so_dien_thoai, ngay_sinh, gioi_tinh, luong, ngay_vao_lam, phong_ban_id, chuc_vu, trang_thai) VALUES
('Nguyễn Văn An',    'an.nguyen@company.com',    '0901234567', '1990-05-15', 'Nam',  25000000, '2020-02-01', 1, 'Trưởng phòng', 'Đang làm'),
('Trần Thị Bình',    'binh.tran@company.com',    '0912345678', '1992-08-22', 'Nữ',   18000000, '2020-03-15', 1, 'Nhân viên',    'Đang làm'),
('Lê Văn Cường',     'cuong.le@company.com',     '0923456789', '1988-12-01', 'Nam',  22000000, '2020-04-01', 2, 'Trưởng phòng', 'Đang làm'),
('Phạm Thị Dung',    'dung.pham@company.com',    '0934567890', '1995-03-10', 'Nữ',   15000000, '2021-01-10', 2, 'Nhân viên',    'Đang làm'),
('Hoàng Văn Em',     'em.hoang@company.com',     '0945678901', '1993-07-25', 'Nam',  20000000, '2020-06-01', 3, 'Trưởng phòng', 'Đang làm'),
('Ngô Thị Phương',   'phuong.ngo@company.com',   '0956789012', '1996-11-30', 'Nữ',   14000000, '2021-07-01', 1, 'Nhân viên',    'Đang làm'),
('Đỗ Văn Giang',     'giang.do@company.com',     '0967890123', '1991-01-18', 'Nam',  19000000, '2020-08-15', 4, 'Trưởng phòng', 'Đang làm'),
('Vũ Thị Hoa',       'hoa.vu@company.com',       '0978901234', '1994-09-05', 'Nữ',   16000000, '2022-01-10', 4, 'Nhân viên',    'Đang làm'),
('Bùi Văn Khang',    'khang.bui@company.com',    '0989012345', '1997-04-20', 'Nam',  13000000, '2022-06-01', 5, 'Nhân viên',    'Đang làm'),
('Lý Thị Lan',       'lan.ly@company.com',       '0990123456', '1993-06-12', 'Nữ',   17000000, '2021-03-01', 5, 'Trưởng phòng', 'Đang làm'),
('Trương Văn Minh',  'minh.truong@company.com',  '0901122334', '1989-02-28', 'Nam',  21000000, '2020-05-01', 1, 'Nhân viên',    'Đang làm'),
('Đinh Thị Ngọc',    'ngoc.dinh@company.com',    '0912233445', '1998-10-14', 'Nữ',   12000000, '2023-01-15', 2, 'Nhân viên',    'Đang làm'),
('Cao Văn Phúc',     'phuc.cao@company.com',     '0923344556', '1990-08-08', 'Nam',  16500000, '2021-09-01', 3, 'Nhân viên',    'Đang làm'),
('Mai Thị Quỳnh',    'quynh.mai@company.com',    '0934455667', '1995-12-25', 'Nữ',   15500000, '2022-03-01', 1, 'Nhân viên',    'Đang làm'),
('Tô Văn Sơn',       'son.to@company.com',       '0945566778', '1987-06-30', 'Nam',  23000000, '2020-02-15', 2, 'Nhân viên',    'Nghỉ việc');

-- Dự án
INSERT INTO du_an (ten_du_an, mo_ta, ngay_bat_dau, ngay_ket_thuc, ngan_sach, trang_thai) VALUES
('Website Thương mại điện tử', 'Xây dựng website bán hàng online', '2024-01-01', '2024-06-30', 500000000, 'Hoàn thành'),
('App Mobile Banking', 'Phát triển ứng dụng ngân hàng di động', '2024-03-01', '2024-12-31', 800000000, 'Đang thực hiện'),
('Hệ thống CRM', 'Quản lý quan hệ khách hàng', '2024-06-01', '2025-03-31', 350000000, 'Đang thực hiện'),
('Data Analytics Platform', 'Nền tảng phân tích dữ liệu', '2025-01-01', '2025-12-31', 600000000, 'Chưa bắt đầu'),
('AI Chatbot', 'Chatbot hỗ trợ khách hàng', '2024-09-01', '2025-06-30', 450000000, 'Đang thực hiện');

-- Phân công
INSERT INTO phan_cong (nhan_vien_id, du_an_id, vai_tro, ngay_phan_cong) VALUES
(1, 1, 'Tech Lead', '2024-01-01'),
(2, 1, 'Developer', '2024-01-01'),
(11, 1, 'Developer', '2024-01-15'),
(1, 2, 'Tech Lead', '2024-03-01'),
(6, 2, 'Developer', '2024-03-01'),
(14, 2, 'Developer', '2024-03-15'),
(2, 3, 'Developer', '2024-06-01'),
(11, 3, 'Developer', '2024-06-01'),
(3, 3, 'Project Manager', '2024-06-01'),
(9, 1, 'Designer', '2024-01-10'),
(10, 2, 'Designer', '2024-03-05'),
(9, 5, 'Designer', '2024-09-01'),
(1, 5, 'Tech Lead', '2024-09-01'),
(6, 5, 'Developer', '2024-09-15');

-- Sản phẩm
INSERT INTO san_pham (ten_sp, danh_muc, gia, so_luong_ton) VALUES
('Laptop Dell XPS 15', 'Laptop', 35000000, 25),
('iPhone 15 Pro Max', 'Điện thoại', 32000000, 50),
('Samsung Galaxy S24', 'Điện thoại', 25000000, 40),
('iPad Pro M2', 'Máy tính bảng', 28000000, 30),
('AirPods Pro 2', 'Phụ kiện', 6000000, 100),
('Bàn phím cơ Keychron K2', 'Phụ kiện', 2500000, 80),
('Màn hình Dell 27 inch', 'Màn hình', 8000000, 35),
('Chuột Logitech MX Master', 'Phụ kiện', 2200000, 60),
('MacBook Pro M3', 'Laptop', 45000000, 15),
('Tai nghe Sony WH-1000XM5', 'Phụ kiện', 7500000, 45);

-- Đơn hàng
INSERT INTO don_hang (nhan_vien_id, ngay_dat, tong_tien, trang_thai) VALUES
(3, '2025-01-10', 67000000, 'Hoàn thành'),
(4, '2025-01-15', 6000000, 'Hoàn thành'),
(3, '2025-02-01', 35000000, 'Hoàn thành'),
(12, '2025-02-10', 56000000, 'Đang giao'),
(4, '2025-02-20', 10200000, 'Đang giao'),
(3, '2025-03-01', 45000000, 'Chờ xử lý');

-- Chi tiết đơn hàng
INSERT INTO chi_tiet_don_hang (don_hang_id, san_pham_id, so_luong, don_gia) VALUES
(1, 1, 1, 35000000),
(1, 2, 1, 32000000),
(2, 5, 1, 6000000),
(3, 1, 1, 35000000),
(4, 3, 1, 25000000),
(4, 4, 1, 28000000),
(4, 8, 1, 2200000),
(5, 6, 2, 2500000),
(5, 5, 1, 6000000),
(6, 9, 1, 45000000);

-- ============================================
-- ✅ Kiểm tra dữ liệu
-- ============================================
SELECT 'phong_ban' AS bang, COUNT(*) AS so_ban_ghi FROM phong_ban
UNION ALL
SELECT 'nhan_vien', COUNT(*) FROM nhan_vien
UNION ALL
SELECT 'du_an', COUNT(*) FROM du_an
UNION ALL
SELECT 'phan_cong', COUNT(*) FROM phan_cong
UNION ALL
SELECT 'san_pham', COUNT(*) FROM san_pham
UNION ALL
SELECT 'don_hang', COUNT(*) FROM don_hang
UNION ALL
SELECT 'chi_tiet_don_hang', COUNT(*) FROM chi_tiet_don_hang;

-- 🎉 Hoàn thành! Giờ bạn có thể chuyển sang bài tiếp theo.
