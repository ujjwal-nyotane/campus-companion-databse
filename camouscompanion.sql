drop database Campusdb;

CREATE DATABASE CampusDB;
USE CampusDB;



CREATE TABLE Department (
 DeptID INT PRIMARY KEY,
 DeptName VARCHAR(100) NOT NULL UNIQUE,
 Building VARCHAR(100),
 EstablishedYear SMALLINT
);

CREATE TABLE Program (
 ProgramCode VARCHAR(20) PRIMARY KEY,
 ProgramName VARCHAR(120) NOT NULL,
 Level VARCHAR(2) NOT NULL CHECK (Level IN ('UG','PG')),
 DurationYears TINYINT NOT NULL CHECK (DurationYears BETWEEN 1 AND 6),
 TotalSeats INT CHECK (TotalSeats >= 0),
 DeptID INT NOT NULL,
 FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE Faculty (
 FacultyID INT PRIMARY KEY,
 FirstName VARCHAR(60) NOT NULL, LastName VARCHAR(60) NOT NULL,
 Designation VARCHAR(80), DateOfJoining DATE,
 Email VARCHAR(254) NOT NULL UNIQUE,
 DeptID INT NOT NULL,
 FOREIGN KEY (DeptID) REFERENCES Department(DeptID)
);

CREATE TABLE FacultyPhone (
 FacultyID INT NOT NULL, 
 PhoneNumber VARCHAR(25) NOT NULL,
 PRIMARY KEY (FacultyID, PhoneNumber),
 FOREIGN KEY (FacultyID) REFERENCES Faculty(FacultyID) ON DELETE CASCADE
);

CREATE TABLE Student (
    StudentID INT PRIMARY KEY,
    FirstName VARCHAR(60) NOT NULL,
    LastName VARCHAR(60) NOT NULL,
    DateOfBirth DATE,
    Gender VARCHAR(30),
    Address VARCHAR(255),
    AdmissionYear SMALLINT NOT NULL,
    Status VARCHAR(12) NOT NULL DEFAULT 'Active' CHECK (Status IN ('Active','Suspended','Graduated')),
    ProgramCode VARCHAR(20) NOT NULL,
    FOREIGN KEY (ProgramCode) REFERENCES Program(ProgramCode)
);

CREATE TABLE StudentPhone (
 StudentID INT NOT NULL, PhoneNumber VARCHAR(25) NOT NULL,
 PRIMARY KEY (StudentID, PhoneNumber),
 FOREIGN KEY (StudentID) REFERENCES Student(StudentID) ON DELETE CASCADE
);

CREATE TABLE Course (
 CourseCode VARCHAR(20) PRIMARY KEY,
 CourseTitle VARCHAR(150) NOT NULL,
 Credits SMALLINT NOT NULL CHECK (Credits > 0),
 CourseType VARCHAR(10) NOT NULL CHECK (CourseType IN ('Core','Elective')),
 ProgramCode VARCHAR(20) NOT NULL,
 FOREIGN KEY (ProgramCode) REFERENCES Program(ProgramCode)
);

CREATE TABLE CoursePrerequisite (
 CourseCode VARCHAR(20) NOT NULL,
 PrerequisiteCourseCode VARCHAR(20) NOT NULL,
 PRIMARY KEY (CourseCode, PrerequisiteCourseCode),
 CHECK (CourseCode <> PrerequisiteCourseCode),
 FOREIGN KEY (CourseCode) REFERENCES Course(CourseCode) ON DELETE CASCADE,
 FOREIGN KEY (PrerequisiteCourseCode) REFERENCES Course(CourseCode) ON DELETE CASCADE
);

CREATE TABLE Semester (
 SemesterID INT PRIMARY KEY,
 TermName VARCHAR(40) NOT NULL,
 StartDate DATE NOT NULL, EndDate DATE NOT NULL,
 CHECK (EndDate > StartDate)
);

CREATE TABLE TeachingAssignment (
 AssignmentID INT PRIMARY KEY,
 FacultyID INT NOT NULL, 
 CourseCode VARCHAR(20) NOT NULL,
 SemesterID INT NOT NULL, 
 SectionNumber VARCHAR(10) NOT NULL,
 RoomAllotted VARCHAR(40),
 UNIQUE (CourseCode, SemesterID, SectionNumber),
 FOREIGN KEY (FacultyID) REFERENCES Faculty(FacultyID),
 FOREIGN KEY (CourseCode) REFERENCES Course(CourseCode),
 FOREIGN KEY (SemesterID) REFERENCES Semester(SemesterID)
);

CREATE TABLE Enrollment (
 EnrollmentID INT PRIMARY KEY,
 StudentID INT NOT NULL,
 AssignmentID INT NOT NULL,
 RegistrationDate DATE NOT NULL,
 AttemptNumber SMALLINT NOT NULL CHECK (AttemptNumber > 0),
 UNIQUE (StudentID, AssignmentID, AttemptNumber),
 FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
 FOREIGN KEY (AssignmentID) REFERENCES TeachingAssignment(AssignmentID)
);

CREATE TABLE Exam (
 ExamID INT PRIMARY KEY,
 CourseCode VARCHAR(20) NOT NULL, 
 SemesterID INT NOT NULL,
 ExamType VARCHAR(40) NOT NULL, 
 ExamDate DATE,
 MaxMarks DECIMAL(7,2) NOT NULL CHECK (MaxMarks > 0),
 FOREIGN KEY (CourseCode) REFERENCES Course(CourseCode),
 FOREIGN KEY (SemesterID) REFERENCES Semester(SemesterID)
);

CREATE TABLE Result (
 ResultID INT PRIMARY KEY,
 EnrollmentID INT NOT NULL, 
 ExamID INT NOT NULL,
 MarksObtained DECIMAL(7,2),
 ResultStatus VARCHAR(10) NOT NULL CHECK (ResultStatus IN ('Pass','Fail','Withheld')),
 UNIQUE (EnrollmentID, ExamID),
 CHECK (MarksObtained IS NULL OR MarksObtained >= 0),
 FOREIGN KEY (EnrollmentID) REFERENCES Enrollment(EnrollmentID) ON DELETE CASCADE,
 FOREIGN KEY (ExamID) REFERENCES Exam(ExamID)
);

CREATE TABLE Attendance (
 EnrollmentID INT NOT NULL, AttendanceDate DATE NOT NULL,
 AttendanceStatus VARCHAR(7) NOT NULL CHECK (AttendanceStatus IN ('Present','Absent')),
 PRIMARY KEY (EnrollmentID, AttendanceDate),
 FOREIGN KEY (EnrollmentID) REFERENCES Enrollment(EnrollmentID) ON DELETE CASCADE
);

CREATE TABLE FeePayment (
 PaymentID INT PRIMARY KEY,
 StudentID INT NOT NULL,
 SemesterID INT NOT NULL,
 AmountPaid DECIMAL(10,2) NOT NULL CHECK (AmountPaid > 0),
 PaymentDate DATE,
 PaymentMode VARCHAR(30),
 PaymentStatus VARCHAR(10) NOT NULL CHECK (PaymentStatus IN ('Paid','Pending','Overdue')),
 FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
 FOREIGN KEY (SemesterID) REFERENCES Semester(SemesterID)
);

CREATE TABLE Hostel (
 HostelID INT PRIMARY KEY,
 HostelName VARCHAR(100) NOT NULL UNIQUE,
 Warden VARCHAR(100),
 TotalRooms INT NOT NULL CHECK (TotalRooms >= 0)
);

CREATE TABLE HostelRoom (
 HostelID INT NOT NULL, RoomNumber VARCHAR(15) NOT NULL,
 Capacity SMALLINT NOT NULL CHECK (Capacity > 0),
 RoomType VARCHAR(10) NOT NULL CHECK (RoomType IN ('Single','Shared')),
 PRIMARY KEY (HostelID, RoomNumber),
 FOREIGN KEY (HostelID) REFERENCES Hostel(HostelID) ON DELETE CASCADE
);

CREATE TABLE RoomAllotment (
 AllotmentID INT PRIMARY KEY,
 StudentID INT NOT NULL, HostelID INT NOT NULL,
 RoomNumber VARCHAR(15) NOT NULL,
 StartDate DATE NOT NULL, EndDate DATE,
 FOREIGN KEY (StudentID) REFERENCES Student(StudentID),
 FOREIGN KEY (HostelID, RoomNumber) REFERENCES HostelRoom(HostelID, RoomNumber),
 CHECK (EndDate IS NULL OR EndDate >= StartDate)
);



show tables;


INSERT INTO Department VALUES (1,'Computer Science','Block A',2010);
INSERT INTO Program VALUES ('CSE-AIML','B.E. CSE AI & ML','UG',4,120,1);
INSERT INTO Faculty VALUES (101,'Aarav','Sharma','Assistant Professor','2021-07-01','aarav.sharma@example.edu',1);
INSERT INTO FacultyPhone VALUES (101,'9876500001');
INSERT INTO Student VALUES (1001,'Riya','Verma','2006-04-12','Female','Yamunanagar',2024,'Active','CSE-AIML');
INSERT INTO StudentPhone VALUES (1001,'9876500002');
INSERT INTO Course VALUES ('DBMS301','Database Management Systems',4,'Core','CSE-AIML');
INSERT INTO Course VALUES ('PY101','Python Programming',3,'Core','CSE-AIML');
INSERT INTO CoursePrerequisite VALUES ('DBMS301','PY101');
INSERT INTO Semester VALUES (20261,'Semester 3','2026-07-01','2026-12-15');
INSERT INTO TeachingAssignment VALUES (501,101,'DBMS301',20261,'A','A-204');
INSERT INTO Enrollment VALUES (9001,1001,501,'2026-07-05',1);
INSERT INTO Exam VALUES (7001,'DBMS301',20261,'Midterm','2026-09-20',50.00);
INSERT INTO Result VALUES (8001,9001,7001,42.00,'Pass');
INSERT INTO Attendance VALUES (9001,'2026-09-21','Present');
INSERT INTO FeePayment VALUES (6001,1001,20261,25000.00,'2026-07-10','Online','Paid');
INSERT INTO Hostel VALUES (301,'Alfred Nobel A','Dr. Mehta',80);
INSERT INTO HostelRoom VALUES (301,'A-101',2,'Shared');
INSERT INTO RoomAllotment VALUES (4001,1001,301,'A-101','2026-07-01',NULL);


DELIMITER $$
CREATE PROCEDURE sp_student_attendance_summary()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_enrollment_id INT;
    DECLARE v_student_id INT;
    DECLARE v_first_name VARCHAR(60);
    DECLARE v_last_name VARCHAR(60);
    DECLARE v_present INT DEFAULT 0;
    DECLARE v_absent INT DEFAULT 0;
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_percentage DECIMAL(5,2) DEFAULT 0.00;
    DECLARE cur_enrollments CURSOR FOR
        SELECT e.EnrollmentID, s.StudentID, s.FirstName, s.LastName
        FROM Enrollment e
        JOIN Student s ON s.StudentID = e.StudentID
        ORDER BY e.EnrollmentID;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_attendance_summary;
        RESIGNAL;
    END;
    DROP TEMPORARY TABLE IF EXISTS tmp_attendance_summary;
    CREATE TEMPORARY TABLE tmp_attendance_summary (
        EnrollmentID INT,
        StudentID INT,
        StudentName VARCHAR(125),
        PresentDays INT,
        AbsentDays INT,
        AttendancePercentage DECIMAL(5,2),
        AttendanceRemark VARCHAR(20)
    );
    OPEN cur_enrollments;
    attendance_loop: LOOP
        FETCH cur_enrollments
        INTO v_enrollment_id, v_student_id, v_first_name, v_last_name;
        IF v_done THEN
            LEAVE attendance_loop;
        END IF;
        SELECT
            COALESCE(SUM(AttendanceStatus = 'Present'), 0),
            COALESCE(SUM(AttendanceStatus = 'Absent'), 0),
            COUNT(*)
        INTO v_present, v_absent, v_total
        FROM Attendance
        WHERE EnrollmentID = v_enrollment_id;
        IF v_total = 0 THEN
            SET v_percentage = 0.00;
        ELSE
            SET v_percentage = (v_present / v_total) * 100;
        END IF;
        INSERT INTO tmp_attendance_summary
        VALUES (
            v_enrollment_id,
            v_student_id,
            CONCAT(v_first_name, ' ', v_last_name),
            v_present,
            v_absent,

            v_percentage,
            IF(v_percentage < 75.00, 'Below 75%', 'Satisfactory')
        );
    END LOOP;
    CLOSE cur_enrollments;
    SELECT * FROM tmp_attendance_summary ORDER BY StudentID, EnrollmentID;
    DROP TEMPORARY TABLE tmp_attendance_summary;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_hostel_room_occupancy_report()
BEGIN
    DECLARE v_done BOOLEAN DEFAULT FALSE;
    DECLARE v_hostel_id INT;
    DECLARE v_hostel_name VARCHAR(100);
    DECLARE v_room_number VARCHAR(15);
    DECLARE v_capacity SMALLINT;
    DECLARE v_occupied INT DEFAULT 0;
    DECLARE cur_rooms CURSOR FOR
        SELECT h.HostelID, h.HostelName, hr.RoomNumber, hr.Capacity
        FROM Hostel h
        JOIN HostelRoom hr ON hr.HostelID = h.HostelID
        ORDER BY h.HostelID, hr.RoomNumber;
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = TRUE;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        DROP TEMPORARY TABLE IF EXISTS tmp_room_occupancy;
        RESIGNAL;
    END;
    DROP TEMPORARY TABLE IF EXISTS tmp_room_occupancy;
    CREATE TEMPORARY TABLE tmp_room_occupancy (
        HostelID INT,
        HostelName VARCHAR(100),
        RoomNumber VARCHAR(15),
        Capacity INT,
        OccupiedBeds INT,
        VacantBeds INT,
        OccupancyStatus VARCHAR(20)
    );
    OPEN cur_rooms;
    room_loop: LOOP
        FETCH cur_rooms
        INTO v_hostel_id, v_hostel_name, v_room_number, v_capacity;
        IF v_done THEN
            LEAVE room_loop;
        END IF;
        SELECT COUNT(*)
        INTO v_occupied
        FROM RoomAllotment ra
        WHERE ra.HostelID = v_hostel_id
          AND ra.RoomNumber = v_room_number
          AND ra.StartDate <= CURDATE()
          AND (ra.EndDate IS NULL OR ra.EndDate >= CURDATE());
        INSERT INTO tmp_room_occupancy
        VALUES (
            v_hostel_id,
            v_hostel_name,
            v_room_number,
            v_capacity,
            v_occupied,
            GREATEST(v_capacity - v_occupied, 0),
            CASE
                WHEN v_occupied = 0 THEN 'Vacant'
                WHEN v_occupied >= v_capacity THEN 'Full'
                ELSE 'Available'
            END
        );
    END LOOP;
    CLOSE cur_rooms;

    SELECT * FROM tmp_room_occupancy ORDER BY HostelID, RoomNumber;
    DROP TEMPORARY TABLE tmp_room_occupancy;
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_enroll_student(
    IN p_enrollment_id INT,
    IN p_student_id INT,
    IN p_assignment_id INT,
    IN p_registration_date DATE,
    IN p_attempt_number SMALLINT,
    OUT p_status VARCHAR(255)
)
BEGIN
    DECLARE v_student_count INT DEFAULT 0;
    DECLARE v_assignment_count INT DEFAULT 0;
    DECLARE v_program_match INT DEFAULT 0;
    DECLARE v_duplicate_count INT DEFAULT 0;
    DECLARE v_error_message TEXT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_message = MESSAGE_TEXT;
        ROLLBACK;
        SET p_status = CONCAT('FAILED: ', v_error_message);
    END;
    SET p_status = 'NOT PROCESSED';
    START TRANSACTION;
    SELECT COUNT(*) INTO v_student_count
    FROM Student WHERE StudentID = p_student_id;
    IF v_student_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student does not exist';
    END IF;
    SELECT COUNT(*) INTO v_assignment_count
    FROM TeachingAssignment WHERE AssignmentID = p_assignment_id;
    IF v_assignment_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Teaching assignment does not exist';
    END IF;
    SELECT COUNT(*) INTO v_program_match
    FROM Student s
    JOIN TeachingAssignment ta ON ta.AssignmentID = p_assignment_id
    JOIN Course c ON c.CourseCode = ta.CourseCode
    WHERE s.StudentID = p_student_id
      AND s.ProgramCode = c.ProgramCode;
    IF v_program_match = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student and course belong to different programs';
    END IF;
    SELECT COUNT(*) INTO v_duplicate_count
    FROM Enrollment
    WHERE EnrollmentID = p_enrollment_id
       OR (StudentID = p_student_id
           AND AssignmentID = p_assignment_id
           AND AttemptNumber = p_attempt_number);
    IF v_duplicate_count > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment ID or student-attempt combination already exists';
    END IF;
    INSERT INTO Enrollment
        (EnrollmentID, StudentID, AssignmentID, RegistrationDate, AttemptNumber)
    VALUES
        (p_enrollment_id, p_student_id, p_assignment_id,

         p_registration_date, p_attempt_number);
    COMMIT;
    SET p_status = 'SUCCESS: Student enrolled';
END$$
DELIMITER ;

DELIMITER $$
CREATE PROCEDURE sp_record_exam_result(
    IN p_result_id INT,
    IN p_enrollment_id INT,
    IN p_exam_id INT,
    IN p_marks DECIMAL(7,2),
    IN p_result_status VARCHAR(10),
    OUT p_status VARCHAR(255)
)
BEGIN
    DECLARE v_exam_max DECIMAL(7,2);
    DECLARE v_exam_count INT DEFAULT 0;
    DECLARE v_enrollment_count INT DEFAULT 0;
    DECLARE v_course_match INT DEFAULT 0;
    DECLARE v_duplicate_count INT DEFAULT 0;
    DECLARE v_error_message TEXT;
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        GET DIAGNOSTICS CONDITION 1 v_error_message = MESSAGE_TEXT;
        ROLLBACK;
        SET p_status = CONCAT('FAILED: ', v_error_message);
    END;
    SET p_status = 'NOT PROCESSED';
    START TRANSACTION;
    SELECT COUNT(*) INTO v_exam_count
    FROM Exam WHERE ExamID = p_exam_id;
    IF v_exam_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Exam does not exist';
    END IF;
    SELECT COUNT(*) INTO v_enrollment_count
    FROM Enrollment WHERE EnrollmentID = p_enrollment_id;
    IF v_enrollment_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment does not exist';
    END IF;
    SELECT MaxMarks INTO v_exam_max
    FROM Exam WHERE ExamID = p_exam_id;
    IF p_marks IS NOT NULL AND (p_marks < 0 OR p_marks > v_exam_max) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Marks must be between zero and exam maximum marks';
    END IF;
    SELECT COUNT(*) INTO v_course_match
    FROM Enrollment e
    JOIN TeachingAssignment ta ON ta.AssignmentID = e.AssignmentID
    JOIN Exam ex ON ex.ExamID = p_exam_id
    WHERE e.EnrollmentID = p_enrollment_id
      AND ta.CourseCode = ex.CourseCode
      AND ta.SemesterID = ex.SemesterID;
    IF v_course_match = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Exam does not match enrollment course and semester';
    END IF;
    SELECT COUNT(*) INTO v_duplicate_count
    FROM Result
    WHERE ResultID = p_result_id
       OR (EnrollmentID = p_enrollment_id AND ExamID = p_exam_id);
    IF v_duplicate_count > 0 THEN

        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Result ID or enrollment-exam result already exists';
    END IF;
    INSERT INTO Result
        (ResultID, EnrollmentID, ExamID, MarksObtained, ResultStatus)
    VALUES
        (p_result_id, p_enrollment_id, p_exam_id, p_marks, p_result_status);
    COMMIT;
    SET p_status = 'SUCCESS: Examination result recorded';
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION fn_attendance_percentage(p_enrollment_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_present INT DEFAULT 0;
    DECLARE v_total INT DEFAULT 0;
    DECLARE v_exists INT DEFAULT 0;
    SELECT COUNT(*) INTO v_exists
    FROM Enrollment
    WHERE EnrollmentID = p_enrollment_id;
    IF v_exists = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Enrollment does not exist';
    END IF;
    SELECT
        COALESCE(SUM(AttendanceStatus = 'Present'), 0),
        COUNT(*)
    INTO v_present, v_total
    FROM Attendance
    WHERE EnrollmentID = p_enrollment_id;
    IF v_total = 0 THEN
        RETURN 0.00;
    END IF;
    RETURN ROUND((v_present / v_total) * 100, 2);
END$$
DELIMITER ;

DELIMITER $$
CREATE FUNCTION fn_exam_percentage(p_result_id INT)
RETURNS DECIMAL(5,2)
READS SQL DATA
BEGIN
    DECLARE v_marks DECIMAL(7,2);
    DECLARE v_max_marks DECIMAL(7,2);
    DECLARE v_result_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_result_count
    FROM Result
    WHERE ResultID = p_result_id;
    IF v_result_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Result does not exist';
    END IF;
    SELECT r.MarksObtained, ex.MaxMarks
    INTO v_marks, v_max_marks
    FROM Result r
    JOIN Exam ex ON ex.ExamID = r.ExamID
    WHERE r.ResultID = p_result_id;
    IF v_marks IS NULL THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Percentage unavailable because marks are NULL';
    END IF;
    IF v_max_marks <= 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Maximum marks must be greater than zero';
    END IF;
    RETURN ROUND((v_marks / v_max_marks) * 100, 2);
END$$
DELIMITER ;

DELIMITER $$
CREATE TRIGGER trg_validate_result_marks
BEFORE INSERT ON Result
FOR EACH ROW
BEGIN
    DECLARE v_max_marks DECIMAL(7,2);
    DECLARE v_exam_count INT DEFAULT 0;
    SELECT COUNT(*) INTO v_exam_count
    FROM Exam
    WHERE ExamID = NEW.ExamID;
    IF v_exam_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Cannot record result: exam does not exist';
    END IF;
    SELECT MaxMarks INTO v_max_marks
    FROM Exam
    WHERE ExamID = NEW.ExamID;
    IF NEW.MarksObtained IS NOT NULL
       AND (NEW.MarksObtained < 0 OR NEW.MarksObtained > v_max_marks) THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Invalid marks: marks must be within exam maximum';
    END IF;
END$$
DELIMITER ;


DELIMITER $$
CREATE TRIGGER trg_validate_room_allotment
BEFORE INSERT ON RoomAllotment
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT DEFAULT 0;
    DECLARE v_room_count INT DEFAULT 0;
    DECLARE v_room_occupancy INT DEFAULT 0;
    DECLARE v_student_overlap INT DEFAULT 0;
    IF NEW.EndDate IS NOT NULL AND NEW.EndDate < NEW.StartDate THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Room allotment end date cannot be before start date';
    END IF;
    SELECT COUNT(*) INTO v_room_count
    FROM HostelRoom
    WHERE HostelID = NEW.HostelID
      AND RoomNumber = NEW.RoomNumber;
    IF v_room_count = 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Hostel room does not exist';
    END IF;
    SELECT Capacity INTO v_capacity
    FROM HostelRoom
    WHERE HostelID = NEW.HostelID
      AND RoomNumber = NEW.RoomNumber;
    SELECT COUNT(*) INTO v_room_occupancy
    FROM RoomAllotment ra
    WHERE ra.HostelID = NEW.HostelID
      AND ra.RoomNumber = NEW.RoomNumber
      AND ra.StartDate <= COALESCE(NEW.EndDate, '9999-12-31')
      AND COALESCE(ra.EndDate, '9999-12-31') >= NEW.StartDate;
    IF v_room_occupancy >= v_capacity THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Room capacity exceeded for the requested allotment period';
    END IF;
    SELECT COUNT(*) INTO v_student_overlap
    FROM RoomAllotment ra
    WHERE ra.StudentID = NEW.StudentID
      AND ra.StartDate <= COALESCE(NEW.EndDate, '9999-12-31')
      AND COALESCE(ra.EndDate, '9999-12-31') >= NEW.StartDate;
    IF v_student_overlap > 0 THEN
        SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = 'Student already has an overlapping room allotment';
    END IF;
END$$
DELIMITER ;








CALL sp_student_attendance_summary();
CALL sp_hostel_room_occupancy_report();


SET @enroll_status = '';
CALL sp_enroll_student(9002, 1001, 501, '2026-12-09', 2, @enroll_status);
SELECT @enroll_status AS EnrollmentStatus;


SET @result_status = '';
CALL sp_record_exam_result(8002, 9002, 7001, 45.00, 'Pass', @result_status);
SELECT @result_status AS ResultStatus;


SELECT fn_attendance_percentage(9001) AS AttendancePercentage;
SELECT fn_exam_percentage(8001) AS ExamPercentage;


SELECT * FROM Department;
SELECT * FROM Student;


describe student;


SELECT
    s.StudentID,
    s.FirstName,
    p.ProgramName,
    d.DeptName
FROM Student s
JOIN Program p
    ON s.ProgramCode = p.ProgramCode
JOIN Department d
    ON p.DeptID = d.DeptID;
    
SELECT e.EnrollmentID, s.FirstName,
       c.CourseTitle, ta.SectionNumber,
       f.FirstName AS Faculty
FROM Enrollment e
JOIN Student s ON e.StudentID = s.StudentID
JOIN TeachingAssignment ta
     ON e.AssignmentID = ta.AssignmentID
JOIN Course c ON ta.CourseCode = c.CourseCode
JOIN Faculty f ON ta.FacultyID = f.FacultyID;


SELECT r.ResultID, e.EnrollmentID,
       ex.ExamType, r.MarksObtained,
       r.ResultStatus
FROM Result r
JOIN Enrollment e
     ON r.EnrollmentID = e.EnrollmentID
JOIN Exam ex ON r.ExamID = ex.ExamID;



CALL sp_hostel_room_occupancy_report();

SET @enroll_status = '';
CALL sp_enroll_student(9002, 1001, 501, '2026-12-09', 2, @enroll_status);
SELECT @enroll_status AS EnrollmentStatus;

-- Duplicate test
CALL sp_enroll_student(9003, 1001, 501, '2026-12-09', 2, @enroll_status);
SELECT @enroll_status AS EnrollmentStatus;


SET @result_status = '';
CALL sp_record_exam_result(8002, 9002, 7001, 45.00, 'Pass', @result_status);
SELECT @result_status AS ResultStatus;

-- Marks exceeding maximum (50) test
CALL sp_record_exam_result(8003, 9002, 7001, 55.00, 'Pass', @result_status);
SELECT @result_status AS ResultStatus;

SELECT fn_attendance_percentage(9001) AS AttendancePercentage;

-- Invalid ID test


SELECT fn_exam_percentage(8001) AS ExamPercentage;

-- Invalid ID test
SELECT fn_exam_percentage(9999);

-- Invalid insert test (Exam 7001 MaxMarks = 50)
INSERT INTO Result (ResultID, EnrollmentID, ExamID, MarksObtained, ResultStatus)
VALUES (8999, 9001, 7001, 55.00, 'Pass');

-- Overlap test for Student 1001 (already allotted in A-101)
INSERT INTO RoomAllotment (AllotmentID, StudentID, HostelID, RoomNumber, StartDate, EndDate)
VALUES (4999, 1001, 301, 'A-101', '2026-12-01', NULL);


CALL sp_student_attendance_summary();





































