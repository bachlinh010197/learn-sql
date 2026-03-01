-- ============================================
-- 📖 BÀI 2: LỌC & SẮP XẾP DỮ LIỆU
-- ============================================
-- WHERE, ORDER BY, LIMIT, OFFSET, LIKE, IN, BETWEEN
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. WHERE — Lọc dữ liệu theo điều kiện
-- ============================================

-- So sánh cơ bản: =, !=, <>, <, >, <=, >=
SELECT * FROM nhan_vien WHERE gioi_tinh = 'Nữ';

SELECT * FROM nhan_vien WHERE luong > 18000000;

SELECT * FROM nhan_vien WHERE luong >= 15000000 AND luong <= 20000000;

-- Khác nhau
SELECT * FROM nhan_vien WHERE chuc_vu != 'Nhân viên';
-- hoặc
SELECT * FROM nhan_vien WHERE chuc_vu <> 'Nhân viên';

-- ============================================
-- 🔹 2. AND, OR, NOT — Kết hợp điều kiện
-- ============================================

-- AND: Tất cả điều kiện đều đúng
SELECT * FROM nhan_vien
WHERE gioi_tinh = 'Nam' AND luong > 20000000;

-- OR: Ít nhất 1 điều kiện đúng
SELECT * FROM nhan_vien
WHERE phong_ban_id = 1 OR phong_ban_id = 2;

-- NOT: Phủ định
SELECT * FROM nhan_vien
WHERE NOT trang_thai = 'Nghỉ việc';

-- Kết hợp AND + OR (dùng ngoặc để rõ ràng!)
SELECT * FROM nhan_vien
WHERE (phong_ban_id = 1 OR phong_ban_id = 2) 
  AND luong > 15000000;

-- ============================================
-- 🔹 3. IN — Kiểm tra giá trị trong danh sách
-- ============================================

-- Thay vì dùng nhiều OR
SELECT * FROM nhan_vien
WHERE phong_ban_id IN (1, 2, 5);

-- NOT IN
SELECT * FROM san_pham
WHERE danh_muc NOT IN ('Phụ kiện');

-- ============================================
-- 🔹 4. BETWEEN — Kiểm tra khoảng giá trị
-- ============================================

-- Lương từ 15 triệu đến 20 triệu (bao gồm 2 đầu)
SELECT ho_ten, luong FROM nhan_vien
WHERE luong BETWEEN 15000000 AND 20000000;

-- Ngày vào làm trong năm 2021
SELECT ho_ten, ngay_vao_lam FROM nhan_vien
WHERE ngay_vao_lam BETWEEN '2021-01-01' AND '2021-12-31';

-- NOT BETWEEN
SELECT * FROM san_pham
WHERE gia NOT BETWEEN 5000000 AND 30000000;

-- ============================================
-- 🔹 5. LIKE — Tìm kiếm theo mẫu (pattern)
-- ============================================

-- % = bất kỳ ký tự nào (0 hoặc nhiều)
-- _ = đúng 1 ký tự

-- Tên bắt đầu bằng "Nguyễn"
SELECT * FROM nhan_vien WHERE ho_ten LIKE 'Nguyễn%';

-- Email chứa "company"
SELECT * FROM nhan_vien WHERE email LIKE '%company%';

-- Tên sản phẩm kết thúc bằng số
SELECT * FROM san_pham WHERE ten_sp LIKE '%_';

-- ILIKE: Tìm không phân biệt hoa thường (PostgreSQL đặc biệt!)
SELECT * FROM san_pham WHERE ten_sp ILIKE '%pro%';

-- ============================================
-- 🔹 6. IS NULL / IS NOT NULL
-- ============================================

-- Tìm giá trị NULL
SELECT * FROM nhan_vien WHERE so_dien_thoai IS NULL;

-- Tìm giá trị KHÔNG NULL
SELECT * FROM du_an WHERE ngay_ket_thuc IS NOT NULL;

-- ⚠️ Lưu ý: KHÔNG dùng = NULL, phải dùng IS NULL
-- SAI:  WHERE so_dien_thoai = NULL
-- ĐÚNG: WHERE so_dien_thoai IS NULL

-- ============================================
-- 🔹 7. ORDER BY — Sắp xếp kết quả
-- ============================================

-- Sắp xếp tăng dần (mặc định = ASC)
SELECT ho_ten, luong FROM nhan_vien
ORDER BY luong;

-- Sắp xếp giảm dần
SELECT ho_ten, luong FROM nhan_vien
ORDER BY luong DESC;

-- Sắp xếp theo nhiều cột
SELECT ho_ten, phong_ban_id, luong FROM nhan_vien
ORDER BY phong_ban_id ASC, luong DESC;

-- Sắp xếp theo tên cột alias hoặc vị trí
SELECT ho_ten, luong * 12 AS luong_nam FROM nhan_vien
ORDER BY luong_nam DESC;

-- ============================================
-- 🔹 8. LIMIT & OFFSET — Phân trang
-- ============================================

-- Lấy 5 bản ghi đầu tiên
SELECT * FROM nhan_vien LIMIT 5;

-- Lấy 5 bản ghi, bỏ qua 5 bản ghi đầu (trang 2)
SELECT * FROM nhan_vien LIMIT 5 OFFSET 5;

-- Top 3 nhân viên lương cao nhất
SELECT ho_ten, luong FROM nhan_vien
ORDER BY luong DESC
LIMIT 3;

-- Top 3 sản phẩm rẻ nhất
SELECT ten_sp, gia FROM san_pham
ORDER BY gia ASC
LIMIT 3;

-- ============================================
-- 🔹 9. KẾT HỢP TẤT CẢ
-- ============================================

-- Tìm nhân viên nữ, phòng kỹ thuật, lương > 13 triệu, sắp xếp theo lương giảm dần
SELECT ho_ten, luong, chuc_vu
FROM nhan_vien
WHERE gioi_tinh = 'Nữ'
  AND phong_ban_id = 1
  AND luong > 13000000
ORDER BY luong DESC;

-- Sản phẩm phụ kiện, giá từ 2-7 triệu, sắp xếp theo giá
SELECT ten_sp, gia, so_luong_ton
FROM san_pham
WHERE danh_muc = 'Phụ kiện'
  AND gia BETWEEN 2000000 AND 7000000
ORDER BY gia ASC;

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Tìm tất cả nhân viên nam có lương trên 20 triệu

-- Bài 2: Tìm sản phẩm thuộc danh mục 'Laptop' hoặc 'Điện thoại'

-- Bài 3: Tìm nhân viên vào làm từ năm 2022 trở đi, sắp xếp theo ngày vào làm

-- Bài 4: Tìm 3 sản phẩm đắt nhất

-- Bài 5: Tìm nhân viên có tên chứa chữ "Văn" và lương trên 15 triệu

-- Bài 6: Hiển thị trang 2 của danh sách nhân viên (mỗi trang 5 người),
--         sắp xếp theo tên

-- 💡 Thứ tự viết câu lệnh: SELECT → FROM → WHERE → ORDER BY → LIMIT → OFFSET
