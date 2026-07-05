
-- Advisors table resolves the advisor_name - advisor_email dependency
CREATE TABLE Advisors (
    advisor_name  VARCHAR(100) PRIMARY KEY,
    advisor_email VARCHAR(150) NOT NULL UNIQUE
);

-- Instructors table resolves the instructor_name - instructor_email dependency
CREATE TABLE Instructors (
    instructor_name VARCHAR(100) PRIMARY KEY,
    instructor_email VARCHAR(150) NOT NULL UNIQUE
);

-- Students table resolves the partial dependency student_id  student_name,
-- department, advisor_name (all depended only on part of the original composite key (student_id, course_code))

CREATE TABLE Students (
    student_id   INT PRIMARY KEY,
    student_name  VARCHAR(100) NOT NULL,
    department    VARCHAR(100) NOT NULL,
    advisor_name  VARCHAR(100),
    FOREIGN KEY (advisor_name) REFERENCES Advisors(advisor_name)
);

-- Courses: resolves the partial dependency course_code - course_name,
-- instructor_name (depended only on part of  composite key)
CREATE TABLE Courses (
    course_code    VARCHAR(10) PRIMARY KEY,
    course_name    VARCHAR(150) NOT NULL,
    instructor_name VARCHAR(100),
    FOREIGN KEY (instructor_name) REFERENCES Instructors(instructor_name)
);
-- Enrollments the associative table carrying the original composite key and the attributes that genuinely depend on the FULL (student_id, course_code)
-- key: enrollment_year and marks_obtained.
CREATE TABLE Enrollments (
    student_id    INT NOT NULL,
    course_code  VARCHAR(10) NOT NULL,
    enrollment_year INT NOT NULL DEFAULT 2026,
    marks_obtained  DECIMAL(5,2) CHECK (marks_obtained BETWEEN 0 AND 100),
    PRIMARY KEY (student_id, course_code),
    FOREIGN KEY (student_id) REFERENCES Students(student_id),
    FOREIGN KEY (course_code) REFERENCES Courses(course_code)
);