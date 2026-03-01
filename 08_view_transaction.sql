-- ============================================
-- 📖 BÀI 8: VIEW & TRANSACTION
-- ============================================
-- View (bảng ảo), Transaction (giao dịch)
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- PHẦN A: VIEW — Bảng ảo
-- ============================================

-- 🔹 1. Tạo View cơ bản
-- ============================================

-- View = câu SELECT được lưu lại, dùng như một bảng

-- View danh sách nhân viên đầy đủ thông tin
CREATE VIEW v_nhan_vien_day_du AS
SELECT 
    nv.id,
    nv.ho_ten,
    nv.email,
    nv.gioi_tinh,
    nv.luong,
    nv.chuc_vu,
    nv.ngay_vao_lam,
    nv.trang_thai,
    pb.ten_phong
FROM nhan_vien nv
LEFT JOIN phong_ban pb ON nv.phong_ban_id = pb.id;

-- Sử dụng View giống như bảng thông thường
SELECT * FROM v_nhan_vien_day_du;
SELECT * FROM v_nhan_vien_day_du WHERE ten_phong = 'Kỹ thuật';
SELECT ten_phong, COUNT(*) FROM v_nhan_vien_day_du GROUP BY ten_phong;

-- 🔹 2. View thống kê
-- ============================================

-- View thống kê theo phòng ban
CREATE VIEW v_thong_ke_phong_ban AS
SELECT 
    pb.ten_phong,
    COUNT(nv.id) AS so_nhan_vien,
    COALESCE(ROUND(AVG(nv.luong), 0), 0) AS luong_tb,
    COALESCE(SUM(nv.luong), 0) AS tong_luong,
    COALESCE(MIN(nv.luong), 0) AS luong_min,
    COALESCE(MAX(nv.luong), 0) AS luong_max
FROM phong_ban pb
LEFT JOIN nhan_vien nv ON pb.id = nv.phong_ban_id
GROUP BY pb.ten_phong;

SELECT * FROM v_thong_ke_phong_ban ORDER BY tong_luong DESC;

-- View doanh thu đơn hàng chi tiết
CREATE VIEW v_chi_tiet_don_hang AS
SELECT 
    dh.id AS ma_don,
    nv.ho_ten AS nguoi_ban,
    dh.ngay_dat,
    sp.ten_sp,
    ct.so_luong,
    ct.don_gia,
    ct.so_luong * ct.don_gia AS thanh_tien,
    dh.trang_thai
FROM chi_tiet_don_hang ct
JOIN don_hang dh ON ct.don_hang_id = dh.id
JOIN nhan_vien nv ON dh.nhan_vien_id = nv.id
JOIN san_pham sp ON ct.san_pham_id = sp.id;

SELECT * FROM v_chi_tiet_don_hang;

-- 🔹 3. Sửa & Xóa View
-- ============================================

-- Sửa View (CREATE OR REPLACE)
CREATE OR REPLACE VIEW v_nhan_vien_day_du AS
SELECT 
    nv.id,
    nv.ho_ten,
    nv.email,
    nv.gioi_tinh,
    nv.luong,
    nv.luong * 12 AS luong_nam,     -- Thêm cột mới
    nv.chuc_vu,
    nv.ngay_vao_lam,
    nv.trang_thai,
    pb.ten_phong
FROM nhan_vien nv
LEFT JOIN phong_ban pb ON nv.phong_ban_id = pb.id;

-- Xóa View
-- DROP VIEW v_nhan_vien_day_du;

-- Xóa View nếu tồn tại (an toàn hơn)
-- DROP VIEW IF EXISTS v_nhan_vien_day_du;

-- ============================================
-- PHẦN B: TRANSACTION — Giao dịch
-- ============================================

-- 🔹 4. Transaction là gì?
-- ============================================
-- Transaction đảm bảo một nhóm lệnh SQL thực hiện TOÀN BỘ hoặc KHÔNG THỰC HIỆN gì
-- Tính chất ACID:
--   A (Atomicity)    : Tất cả hoặc không gì cả
--   C (Consistency)  : Dữ liệu luôn hợp lệ
--   I (Isolation)    : Các transaction không ảnh hưởng nhau
--   D (Durability)   : Khi COMMIT xong, dữ liệu được lưu vĩnh viễn

-- 🔹 5. Cú pháp Transaction
-- ============================================

-- Transaction thành công → COMMIT
BEGIN;  -- Bắt đầu transaction

    -- Giảm lương phòng kỹ thuật 500k
    UPDATE nhan_vien SET luong = luong - 500000
    WHERE phong_ban_id = 1;

    -- Tăng lương phòng kinh doanh 500k
    UPDATE nhan_vien SET luong = luong + 500000
    WHERE phong_ban_id = 2;

COMMIT;  -- Xác nhận thay đổi

-- Transaction thất bại → ROLLBACK
BEGIN;

    UPDATE nhan_vien SET luong = luong + 1000000
    WHERE id = 1;

    -- Ồ, nhầm rồi! Hủy toàn bộ thay đổi
ROLLBACK;  -- Hủy bỏ, quay về trạng thái trước BEGIN

-- 🔹 6. SAVEPOINT — Điểm lưu trong transaction
-- ============================================

BEGIN;

    UPDATE nhan_vien SET luong = luong + 100000 WHERE id = 1;
    SAVEPOINT diem_luu_1;  -- Tạo điểm lưu

    UPDATE nhan_vien SET luong = luong + 200000 WHERE id = 2;
    SAVEPOINT diem_luu_2;

    UPDATE nhan_vien SET luong = luong + 300000 WHERE id = 3;

    -- Hủy chỉ lệnh cuối (quay về diem_luu_2)
    ROLLBACK TO diem_luu_2;

    -- Hủy cả lệnh thứ 2 (quay về diem_luu_1)
    -- ROLLBACK TO diem_luu_1;

COMMIT;  -- Chỉ lưu thay đổi id=1 và id=2

-- 🔹 7. Ví dụ thực tế: Chuyển lương
-- ============================================

-- Chuyển 1 triệu từ nhân viên id=1 sang id=2
BEGIN;

    -- Trừ tiền người gửi
    UPDATE nhan_vien SET luong = luong - 1000000
    WHERE id = 1 AND luong >= 1000000;  -- Kiểm tra đủ tiền

    -- Cộng tiền người nhận
    UPDATE nhan_vien SET luong = luong + 1000000
    WHERE id = 2;

    -- Kiểm tra kết quả trước khi commit
    SELECT id, ho_ten, luong FROM nhan_vien WHERE id IN (1, 2);

COMMIT;

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Tạo View hiển thị nhân viên + số dự án họ tham gia

-- Bài 2: Tạo View thống kê doanh thu theo tháng

-- Bài 3: Viết transaction: Thêm đơn hàng mới + chi tiết đơn hàng
--         (nếu 1 trong 2 lỗi thì hủy toàn bộ)

-- Bài 4: Viết transaction với SAVEPOINT: Cập nhật lương 3 nhân viên,
--         nếu nhân viên thứ 3 lỗi thì chỉ hủy thay đổi của NV thứ 3

-- Bài 5: Tạo View hiển thị sản phẩm bán chạy nhất (số lượng bán nhiều nhất)
