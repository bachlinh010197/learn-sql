-- ============================================
-- 📖 BÀI 3: HÀM TỔNG HỢP (AGGREGATE FUNCTIONS)
-- ============================================
-- COUNT, SUM, AVG, MIN, MAX
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. COUNT — Đếm số bản ghi
-- ============================================

-- Đếm tổng số nhân viên
SELECT COUNT(*) AS tong_nhan_vien FROM nhan_vien;

-- Đếm nhân viên đang làm
SELECT COUNT(*) AS nv_dang_lam FROM nhan_vien
WHERE trang_thai = 'Đang làm';

-- Đếm số giá trị KHÔNG NULL
SELECT COUNT(so_dien_thoai) AS co_sdt FROM nhan_vien;

-- Đếm giá trị duy nhất (DISTINCT)
SELECT COUNT(DISTINCT phong_ban_id) AS so_phong_ban FROM nhan_vien;
SELECT COUNT(DISTINCT danh_muc) AS so_danh_muc FROM san_pham;

-- ============================================
-- 🔹 2. SUM — Tính tổng
-- ============================================

-- Tổng lương toàn công ty
SELECT SUM(luong) AS tong_luong FROM nhan_vien;

-- Tổng lương phòng Kỹ thuật (phong_ban_id = 1)
SELECT SUM(luong) AS tong_luong_kt FROM nhan_vien
WHERE phong_ban_id = 1;

-- Tổng giá trị tồn kho (giá × số lượng)
SELECT SUM(gia * so_luong_ton) AS gia_tri_ton_kho FROM san_pham;

-- Tổng doanh thu đơn hàng hoàn thành
SELECT SUM(tong_tien) AS doanh_thu FROM don_hang
WHERE trang_thai = 'Hoàn thành';

-- ============================================
-- 🔹 3. AVG — Tính trung bình
-- ============================================

-- Lương trung bình
SELECT AVG(luong) AS luong_trung_binh FROM nhan_vien;

-- Làm tròn lương trung bình
SELECT ROUND(AVG(luong), 0) AS luong_tb FROM nhan_vien;

-- Giá trung bình sản phẩm
SELECT ROUND(AVG(gia), 0) AS gia_tb FROM san_pham;

-- Lương trung bình của nhân viên nữ
SELECT ROUND(AVG(luong), 0) AS luong_tb_nu FROM nhan_vien
WHERE gioi_tinh = 'Nữ';

-- ============================================
-- 🔹 4. MIN & MAX — Giá trị nhỏ nhất / lớn nhất
-- ============================================

-- Lương thấp nhất và cao nhất
SELECT 
    MIN(luong) AS luong_thap_nhat,
    MAX(luong) AS luong_cao_nhat
FROM nhan_vien;

-- Sản phẩm rẻ nhất và đắt nhất
SELECT 
    MIN(gia) AS gia_thap_nhat,
    MAX(gia) AS gia_cao_nhat
FROM san_pham;

-- Nhân viên vào làm sớm nhất và muộn nhất
SELECT 
    MIN(ngay_vao_lam) AS vao_som_nhat,
    MAX(ngay_vao_lam) AS vao_muon_nhat
FROM nhan_vien;

-- ============================================
-- 🔹 5. KẾT HỢP NHIỀU HÀM
-- ============================================

-- Thống kê tổng quan nhân viên
SELECT 
    COUNT(*) AS tong_nv,
    ROUND(AVG(luong), 0) AS luong_tb,
    MIN(luong) AS luong_min,
    MAX(luong) AS luong_max,
    SUM(luong) AS tong_quy_luong
FROM nhan_vien
WHERE trang_thai = 'Đang làm';

-- Thống kê sản phẩm
SELECT 
    COUNT(*) AS tong_sp,
    SUM(so_luong_ton) AS tong_ton_kho,
    ROUND(AVG(gia), 0) AS gia_tb,
    MIN(gia) AS gia_min,
    MAX(gia) AS gia_max
FROM san_pham;

-- Thống kê đơn hàng
SELECT 
    COUNT(*) AS tong_don,
    SUM(tong_tien) AS tong_doanh_thu,
    ROUND(AVG(tong_tien), 0) AS tb_don_hang,
    MIN(tong_tien) AS don_nho_nhat,
    MAX(tong_tien) AS don_lon_nhat
FROM don_hang;

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Đếm số nhân viên nam và hiển thị

-- Bài 2: Tính tổng ngân sách tất cả dự án

-- Bài 3: Tìm lương trung bình của Trưởng phòng

-- Bài 4: Tìm sản phẩm có giá cao nhất thuộc danh mục 'Phụ kiện'

-- Bài 5: Tính tổng giá trị tất cả đơn hàng đang giao

-- Bài 6: Đếm có bao nhiêu danh mục sản phẩm khác nhau

-- 💡 Ghi nhớ: Hàm tổng hợp bỏ qua giá trị NULL (trừ COUNT(*))
