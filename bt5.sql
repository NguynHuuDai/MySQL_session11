-- 1. Sơ đồ luồng xử lý
/*
[BẮT ĐẦU: Nhận Patient_ID & Dept_ID]
         │
         ▼
[CHỐT 1: Kiểm tra Khoa đích] ──(Không tồn tại)──► [Hủy: Báo lỗi Khoa không tồn tại]
         │ (Tồn tại)
         ▼
[CHỐT 2: Kiểm tra Bệnh nhân]
   - Có đang nằm viện không?
   - Có nợ viện phí không? ────(Không hợp lệ)───► [Hủy: Giữ nguyên giường cũ & Báo lỗi]
         │ (Hợp lệ)
         ▼
[GỌI THỦ TỤC PHỤ: Tìm giường]
         │
         ▼
[CHỐT 3: Kiểm tra Giường trống] ─(Hết giường)──► [Hủy: Giữ nguyên giường cũ & Báo lỗi]
         │ (Tìm thấy Bed_ID)
         ▼
[BẮT ĐẦU TRANSACTON]
   - Bước 1: Giải phóng giường cũ (Đặt patient_id = NULL)
   - Bước 2: Cập nhật giường mới (Đặt patient_id = p_patient_id)
[COMMIT TRANSACTION]
         │
         ▼
[KẾT THÚC: Trả về Mã giường mới + Thông báo thành công]
*/

/*
Để đảm bảo tính modular (kiến trúc phân lớp), chúng ta sẽ có:

Procedure Phụ (FindAvailableBed): Chuyên trách tìm kiếm. Thủ tục này nhận IN p_dept_id và trả kết quả ra ngoài qua một tham số OUT p_bed_id INT.

Procedure Master (TransferPatientWard): Tiếp nhận yêu cầu từ y tá. Thủ tục này sẽ khai báo một biến cục bộ (DECLARE v_new_bed_id INT;), sau đó gọi thủ tục phụ và truyền biến cục bộ này vào tham số OUT của thủ tục phụ để "hứng" mã giường trống trả về.
*/
DELIMITER //

CREATE PROCEDURE FindAvailableBed(
    IN p_dept_id INT,
    OUT p_bed_id INT
)
BEGIN
    -- Tìm giường đầu tiên còn trống (patient_id IS NULL) thuộc khoa yêu cầu
    -- Dùng LIMIT 1 để tối ưu tốc độ quét dữ liệu
    SET p_bed_id = NULL;
    
    SELECT bed_id INTO p_bed_id
    FROM Beds
    WHERE dept_id = p_dept_id AND patient_id IS NULL
    LIMIT 1;
END //

DELIMITER ;

DELIMITER //

CREATE PROCEDURE TransferPatientWard(
    IN p_patient_id INT,
    IN p_target_dept_id INT,
    OUT p_assigned_bed_id INT,
    OUT p_status_msg VARCHAR(255)
)
BEGIN
    -- Khai báo các biến tạm để kiểm tra logic
    DECLARE v_dept_name VARCHAR(100) DEFAULT NULL;
    DECLARE v_patient_exists INT DEFAULT 0;
    DECLARE v_invoice_status DECIMAL(18,2) DEFAULT 0;
    DECLARE v_current_bed_id INT DEFAULT NULL;
    DECLARE v_new_bed_id INT DEFAULT NULL;

    -- Mặc định ban đầu cấu hình đầu ra thất bại
    SET p_assigned_bed_id = 0;

    -- CHỐT 1: Kiểm tra mã khoa chuyển đến có tồn tại không
    SELECT dept_name INTO v_dept_name FROM Departments WHERE dept_id = p_target_dept_id;
    IF v_dept_name IS NULL THEN
        SET p_status_msg = 'Hủy: Khoa chuyển đến không tồn tại trên hệ thống.';
        
    ELSE
        -- CHỐT 2: Kiểm tra bệnh nhân có tồn tại và đang nội trú không (Dựa trên bảng Beds)
        SELECT COUNT(*), bed_id INTO v_patient_exists, v_current_bed_id
        FROM Beds 
        WHERE patient_id = p_patient_id;

        -- Bẫy dữ liệu: Bệnh nhân đã xuất viện (Trạng thái Completed / Không có giường nội trú hiện tại)
        IF v_patient_exists = 0 OR v_current_bed_id IS NULL THEN
            SET p_status_msg = 'Hủy: Bệnh nhân không ở trong trạng thái nội trú hoặc đã làm thủ tục xuất viện.';
            
        ELSE
            -- GỌI THỦ TỤC PHỤ: Tìm giường trống tại khoa mới
            CALL FindAvailableBed(p_target_dept_id, v_new_bed_id);

            -- CHỐT 3: Bẫy Overbooking (Khoa mới hết giường)
            IF v_new_bed_id IS NULL THEN
                SET p_status_msg = CONCAT('Từ chối: Khoa ', v_dept_name, ' đã hết giường.');
                
            ELSE
                -- TẤT CẢ ĐIỀU KIỆN HỢP LỆ -> TIẾN HÀNH TRANSACTION AN TOÀN DỮ LIỆU
                START TRANSACTION;
                
                -- Bước 1: Giải phóng giường cũ của bệnh nhân
                UPDATE Beds 
                SET patient_id = NULL 
                WHERE bed_id = v_current_bed_id;
                
                -- Bước 2: Gán bệnh nhân vào giường mới tìm được
                UPDATE Beds 
                SET patient_id = p_patient_id 
                WHERE bed_id = v_new_bed_id;
                
                -- Hoàn tất giao dịch thành công
                COMMIT;

                -- Trả kết quả đầu ra
                SET p_assigned_bed_id = v_new_bed_id;
                SET p_status_msg = CONCAT('Thành công: Đã chuyển bệnh nhân đến khoa ', v_dept_name, ', giường số ', v_new_bed_id);
            END IF;
        END IF;
    END IF;
END //

DELIMITER ;

-- Kiểm thử
SET @out_bed = 0;
SET @out_msg = '';

-- Kịch bản 1: Chuyển khoa thành công
CALL TransferPatientWard(1, 2, @out_bed, @out_msg);
SELECT @out_bed AS Assigned_Bed_ID, @out_msg AS Status_Message;

-- Kịch bản 2: Bẫy Overbooking
CALL TransferPatientWard(1, 3, @out_bed, @out_msg);
SELECT @out_bed AS Assigned_Bed_ID, @out_msg AS Status_Message;

-- Kịch bản 3:Bẫy bệnh nhân đã xuất viện
CALL TransferPatientWard(3, 2, @out_bed, @out_msg);
SELECT @out_bed AS Assigned_Bed_ID, @out_msg AS Status_Message;

-- Kịch bản 4: Chuyển vào một Khoa có mã Dept_ID không tồn tại
CALL TransferPatientWard(1, 999, @out_bed, @out_msg);
SELECT @out_bed AS Assigned_Bed_ID, @out_msg AS Status_Message;