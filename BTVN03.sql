-- tạo bảng để ghi log thay đổi giá

CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_id INT,
    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),
    status_change VARCHAR(20),
    difference_amount DECIMAL(10,2),
    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP
);
DROP TABLE Price_Changes_Log
-- tạo trigger khi thay đổi giá

DELIMITER $$
CREATE TRIGGER changePrice
BEFORE UPDATE on medicines
FOR EACH ROW
BEGIN

	IF NEW.price <0 THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Lỗi: Không được bé hơn 0';
    END IF;
	
    
    IF NEW.price > OLD.price THEN
		INSERT INTO Price_Changes_Log(medicine_id,old_price,new_price,status_change,difference_amount)
        VALUE(OLD.medicine_id,OLD.price,NEW.price,'TĂNG GIÁ',NEW.price - OLD.price);
        END IF;
	 IF NEW.price < OLD.price THEN
		INSERT INTO Price_Changes_Log(medicine_id,old_price,new_price,status_change,difference_amount)
        VALUE(OLD.medicine_id,OLD.price,NEW.price,'GIẢM GIÁ',OLD.price - NEW.price);
        END IF;
END$$
DELIMITER ;
DROP TRIGGER changePrice;
-- Test 1: Tăng giá hợp lệ
UPDATE Medicines
SET price = 120000
WHERE medicine_id = 1;


-- Test 2: Giảm giá hợp lệ
UPDATE Medicines
SET price = 90000
WHERE medicine_id = 1;


-- Test 3: Cập nhật tồn kho (không đổi giá -> không sinh log)
UPDATE Medicines
SET stock_quantity = 200
WHERE medicine_id = 1;


-- Test 4: Nhập giá âm -> bị chặn
UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;

-- XEM Bảng kết quả LOG 
SELECT * FROM Price_Changes_Log;

-- Thời điểm thêm trigger hợp lý nhất là trước khi update nhằm để kiểm tra những dữ liệu mà ta nhập vào cột price có chính xác chưa 
-- sau khi xác nhận đầy đủ và set insert value hợp lý cho bảng log thì mới bắt đầu insert
-- theo tôi nghĩ thì khi xài trigger upadate mà muốn ktra thì cứ để before hết cho an toàn