-- ============================================
-- 📖 BÀI 7: RÀNG BUỘC & INDEX
-- ============================================
-- Constraints, Primary Key, Foreign Key, Index
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. CÁC LOẠI RÀNG BUỘC (CONSTRAINTS)
-- ============================================

-- Tạo bảng với đầy đủ ràng buộc
CREATE TABLE khach_hang (
    id SERIAL PRIMARY KEY,                             -- PRIMARY KEY: Khóa chính, duy nhất & không NULL
    ho_ten VARCHAR(100) NOT NULL,                      -- NOT NULL: Bắt buộc có giá trị
    email VARCHAR(150) UNIQUE NOT NULL,                -- UNIQUE: Không được trùng
    tuoi INTEGER CHECK (tuoi >= 18 AND tuoi <= 120),   -- CHECK: Kiểm tra giá trị
    thanh_pho VARCHAR(50) DEFAULT 'Hà Nội',            -- DEFAULT: Giá trị mặc định
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Thử các ràng buộc:

-- ✅ Thành công
INSERT INTO khach_hang (ho_ten, email, tuoi)
VALUES ('Nguyễn Văn A', 'a@email.com', 25);

-- ❌ Lỗi NOT NULL: thiếu ho_ten
-- INSERT INTO khach_hang (email, tuoi)
-- VALUES ('b@email.com', 30);

-- ❌ Lỗi UNIQUE: email trùng
-- INSERT INTO khach_hang (ho_ten, email, tuoi)
-- VALUES ('Nguyễn Văn B', 'a@email.com', 28);

-- ❌ Lỗi CHECK: tuổi < 18
-- INSERT INTO khach_hang (ho_ten, email, tuoi)
-- VALUES ('Nguyễn Văn C', 'c@email.com', 15);

-- ============================================
-- 🔹 2. PRIMARY KEY — Khóa chính
-- ============================================

-- Khóa chính đơn (1 cột)
CREATE TABLE vi_du_pk (
    ma_sv VARCHAR(10) PRIMARY KEY,  -- Tự chỉ định kiểu khóa chính
    ho_ten VARCHAR(100) NOT NULL
);

-- Khóa chính kết hợp (composite key)
CREATE TABLE diem_thi (
    ma_sv VARCHAR(10),
    ma_mon VARCHAR(10),
    diem DECIMAL(4, 2),
    PRIMARY KEY (ma_sv, ma_mon)  -- Khóa chính gồm 2 cột
);

-- ============================================
-- 🔹 3. FOREIGN KEY — Khóa ngoại
-- ============================================

-- Xem lại cách tạo FK trong bảng nhan_vien:
-- phong_ban_id INTEGER REFERENCES phong_ban(id)

-- Tạo FK với hành vi khi xóa/cập nhật
CREATE TABLE binh_luan (
    id SERIAL PRIMARY KEY,
    noi_dung TEXT NOT NULL,
    khach_hang_id INTEGER,
    ngay_tao TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    -- ON DELETE CASCADE: Xóa khách hàng → tự xóa bình luận
    -- ON DELETE SET NULL: Xóa khách hàng → đặt khach_hang_id = NULL
    -- ON DELETE RESTRICT: Không cho xóa khách hàng nếu còn bình luận
    FOREIGN KEY (khach_hang_id) REFERENCES khach_hang(id)
        ON DELETE CASCADE
        ON UPDATE CASCADE
);

-- Thêm dữ liệu test
INSERT INTO binh_luan (noi_dung, khach_hang_id) VALUES ('Sản phẩm tốt!', 1);
INSERT INTO binh_luan (noi_dung, khach_hang_id) VALUES ('Giao hàng nhanh', 1);

-- Thử xóa khách hàng → bình luận cũng bị xóa (CASCADE)
-- DELETE FROM khach_hang WHERE id = 1;

-- ============================================
-- 🔹 4. THÊM / XÓA RÀNG BUỘC SAU KHI TẠO BẢNG
-- ============================================

-- Thêm ràng buộc UNIQUE
ALTER TABLE khach_hang ADD CONSTRAINT uk_sdt UNIQUE (ho_ten);

-- Thêm ràng buộc CHECK
ALTER TABLE khach_hang ADD CONSTRAINT chk_email 
    CHECK (email LIKE '%@%.%');

-- Xóa ràng buộc
ALTER TABLE khach_hang DROP CONSTRAINT uk_sdt;
ALTER TABLE khach_hang DROP CONSTRAINT chk_email;

-- Thêm cột mới
ALTER TABLE khach_hang ADD COLUMN so_dien_thoai VARCHAR(20);

-- Đổi kiểu dữ liệu cột
ALTER TABLE khach_hang ALTER COLUMN thanh_pho TYPE VARCHAR(100);

-- Xóa cột
ALTER TABLE khach_hang DROP COLUMN so_dien_thoai;

-- ============================================
-- 🔹 5. INDEX — Chỉ mục (tăng tốc truy vấn)
-- ============================================

-- 💡 Index giống như mục lục trong sách, giúp tìm kiếm nhanh hơn
-- Nên tạo index cho cột thường dùng trong WHERE, JOIN, ORDER BY

-- Tạo index cho cột email
CREATE INDEX idx_nv_email ON nhan_vien(email);

-- Tạo index cho cột phong_ban_id (dùng nhiều trong JOIN)
CREATE INDEX idx_nv_phongban ON nhan_vien(phong_ban_id);

-- Tạo index kết hợp nhiều cột
CREATE INDEX idx_nv_phongban_chucvu ON nhan_vien(phong_ban_id, chuc_vu);

-- Tạo index cho cột tên sản phẩm
CREATE INDEX idx_sp_ten ON san_pham(ten_sp);

-- Tạo index cho danh mục sản phẩm
CREATE INDEX idx_sp_danhmuc ON san_pham(danh_muc);

-- Xem danh sách index của bảng
SELECT indexname, indexdef 
FROM pg_indexes 
WHERE tablename = 'nhan_vien';

-- Xóa index
DROP INDEX idx_nv_email;

-- ============================================
-- 🔹 6. EXPLAIN — Xem kế hoạch thực thi (Query Plan)
-- ============================================

-- Xem query có dùng index không
EXPLAIN SELECT * FROM nhan_vien WHERE phong_ban_id = 1;

-- Xem chi tiết hơn với ANALYZE
EXPLAIN ANALYZE SELECT * FROM nhan_vien WHERE phong_ban_id = 1;

-- So sánh: có index vs không index
EXPLAIN ANALYZE SELECT * FROM san_pham WHERE danh_muc = 'Phụ kiện';

-- ============================================
-- 📌 KHI NÀO NÊN TẠO INDEX?
-- ============================================
-- ✅ Nên: Cột WHERE, JOIN, ORDER BY dùng thường xuyên
-- ✅ Nên: Cột UNIQUE (tự động tạo index)
-- ✅ Nên: Bảng có nhiều dữ liệu
-- ❌ Không nên: Bảng nhỏ (vài chục bản ghi)
-- ❌ Không nên: Cột ít giá trị khác nhau (VD: giới tính)
-- ❌ Không nên: Bảng INSERT/UPDATE nhiều (index làm chậm ghi)

-- ============================================
-- 🧹 DỌN DẸP (tùy chọn)
-- ============================================
-- DROP TABLE binh_luan;
-- DROP TABLE khach_hang;
-- DROP TABLE diem_thi;
-- DROP TABLE vi_du_pk;

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Tạo bảng "sinh_vien" với các ràng buộc phù hợp:
--         ma_sv (PK), ho_ten (NOT NULL), email (UNIQUE), 
--         diem_tb (CHECK 0-10), khoa (DEFAULT 'CNTT')

-- Bài 2: Tạo index cho cột ngay_vao_lam của bảng nhan_vien

-- Bài 3: Dùng EXPLAIN ANALYZE so sánh tốc độ truy vấn  
--         trước và sau khi tạo index

-- Bài 4: Thêm ràng buộc CHECK cho bảng don_hang:
--         tong_tien >= 0

-- Bài 5: Tạo bảng "lop_hoc" có FK tham chiếu đến bảng "sinh_vien"
--         với ON DELETE SET NULL
