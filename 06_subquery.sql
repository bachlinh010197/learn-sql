-- ============================================
-- 📖 BÀI 6: SUBQUERY (TRUY VẤN CON)
-- ============================================
-- Subquery trong WHERE, FROM, SELECT
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. Subquery trong WHERE
-- ============================================

-- Tìm nhân viên có lương cao nhất
SELECT * FROM nhan_vien
WHERE luong = (SELECT MAX(luong) FROM nhan_vien);

-- Tìm nhân viên có lương CAO HƠN mức trung bình
SELECT ho_ten, luong FROM nhan_vien
WHERE luong > (SELECT AVG(luong) FROM nhan_vien)
ORDER BY luong DESC;

-- Tìm nhân viên thuộc phòng "Kỹ thuật"
SELECT ho_ten, luong FROM nhan_vien
WHERE phong_ban_id = (
    SELECT id FROM phong_ban WHERE ten_phong = 'Kỹ thuật'
);

-- Tìm sản phẩm chưa từng được đặt hàng
SELECT * FROM san_pham
WHERE id NOT IN (
    SELECT DISTINCT san_pham_id FROM chi_tiet_don_hang
);

-- ============================================
-- 🔹 2. Subquery với IN
-- ============================================

-- Nhân viên có tham gia ít nhất 1 dự án
SELECT ho_ten, chuc_vu FROM nhan_vien
WHERE id IN (
    SELECT DISTINCT nhan_vien_id FROM phan_cong
);

-- Nhân viên KHÔNG tham gia dự án nào
SELECT ho_ten, chuc_vu FROM nhan_vien
WHERE id NOT IN (
    SELECT DISTINCT nhan_vien_id FROM phan_cong
);

-- Phòng ban có nhân viên lương > 20 triệu
SELECT ten_phong FROM phong_ban
WHERE id IN (
    SELECT DISTINCT phong_ban_id FROM nhan_vien
    WHERE luong > 20000000
);

-- ============================================
-- 🔹 3. Subquery với EXISTS
-- ============================================

-- EXISTS kiểm tra subquery có trả về bản ghi nào không
-- Thường nhanh hơn IN khi dữ liệu lớn

-- Nhân viên có tham gia dự án
SELECT nv.ho_ten FROM nhan_vien nv
WHERE EXISTS (
    SELECT 1 FROM phan_cong pc
    WHERE pc.nhan_vien_id = nv.id
);

-- Phòng ban có nhân viên
SELECT pb.ten_phong FROM phong_ban pb
WHERE EXISTS (
    SELECT 1 FROM nhan_vien nv
    WHERE nv.phong_ban_id = pb.id
);

-- Dự án chưa có ai tham gia
SELECT da.ten_du_an FROM du_an da
WHERE NOT EXISTS (
    SELECT 1 FROM phan_cong pc
    WHERE pc.du_an_id = da.id
);

-- ============================================
-- 🔹 4. Subquery trong FROM (Derived Table)
-- ============================================

-- Lương trung bình theo phòng ban → tìm phòng lương TB cao nhất
SELECT * FROM (
    SELECT 
        phong_ban_id,
        ROUND(AVG(luong), 0) AS luong_tb,
        COUNT(*) AS so_nv
    FROM nhan_vien
    GROUP BY phong_ban_id
) AS thong_ke_phong
WHERE luong_tb = (
    SELECT MAX(luong_tb) FROM (
        SELECT ROUND(AVG(luong), 0) AS luong_tb
        FROM nhan_vien
        GROUP BY phong_ban_id
    ) AS t
);

-- Top nhân viên mỗi phòng ban (dùng subquery + JOIN)
SELECT 
    stats.phong_ban_id,
    pb.ten_phong,
    stats.so_nv,
    stats.tong_luong
FROM (
    SELECT 
        phong_ban_id,
        COUNT(*) AS so_nv,
        SUM(luong) AS tong_luong
    FROM nhan_vien
    GROUP BY phong_ban_id
) AS stats
INNER JOIN phong_ban pb ON stats.phong_ban_id = pb.id
ORDER BY stats.tong_luong DESC;

-- ============================================
-- 🔹 5. Subquery trong SELECT (Scalar Subquery)
-- ============================================

-- Mỗi nhân viên + lương trung bình công ty (để so sánh)
SELECT 
    ho_ten,
    luong,
    (SELECT ROUND(AVG(luong), 0) FROM nhan_vien) AS luong_tb_cty,
    luong - (SELECT ROUND(AVG(luong), 0) FROM nhan_vien) AS chenh_lech
FROM nhan_vien
ORDER BY chenh_lech DESC;

-- Mỗi phòng ban + số nhân viên
SELECT 
    pb.ten_phong,
    (SELECT COUNT(*) FROM nhan_vien nv WHERE nv.phong_ban_id = pb.id) AS so_nv
FROM phong_ban pb;

-- ============================================
-- 🔹 6. Subquery với ANY / ALL
-- ============================================

-- Nhân viên có lương lớn hơn BẤT KỲ trưởng phòng nào
SELECT ho_ten, luong FROM nhan_vien
WHERE luong > ANY (
    SELECT luong FROM nhan_vien WHERE chuc_vu = 'Trưởng phòng'
);

-- Nhân viên có lương lớn hơn TẤT CẢ trưởng phòng
SELECT ho_ten, luong FROM nhan_vien
WHERE luong > ALL (
    SELECT luong FROM nhan_vien WHERE chuc_vu = 'Trưởng phòng'
);

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Tìm nhân viên có lương thấp nhất

-- Bài 2: Tìm sản phẩm có giá cao hơn giá trung bình

-- Bài 3: Tìm nhân viên tham gia dự án "App Mobile Banking"

-- Bài 4: Tìm phòng ban KHÔNG có nhân viên nào tham gia dự án
--         (Gợi ý: NOT EXISTS lồng nhau)

-- Bài 5: Hiển thị mỗi nhân viên + số dự án họ tham gia (dùng scalar subquery)

-- Bài 6: Tìm nhân viên có lương cao hơn lương TB của phòng ban họ
