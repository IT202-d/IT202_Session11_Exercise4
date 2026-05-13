-- PHẦN A: PHÂN TÍCH & ĐỀ XUẤT ĐA GIẢI PHÁP
-- 1. Định nghĩa I/O (Input/Output)
-- Tham số vào (IN): p_PatientID (Kiểu dữ liệu: INT, cho phép NULL).
-- Tham số vào (IN): p_Phone (Kiểu dữ liệu: VARCHAR, cho phép NULL).
-- Tham số ra (OUT): p_TotalDebt (Kiểu dữ liệu: DECIMAL, trả về số nợ).
-- Tham số ra (OUT): p_StatusMessage (Kiểu dữ liệu: VARCHAR, trả về trạng thái).
-- 2. Đề xuất 2 giải pháp logic
-- Cách 1 (Rẽ nhánh IF-ELSE): Sử dụng các điều kiện IF độc lập để kiểm tra từng trường hợp nhập dữ liệu đầu vào.
-- Cách 2 (Mệnh đề WHERE linh hoạt): Gộp chung vào một câu SELECT bằng toán tử OR kết hợp kiểm tra IS NULL.

-- 3. So sánh & Lựa chọn giải pháp
-- Cách 1: sử dụng rẽ nhánh IF/ELSE 
-- Ưu điểm: Tối ưu Index cực tốt. Execution Plan rõ ràng. Dễ bão trì mã nguồn.
-- Nhược điểm: code dài dòng hơn.

-- Cách 2: sử dụng Where linh hoạt (OR)
-- Ưu điểm: code ngắn gọn hơn. Chỉ dùng một câu query
-- Nhược điểm: Không tận dụng được index. Dễ gây chậm hệ thống.


/* 
Thiết kế luồng xử lý:
Kiểm tra nếu cả hai tham số đầu vào đều NULL.
Trả về lỗi lập tức nếu vi phạm điều kiện trên.
Đặt giá trị mặc định cho số nợ bằng 0.
Đặt thông báo mặc định là không tìm thấy.
Kiểm tra nếu p_PatientID có dữ liệu thì truy vấn theo ID.
Kiểm tra nếu p_Phone có dữ liệu thì truy vấn theo Phone.
Gán kết quả tìm thấy vào các tham số đầu ra.*/


-- Triển khai code
DELIMITER //

CREATE PROCEDURE GetPatientDebt (
    IN p_PatientID INT,
    IN p_Phone VARCHAR(15),
    OUT p_TotalDebt DECIMAL(15, 2),
    OUT p_StatusMessage VARCHAR(255)
)
proc_label: BEGIN
    -- Bước 1: Chặn kịch bản lười biếng (Cả 2 đều NULL)
    IF p_PatientID IS NULL AND p_Phone IS NULL THEN
        SET p_TotalDebt = 0;
        SET p_StatusMessage = 'Lỗi: Không được để trống cả ID và Số điện thoại!';
        LEAVE proc_label;
    END IF;

    -- Khởi tạo giá trị mặc định cho kịch bản không tìm thấy
    SET p_TotalDebt = 0;
    SET p_StatusMessage = 'Không tìm thấy thông tin bệnh nhân trong hệ thống.';

    -- Bước 2: Rẽ nhánh xử lý để tối ưu hiệu năng Index
    IF p_PatientID IS NOT NULL THEN
        IF EXISTS (SELECT 1 FROM Patients WHERE PatientID = p_PatientID) THEN
            SELECT TotalDebt, 'Tra cứu thành công.'
            INTO p_TotalDebt, p_StatusMessage
            FROM Patients
            WHERE PatientID = p_PatientID;
        END IF;
        
    ELSEIF p_Phone IS NOT NULL THEN
        IF EXISTS (SELECT 1 FROM Patients WHERE Phone = p_Phone) THEN
            SELECT TotalDebt, 'Tra cứu thành công.'
            INTO p_TotalDebt, p_StatusMessage
            FROM Patients
            WHERE Phone = p_Phone;
        END IF;
    END IF;

END //

DELIMITER ;
--  Nghiệm thu hệ thống (4 lệnh CALL)
-- Khởi tạo biến để nhận kết quả đầu ra
SET @debt = 0;
SET @msg = '';

-- (1) Chỉ truyền ID bệnh nhân
CALL GetPatientDebt(101, NULL, @debt, @msg);
SELECT @debt AS TraVe_No, @msg AS ThongBao;

-- (2) Chỉ truyền Số điện thoại
CALL GetPatientDebt(NULL, '0901234567', @debt, @msg);
SELECT @debt AS TraVe_No, @msg AS ThongBao;

-- (3) Truyền NULL cả 2 tham số (Kịch bản chặn lỗi)
CALL GetPatientDebt(NULL, NULL, @debt, @msg);
SELECT @debt AS TraVe_No, @msg AS ThongBao;

-- (4) Truyền dữ liệu không tồn tại trong DB
CALL GetPatientDebt(9999, NULL, @debt, @msg);
SELECT @debt AS TraVe_No, @msg AS ThongBao;

