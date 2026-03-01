-- ============================================
-- 📖 BÀI 4: GROUP BY & HAVING
-- ============================================
-- Nhóm dữ liệu và lọc theo nhóm
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. GROUP BY — Nhóm dữ liệu
-- ============================================

-- Đếm nhân viên theo phòng ban
SELECT phong_ban_id, COUNT(*) AS so_nhan_vien
FROM nhan_vien
GROUP BY phong_ban_id
ORDER BY phong_ban_id;

-- Đếm nhân viên theo giới tính
SELECT gioi_tinh, COUNT(*) AS so_luong
FROM nhan_vien
GROUP BY gioi_tinh;

-- Đếm nhân viên theo chức vụ
SELECT chuc_vu, COUNT(*) AS so_luong
FROM nhan_vien
GROUP BY chuc_vu;

-- Đếm sản phẩm theo danh mục
SELECT danh_muc, COUNT(*) AS so_san_pham
FROM san_pham
GROUP BY danh_muc
ORDER BY so_san_pham DESC;

-- ============================================
-- 🔹 2. GROUP BY + Hàm tổng hợp
-- ============================================

-- Lương trung bình theo phòng ban
SELECT 
    phong_ban_id,
    ROUND(AVG(luong), 0) AS luong_tb,
    MIN(luong) AS luong_min,
    MAX(luong) AS luong_max
FROM nhan_vien
GROUP BY phong_ban_id
ORDER BY luong_tb DESC;

-- Tổng lương theo phòng ban
SELECT 
    phong_ban_id,
    COUNT(*) AS so_nv,
    SUM(luong) AS tong_luong
FROM nhan_vien
GROUP BY phong_ban_id
ORDER BY tong_luong DESC;

-- Thống kê sản phẩm theo danh mục
SELECT 
    danh_muc,
    COUNT(*) AS so_sp,
    ROUND(AVG(gia), 0) AS gia_tb,
    SUM(so_luong_ton) AS tong_ton_kho
FROM san_pham
GROUP BY danh_muc
ORDER BY gia_tb DESC;

-- Đếm đơn hàng theo trạng thái
SELECT 
    trang_thai,
    COUNT(*) AS so_don,
    SUM(tong_tien) AS tong_gia_tri
FROM don_hang
GROUP BY trang_thai;

-- ============================================
-- 🔹 3. GROUP BY theo nhiều cột
-- ============================================

-- Đếm nhân viên theo phòng ban VÀ giới tính
SELECT 
    phong_ban_id,
    gioi_tinh,
    COUNT(*) AS so_luong
FROM nhan_vien
GROUP BY phong_ban_id, gioi_tinh
ORDER BY phong_ban_id, gioi_tinh;

-- Lương trung bình theo phòng ban VÀ chức vụ
SELECT 
    phong_ban_id,
    chuc_vu,
    ROUND(AVG(luong), 0) AS luong_tb
FROM nhan_vien
GROUP BY phong_ban_id, chuc_vu
ORDER BY phong_ban_id;

-- ============================================
-- 🔹 4. HAVING — Lọc sau khi nhóm
-- ============================================

-- ⚡ WHERE lọc TRƯỚC khi nhóm
-- ⚡ HAVING lọc SAU khi nhóm

-- Phòng ban có từ 3 nhân viên trở lên
SELECT phong_ban_id, COUNT(*) AS so_nv
FROM nhan_vien
GROUP BY phong_ban_id
HAVING COUNT(*) >= 3;

-- Danh mục có tổng tồn kho > 50
SELECT danh_muc, SUM(so_luong_ton) AS tong_ton
FROM san_pham
GROUP BY danh_muc
HAVING SUM(so_luong_ton) > 50;

-- Phòng ban có lương trung bình > 16 triệu
SELECT 
    phong_ban_id,
    ROUND(AVG(luong), 0) AS luong_tb
FROM nhan_vien
GROUP BY phong_ban_id
HAVING AVG(luong) > 16000000
ORDER BY luong_tb DESC;

-- ============================================
-- 🔹 5. WHERE + GROUP BY + HAVING kết hợp
-- ============================================

-- Phòng ban có lương TB > 15 triệu (chỉ tính nhân viên đang làm)
SELECT 
    phong_ban_id,
    COUNT(*) AS so_nv,
    ROUND(AVG(luong), 0) AS luong_tb
FROM nhan_vien
WHERE trang_thai = 'Đang làm'       -- Lọc TRƯỚC khi nhóm
GROUP BY phong_ban_id
HAVING AVG(luong) > 15000000        -- Lọc SAU khi nhóm
ORDER BY luong_tb DESC;

-- Danh mục phụ kiện có giá TB > 3 triệu, tồn kho > 50
SELECT 
    danh_muc,
    COUNT(*) AS so_sp,
    ROUND(AVG(gia), 0) AS gia_tb,
    SUM(so_luong_ton) AS tong_ton
FROM san_pham
WHERE gia > 1000000                  -- Chỉ xét SP giá > 1 triệu
GROUP BY danh_muc
HAVING SUM(so_luong_ton) > 50       -- Danh mục tồn kho > 50
ORDER BY tong_ton DESC;

-- ============================================
-- 📌 THỨ TỰ THỰC THI CÂU LỆNH SQL
-- ============================================
-- 1. FROM      → Chọn bảng
-- 2. WHERE     → Lọc từng dòng
-- 3. GROUP BY  → Nhóm các dòng
-- 4. HAVING    → Lọc theo nhóm
-- 5. SELECT    → Chọn cột hiển thị
-- 6. ORDER BY  → Sắp xếp
-- 7. LIMIT     → Giới hạn kết quả

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Đếm số dự án theo trạng thái

-- Bài 2: Tính tổng lương theo giới tính

-- Bài 3: Tìm phòng ban có tổng lương > 30 triệu

-- Bài 4: Đếm số nhân viên vào làm mỗi năm
--         (Gợi ý: dùng EXTRACT(YEAR FROM ngay_vao_lam))

-- Bài 5: Tìm danh mục sản phẩm có giá trung bình > 10 triệu

-- Bài 6: Tính lương trung bình theo phòng ban, chỉ xét nhân viên
--         có chức vụ 'Nhân viên', chỉ hiển thị phòng có >= 2 người
