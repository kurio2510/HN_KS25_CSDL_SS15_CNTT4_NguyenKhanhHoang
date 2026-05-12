CREATE DATABASE StudentManagement;
USE StudentManagement;

-- Tạo table 
CREATE TABLE students(
student_id VARCHAR(5) PRIMARY KEY,
full_name VARCHAR(50) NOT NULL,
total_debt DECIMAL(10,2) DEFAULT 0
);

CREATE TABLE subject(
subject_id VARCHAR(5) PRIMARY KEY,
subject_name VARCHAR(50) NOT NULL,
credits INT CHECK (credits > 0)
);

CREATE TABLE grades(
student_id VARCHAR(5),
subject_id VARCHAR(5),
score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),

PRIMARY KEY(student_id,subject_id),

FOREIGN KEY (student_id) REFERENCES students(student_id),
FOREIGN KEY (subject_id) REFERENCES subject(subject_id)
);

CREATE TABLE grade_log(
log_id INT PRIMARY KEY AUTO_INCREMENT,
student_id VARCHAR(5), 
old_score DECIMAL(4,2),
new_score DECIMAL(4,2),
change_date DATETIME DEFAULT CURRENT_TIMESTAMP,

FOREIGN KEY (student_id) REFERENCES students(student_id)
);

-- INSERT để test
INSERT INTO students(student_id, full_name, total_debt)
VALUES
('SV01', 'Nguyen Van A', 3000000),
('SV03', 'Tran Thi B', 1000000),
('SV04', 'Le Van C', 0);

INSERT INTO subject(subject_id, subject_name, credits)
VALUES
('MH01', 'Database', 3),
('MH02', 'Java Core', 4),
('MH03', 'Web Design', 2);

INSERT INTO grades(student_id, subject_id, score)
VALUES
('SV01', 'MH01', 12),
('SV01', 'MH02', -5),
('SV03', 'MH01', 7.5),
('SV04', 'MH03', 3.0);

PHẦN A – CƠ BẢN
-- Bài 1 (trigger)
DELIMITER //

CREATE TRIGGER tg_check_score
BEFORE INSERT ON grades
FOR EACH ROW
BEGIN
	IF NEW.score < 0 
    THEN SET NEW.score = 0;
    ELSEIF NEW.score > 10
	THEN SET NEW.score = 10;
    END IF;
END //

DELIMITER ; 

-- Bài 2(Transaction)
START TRANSACTION;
	INSERT INTO students(student_id, full_name)
	VALUES ('SV02', 'Ha Bich Ngoc');

	UPDATE students
	SET total_debt = 5000000
	WHERE student_id = 'SV02';
COMMIT;

-- PHẦN B – KHÁ
-- Bài 3(Trigger)
DELIMITER //

CREATE TRIGGER tg_log_grade_update
AFTER UPDATE ON grades
FOR EACH ROW
BEGIN
    INSERT INTO grade_log(
        student_id,
        old_score,
        new_score,
        change_date
    )
    VALUES(
        NEW.student_id,
        OLD.score,
        NEW.score,
        NOW()
    );
END //

DELIMITER ;

-- Câu 4 (Transaction & Procedure cơ bản)
DELIMITER //

CREATE PROCEDURE sp_pay_tuition()
BEGIN
    DECLARE debt DECIMAL(10,2);
    START TRANSACTION;
    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';
    
    SELECT total_debt
    INTO debt
    FROM students
    WHERE student_id = 'SV01';
    IF debt < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END //

DELIMITER ;

-- PHẦN C – GIỎI 
-- Câu 5 (Trigger nâng cao)
DELIMITER //

CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE ON grades
FOR EACH ROW
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Sinh viên đã qua môn (Điểm cũ >= 4.0) thì không được phép sửa điểm nữa để đảm bảo tính minh bạch';
    END IF;
END //

DELIMITER ;