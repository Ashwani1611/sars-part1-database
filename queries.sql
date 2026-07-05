--  Task 1.3

-- Insert advisor records into the Advisors table.
INSERT INTO Advisors (advisor_name, advisor_email) VALUES
    ('Dr. Rao', 'rao@university.edu'),
    ('Dr. Mehta', 'mehta@university.edu')
    ('Dr. Ashwani', 'ashwani@university.edu');

-- Insert instructor records into the Instructors table.
INSERT INTO Instructors (instructor_name, instructor_email) VALUES
    ('Prof Iyer', 'iyer@university.edu'),
    ('Prof Shah', 'shah@university.edu'),
    ('Prof Murugan', 'murugan@university.edu' );

-- Insert course records into the Courses table.
INSERT INTO Courses (course_code, course_name, instructor_name) VALUES
    ('CS101', 'Intro to Programming', 'Prof Iyer'),
    ('CS202', 'Data Structures', 'Prof Shah')
    ('CS301', 'Algorithm','Prof Murugan');

-- Insert student records into the Students table.
INSERT INTO Students (student_id, student_name, department, advisor_name) VALUES
    (1, 'Aarav Sharma', 'Computer Science', 'Dr. Rao'),
    (2, 'Diya Patel', 'Computer Science', 'Dr. Mehta'),
    (3, 'Kabir Singh', 'Electronics', 'Dr. Rao');

-- Insert student enrollment records into the Enrollments table.
INSERT INTO Enrollments (student_id, course_code, enrollment_year, marks_obtained) VALUES
    (1, 'CS101', 2025, 78),
    (2, 'CS101', 2025, 45),
    (3, 'CS202', 2025, 30);

-- b. Update one instructor's email via UPDATE targeting exactly one row by its primary key
UPDATE Instructors SET instructor_email = 'iyer.new@university.edu'
WHERE instructor_name = 'Prof Iyer';

-- c. Delete all enrollment records for students whose marks_obtained is below 35, without deleting the student or course records themselves.
DELETE FROM Enrollments
WHERE marks_obtained < 35;

-- d. DELETE statement (without a WHERE clause) that removes all rows from the StudentRecords table (the old flat table, before normalization). DELETE is used instead of TRUNCATE because DELETE is a DML statement that respects BEGIN/ROLLBACK in all major databases, whereas TRUNCATE behaviour varies by engine -- in MySQL, TRUNCATE is treated as DDL and implicitly commits any open transaction, making it non-rollback-safe; in PostgreSQL, TRUNCATE is transactional and can be rolled back. The safest cross-database choice for a bulk removal inside a transaction is DELETE
DELETE FROM StudentRecords;



-- Task 1.4: 


-- a. Students enrolled in CS101, CS202, or CS303 (using IN)
SELECT s.student_name, c.course_name
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
JOIN Courses c ON e.course_code = c.course_code
WHERE c.course_code IN ('CS101', 'CS202', 'CS303');

-- b. Students whose marks are between 60 and 85 inclusive, and whose advisor_email is not null (BETWEEN and IS NOT NULL)
SELECT s.student_name, e.marks_obtained
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
JOIN Advisors a ON s.advisor_name = a.advisor_name
WHERE e.marks_obtained BETWEEN 60 AND 85
  AND a.advisor_email IS NOT NULL;

-- c. Per-department average/min/max marks, only departments with average marks > 55 (GROUP BY / HAVING)
SELECT s.department,
       AVG(e.marks_obtained) AS avg_marks,
       MIN(e.marks_obtained) AS min_marks,
       MAX(e.marks_obtained) AS max_marks
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
GROUP BY s.department
HAVING AVG(e.marks_obtained) > 55;

-- d(i). INNER JOIN: only students who are actually enrolled
SELECT s.student_name, c.course_name, e.marks_obtained
FROM Students s
INNER JOIN Enrollments e ON s.student_id = e.student_id
INNER JOIN Courses c ON e.course_code = c.course_code;

-- d(ii). LEFT JOIN from students to enrollments: students with no enrolled courses still appear, with course_name as NULL
SELECT s.student_name, c.course_name
FROM Students s
LEFT JOIN Enrollments e ON s.student_id = e.student_id
LEFT JOIN Courses c ON e.course_code = c.course_code;

-- e. Correlated subquery: students who scored above their own department's average
SELECT s.student_name, e.marks_obtained
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
WHERE e.marks_obtained > (
    SELECT AVG(e2.marks_obtained)
    FROM Students s2
    JOIN Enrollments e2 ON s2.student_id = e2.student_id
    WHERE s2.department = s.department
);

-- f. student_id values in 2024 enrollments but not in 2025 (EXCEPT)
SELECT student_id FROM Enrollments WHERE enrollment_year = 2024
EXCEPT
SELECT student_id FROM Enrollments WHERE enrollment_year = 2025;

-- g. Correlated subquery: second-highest scorer per department(departments with only one student are excluded automatically because there is no row satisfying "count of higher scores = 1")
SELECT s.student_name, e.marks_obtained, s.department
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id
WHERE (
    SELECT COUNT(DISTINCT e2.marks_obtained)
    FROM Students s2
    JOIN Enrollments e2 ON s2.student_id = e2.student_id
    WHERE s2.department = s.department
      AND e2.marks_obtained > e.marks_obtained
) = 1;

-- h. Window functions: ROW_NUMBER, RANK, DENSE_RANK per department
SELECT
    s.student_name,s.department,e.marks_obtained,
    ROW_NUMBER() OVER (PARTITION BY s.department ORDER BY e.marks_obtained DESC) AS row_num,
    RANK()       OVER (PARTITION BY s.department ORDER BY e.marks_obtained DESC) AS rank_val,
    DENSE_RANK() OVER (PARTITION BY s.department ORDER BY e.marks_obtained DESC) AS dense_rank_val
FROM Students s
JOIN Enrollments e ON s.student_id = e.student_id;




-- Task 1.5: 


-- a. Transfer a student from CS101 to CS404, rolling back if the insert fails
BEGIN;
    DELETE FROM Enrollments
    WHERE student_id = 1 AND course_code = 'CS101';

    INSERT INTO Enrollments (student_id, course_code, enrollment_year, marks_obtained)
    VALUES (1, 'CS404', 2025, NULL);
    -- If the INSERT above violates a constraint (e.g., CS404 not in Courses, or a check constraint), the whole block is rolled back:
COMMIT;
-- (In application code this would be wrapped in a try/catch that issues ROLLBACK on any exception instead of COMMIT.)

-- b. Concurrency anomaly: a transaction reads marks_obtained twice within itself and gets two different values because another transaction updated and committed in between. This is a NON-REPEATABLE READ.  Minimum isolation level that prevents it: REPEATABLE READ.

-- c. Two transactions both read the same enrollment count, both decide there's room, both insert -- exceeding capacity. This is a PHANTOM READ (more precisely a write-skew / phantom caused by a read-then-insert race). Minimum isolation level that prevents it: SERIALIZABLE (in most engines; true prevention of this class of anomaly generally requires SERIALIZABLE, since REPEATABLE READ alone does not stop new rows satisfying a predicate from appearing/being inserted concurrently in all databases).

-- d. MVCC read behaviour: see README.md / system_design notes for the full written explanation. Summary query pattern below shows what the reporting transaction would re-read under SNAPSHOT ISOLATION:
BEGIN; -- reporting transaction, e.g. REPEATABLE READ / SNAPSHOT
    SELECT marks_obtained FROM Enrollments WHERE student_id = 2 AND course_code = 'CS101';
    -- concurrent transaction updates + commits here
    SELECT marks_obtained FROM Enrollments WHERE student_id = 2 AND course_code = 'CS101';
    -- Under MVCC with snapshot isolation, this second SELECT returns the SAME (old) value, because the reporting transaction reads from the snapshot taken at its start, not the latest committed version.
COMMIT;