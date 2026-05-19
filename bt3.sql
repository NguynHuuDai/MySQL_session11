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


/*
Dữ liệu đầu vào (Input):

Diện bệnh nhân (p_patient_type - kiểu dữ liệu VARCHAR) nhằm xác định mức giảm giá: 'BHYT', 'VIP', hoặc 'THUONG'.

Tổng chi phí gốc (p_total_cost - kiểu dữ liệu DECIMAL).

Dữ liệu đầu ra (Output):

Số tiền thực tế phải thu (p_amount_due).

Chuỗi thông báo kết quả (p_message).
*/

/*
Đề xuất loại tham số phù hợp:
Chúng ta sẽ sử dụng tham số IN cho dữ liệu đầu vào (Diện bệnh nhân và Tổng chi phí).

Đặc biệt, để vừa nhận dữ liệu tính toán ban đầu vừa có thể lưu/xuất kết quả số tiền thu và lời nhắn, chúng ta sử dụng tham số OUT (hoặc INOUT) cho dữ liệu đầu ra. Trong trường hợp này, dùng OUT là tối ưu nhất vì chúng ta chỉ cần nhận kết quả trả về sau khi tính toán.
*/

/*
Giải pháp và các bước thực hiện
Chúng ta sẽ xây dựng một Stored Procedure có tên là CalculatePatientFee theo các bước logic sau:
Bước 1: Kiểm tra tính hợp lệ của tổng chi phí. Nếu tổng chi phí nhỏ hơn 0, lập tức gán số tiền phải thu bằng 0, gán thông báo "Lỗi: Chi phí không hợp lệ" và kết thúc xử lý.
Bước 2: Phân loại diện bệnh nhân và áp dụng công thức.Nếu là 'BHYT': Bệnh nhân được hỗ trợ 80%, chỉ cần đóng 20% chi phí $\rightarrow$ p_amount_due = p_total_cost * 0.2.Nếu là 'VIP': Bệnh nhân được giảm giá 10% tổng chi phí $\rightarrow$ p_amount_due = p_total_cost * 0.9.Nếu là 'THUONG' (hoặc các trường hợp diện khác không đặc biệt): Đóng 100% chi phí $\rightarrow$ p_amount_due = p_total_cost.
Bước 3: Trả về trạng thái thành công. Gán chuỗi thông báo bằng "Đã tính toán xong".
*/


DELIMITER //

CREATE PROCEDURE CalculatePatientFee(
    IN p_patient_type VARCHAR(20),
    IN p_total_cost DECIMAL(18, 2),
    OUT p_amount_due DECIMAL(18, 2),
    OUT p_message VARCHAR(255)
)
BEGIN
    -- Bước 1: Chặn trường hợp chi phí âm
    IF p_total_cost < 0 THEN
        SET p_amount_due = 0;
        SET p_message = 'Lỗi: Chi phí không hợp lệ';
        
    ELSE
        -- Bước 2: Tính toán dựa trên 3 diện bệnh nhân
        CASE p_patient_type
            WHEN 'BHYT' THEN
                SET p_amount_due = p_total_cost * 0.20; -- Hỗ trợ 80%, đóng 20%
            WHEN 'VIP' THEN
                SET p_amount_due = p_total_cost * 0.90; -- Giảm 10%, đóng 90%
            ELSE
                SET p_amount_due = p_total_cost;        -- Diện THUONG hoặc diện khác đóng 100%
        END CASE;
        
        -- Bước 3: Đặt thông báo thành công
        SET p_message = 'Đã tính toán xong';
    END IF;
END //

DELIMITER ;

-- Trường hợp 1: Diện BHYT với chi phí 1,000,000đ (Kỳ vọng: phải thu 200,000đ)

CALL CalculatePatientFee('BHYT', 1000000.00, @result_fee, @result_msg);
SELECT @result_fee AS Amount_Due, @result_msg AS Message;

-- Trường hợp 2: Diện VIP với chi phí 1,000,000đ (Kỳ vọng: phải thu 900,000đ)

CALL CalculatePatientFee('VIP', 1000000.00, @result_fee, @result_msg);
SELECT @result_fee AS Amount_Due, @result_msg AS Message;

-- Trường hợp 3: Diện THUONG với chi phí 1,000,000đ (Kỳ vọng: phải thu 1,000,000đ)

CALL CalculatePatientFee('THUONG', 1000000.00, @result_fee, @result_msg);
SELECT @result_fee AS Amount_Due, @result_msg AS Message;

-- Trường hợp 4: Chặn dữ liệu lỗi khi tổng chi phí là số âm -500,000đ (Kỳ vọng: phải thu 0đ, báo lỗi)

CALL CalculatePatientFee('BHYT', -500000.00, @result_fee, @result_msg);
SELECT @result_fee AS Amount_Due, @result_msg AS Message;