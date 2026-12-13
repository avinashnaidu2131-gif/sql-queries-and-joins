-- Queries and joins: a small college database (written for SQLite)
-- Run with:  sqlite3 college.db < queries_and_joins.sql

DROP TABLE IF EXISTS enrollments;
DROP TABLE IF EXISTS students;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS departments;

CREATE TABLE departments (
    dept_id   INTEGER PRIMARY KEY,
    dept_name TEXT NOT NULL
);
CREATE TABLE students (
    student_id INTEGER PRIMARY KEY,
    name       TEXT NOT NULL,
    dept_id    INTEGER NOT NULL REFERENCES departments(dept_id),
    year       INTEGER NOT NULL
);
CREATE TABLE courses (
    course_id INTEGER PRIMARY KEY,
    title     TEXT NOT NULL,
    dept_id   INTEGER NOT NULL REFERENCES departments(dept_id),
    credits   INTEGER NOT NULL
);
CREATE TABLE enrollments (
    student_id INTEGER NOT NULL REFERENCES students(student_id),
    course_id  INTEGER NOT NULL REFERENCES courses(course_id),
    marks      INTEGER NOT NULL,
    PRIMARY KEY (student_id, course_id)
);

INSERT INTO departments VALUES
 (1,'AI and Data Science'), (2,'Computer Science'), (3,'Electronics');
INSERT INTO students VALUES
 (1,'Anitha',1,2), (2,'Bala',1,2), (3,'Charles',2,2), (4,'Divya',2,3),
 (5,'Elango',3,2), (6,'Fathima',1,3), (7,'Gokul',3,3);
INSERT INTO courses VALUES
 (101,'Database Systems',2,4), (102,'Machine Learning',1,4),
 (103,'Digital Circuits',3,3), (104,'Statistics',1,3),
 (105,'Computer Networks',2,3);
INSERT INTO enrollments VALUES
 (1,101,88), (1,102,92), (1,104,79), (2,101,67), (2,102,74),
 (3,101,81), (3,104,58), (4,101,95), (4,102,85), (5,103,72),
 (5,104,64), (6,102,90), (6,104,86);

-- Q1. Which department does each student belong to? (one join)
SELECT s.name, d.dept_name, s.year
FROM students s
JOIN departments d ON d.dept_id = s.dept_id
ORDER BY s.name;
-- Result (7 rows):
-- name    | dept_name           | year
-- --------+---------------------+-----
-- Anitha  | AI and Data Science | 2
-- Bala    | AI and Data Science | 2
-- Charles | Computer Science    | 2
-- Divya   | Computer Science    | 3
-- Elango  | Electronics         | 2
-- Fathima | AI and Data Science | 3
-- Gokul   | Electronics         | 3

-- Q2. What marks did each student get in each course? (two joins)
SELECT s.name, c.title, e.marks
FROM enrollments e
JOIN students s ON s.student_id = e.student_id
JOIN courses  c ON c.course_id  = e.course_id
ORDER BY s.name, c.title;
-- Result (13 rows):
-- name    | title            | marks
-- --------+------------------+------
-- Anitha  | Database Systems | 88
-- Anitha  | Machine Learning | 92
-- Anitha  | Statistics       | 79
-- Bala    | Database Systems | 67
-- Bala    | Machine Learning | 74
-- Charles | Database Systems | 81
-- Charles | Statistics       | 58
-- Divya   | Database Systems | 95
-- Divya   | Machine Learning | 85
-- Elango  | Digital Circuits | 72
-- Elango  | Statistics       | 64
-- Fathima | Machine Learning | 90
-- Fathima | Statistics       | 86

-- Q3. Which students take a course run by another department? (four joins)
SELECT s.name, sd.dept_name AS student_dept, c.title, cd.dept_name AS course_dept
FROM enrollments e
JOIN students    s  ON s.student_id = e.student_id
JOIN courses     c  ON c.course_id  = e.course_id
JOIN departments sd ON sd.dept_id   = s.dept_id
JOIN departments cd ON cd.dept_id   = c.dept_id
WHERE s.dept_id <> c.dept_id
ORDER BY s.name, c.title;
-- Result (5 rows):
-- name    | student_dept        | title            | course_dept
-- --------+---------------------+------------------+--------------------
-- Anitha  | AI and Data Science | Database Systems | Computer Science
-- Bala    | AI and Data Science | Database Systems | Computer Science
-- Charles | Computer Science    | Statistics       | AI and Data Science
-- Divya   | Computer Science    | Machine Learning | AI and Data Science
-- Elango  | Electronics         | Statistics       | AI and Data Science

-- Q4. How many students are in each course, and what is the average mark?
SELECT c.title,
       COUNT(e.student_id)    AS students,
       ROUND(AVG(e.marks), 1) AS avg_marks
FROM courses c
LEFT JOIN enrollments e ON e.course_id = c.course_id
GROUP BY c.course_id, c.title
ORDER BY students DESC, c.title;
-- Result (5 rows):
-- title             | students | avg_marks
-- ------------------+----------+----------
-- Database Systems  | 4        | 82.8
-- Machine Learning  | 4        | 85.3
-- Statistics        | 4        | 71.8
-- Digital Circuits  | 1        | 72.0
-- Computer Networks | 0        | NULL

-- Q5. Which students average 80 or more?
SELECT s.name,
       COUNT(*)               AS courses_taken,
       ROUND(AVG(e.marks), 1) AS avg_marks
FROM students s
JOIN enrollments e ON e.student_id = s.student_id
GROUP BY s.student_id, s.name
HAVING AVG(e.marks) >= 80
ORDER BY avg_marks DESC;
-- Result (3 rows):
-- name    | courses_taken | avg_marks
-- --------+---------------+----------
-- Divya   | 2             | 90.0
-- Fathima | 2             | 88.0
-- Anitha  | 3             | 86.3

-- Q6. Which students have not enrolled in any course?
SELECT s.name, d.dept_name
FROM students s
JOIN departments d ON d.dept_id = s.dept_id
LEFT JOIN enrollments e ON e.student_id = s.student_id
WHERE e.course_id IS NULL;
-- Result (1 row):
-- name  | dept_name
-- ------+------------
-- Gokul | Electronics
