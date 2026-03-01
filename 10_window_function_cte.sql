-- ============================================
-- 📖 BÀI 10: WINDOW FUNCTIONS & CTE
-- ============================================
-- Các hàm cửa sổ và Common Table Expressions
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- PHẦN A: WINDOW FUNCTIONS — Hàm cửa sổ
-- ============================================
-- Window Function tính toán trên một "cửa sổ" các dòng liên quan
-- KHÔNG gộp dòng như GROUP BY (vẫn giữ nguyên từng dòng)

-- 🔹 1. ROW_NUMBER — Đánh số thứ tự
-- ============================================

-- Đánh số thứ tự nhân viên theo lương giảm dần
SELECT 
    ROW_NUMBER() OVER (ORDER BY luong DESC) AS stt,
    ho_ten,
    luong,
    chuc_vu
FROM nhan_vien;

-- Đánh số thứ tự TRONG MỖI phòng ban
SELECT 
    ROW_NUMBER() OVER (PARTITION BY phong_ban_id ORDER BY luong DESC) AS stt_trong_phong,
    ho_ten,
    phong_ban_id,
    luong
FROM nhan_vien;

-- 🔹 2. RANK & DENSE_RANK — Xếp hạng
-- ============================================

-- RANK: Xếp hạng (có bỏ trống khi hòa)
-- DENSE_RANK: Xếp hạng liên tục (không bỏ trống)
SELECT 
    ho_ten,
    luong,
    RANK() OVER (ORDER BY luong DESC) AS rank_luong,
    DENSE_RANK() OVER (ORDER BY luong DESC) AS dense_rank_luong
FROM nhan_vien;

-- Xếp hạng lương trong mỗi phòng ban
SELECT 
    ho_ten,
    phong_ban_id,
    luong,
    RANK() OVER (PARTITION BY phong_ban_id ORDER BY luong DESC) AS xep_hang
FROM nhan_vien;

-- 🔹 3. SUM, AVG, COUNT với OVER — Tính tổng tích lũy
-- ============================================

-- Tổng lương tích lũy (running total)
SELECT 
    ho_ten,
    luong,
    SUM(luong) OVER (ORDER BY ngay_vao_lam) AS tong_tich_luy
FROM nhan_vien
ORDER BY ngay_vao_lam;

-- Lương trung bình theo phòng ban (hiển thị cạnh mỗi nhân viên)
SELECT 
    ho_ten,
    phong_ban_id,
    luong,
    ROUND(AVG(luong) OVER (PARTITION BY phong_ban_id), 0) AS luong_tb_phong,
    luong - ROUND(AVG(luong) OVER (PARTITION BY phong_ban_id), 0) AS chenh_lech
FROM nhan_vien
ORDER BY phong_ban_id, luong DESC;

-- Số nhân viên mỗi phòng ban (hiển thị ở mỗi dòng)
SELECT 
    ho_ten,
    phong_ban_id,
    COUNT(*) OVER (PARTITION BY phong_ban_id) AS so_nv_phong
FROM nhan_vien;

-- 🔹 4. LAG & LEAD — Truy cập dòng trước/sau
-- ============================================

-- LAG: Lấy giá trị dòng TRƯỚC
-- LEAD: Lấy giá trị dòng SAU

-- So sánh lương với người có lương ngay trước
SELECT 
    ho_ten,
    luong,
    LAG(luong) OVER (ORDER BY luong DESC) AS luong_nguoi_truoc,
    luong - LAG(luong) OVER (ORDER BY luong DESC) AS chenh_lech
FROM nhan_vien;

-- Ngày vào làm và khoảng cách với người vào trước
SELECT 
    ho_ten,
    ngay_vao_lam,
    LAG(ngay_vao_lam) OVER (ORDER BY ngay_vao_lam) AS ngay_nguoi_truoc,
    ngay_vao_lam - LAG(ngay_vao_lam) OVER (ORDER BY ngay_vao_lam) AS so_ngay_cach
FROM nhan_vien;

-- 🔹 5. FIRST_VALUE & LAST_VALUE
-- ============================================

-- Lương cao nhất và thấp nhất trong mỗi phòng ban
SELECT 
    ho_ten,
    phong_ban_id,
    luong,
    FIRST_VALUE(luong) OVER (PARTITION BY phong_ban_id ORDER BY luong DESC) AS luong_cao_nhat,
    FIRST_VALUE(ho_ten) OVER (PARTITION BY phong_ban_id ORDER BY luong DESC) AS nguoi_luong_cao_nhat
FROM nhan_vien;

-- 🔹 6. NTILE — Chia thành N nhóm bằng nhau
-- ============================================

-- Chia nhân viên thành 3 nhóm lương (cao, trung bình, thấp)
SELECT 
    ho_ten,
    luong,
    NTILE(3) OVER (ORDER BY luong DESC) AS nhom_luong,
    CASE NTILE(3) OVER (ORDER BY luong DESC)
        WHEN 1 THEN 'Cao'
        WHEN 2 THEN 'Trung bình'
        WHEN 3 THEN 'Thấp'
    END AS phan_loai
FROM nhan_vien;

-- ============================================
-- PHẦN B: CTE — Common Table Expressions
-- ============================================

-- 🔹 7. CTE cơ bản (WITH ... AS)
-- ============================================

-- CTE = truy vấn tạm, dễ đọc hơn subquery

-- Tìm nhân viên có lương trên trung bình
WITH luong_tb AS (
    SELECT ROUND(AVG(luong), 0) AS gia_tri FROM nhan_vien
)
SELECT nv.ho_ten, nv.luong, lt.gia_tri AS luong_tb
FROM nhan_vien nv, luong_tb lt
WHERE nv.luong > lt.gia_tri
ORDER BY nv.luong DESC;

-- 🔹 8. CTE nhiều bước
-- ============================================

-- Thống kê phòng ban: tổng NV, lương TB, xếp hạng
WITH thong_ke AS (
    SELECT 
        phong_ban_id,
        COUNT(*) AS so_nv,
        ROUND(AVG(luong), 0) AS luong_tb,
        SUM(luong) AS tong_luong
    FROM nhan_vien
    WHERE trang_thai = 'Đang làm'
    GROUP BY phong_ban_id
),
xep_hang AS (
    SELECT 
        *,
        RANK() OVER (ORDER BY luong_tb DESC) AS hang_luong_tb
    FROM thong_ke
)
SELECT 
    pb.ten_phong,
    xh.so_nv,
    xh.luong_tb,
    xh.tong_luong,
    xh.hang_luong_tb
FROM xep_hang xh
JOIN phong_ban pb ON xh.phong_ban_id = pb.id
ORDER BY xh.hang_luong_tb;

-- 🔹 9. CTE — Ứng dụng thực tế
-- ============================================

-- Top 1 nhân viên lương cao nhất mỗi phòng
WITH xep_hang_luong AS (
    SELECT 
        nv.ho_ten,
        nv.luong,
        pb.ten_phong,
        ROW_NUMBER() OVER (PARTITION BY nv.phong_ban_id ORDER BY nv.luong DESC) AS hang
    FROM nhan_vien nv
    JOIN phong_ban pb ON nv.phong_ban_id = pb.id
)
SELECT ten_phong, ho_ten, luong
FROM xep_hang_luong
WHERE hang = 1
ORDER BY luong DESC;

-- Phân tích doanh thu: so sánh với trung bình
WITH doanh_thu_nv AS (
    SELECT 
        nv.ho_ten,
        COUNT(dh.id) AS so_don,
        COALESCE(SUM(dh.tong_tien), 0) AS tong_dt
    FROM nhan_vien nv
    LEFT JOIN don_hang dh ON nv.id = dh.nhan_vien_id
    GROUP BY nv.ho_ten
),
trung_binh AS (
    SELECT ROUND(AVG(tong_dt), 0) AS dt_tb 
    FROM doanh_thu_nv 
    WHERE tong_dt > 0
)
SELECT 
    d.ho_ten,
    d.so_don,
    d.tong_dt,
    t.dt_tb,
    CASE 
        WHEN d.tong_dt > t.dt_tb THEN 'Trên TB'
        WHEN d.tong_dt = 0 THEN 'Chưa có DT'
        ELSE 'Dưới TB'
    END AS danh_gia
FROM doanh_thu_nv d, trung_binh t
ORDER BY d.tong_dt DESC;

-- 🔹 10. Recursive CTE (CTE đệ quy) — Nâng cao
-- ============================================

-- Ví dụ: Đếm từ 1 đến 10
WITH RECURSIVE dem AS (
    SELECT 1 AS so                    -- Bước khởi tạo
    UNION ALL
    SELECT so + 1 FROM dem WHERE so < 10  -- Bước đệ quy
)
SELECT * FROM dem;

-- Ví dụ: Tạo chuỗi ngày trong tháng 1/2025
WITH RECURSIVE ngay_trong_thang AS (
    SELECT DATE '2025-01-01' AS ngay
    UNION ALL
    SELECT ngay + INTERVAL '1 day'
    FROM ngay_trong_thang
    WHERE ngay < DATE '2025-01-31'
)
SELECT ngay, EXTRACT(DOW FROM ngay) AS thu
FROM ngay_trong_thang;
-- (0=Chủ nhật, 1=Thứ 2, ... 6=Thứ 7)

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Xếp hạng sản phẩm theo giá trong mỗi danh mục (dùng RANK)

-- Bài 2: Tính tổng doanh thu tích lũy theo ngày đặt hàng

-- Bài 3: Dùng CTE tìm nhân viên có lương cao nhất mỗi phòng ban

-- Bài 4: Dùng LAG so sánh giá trị đơn hàng với đơn trước đó

-- Bài 5: Chia sản phẩm thành 4 nhóm giá (dùng NTILE)

-- Bài 6: Dùng CTE + Window Function hiển thị:
--         Tên NV, lương, lương TB phòng, % so với TB phòng

-- 🎉 CHÚC MỪNG! Bạn đã hoàn thành toàn bộ lộ trình cơ bản - nâng cao!
