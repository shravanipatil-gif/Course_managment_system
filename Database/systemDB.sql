CREATE DATABASE course_managment_system;
show tables;

USE course_managment_system;

CREATE TABLE courses(
course_id INT PRIMARY KEY AUTO_INCREMENT,
course_name VARCHAR(150),
description VARCHAR(150),
start_date DATE,
end_date DATE,
total_planed_hours DECIMAL(8,2),
status enum('active', 'inactive') default 'active'
);

CREATE TABLE users(
staff_id INT PRIMARY KEY AUTO_INCREMENT,
name VARCHAR(100) NOT NULL,
email VARCHAR(100) NOT NULL,
password VARCHAR(255) NOT NULL,
phone varchar(255),
designation varchar(100),
role enum('Admin', 'Staff') not null,
status enum('Active', 'Inactive') default 'Active'
);

CREATE TABLE modules(
module_id INT PRIMARY KEY AUTO_INCREMENT,
course_id INT, 
constraint fk_course_id foreign key(course_id)
references courses(course_id),
module_name varchar(150),
planned_hours decimal(8,2),
status enum("Active","Inactive") DEFAULT "Active"
);

CREATE TABLE schedules(
schedule_id INT PRIMARY KEY AUTO_INCREMENT,
course_id INT, 
constraint fk_schedules_course foreign key(course_id)
references courses(course_id),
module_id INT,
constraint fk_schedules_module foreign key(module_id)
references modules(module_id),
staff_id INT,
CONSTRAINT fk_schedules_staff
        FOREIGN KEY(staff_id)
        REFERENCES users(staff_id),
schedule_date date,
start_time time,
end_time time,
session_type enum('Theory', 'Practical', 'Workshop') default "theory",
topic varchar(255),
status enum('Active', 'Inactive') default 'Active',
created_by int,
CONSTRAINT fk_created_by
        FOREIGN KEY(created_by)
        REFERENCES users(staff_id),
created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE teaching_logs(
log_id INT PRIMARY KEY AUTO_INCREMENT,
schedule_id INT,
CONSTRAINT fk_schedule_id
        FOREIGN KEY(schedule_id)
        REFERENCES schedules(schedule_id),
staff_id INT,
CONSTRAINT fk_staff_id
        FOREIGN KEY(staff_id)
        REFERENCES users(staff_id),
topics_covered VARCHAR(150),
actual_start_time time,
actual_end_time time,
hours_completed decimal(5,2),
remarks VARCHAR(150),
status VARCHAR(150),
reviewed_by INT,
CONSTRAINT fk_teaching_logs_reviewer
        FOREIGN KEY(reviewed_by)
        REFERENCES users(staff_id),
rejection_reason varchar(150),
reviewed_at TIMESTAMP,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
                ON UPDATE CURRENT_TIMESTAMP
);


INSERT INTO courses
(course_name, description, start_date, end_date, total_planed_hours, status)
VALUES
('Machine Learning', 'Introduction to Machine Learning', '2026-01-01', '2026-03-31', 120.00, 'active'),

('Excel', 'Spreadsheet and Data Analysis', '2026-01-05', '2026-02-28', 80.00, 'active'),

('Regression', 'Understanding Regression Techniques', '2026-02-01', '2026-04-30', 100.00, 'active'),

('Java Programming', 'Core Java and OOP Concepts', '2026-01-10', '2026-04-10', 150.00, 'active'),

('Web Development', 'HTML CSS JavaScript and React', '2026-02-15', '2026-05-15', 180.00, 'inactive');



INSERT INTO users
(name, email, password, phone, designation, role, status)
VALUES
('Rahul Sharma', 'rahul@gmail.com', 'pass_123', '9876543210', 'Administrator', 'Admin', 'Active'),

('Priya Patil', 'priya@gmail.com', 'pass_123', '9876543211', 'Senior Faculty', 'Staff', 'Active'),

('Amit Deshmukh', 'amit@gmail.com', 'pass_123', '9876543212', 'Faculty', 'Staff', 'Active'),

('Neha Joshi', 'neha@gmail.com', 'pass_123', '9876543213', 'Assistant Faculty', 'Staff', 'Active'),

('Rohan Kulkarni', 'rohan@gmail.com', 'pass_123', '9876543214', 'Faculty', 'Staff', 'Inactive');



INSERT INTO modules
(course_id, module_name, planned_hours, status)
VALUES
(1, 'Introduction to Machine Learning', 20.00, 'Active'),

(1, 'Supervised Learning', 30.00, 'Active'),

(2, 'Excel Basics', 15.00, 'Active'),

(2, 'Advanced Excel', 25.00, 'Active'),

(3, 'Linear Regression', 20.00, 'Active'),

(4, 'Core Java', 40.00, 'Active'),

(4, 'Object Oriented Programming', 30.00, 'Active'),

(5, 'HTML and CSS', 30.00, 'Inactive');



INSERT INTO schedules
(course_id, module_id, staff_id, schedule_date, start_time, end_time, session_type, topic, status, created_by)
VALUES
(1, 1, 2, '2026-01-10', '09:00:00', '11:00:00', 'Theory', 'Introduction to Machine Learning', 'Active', 1),

(1, 2, 2, '2026-01-12', '10:00:00', '12:00:00', 'Practical', 'Supervised Learning', 'Active', 1),

(2, 3, 3, '2026-01-15', '09:00:00', '11:00:00', 'Practical', 'Excel Basics and Formulas', 'Active', 1),

(2, 4, 3, '2026-01-17', '11:00:00', '13:00:00', 'Workshop', 'Advanced Excel Functions', 'Active', 1),

(3, 5, 4, '2026-02-05', '10:00:00', '12:00:00', 'Theory', 'Introduction to Linear Regression', 'Active', 1),

(4, 6, 2, '2026-02-10', '09:00:00', '12:00:00', 'Practical', 'Java Data Types and Loops', 'Active', 1),

(4, 7, 3, '2026-02-12', '10:00:00', '12:00:00', 'Theory', 'Classes and Objects', 'Active', 1),

(5, 8, 4, '2026-02-20', '09:00:00', '11:00:00', 'Practical', 'Introduction to HTML', 'Inactive', 1);



INSERT INTO teaching_logs
(schedule_id, staff_id, topics_covered, actual_start_time, actual_end_time, hours_completed, remarks, status, reviewed_by, rejection_reason, reviewed_at)
VALUES
(1, 2, 'Introduction to Machine Learning', '09:00:00', '11:00:00', 2.00, 'Session completed successfully', 'Approved', 1, NULL, '2026-01-11 10:00:00'),

(2, 2, 'Supervised Learning and Classification', '10:00:00', '12:00:00', 2.00, 'Practical completed', 'Approved', 1, NULL, '2026-01-13 10:00:00'),

(3, 3, 'Excel Basics and Formulas', '09:00:00', '11:00:00', 2.00, 'Students practiced formulas', 'Approved', 1, NULL, '2026-01-16 10:00:00'),

(4, 3, 'Advanced Excel Functions', '11:00:00', '13:00:00', 2.00, 'Workshop completed', 'Pending', NULL, NULL, NULL),

(5, 4, 'Linear Regression Concepts', '10:00:00', '12:00:00', 2.00, 'Session completed', 'Approved', 1, NULL, '2026-02-06 10:00:00'),

(6, 2, 'Java Data Types and Loops', '09:00:00', '11:30:00', 2.50, 'Some topics remaining', 'Rejected', 1, 'Incomplete syllabus coverage', '2026-02-11 10:00:00'),

(7, 3, 'Classes and Objects', '10:00:00', '12:00:00', 2.00, 'Session completed', 'Pending', NULL, NULL, NULL),

(8, 4, 'Introduction to HTML', NULL, NULL, 0.00, 'Session cancelled', 'Cancelled', NULL, NULL, NULL);


SELECT * FROM courses;

SELECT * FROM users;

SELECT * FROM modules;

SELECT * FROM schedules;

SELECT * FROM teaching_logs;