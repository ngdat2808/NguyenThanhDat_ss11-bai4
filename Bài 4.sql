use RikkeiClinicDB;

DELIMITER //
CREATE PROCEDURE GetPatientDebt (
	IN p_patient_id INT ,
    IN p_phone VARCHAR(15),
    OUT p_total_debt DECIMAL(18,2),
    OUT p_content VARCHAR(255)
)
BEGIN
	IF p_patient_id IS NULL and p_phone IS NULL THEN 
		SET p_content = 'Lỗi. Vui lòng nhập ID và PHONE để truy vấn!';
	ElSE
		IF p_patient_id IS NOT NULL THEN
			SELECT total_due INTO p_total_debt 
            FROM patient_invoices
            WHERE patient_id = p_patient_id;
		ELSE 	
			SELECT pi.total_due INTO p_total_debt
            FROM patient_invoices pi
            JOIN patients p ON p.patient_id = pi.patient_id
            WHERE p.phone = p_phone;
		END IF;
			
		IF p_total_debt IS NULL THEN
			SET p_total_debt = 0;
            SET p_content = 'Không tìm thấy';
		ELSE 
			SET p_content = 'Đã tìm thấy';
		END IF;
	END IF;
END //
DELIMITER ;

-- check bằng ID
CALL GetPatientDebt(1, null, @total_dept , @content);
SELECT @total_dept , @content;

-- Check bằng SDT
CALL GetPatientDebt(null, '0923333444', @total_dept , @content);
SELECT @total_dept , @content;

-- check null cả 2
CALL GetPatientDebt(null, null, @total_dept , @content);
SELECT @total_dept , @content;

-- dữ liệu không tồn tại bảng bệnh nhân có 3 người nên truyền vào trong ID không tồn tại
CALL GetPatientDebt(4, null, @total_dept , @content);
SELECT @total_dept , @content;


-- Đề xuất 2 giải pháp: IF-ELSE và toán tử OR
-- So sánh:
-- IF ELSE: dễ quan sát , logic hơn, mã thì có vẻ khá dài , hiệu năng tốt hơn , linh hoạt và có khả năng bảo trì tốt hơn
-- OR : mã nguồn có thể ngắn vì chỉ cần dùng OR , nhưng hiệu năng kém hơn nếu bảng có nhiều dữ liệu, khó đọc và có thể sẽ dính lỗi khi truy vấn vì có thể truy vấn sai từ cột Phone với cột ID
-- => và cách em lựa chọn là sử dụng IF-ELSE