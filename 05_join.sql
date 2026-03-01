-- ============================================
-- 📖 BÀI 5: JOIN — Kết hợp nhiều bảng
-- ============================================
-- INNER JOIN, LEFT JOIN, RIGHT JOIN, FULL JOIN, CROSS JOIN, Self JOIN
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. INNER JOIN — Chỉ lấy dữ liệu khớp ở CẢ HAI bảng
-- ============================================

-- Nhân viên + tên phòng ban
SELECT 
    nv.ho_ten,
    nv.chuc_vu,
    nv.luong,
    pb.ten_phong
FROM nhan_vien nv
INNER JOIN phong_ban pb ON nv.phong_ban_id = pb.id;

-- Đơn hàng + tên nhân viên bán hàng
SELECT 
    dh.id AS ma_don,
    nv.ho_ten AS nguoi_ban,
    dh.ngay_dat,
    dh.tong_tien,
    dh.trang_thai
FROM don_hang dh
INNER JOIN nhan_vien nv ON dh.nhan_vien_id = nv.id;

-- ============================================
-- 🔹 2. LEFT JOIN — Lấy TẤT CẢ từ bảng trái + dữ liệu khớp từ bảng phải
-- ============================================

-- Tất cả nhân viên + phòng ban (kể cả NV chưa có phòng ban)
SELECT 
    nv.ho_ten,
    nv.luong,
    pb.ten_phong
FROM nhan_vien nv
LEFT JOIN phong_ban pb ON nv.phong_ban_id = pb.id;

-- Tất cả phòng ban + số nhân viên (kể cả phòng chưa có ai)
SELECT 
    pb.ten_phong,
    COUNT(nv.id) AS so_nhan_vien
FROM phong_ban pb
LEFT JOIN nhan_vien nv ON pb.id = nv.phong_ban_id
GROUP BY pb.ten_phong
ORDER BY so_nhan_vien DESC;

-- ============================================
-- 🔹 3. RIGHT JOIN — Lấy TẤT CẢ từ bảng phải + dữ liệu khớp từ bảng trái
-- ============================================

-- Tất cả phòng ban + nhân viên
SELECT 
    nv.ho_ten,
    pb.ten_phong
FROM nhan_vien nv
RIGHT JOIN phong_ban pb ON nv.phong_ban_id = pb.id;

-- 💡 RIGHT JOIN ít dùng vì có thể viết lại bằng LEFT JOIN (đổi thứ tự bảng)

-- ============================================
-- 🔹 4. FULL OUTER JOIN — Lấy TẤT CẢ từ CẢ HAI bảng
-- ============================================

-- Tất cả nhân viên và phòng ban (không bỏ sót bên nào)
SELECT 
    nv.ho_ten,
    pb.ten_phong
FROM nhan_vien nv
FULL OUTER JOIN phong_ban pb ON nv.phong_ban_id = pb.id;

-- ============================================
-- 🔹 5. JOIN nhiều bảng
-- ============================================

-- Nhân viên + Phòng ban + Dự án (qua bảng phân công)
SELECT 
    nv.ho_ten,
    pb.ten_phong,
    da.ten_du_an,
    pc.vai_tro
FROM nhan_vien nv
INNER JOIN phong_ban pb ON nv.phong_ban_id = pb.id
INNER JOIN phan_cong pc ON nv.id = pc.nhan_vien_id
INNER JOIN du_an da ON pc.du_an_id = da.id
ORDER BY da.ten_du_an, nv.ho_ten;

-- Chi tiết đơn hàng đầy đủ: Đơn hàng + Nhân viên + Sản phẩm
SELECT 
    dh.id AS ma_don,
    nv.ho_ten AS nguoi_ban,
    sp.ten_sp,
    ct.so_luong,
    ct.don_gia,
    ct.so_luong * ct.don_gia AS thanh_tien
FROM chi_tiet_don_hang ct
INNER JOIN don_hang dh ON ct.don_hang_id = dh.id
INNER JOIN nhan_vien nv ON dh.nhan_vien_id = nv.id
INNER JOIN san_pham sp ON ct.san_pham_id = sp.id
ORDER BY dh.id;

-- ============================================
-- 🔹 6. JOIN + GROUP BY — Thống kê kết hợp
-- ============================================

-- Tổng lương theo tên phòng ban
SELECT 
    pb.ten_phong,
    COUNT(nv.id) AS so_nv,
    SUM(nv.luong) AS tong_luong,
    ROUND(AVG(nv.luong), 0) AS luong_tb
FROM phong_ban pb
LEFT JOIN nhan_vien nv ON pb.id = nv.phong_ban_id
GROUP BY pb.ten_phong
ORDER BY tong_luong DESC;

-- Số nhân viên tham gia mỗi dự án
SELECT 
    da.ten_du_an,
    COUNT(pc.nhan_vien_id) AS so_thanh_vien,
    da.ngan_sach
FROM du_an da
LEFT JOIN phan_cong pc ON da.id = pc.du_an_id
GROUP BY da.ten_du_an, da.ngan_sach
ORDER BY so_thanh_vien DESC;

-- Doanh thu theo nhân viên
SELECT 
    nv.ho_ten,
    COUNT(dh.id) AS so_don,
    COALESCE(SUM(dh.tong_tien), 0) AS tong_doanh_thu
FROM nhan_vien nv
LEFT JOIN don_hang dh ON nv.id = dh.nhan_vien_id
GROUP BY nv.ho_ten
HAVING SUM(dh.tong_tien) > 0
ORDER BY tong_doanh_thu DESC;

-- ============================================
-- 🔹 7. CROSS JOIN — Tích Descartes (mọi tổ hợp)
-- ============================================

-- Mọi tổ hợp nhân viên - dự án (ít dùng, chỉ để biết)
SELECT nv.ho_ten, da.ten_du_an
FROM nhan_vien nv
CROSS JOIN du_an da
LIMIT 10;  -- Giới hạn vì kết quả rất lớn

-- ============================================
-- 📌 SO SÁNH CÁC LOẠI JOIN
-- ============================================
-- ┌─────────────────┬────────────────────────────────────┐
-- │ Loại JOIN       │ Kết quả                            │
-- ├─────────────────┼────────────────────────────────────┤
-- │ INNER JOIN      │ Chỉ dòng khớp ở cả 2 bảng         │
-- │ LEFT JOIN       │ Tất cả bảng trái + khớp bảng phải  │
-- │ RIGHT JOIN      │ Tất cả bảng phải + khớp bảng trái  │
-- │ FULL OUTER JOIN │ Tất cả từ cả 2 bảng               │
-- │ CROSS JOIN      │ Mọi tổ hợp (tích Descartes)        │
-- └─────────────────┴────────────────────────────────────┘

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Hiển thị danh sách nhân viên kèm tên phòng ban, 
--         sắp xếp theo phòng ban

-- Bài 2: Tìm phòng ban nào chưa có nhân viên
--         (Gợi ý: LEFT JOIN + WHERE ... IS NULL)

-- Bài 3: Liệt kê tất cả dự án và số nhân viên tham gia mỗi dự án

-- Bài 4: Hiển thị chi tiết đơn hàng: mã đơn, tên sản phẩm, 
--         số lượng, đơn giá, thành tiền — chỉ đơn hàng 'Hoàn thành'

-- Bài 5: Tìm nhân viên tham gia nhiều dự án nhất

-- Bài 6: Tính tổng ngân sách dự án theo phòng ban
--         (dựa trên nhân viên phòng nào quản lý dự án đó)
