-- ============================================
-- 📖 BÀI 9: FUNCTION & STORED PROCEDURE
-- ============================================
-- Tạo hàm và thủ tục trong PostgreSQL
-- ⚠️ Hãy chạy file 00_setup_database.sql trước!

-- ============================================
-- 🔹 1. FUNCTION — Hàm do người dùng định nghĩa
-- ============================================

-- Hàm tính thuế thu nhập cá nhân (đơn giản hóa)
CREATE OR REPLACE FUNCTION tinh_thue(luong_thang DECIMAL)
RETURNS DECIMAL AS $$
BEGIN
    IF luong_thang <= 11000000 THEN
        RETURN 0;
    ELSIF luong_thang <= 20000000 THEN
        RETURN (luong_thang - 11000000) * 0.05;
    ELSIF luong_thang <= 30000000 THEN
        RETURN (luong_thang - 20000000) * 0.10 + 450000;
    ELSE
        RETURN (luong_thang - 30000000) * 0.15 + 1450000;
    END IF;
END;
$$ LANGUAGE plpgsql;

-- Sử dụng hàm
SELECT 
    ho_ten, 
    luong,
    tinh_thue(luong) AS thue,
    luong - tinh_thue(luong) AS luong_thuc_nhan
FROM nhan_vien
ORDER BY luong DESC;

-- ============================================
-- 🔹 2. Hàm trả về TABLE
-- ============================================

-- Hàm lấy nhân viên theo phòng ban
CREATE OR REPLACE FUNCTION lay_nv_phong_ban(p_phong_ban_id INTEGER)
RETURNS TABLE(
    ho_ten VARCHAR,
    luong DECIMAL,
    chuc_vu VARCHAR
) AS $$
BEGIN
    RETURN QUERY
    SELECT nv.ho_ten, nv.luong, nv.chuc_vu
    FROM nhan_vien nv
    WHERE nv.phong_ban_id = p_phong_ban_id
    ORDER BY nv.luong DESC;
END;
$$ LANGUAGE plpgsql;

-- Gọi hàm
SELECT * FROM lay_nv_phong_ban(1);  -- Phòng Kỹ thuật
SELECT * FROM lay_nv_phong_ban(2);  -- Phòng Kinh doanh

-- ============================================
-- 🔹 3. Hàm thống kê
-- ============================================

-- Hàm đếm nhân viên theo trạng thái
CREATE OR REPLACE FUNCTION dem_nv_theo_trang_thai(p_trang_thai VARCHAR)
RETURNS INTEGER AS $$
DECLARE
    so_luong INTEGER;
BEGIN
    SELECT COUNT(*) INTO so_luong
    FROM nhan_vien
    WHERE trang_thai = p_trang_thai;
    
    RETURN so_luong;
END;
$$ LANGUAGE plpgsql;

SELECT dem_nv_theo_trang_thai('Đang làm');
SELECT dem_nv_theo_trang_thai('Nghỉ việc');

-- ============================================
-- 🔹 4. PROCEDURE — Thủ tục (PostgreSQL 11+)
-- ============================================

-- Procedure vs Function:
-- Function  : Trả về giá trị, dùng trong SELECT
-- Procedure : Không bắt buộc trả về, có thể dùng COMMIT/ROLLBACK bên trong

-- Procedure tăng lương
CREATE OR REPLACE PROCEDURE tang_luong(
    p_nhan_vien_id INTEGER,
    p_so_tien DECIMAL
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE nhan_vien
    SET luong = luong + p_so_tien
    WHERE id = p_nhan_vien_id;
    
    -- In kết quả (dùng RAISE NOTICE)
    RAISE NOTICE 'Đã tăng lương % VND cho nhân viên ID %', p_so_tien, p_nhan_vien_id;
END;
$$;

-- Gọi Procedure bằng CALL
CALL tang_luong(2, 1000000);  -- Tăng 1 triệu cho NV id=2

-- Procedure chuyển nhân viên sang phòng ban khác
CREATE OR REPLACE PROCEDURE chuyen_phong_ban(
    p_nhan_vien_id INTEGER,
    p_phong_ban_moi INTEGER
)
LANGUAGE plpgsql
AS $$
DECLARE
    v_ten_nv VARCHAR;
    v_ten_pb VARCHAR;
BEGIN
    -- Lấy tên nhân viên
    SELECT ho_ten INTO v_ten_nv FROM nhan_vien WHERE id = p_nhan_vien_id;
    
    -- Lấy tên phòng ban mới
    SELECT ten_phong INTO v_ten_pb FROM phong_ban WHERE id = p_phong_ban_moi;
    
    -- Kiểm tra tồn tại
    IF v_ten_nv IS NULL THEN
        RAISE EXCEPTION 'Không tìm thấy nhân viên ID %', p_nhan_vien_id;
    END IF;
    
    IF v_ten_pb IS NULL THEN
        RAISE EXCEPTION 'Không tìm thấy phòng ban ID %', p_phong_ban_moi;
    END IF;
    
    -- Cập nhật
    UPDATE nhan_vien SET phong_ban_id = p_phong_ban_moi
    WHERE id = p_nhan_vien_id;
    
    RAISE NOTICE 'Đã chuyển % sang phòng %', v_ten_nv, v_ten_pb;
END;
$$;

-- CALL chuyen_phong_ban(6, 2);

-- ============================================
-- 🔹 5. TRIGGER — Tự động thực thi
-- ============================================

-- Trigger = hàm tự động chạy khi INSERT/UPDATE/DELETE

-- Bước 1: Tạo trigger function
CREATE OR REPLACE FUNCTION cap_nhat_tong_tien()
RETURNS TRIGGER AS $$
BEGIN
    -- Sau khi thêm chi tiết đơn hàng, cập nhật tổng tiền đơn hàng
    UPDATE don_hang
    SET tong_tien = (
        SELECT COALESCE(SUM(so_luong * don_gia), 0)
        FROM chi_tiet_don_hang
        WHERE don_hang_id = NEW.don_hang_id
    )
    WHERE id = NEW.don_hang_id;
    
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Bước 2: Gắn trigger vào bảng
CREATE TRIGGER trg_cap_nhat_tong_tien
AFTER INSERT OR UPDATE OR DELETE
ON chi_tiet_don_hang
FOR EACH ROW
EXECUTE FUNCTION cap_nhat_tong_tien();

-- Trigger ghi log khi cập nhật lương
CREATE TABLE log_luong (
    id SERIAL PRIMARY KEY,
    nhan_vien_id INTEGER,
    luong_cu DECIMAL(12, 2),
    luong_moi DECIMAL(12, 2),
    ngay_thay_doi TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION ghi_log_luong()
RETURNS TRIGGER AS $$
BEGIN
    IF OLD.luong != NEW.luong THEN
        INSERT INTO log_luong (nhan_vien_id, luong_cu, luong_moi)
        VALUES (OLD.id, OLD.luong, NEW.luong);
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE TRIGGER trg_ghi_log_luong
BEFORE UPDATE ON nhan_vien
FOR EACH ROW
EXECUTE FUNCTION ghi_log_luong();

-- Test trigger log lương
UPDATE nhan_vien SET luong = luong + 500000 WHERE id = 1;
SELECT * FROM log_luong;

-- ============================================
-- 🏋️ BÀI TẬP THỰC HÀNH
-- ============================================

-- Bài 1: Tạo function tính lương sau thuế cho nhân viên (dùng hàm tinh_thue)

-- Bài 2: Tạo function trả về danh sách nhân viên có lương 
--         nằm trong khoảng min-max cho trước

-- Bài 3: Tạo procedure tạo đơn hàng mới (đầu vào: nhan_vien_id)

-- Bài 4: Tạo trigger tự động cập nhật so_luong_ton trong bảng san_pham
--         khi có chi tiết đơn hàng mới được thêm

-- Bài 5: Tạo function tính tổng doanh thu của 1 nhân viên
