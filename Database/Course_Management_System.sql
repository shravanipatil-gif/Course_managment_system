CREATE DATABASE IF NOT EXISTS CourseManagementSystem;
Show databases;

USE CourseManagementSystem;

CREATE TABLE users (
    staff_id INT AUTO_INCREMENT,
    name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    phone VARCHAR(15),
    designation VARCHAR(100),
    role ENUM('admin','staff') NOT NULL,
    status ENUM('active','inactive') DEFAULT 'active',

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
    total_planned_hours DECIMAL(8,2)NOT NULL,
    status ENUM('upcoming', 'ongoing', 'completed') DEFAULT 'upcoming',

    CONSTRAINT pk_courses
        PRIMARY KEY (course_id),

    CONSTRAINT chk_course_dates
        CHECK (end_date >= start_date),

    CONSTRAINT chk_course_hours
        CHECK (total_planned_hours > 0)

);


CREATE TABLE modules (
    module_id INT AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_name VARCHAR(150) NOT NULL,
    description VARCHAR(150) NOT NULL,
    planned_hours DECIMAL(8,2)NOT NULL,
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
        'missed',
        'cancelled'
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
    hours_completed DECIMAL(5,2)NOT NULL,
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

SHOW TABLES;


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
 
 select* from modules;
 
INSERT INTO modules
(course_id, module_name, description,
 planned_hours, status)
VALUES

-- 1. Java Programming (120 hours)

(1, 'Core Java',
'Java fundamentals, data types and control statements',
40, 'ongoing'),

(1, 'Object Oriented Programming',
'Classes, objects, inheritance and polymorphism',
40, 'upcoming'),

(1, 'Advanced Java',
'Exception handling, JDBC and advanced concepts',
40, 'upcoming'),

-- 2. Database Management (100 hours)

(2, 'Database Fundamentals',
'Introduction to databases and relational models',
30, 'ongoing'),

(2, 'SQL and MySQL',
'DDL, DML, joins and SQL queries',
40, 'upcoming'),

(2, 'Database Connectivity',
'Connecting applications with databases',
30, 'upcoming'),

-- 3. Python Programming (100 hours)

(3, 'Python Basics',
'Variables, data types and operators',
30, 'upcoming'),

(3, 'Python Programming Concepts',
'Loops, functions, collections and OOP',
40, 'upcoming'),

(3, 'Advanced Python',
'File handling, modules and exception handling',
30, 'upcoming'),

-- 4. Web Development (90 hours)

(4, 'HTML',
'HTML elements, forms and tables',
30, 'completed'),

(4, 'CSS',
'Selectors, styling, flexbox and layouts',
30, 'completed'),

(4, 'JavaScript',
'Functions, events and DOM manipulation',
30, 'completed'),

-- 5. Data Science (150 hours)

(5, 'Python for Data Science',
'Python libraries, NumPy and Pandas',
50, 'upcoming'),

(5, 'Data Analysis and Visualization',
'Data cleaning, analysis and visualization',
50, 'upcoming'),

(5, 'Machine Learning',
'Machine learning fundamentals and algorithms',
50, 'upcoming');


INSERT INTO schedules
(course_id, module_id, staff_id, schedule_date,
 start_time, end_time, session_type,
 topic, status, created_by)
VALUES

-- Course 1: Java
(1, 1, 2, '2026-07-01',
 '09:00:00', '11:00:00', 'theory',
 'Introduction to Core Java', 'scheduled', 1),

(1, 2, 2, '2026-07-02',
 '09:00:00', '11:00:00', 'theory',
 'Classes and Objects', 'scheduled', 1),

(1, 3, 2, '2026-07-03',
 '09:00:00', '11:00:00', 'theory',
 'Exception Handling and JDBC', 'scheduled', 1),

-- Course 2: Database
(2, 4, 2, '2026-07-06',
 '10:00:00', '12:00:00', 'theory',
 'Introduction to Databases', 'scheduled', 1),

(2, 5, 2, '2026-07-07',
 '10:00:00', '12:00:00', 'theory',
 'SQL and MySQL Queries', 'scheduled', 1),

(2, 6, 2, '2026-07-08',
 '10:00:00', '12:00:00', 'theory',
 'Database Connectivity', 'scheduled', 1),

-- Course 3: Python
(3, 7, 2, '2026-07-09',
 '09:00:00', '11:00:00', 'theory',
 'Python Variables and Data Types', 'scheduled', 1),

(3, 8, 2, '2026-07-10',
 '09:00:00', '11:00:00', 'theory',
 'Loops and Functions', 'scheduled', 1),

(3, 9, 2, '2026-07-13',
 '09:00:00', '11:00:00', 'theory',
 'File Handling in Python', 'scheduled', 1),

-- Course 4: Web Development
(4, 10, 2, '2026-07-14',
 '11:00:00', '13:00:00', 'theory',
 'HTML Elements and Forms', 'scheduled', 1),

(4, 11, 2, '2026-07-15',
 '11:00:00', '13:00:00', 'theory',
 'CSS Selectors and Styling', 'scheduled', 1),

(4, 12, 2, '2026-07-16',
 '11:00:00', '13:00:00', 'theory',
 'JavaScript Functions and DOM', 'scheduled', 1),

-- Course 5: Data Science
(5, 13, 2, '2026-07-17',
 '09:00:00', '11:00:00', 'theory',
 'NumPy and Pandas', 'scheduled', 1),

(5, 14, 2, '2026-07-20',
 '09:00:00', '11:00:00', 'theory',
 'Data Analysis and Visualization', 'scheduled', 1),

(5, 15, 2, '2026-07-21',
 '09:00:00', '11:00:00', 'theory',
 'Introduction to Machine Learning', 'scheduled', 1);

select * from schedules;

INSERT INTO teaching_logs
(schedule_id, staff_id, topics_covered,
 actual_start_time, actual_end_time,
 hours_completed, remarks, status)
VALUES

(1, 1, 'Introduction to Core Java',
 '09:00:00', '11:00:00',
 2.00, 'Lecture completed', 'pending'),

(2, 1, 'Classes and Objects',
 '09:00:00', '11:00:00',
 2.00, 'Practical examples explained', 'pending'),

(3, 1, 'Exception Handling and JDBC',
 '09:00:00', '11:00:00',
 2.00, 'Lecture completed successfully', 'pending');


CREATE TABLE weekly_schedules (
    weekly_schedule_id INT PRIMARY KEY AUTO_INCREMENT,
    course_id INT NOT NULL,
    module_id INT NOT NULL,
    start_date DATE NOT NULL,
    end_date DATE NOT NULL,
    working_days JSON NOT NULL,
    sessions JSON NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (course_id)
        REFERENCES courses(course_id),

    FOREIGN KEY (module_id)
        REFERENCES modules(module_id)
);
 
 
 INSERT INTO weekly_schedules
(
    course_id,
    module_id,
    start_date,
    end_date,
    working_days,
    sessions
)
VALUES
(
    1,
    1,
    '2026-01-05',
    '2026-01-10',
    JSON_ARRAY(
        'Monday',
        'Tuesday',
        'Wednesday',
        'Thursday',
        'Friday',
        'Saturday'
    ),
    JSON_ARRAY(
        JSON_OBJECT(
            'session_name', 'Java Theory',
            'start_time', '09:00:00',
            'end_time', '11:00:00'
        ),
        JSON_OBJECT(
            'session_name', 'Java Practical',
            'start_time', '11:30:00',
            'end_time', '13:30:00'
        ),
        JSON_OBJECT(
            'session_name', 'Lab Practice',
            'start_time', '14:30:00',
            'end_time', '17:00:00'
        )
    )
);
 
