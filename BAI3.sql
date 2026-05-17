-- =========================
-- TẠO DATABASE MỚI
-- =========================

CREATE DATABASE Clinic_Medicine_Management;
USE Clinic_Medicine_Management;

-- =========================
-- TẠO BẢNG MEDICINES
-- =========================

CREATE TABLE Medicines (
    medicine_id INT PRIMARY KEY AUTO_INCREMENT,
    medicine_name VARCHAR(100) NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    stock INT DEFAULT 0
);

-- =========================
-- TẠO BẢNG LOG LỊCH SỬ GIÁ
-- =========================

CREATE TABLE Price_Changes_Log (
    log_id INT PRIMARY KEY AUTO_INCREMENT,

    medicine_id INT NOT NULL,

    old_price DECIMAL(10,2),
    new_price DECIMAL(10,2),

    change_type VARCHAR(20),

    difference_amount DECIMAL(10,2),

    changed_at DATETIME DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (medicine_id)
    REFERENCES Medicines(medicine_id)
);

-- =========================
-- TẠO TRIGGER KIỂM SOÁT GIÁ
-- =========================

DELIMITER $$

CREATE TRIGGER trg_price_change
BEFORE UPDATE ON Medicines
FOR EACH ROW
BEGIN

    -- CHẶN GIÁ <= 0
    IF NEW.price <= 0 THEN

        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Loi: Gia thuoc moi khong hop le';

    END IF;

    -- TRƯỜNG HỢP TĂNG GIÁ
    IF NEW.price > OLD.price THEN

        INSERT INTO Price_Changes_Log(
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES(
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'TANG GIA',
            NEW.price - OLD.price
        );

    END IF;

    -- TRƯỜNG HỢP GIẢM GIÁ
    IF NEW.price < OLD.price THEN

        INSERT INTO Price_Changes_Log(
            medicine_id,
            old_price,
            new_price,
            change_type,
            difference_amount
        )
        VALUES(
            OLD.medicine_id,
            OLD.price,
            NEW.price,
            'GIAM GIA',
            OLD.price - NEW.price
        );

    END IF;

END$$

DELIMITER ;

-- =========================
-- THÊM DỮ LIỆU MẪU
-- =========================

INSERT INTO Medicines(medicine_name, price, stock)
VALUES
('Paracetamol', 10000, 50),
('Vitamin C', 15000, 40),
('Amoxicillin', 25000, 30);

-- =========================
-- KIỂM THỬ 1: TĂNG GIÁ
-- =========================

UPDATE Medicines
SET price = 12000
WHERE medicine_id = 1;

-- XEM LOG
SELECT * FROM Price_Changes_Log;

-- =========================
-- KIỂM THỬ 2: GIẢM GIÁ
-- =========================

UPDATE Medicines
SET price = 8000
WHERE medicine_id = 1;

-- XEM LOG
SELECT * FROM Price_Changes_Log;

-- =========================
-- KIỂM THỬ 3:
-- UPDATE TỒN KHO
-- KHÔNG SINH LOG
-- =========================

UPDATE Medicines
SET stock = 200
WHERE medicine_id = 1;

-- XEM LOG
SELECT * FROM Price_Changes_Log;

-- =========================
-- KIỂM THỬ 4:
-- NHẬP GIÁ ÂM
-- BỊ CHẶN
-- =========================

UPDATE Medicines
SET price = -5000
WHERE medicine_id = 1;

-- =========================
-- XEM TOÀN BỘ DỮ LIỆU
-- =========================

SELECT * FROM Medicines;

SELECT * FROM Price_Changes_Log;