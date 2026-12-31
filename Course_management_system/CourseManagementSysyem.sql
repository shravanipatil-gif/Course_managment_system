show databases;

drop database coursemanagementsystem;

CREATE DATABASE CourseManagementSystem;

USE CourseManagementSystem;

CREATE TABLE users (

    staff_id INT AUTO_INCREMENT,
	name VARCHAR(100) NOT NULL,
	email VARCHAR(100) NOT NULL,
	password VARCHAR(255) NOT NULL,
	phone VARCHAR(15),
	designation VARCHAR(100),
	role ENUM(
        'admin','staff')NOT NULL,
	status ENUM(
        'active',
        'inactive'
    ) DEFAULT 'active',

    CONSTRAINT pk_users
        PRIMARY KEY (staff_id),

    CONSTRAINT uq_users_email
        UNIQUE (email)
);

CREATE TABLE courses (

    course_id INT AUTO_INCREMENT,

    course_name VARCHAR(150) NOT NULL,

    description VARCHAR(150) NOT NULL,

    start_date DATE NOT NULL,

    end_date DATE NOT NULL,

    total_planned_hours DECIMAL(8,2)
        NOT NULL,

    status ENUM('upcoming', 'ongoing', 'completed') DEFAULT 'upcoming',

    CONSTRAINT pk_courses
        PRIMARY KEY (course_id),

    CONSTRAINT chk_course_dates
        CHECK (end_date >= start_date),

    CONSTRAINT chk_course_hours
        CHECK (total_planned_hours > 0)

);

drop table courses;

CREATE TABLE modules (

    module_id INT AUTO_INCREMENT,

    course_id INT NOT NULL,

    module_name VARCHAR(150) NOT NULL,

    description VARCHAR(150) NOT NULL,

    planned_hours DECIMAL(8,2)
        NOT NULL,

    status ENUM('upcoming', 'ongoing', 'completed') DEFAULT 'upcoming',

    CONSTRAINT pk_modules
        PRIMARY KEY (module_id),

    CONSTRAINT fk_modules_course
        FOREIGN KEY (course_id)
        REFERENCES courses(course_id),

    CONSTRAINT chk_module_hours
        CHECK (planned_hours > 0)

);

CREATE TABLE schedules (

    schedule_id INT AUTO_INCREMENT,

    course_id INT NOT NULL,

    module_id INT NOT NULL,

    staff_id INT NOT NULL,

    schedule_date DATE NOT NULL,

    start_time TIME NOT NULL,

    end_time TIME NOT NULL,

    session_type ENUM(
        'theory',
        'practical',
        'lab'
    ) NOT NULL,

    topic VARCHAR(255),

    status ENUM(
        'scheduled',
        'completed',
        'cancelled',
        'missed'
    ) DEFAULT 'scheduled',

    created_by INT NOT NULL,

    created_at TIMESTAMP
        DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT pk_schedules
        PRIMARY KEY (schedule_id),

    CONSTRAINT fk_schedules_course
        FOREIGN KEY (course_id)
        REFERENCES courses(course_id),

    CONSTRAINT fk_schedules_module
        FOREIGN KEY (module_id)
        REFERENCES modules(module_id),

    CONSTRAINT fk_schedules_staff
        FOREIGN KEY (staff_id)
        REFERENCES users(staff_id),

    CONSTRAINT fk_schedules_created_by
        FOREIGN KEY (created_by)
        REFERENCES users(staff_id),

    CONSTRAINT chk_schedule_time
        CHECK (end_time > start_time)

);

CREATE TABLE teaching_logs (

    log_id INT AUTO_INCREMENT,

    schedule_id INT NOT NULL,

    staff_id INT NOT NULL,

    topics_covered TEXT NOT NULL,

    actual_start_time TIME NOT NULL,

    actual_end_time TIME NOT NULL,

    hours_completed DECIMAL(5,2)
        NOT NULL,

    remarks TEXT,

    status ENUM(
        'pending',
        'approved',
        'rejected'
    ) DEFAULT 'pending',

    reviewed_by INT,

    rejection_reason TEXT,

    reviewed_at TIMESTAMP NULL
        DEFAULT NULL,

    submitted_at TIMESTAMP
        DEFAULT CURRENT_TIMESTAMP,

    updated_at TIMESTAMP NULL
        DEFAULT NULL
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT pk_teaching_logs
        PRIMARY KEY (log_id),

    CONSTRAINT uq_teaching_logs_schedule
        UNIQUE (schedule_id),

    CONSTRAINT fk_logs_schedule
        FOREIGN KEY (schedule_id)
        REFERENCES schedules(schedule_id),

    CONSTRAINT fk_logs_staff
        FOREIGN KEY (staff_id)
        REFERENCES users(staff_id),

    CONSTRAINT fk_logs_reviewed_by
        FOREIGN KEY (reviewed_by)
        REFERENCES users(staff_id),

    CONSTRAINT chk_log_time
        CHECK (
            actual_end_time > actual_start_time
        ),

    CONSTRAINT chk_log_hours
        CHECK (hours_completed > 0)

);

select * from users;

INSERT INTO users
(name, email, password, phone, designation, role, status)
VALUES
('Amit Sharma', 'amit@gmail.com', 'pass123',
 '9876543210', 'System Administrator', 'admin', 'active'),

('Rahul Patil', 'rahul@gmail.com', 'pass123',
 '9876543211', 'Java Trainer', 'staff', 'active'),

('Sneha Kulkarni', 'sneha@gmail.com', 'pass123',
 '9876543212', 'Database Trainer', 'staff', 'active'),

('Rohit Jadhav', 'rohit@gmail.com', 'pass123',
 '9876543213', 'Python Trainer', 'staff', 'active'),

('Priya Deshmukh', 'priya@gmail.com', 'pass123',
 '9876543214', 'Web Development Trainer', 'staff', 'active'),

('Neha Joshi', 'neha@gmail.com', 'pass123',
 '9876543215', 'Java Trainer', 'staff', 'inactive'),

('Vikas Pawar', 'vikas@gmail.com', 'pass123',
 '9876543216', 'Database Trainer', 'staff', 'active');
 
 select * from courses;
 INSERT INTO courses
(course_name, description, start_date, end_date,
 total_planned_hours, status)
VALUES
('Java Programming', 'Core Java and Advanced Java',
 '2026-12-01', '2027-02-28', 120.00, 'ongoing'),

('Database Management', 'SQL and MySQL Database',
 '2026-11-01', '2027-01-31', 100.00, 'ongoing'),

('Python Programming', 'Python Fundamentals and OOP',
 '2027-01-01', '2027-03-31', 100.00, 'upcoming'),

('Web Development', 'HTML CSS and JavaScript',
 '2026-10-01', '2026-12-20', 90.00, 'completed'),

('Data Science', 'Python and Machine Learning',
 '2027-02-01', '2027-05-31', 150.00, 'upcoming'),

('C Programming', 'C Programming Fundamentals',
 '2026-09-01', '2026-11-30', 80.00, 'completed'),

('Cloud Computing', 'AWS and Cloud Fundamentals',
 '2027-01-15', '2027-04-15', 120.00, 'upcoming');
 
  select * from modules;
 INSERT INTO modules
(course_id, module_name, description, planned_hours, status)
VALUES
(1, 'Core Java', 'OOP Classes Objects and Inheritance',
 40.00, 'ongoing'),

(1, 'Advanced Java', 'Collections JDBC and Multithreading',
 30.00, 'upcoming'),

(2, 'SQL Basics', 'SQL Queries and Database Operations',
 35.00, 'ongoing'),

(2, 'Database Constraints', 'Primary Key Foreign Key and Joins',
 25.00, 'upcoming'),

(3, 'Python Fundamentals', 'Variables Loops and Functions',
 40.00, 'upcoming'),

(4, 'Frontend Development', 'HTML CSS and JavaScript',
 45.00, 'completed'),

(5, 'Machine Learning', 'ML Algorithms and Data Analysis',
 50.00, 'upcoming');
 
   select * from schedules;
 INSERT INTO schedules
(course_id, module_id, staff_id, schedule_date,
 start_time, end_time, session_type, topic,
 status, created_by)
VALUES
(1, 1, 2, '2026-12-20',
 '09:00:00', '11:00:00', 'theory',
 'Introduction to Java', 'completed', 1),

(1, 2, 2, '2026-12-21',
 '11:00:00', '13:00:00', 'practical',
 'Java Collections', 'completed', 1),

(2, 3, 3, '2026-12-22',
 '09:00:00', '11:00:00', 'theory',
 'Introduction to SQL', 'completed', 1),

(2, 4, 3, '2026-12-23',
 '14:00:00', '16:00:00', 'lab',
 'Database Constraints', 'completed', 1),

(3, 5, 4, '2026-12-24',
 '10:00:00', '12:00:00', 'practical',
 'Python Variables and Loops', 'completed', 1),

(4, 6, 5, '2026-12-25',
 '09:00:00', '11:00:00', 'lab',
 'HTML and CSS Practical', 'cancelled', 1),

(5, 7, 7, '2026-12-26',
 '11:00:00', '13:00:00', 'theory',
 'Introduction to Machine Learning', 'scheduled', 1);
 
INSERT INTO teaching_logs
(schedule_id, staff_id, topics_covered,
 actual_start_time, actual_end_time,
 hours_completed, remarks, status,
 reviewed_by, rejection_reason, reviewed_at)
VALUES

(1, 2,
 'Introduction to Java and OOP Concepts',
 '09:00:00', '11:00:00',
 2.00, 'Session completed successfully',
 'approved', 1, NULL, '2026-12-20 12:00:00'),

(2, 2,
 'Java Collections and ArrayList',
 '11:00:00', '13:00:00',
 2.00, 'Practical completed successfully',
 'approved', 1, NULL, '2026-12-21 14:00:00'),

(3, 3,
 'SQL Select Insert Update and Delete',
 '09:00:00', '11:00:00',
 2.00, 'Students completed SQL exercises',
 'pending', NULL, NULL, NULL),

(4, 3,
 'Primary Key Foreign Key and Unique Constraints',
 '14:00:00', '16:00:00',
 2.00, 'Some topics need clarification',
 'rejected', 1,
 'Please provide complete practical details',
 '2026-12-23 17:00:00'),

(5, 4,
 'Python Variables Loops and Functions',
 '10:00:00', '12:00:00',
 2.00, 'Practical session completed',
 'approved', 1, NULL, '2026-12-24 15:00:00'),

(6, 5,
 'HTML Tags and CSS Styling',
 '09:00:00', '11:00:00',
 2.00, 'Session cancelled; dummy log for testing',
 'rejected', 1,
 'Schedule was cancelled',
 '2026-12-25 12:00:00'),

(7, 7,
 'Introduction to Machine Learning',
 '11:00:00', '13:00:00',
 2.00, 'Teaching log submitted for verification',
 'pending', NULL, NULL, NULL);
 
 select * from teaching_logs;