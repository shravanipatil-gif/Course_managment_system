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