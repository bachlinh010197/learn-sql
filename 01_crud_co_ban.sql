-- ============================================
-- 📖 BÀI 1: CÁC LỆNH CRUD CƠ BẢN
-- ============================================
-- CRUD = Create (Thêm), Read (Đọc), Update (Sửa), Delete (Xóa)
-- Đây là 4 thao tác cơ bản nhất khi làm việc với database.
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. CREATE (INSERT) — Thêm dữ liệu
-- ============================================

-- Cách 1: Thêm 1 bản ghi, chỉ định đầy đủ các cột
INSERT INTO nhan_vien (ho_ten, email, ngay_sinh, gioi_tinh, luong, ngay_vao_lam, phong_ban_id, chuc_vu)
VALUES ('Nguyễn Thị Test', 'test@company.com', '1999-01-01', 'Nữ', 13000000, '2025-03-01', 1, 'Nhân viên');

-- Cách 2: Thêm nhiều bản ghi cùng lúc
INSERT INTO san_pham (ten_sp, danh_muc, gia, so_luong_ton) VALUES
('Webcam Logitech C920', 'Phụ kiện', 1800000, 40),
('Loa Bluetooth JBL', 'Phụ kiện', 3500000, 25);

-- Cách 3: Thêm và trả về bản ghi vừa thêm (đặc biệt của PostgreSQL!)
INSERT INTO phong_ban (ten_phong, mo_ta)
VALUES ('Marketing', 'Phòng tiếp thị và quảng cáo')
RETURNING *;

-- ============================================
-- 🔹 2. READ (SELECT) — Đọc dữ liệu
-- ============================================

-- Lấy tất cả dữ liệu
SELECT * FROM nhan_vien;

-- Lấy các cột cụ thể
SELECT ho_ten, email, luong FROM nhan_vien;

-- Đặt bí danh (alias) cho cột
SELECT 
    ho_ten AS "Họ và tên",
    luong AS "Lương (VND)",
    chuc_vu AS "Chức vụ"
FROM nhan_vien;

-- Tính toán trong SELECT
SELECT 
    ho_ten,
    luong AS luong_thang,
    luong * 12 AS luong_nam,
    luong * 13 AS luong_nam_co_thuong
FROM nhan_vien;

-- Lấy giá trị duy nhất (không trùng)
SELECT DISTINCT gioi_tinh FROM nhan_vien;
SELECT DISTINCT chuc_vu FROM nhan_vien;
SELECT DISTINCT danh_muc FROM san_pham;

-- ============================================
-- 🔹 3. UPDATE — Cập nhật dữ liệu
-- ============================================

-- ⚠️ LUÔN dùng WHERE khi UPDATE để tránh sửa toàn bộ bảng!

-- Cập nhật 1 bản ghi
UPDATE nhan_vien
SET luong = 20000000
WHERE email = 'test@company.com';

-- Cập nhật nhiều cột cùng lúc
UPDATE nhan_vien
SET luong = 15000000,
    chuc_vu = 'Senior'
WHERE email = 'test@company.com';

-- Cập nhật dựa trên giá trị hiện tại (tăng lương 10%)
UPDATE nhan_vien
SET luong = luong * 1.1
WHERE phong_ban_id = 1;

-- Cập nhật và xem kết quả (PostgreSQL đặc biệt!)
UPDATE nhan_vien
SET luong = luong * 1.05
WHERE chuc_vu = 'Trưởng phòng'
RETURNING ho_ten, luong;

-- ============================================
-- 🔹 4. DELETE — Xóa dữ liệu
-- ============================================

-- ⚠️ LUÔN dùng WHERE khi DELETE để tránh xóa toàn bộ bảng!

-- Xóa 1 bản ghi
DELETE FROM nhan_vien
WHERE email = 'test@company.com';

-- Xóa sản phẩm vừa thêm
DELETE FROM san_pham
WHERE ten_sp IN ('Webcam Logitech C920', 'Loa Bluetooth JBL');

-- Xóa phòng ban vừa thêm
DELETE FROM phong_ban
WHERE ten_phong = 'Marketing';

-- Xóa và xem bản ghi đã xóa
DELETE FROM san_pham
WHERE ten_sp = 'Webcam Logitech C920'
RETURNING *;

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Thêm 2 sản phẩm mới vào bảng san_pham
--         (tự nghĩ tên, danh mục, giá, số lượng)

-- Bài 2: Hiển thị tên, email và lương của tất cả nhân viên

-- Bài 3: Tăng lương 500,000 VND cho nhân viên có id = 6

-- Bài 4: Hiển thị tất cả danh mục sản phẩm (không trùng lặp)

-- Bài 5: Xóa sản phẩm bạn vừa thêm ở Bài 1

-- 💡 Mẹo: Dùng RETURNING * sau INSERT/UPDATE/DELETE để xem kết quả ngay!
