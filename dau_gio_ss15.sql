create database ss15;
use ss15;

create table students (
	student_id VARCHAR(5) PRIMARY KEY,
    full_name VARCHAR(50) NOT NULL,
    total_debt DECIMAL(10,2) DEFAULT 0 
);

create table subjects (
	subject_id VARCHAR(5) PRIMARY KEY,
    subject_name VARCHAR(50) NOT NULL,
    credits INT CHECK (credits > 0) 
);

create table grades (
	student_id VARCHAR(5),
    subject_id VARCHAR(5),
    primary key (student_id, subject_id),
    score DECIMAL(4,2) CHECK (score BETWEEN 0 AND 10),
    foreign key (student_id) references students (student_id),
    foreign key (subject_id) references subjects (subject_id)
);

create table grade_log (
	log_id INT PRIMARY KEY AUTO_INCREMENT,
    student_id VARCHAR(5),
    old_score DECIMAL(4,2),
    new_score DECIMAL(4,2),
    change_date DATETIME DEFAULT CURRENT_TIMESTAMP,
    foreign key (student_id) references students (student_id)
);

-- cau 1
delimiter //
create trigger tg_check_score 
BEFORE INSERT on grades
for each row 

begin
	if new.score < 0 then 
		set new.score = 0;
	end if;
	if new.score > 10 then 
		set new.score = 10;
	end if;
end //

delimiter ;

insert into students 
values 
('SD001', 'Nguyen Van A',10);

insert into subjects 
values 
('SJ001', 'Cong nghe phan mem',3);

insert into grades 
values 
-- ('SD001','SJ001',-1),
('SD001','SJ001',11);

-- cau 2
start transaction;

insert into students 
values 
('SD002', 'Ha Bich Ngoc',1000000);

update students set total_debt = 5000000 where student_id = 'SD002';

commit;

-- cau 3
drop trigger tg_log_grade_update;
delimiter //

create trigger tg_log_grade_update 
AFTER UPDATE on grades
for each row 

begin
	insert into grade_log (student_id, old_score, new_score)
    values (old.student_id, old.score, new.score);
end //

delimiter ;

update grades set score = 9 where student_id = 'SD001' and subject_id = 'SJ001';

-- Câu 4
DELIMITER $$
CREATE PROCEDURE sp_pay_tuition()
BEGIN
    START TRANSACTION;
    UPDATE students
    SET total_debt = total_debt - 2000000
    WHERE student_id = 'SV01';
    IF (
        SELECT total_debt
        FROM students
        WHERE student_id = 'SV01'
    ) < 0 THEN
        ROLLBACK;
    ELSE
        COMMIT;
    END IF;
END $$
DELIMITER ;

CALL sp_pay_tuition();


-- Câu 5
DELIMITER $$
CREATE TRIGGER tg_prevent_pass_update
BEFORE UPDATE
ON grades
FOR EACH ROW
BEGIN
    IF OLD.score >= 4.0 THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT ='Sinh vien da qua mon nen khong duoc sua diem!';
    END IF;
END $$
DELIMITER ;

UPDATE grades
SET score = 9
WHERE student_id = 'SV01'
AND subject_id = 'MH01';
