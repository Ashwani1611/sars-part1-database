# Part 1 — Task 1.1 Answer

## a) Partial and Transitive Dependencies

The StudentRecords table has a composite key of (student_id, course_code). 
That means every column in the table should ideally depend on BOTH of these 
together, not just one of them.

But that's not what's happening here.

Partial dependencies (columns that only need HALF the key):
- student_name, department, advisor_name and advisor_email only need 
  student_id to be known. You don't need to know which course a student 
  is taking to know their name or their advisor. So these are partial 
  dependencies on student_id.
- Similarly, course_name, instructor_name and instructor_email only need 
  course_code. You don't need to know which student is enrolled to know 
  who teaches CS101. So these are partial dependencies on course_code.

Transitive dependencies (a non-key column determining another non-key column):
- advisor_name determines advisor_email. Since advisor_name itself is not 
  part of the key, this is a transitive dependency (student_id -> 
  advisor_name -> advisor_email).
- Same thing with course_code -> instructor_name -> instructor_email.

Basically only enrollment_year and marks_obtained actually need BOTH 
student_id and course_code to make sense, everything else is hitching a 
ride on just one part of the key.

## b) Splitting into BCNF Tables

To fix this I broke the one big table into five smaller ones:

1. Advisors table – advisor_name as the key, with advisor_email. This 
   pulls the advisor info out on its own so it's not repeated for every 
   course a student takes.

2. Instructors table – instructor_name as the key, with instructor_email. 
   Same idea, for instructors.

3. Students table – student_id as the key, holding student_name, 
   department, and advisor_name (which points back to the Advisors table).

4. Courses table – course_code as the key, holding course_name and 
   instructor_name (pointing back to Instructors).

5. Enrollments table – this is the linking table, with student_id and 
   course_code together as the key, and it only holds enrollment_year and 
   marks_obtained, since those are the only things that actually depend on 
   the combination of student + course.

Why this fixes the problems from before:
- If an advisor's email changes, I update ONE row in the Advisors table 
  instead of hunting through every student record they're linked to.
- If a student drops all their courses, deleting their enrollment rows 
  doesn't wipe out course info anymore, because Courses is its own table.
- Adding a new course doesn't require a student to exist first, because 
  Courses has nothing to do with Students directly.

Every table now has one key, and everything in that table depends on that 
key completely — that's what makes it BCNF.

## c) Checking the Four Integrity Rules

- Entity integrity: Fine. Every table has its own primary key and none of 
  those key columns can be left empty.
- Referential integrity: Fine, as long as the foreign keys are actually 
  enforced (advisor_name in Students, instructor_name in Courses, and both 
  student_id and course_code in Enrollments all point back correctly).
- Domain integrity: Fine, as long as I set sensible data types and add a 
  check like marks_obtained having to be between 0 and 100 — a mark of 
  150 or -5 shouldn't be allowed in.
- User-defined integrity: This is basically the same check constraint 
  above — the 0 to 100 rule for marks is a business rule specific to this 
  system, and putting it directly in the database means it can't be 
  broken even by accident.