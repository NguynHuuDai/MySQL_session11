CREATE DATABASE RikkeiClinicDB;
USE RikkeiClinicDB;

-- PHẦN 1: KHỞI TẠO CẤU TRÚC BẢNG 

-- 1. Bảng Bệnh nhân (Patients)
CREATE TABLE Patients (
    patient_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(15) UNIQUE NOT NULL,
    date_of_birth DATE
);

-- 2. Bảng Nhân sự / Bác sĩ (Employees)
CREATE TABLE Employees (
    employee_id INT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    position VARCHAR(50) NOT NULL,
    salary DECIMAL(18,2) NOT NULL
);

-- 3. Bảng Khoa (Departments)
CREATE TABLE Departments (
    dept_id INT PRIMARY KEY,
    dept_name VARCHAR(100) NOT NULL
);

-- 4. Bảng Giường bệnh (Beds)
CREATE TABLE Beds (
    bed_id INT PRIMARY KEY,
    dept_id INT NOT NULL,
    patient_id INT DEFAULT NULL, -- NULL nghĩa là giường trống
    FOREIGN KEY (dept_id) REFERENCES Departments(dept_id),
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- 5. Bảng Lịch khám (Appointments)
CREATE TABLE Appointments (
    appointment_id INT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    appointment_date DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending', -- 'Pending', 'Completed', 'Cancelled'
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (doctor_id) REFERENCES Employees(employee_id)
);

-- 6. Bảng Kho Vật tư Y tế (Inventory)
CREATE TABLE Inventory (
    item_id INT PRIMARY KEY,
    item_name VARCHAR(100) NOT NULL,
    stock_quantity INT NOT NULL DEFAULT 0
);

-- 7. Bảng Kho Thuốc (Medicines)
CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- 8. Bảng Công nợ Bệnh nhân (Patient_Invoices)
CREATE TABLE Patient_Invoices (
    patient_id INT PRIMARY KEY,
    total_due DECIMAL(18,2) NOT NULL DEFAULT 0,
    last_updated DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- 9. Bảng Sản phẩm (Products)
CREATE TABLE Products (
    product_id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    price DECIMAL(18,2) NOT NULL,
    stock INT NOT NULL DEFAULT 0
);

-- 10. Bảng Dịch vụ khám (Services) 
CREATE TABLE Services (
    service_id INT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    price DECIMAL(18,2) NOT NULL
);

-- 11. Bảng Ví điện tử (Wallets) 
CREATE TABLE Wallets (
    patient_id INT PRIMARY KEY,
    balance DECIMAL(18,2) NOT NULL DEFAULT 0,
    status VARCHAR(20) NOT NULL DEFAULT 'Active', -- 'Active', 'Inactive'
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id)
);

-- 12. Bảng Lịch sử sử dụng dịch vụ (Service_Usages) 
CREATE TABLE Service_Usages (
    usage_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    service_id INT NOT NULL,
    actual_price DECIMAL(18,2) DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (patient_id) REFERENCES Patients(patient_id),
    FOREIGN KEY (service_id) REFERENCES Services(service_id)
);

-- PHẦN 2: CHÈN DỮ LIỆU MẪU (TEST CASES)
-- Chèn Bệnh nhân
INSERT INTO Patients (patient_id, full_name, phone, date_of_birth) VALUES
(1, 'Nguyen Van An', '0901111222', '1990-05-15'),
(2, 'Tran Thi Binh', '0912222333', '1985-08-20'),
(3, 'Le Hoang Cuong', '0923333444', '2000-12-01');

-- Chèn Nhân sự 
INSERT INTO Employees (employee_id, full_name, position, salary) VALUES
(101, 'Dr. Hoang Minh', 'Doctor', 20000.00),
(102, 'Dr. Lan Anh', 'Doctor', 25000.00),
(103, 'Nurse Thu Ha', 'Nurse', 12000.00);

-- Chèn Khoa
INSERT INTO Departments (dept_id, dept_name) VALUES
(1, 'Khoa Ngoai'),
(2, 'Khoa Noi'),
(3, 'Khoa ICU');

-- Chèn Giường bệnh
INSERT INTO Beds (bed_id, dept_id, patient_id) VALUES
(101, 1, 1),    -- Bệnh nhân 1 đang nằm giường 101 Khoa Ngoại
(201, 2, NULL), -- Giường 201 Khoa Nội đang trống
(301, 3, 2);    -- Bệnh nhân 2 đang nằm ICU

-- Chèn Lịch khám 
INSERT INTO Appointments (appointment_id, patient_id, doctor_id, appointment_date, status) VALUES
(104, 1, 101, '2026-06-10 08:30:00', 'Pending'),
(105, 2, 102, '2026-05-01 09:00:00', 'Completed'),
(106, 3, 101, '2026-05-02 10:00:00', 'Cancelled');

-- Chèn Vật tư 
INSERT INTO Inventory (item_id, item_name, stock_quantity) VALUES
(10, 'Khau trang y te N95', 1000),
(11, 'Gang tay vo trung', 500),
(12, 'Dung dich sat khuan', 200);

-- Chèn Thuốc
INSERT INTO Medicines (medicine_id, name, price, stock) VALUES
(1, 'Amoxicillin 500mg', 15000, 100),  -- Tồn kho nhiều
(2, 'Panadol Extra', 5000, 5);         -- Tồn kho ít

-- Chèn Công nợ Bệnh nhân
INSERT INTO Patient_Invoices (patient_id, total_due) VALUES
(1, 1500000.00), -- Đã sửa: Nợ 1.5tr để test bài Giải phóng giường bệnh
(2, 0),
(3, 0);

-- Chèn Sản phẩm E-commerce 
INSERT INTO Products (name, price, stock) VALUES
('May do huyet ap Omron', 850000.00, 20),
('May do duong huyet', 450000.00, 15);

-- Chèn Dịch vụ
INSERT INTO Services (service_id, name, price) VALUES
(1, 'Sieu am o bung', 200000.00),
(2, 'Xet nghiem mau', 150000.00),
(3, 'Chup X-Quang', 250000.00);

-- Chèn Ví điện tử
INSERT INTO Wallets (patient_id, balance, status) VALUES
(1, 500000.00, 'Active'),    -- Test Case 1: Đủ tiền thanh toán
(2, 50000.00, 'Active'),     -- Test Case 3: Cháy ví (Chỉ có 50k, không đủ khám 200k)
(3, 1000000.00, 'Inactive'); -- Test Case 2: Nhiều tiền nhưng thẻ bị khóa



/*Thủ tục cần sử dụng tổng cộng 4 tham số:

IN p_patient_id INT: Tham số đầu vào chứa ID bệnh nhân cần tra cứu (có thể nhận NULL).

IN p_phone VARCHAR(15): Tham số đầu vào chứa Số điện thoại bệnh nhân cần tra cứu (có thể nhận NULL).

OUT p_total_due DECIMAL(18,2): Tham số đầu ra chứa tổng số tiền nợ tìm thấy.

OUT p_status_msg VARCHAR(255): Tham số đầu ra chứa thông báo trạng thái phục vụ cho việc hiển thị ở Frontend.

*/
/*
Cách 1: Sử dụng cấu trúc rẽ nhánh IF - ELSEIF - ELSE chia nhỏ kịch bản truy vấn 
Logic: Kiểm tra xem tham số nào có dữ liệu. Nếu chỉ có p_patient_id, thực hiện SELECT theo ID. 
Nếu chỉ có p_phone, thực hiện SELECT theo Số điện thoại. Nếu có cả hai, ưu tiên tìm theo ID hoặc gộp điều kiện.

Cách 2: Sử dụng mệnh đề truy vấn linh hoạt kết hợp toán tử toán học OR (Dynamic-like Static SQL)

Logic: Gom tất cả vào một câu lệnh SELECT duy nhất với điều kiện WHERE linh hoạt xử lý giá trị NULL:
WHERE (p_patient_id IS NOT NULL AND p.patient_id = p_patient_id) OR (p_phone IS NOT NULL AND p.phone = p_phone)
*/


/*
Tiêu chí
Cách 1: Rẽ nhánh IF - ELSE (Tách câu lệnh)
Ưu điểm	
- Tối ưu hiệu năng cực tốt: MySQL dễ dàng sử dụng đúng Index (PRIMARY KEY cho ID hoặc UNIQUE cho Phone).
- Câu lệnh SQL tường minh, dễ đọc, dễ tối ưu độc lập.
Nhược điểm	- Code dài dòng vì phải lặp lại cấu trúc câu lệnh SELECT ở các nhánh khác nhau.


ách 2: Gộp mệnh đề OR (Một câu lệnh)
Ưu điểm
- Code ngắn gọn hơn, không cần viết lại cấu trúc SELECT ... JOIN nhiều lần.

Nhược điểm

- Hiệu năng kém trên tập dữ liệu lớn: Việc dùng toán tử OR phức tạp kèm kiểm tra IS NOT NULL dễ khiến MySQL bỏ qua Index và chuyển sang quét toàn bộ bảng (Full Table Scan), gây chậm hệ thống.


Lựa chọn tối ưu: Cách 1 (Rẽ nhánh IF - ELSE) được lựa chọn vì hệ thống bệnh viện ưu tiên hàng đầu tính chính xác và tốc độ phản hồi (Sử dụng tối đa Index để tránh gây sập hoặc treo server khi lượng dữ liệu lớn).
*/
/*
1. Thiết kế luồng xử lý (Kịch bản chọn Cách 1)
Bước 1 (Chặn Kịch bản 1): Kiểm tra nếu cả p_patient_id và p_phone đều là NULL. Nếu đúng, gán p_total_due = 0, trả về thông báo lỗi nghiệp vụ và kết thúc luôn.

Bước 2 (Khởi tạo biến tạm): Khai báo một biến kiểm tra xem tìm thấy bệnh nhân hay không (ví dụ: v_patient_id).

Bước 3 (Tra cứu theo nhánh):

Nếu p_patient_id có giá trị: Truy vấn tìm patient_id và total_due tương ứng dựa vào ID.

Ngược lại (Nếu p_phone có giá trị): Truy vấn tìm patient_id và total_due tương ứng dựa vào Phone.

Bước 4 (Chặn Kịch bản 2 & Trả kết quả): * Nếu biến v_patient_id vẫn là NULL (không tìm thấy): Gán nợ bằng 0 và thông báo không tìm thấy.

Nếu tìm thấy: Gán giá trị công nợ vào tham số đầu ra và trả về thông báo "Tìm thấy thông tin công nợ bệnh nhân".
*/

DELIMITER //

CREATE PROCEDURE GetPatientDebt(
    IN p_patient_id INT,
    IN p_phone VARCHAR(15),
    OUT p_total_due DECIMAL(18,2),
    OUT p_status_msg VARCHAR(255)
)
BEGIN
    DECLARE v_found_id INT DEFAULT NULL;
    DECLARE v_debt DECIMAL(18,2) DEFAULT 0;

    -- Bước 1: Chặn trường hợp tiếp tân bỏ trống cả 2 thông tin
    IF p_patient_id IS NULL AND p_phone IS NULL THEN
        SET p_total_due = 0;
        SET p_status_msg = 'Lỗi: Vui lòng nhập ID hoặc Số điện thoại để tra cứu!';
        
    ELSE
        -- Bước 3: Rẽ nhánh tìm kiếm để tối ưu hóa Index hiệu năng
        IF p_patient_id IS NOT NULL THEN
            -- Tìm theo ID (Sử dụng PRIMARY KEY của bảng Patients)
            SELECT p.patient_id, IFNULL(i.total_due, 0) 
            INTO v_found_id, v_debt
            FROM Patients p
            LEFT JOIN Patient_Invoices i ON p.patient_id = i.patient_id
            WHERE p.patient_id = p_patient_id;
            
        ELSE
            -- Tìm theo Số điện thoại (Sử dụng UNIQUE KEY của bảng Patients)
            SELECT p.patient_id, IFNULL(i.total_due, 0) 
            INTO v_found_id, v_debt
            FROM Patients p
            LEFT JOIN Patient_Invoices i ON p.patient_id = i.patient_id
            WHERE p.phone = p_phone;
        END IF;

        -- Bước 4: Kiểm tra kết quả sau tra cứu
        IF v_found_id IS NULL THEN
            -- Kịch bản 2: Không tồn tại trong hệ thống
            SET p_total_due = 0;
            SET p_status_msg = 'Không tìm thấy thông tin bệnh nhân trên hệ thống.';
        ELSE
            -- Tìm thấy thành công
            SET p_total_due = v_debt;
            SET p_status_msg = 'Tra cứu thành công. Hiển thị thông tin công nợ.';
        END IF;
        
    END IF;
END //

DELIMITER ;


Để thực hiện kiểm thử, ta chuẩn bị sẵn các câu lệnh khai báo biến môi trường nhận kết quả đầu ra:

SQL
-- Khai báo 2 biến nhận kết quả trả về
SET @out_debt = 0;
SET @out_msg = '';
-- (1) Chi truyền ID (Tìm kiếm bệnh nhân số 1 đang nợ 1.500.000đ)
CALL GetPatientDebt(1, NULL, @out_debt, @out_msg);
SELECT @out_debt AS Total_Due, @out_msg AS Status_Message;

-- (2) Chi truyền Phone (Tìm kiếm bệnh nhân số 2 đang nợ 0đ qua sđt)
CALL GetPatientDebt(NULL, '0912222333', @out_debt, @out_msg);
SELECT @out_debt AS Total_Due, @out_msg AS Status_Message;

-- (3) Truyền NULL cả 2 (Chặn lỗi tiếp tân ấn nhầm nút khi chưa điền dữ liệu)
CALL GetPatientDebt(NULL, NULL, @out_debt, @out_msg);
SELECT @out_debt AS Total_Due, @out_msg AS Status_Message;

-- (4) Truyền dữ liệu không tồn tại (Tìm kiếm thông tin ma không có trong máy)

CALL GetPatientDebt(999, NULL, @out_debt, @out_msg);
SELECT @out_debt AS Total_Due, @out_msg AS Status_Message;