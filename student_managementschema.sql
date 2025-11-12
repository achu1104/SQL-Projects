-- student_management/schema.sql
CREATE DATABASE IF NOT EXISTS student_management;
USE student_management;

CREATE TABLE Students (
  student_id INT AUTO_INCREMENT PRIMARY KEY,
  first_name VARCHAR(50) NOT NULL,
  last_name VARCHAR(50),
  dob DATE,
  email VARCHAR(100) UNIQUE,
  enrollment_date DATE
);

CREATE TABLE Courses (
  course_id INT AUTO_INCREMENT PRIMARY KEY,
  course_name VARCHAR(100) NOT NULL,
  credits INT NOT NULL
);

CREATE TABLE Enrollments (
  enrollment_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT,
  course_id INT,
  semester VARCHAR(10),
  grade VARCHAR(2),
  FOREIGN KEY (student_id) REFERENCES Students(student_id),
  FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);

CREATE TABLE Attendance (
  attendance_id INT AUTO_INCREMENT PRIMARY KEY,
  student_id INT,
  course_id INT,
  date DATE,
  status ENUM('Present','Absent') DEFAULT 'Present',
  FOREIGN KEY (student_id) REFERENCES Students(student_id),
  FOREIGN KEY (course_id) REFERENCES Courses(course_id)
);





-- student_management/sample_data.sql
USE student_management;
INSERT INTO Students (first_name,last_name,dob,email,enrollment_date) VALUES
('Priya','Sharma','2003-05-12','priya.sharma@example.com','2022-08-01'),
('Arjun','Kumar','2002-11-23','arjun.k@example.com','2021-08-01'),
('Neha','Rao','2004-01-30','neha.rao@example.com','2023-01-15');

INSERT INTO Courses (course_name,credits) VALUES
('Data Structures',4),('DBMS',3),('Operating Systems',4);

INSERT INTO Enrollments (student_id,course_id,semester,grade) VALUES
(1,1,'Sem3','A'),(1,2,'Sem3','B'),(2,1,'Sem5','B+'),(3,2,'Sem1',NULL);

INSERT INTO Attendance (student_id,course_id,date,status) VALUES
(1,1,'2025-11-10','Present'),(1,1,'2025-11-11','Absent'),(2,1,'2025-11-10','Present');


SQL_QUERIES

-- 1. Student transcript (join)
SELECT s.first_name,s.last_name,c.course_name,e.semester,e.grade
FROM Enrollments e
JOIN Students s ON e.student_id=s.student_id
JOIN Courses c ON e.course_id=c.course_id
WHERE s.student_id=1;

-- 2. Attendance percentage per student per course
SELECT s.student_id, s.first_name, c.course_name,
  ROUND( SUM(status='Present')/COUNT(*)*100,2) AS attendance_pct
FROM Attendance a
JOIN Students s ON a.student_id=s.student_id
JOIN Courses c ON a.course_id=c.course_id
GROUP BY a.student_id,a.course_id;

-- 3. Students with no grades yet
SELECT s.* FROM Students s
LEFT JOIN Enrollments e ON s.student_id=e.student_id
WHERE e.grade IS NULL;

-- 4. Top students by grade count (example using grade precedence)
SELECT s.student_id, s.first_name, COUNT(*) AS a_count
FROM Enrollments e JOIN Students s ON e.student_id=s.student_id
WHERE e.grade IN ('A','A+')
GROUP BY s.student_id ORDER BY a_count DESC;

-- 5. Courses and enrolled student counts
SELECT c.course_name, COUNT(e.enrollment_id) AS enrolled
FROM Courses c LEFT JOIN Enrollments e ON c.course_id=e.course_id
GROUP BY c.course_id;

-- 6. Add index for faster lookups
CREATE INDEX idx_students_email ON Students(email);
