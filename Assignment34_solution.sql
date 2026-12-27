-- =========================================================
-- ნაწილი 1 — SQL პრაქტიკული სავარჯიშო
-- =========================================================

-- A. SELECT, WHERE, ORDER BY, LIMIT

-- 1. ყველა სტუდენტი
SELECT * FROM students;

-- 2. სტუდენტების სახელი და ელფოსტა
SELECT name, email
FROM students;

-- 3. 20 წელზე უფროსი სტუდენტები
SELECT *
FROM students
WHERE age > 20;

-- 4. Tbilisi-ში მცხოვრები სტუდენტები
SELECT *
FROM students
WHERE city = 'Tbilisi';

-- 5. სტუდენტები, რომელთა სახელი იწყება A-ზე
SELECT *
FROM students
WHERE name ILIKE 'A%';

-- 6. სტუდენტები, რომელთა ელფოსტა შეიცავს gmail-ს
SELECT *
FROM students
WHERE email ILIKE '%gmail%';

-- 7. სტუდენტები ასაკის კლებადობით
SELECT *
FROM students
ORDER BY age DESC;

-- 8. სამი ყველაზე ახალგაზრდა სტუდენტი
SELECT *
FROM students
ORDER BY age ASC
LIMIT 3;

-- 9. აქტიური სტუდენტები Kutaisi-დან
SELECT *
FROM students
WHERE enrolled = TRUE
  AND city = 'Kutaisi';

-- 10. კურსები, რომელთა ფასი 450-ზე მეტია
SELECT *
FROM courses
WHERE price > 450;


-- B. INSERT, UPDATE, DELETE

-- 11. ახალი სტუდენტის დამატება (ყველა აუცილებელი ველი)
INSERT INTO students (name, email, age, city, enrolled)
VALUES ('Giga Mchedlishvili', 'giga@gmail.com', 22, 'Tbilisi', TRUE);

-- 12. Artificial Intelligence კურსის დამატება
INSERT INTO courses (title, credits, price)
VALUES ('Artificial Intelligence', 6, 700.00);

-- 13. Nika Beridze-ს ასაკის შეცვლა
UPDATE students
SET age = 21
WHERE name = 'Nika Beridze';

-- 14. 450 ლარზე იაფი კურსების ფასის 10%-ით გაზრდა
UPDATE courses
SET price = price * 1.10
WHERE price < 450;

-- 15. David Maisuradze-ს გააქტიურება
UPDATE students
SET enrolled = TRUE
WHERE name = 'David Maisuradze';

-- 16. სტუდენტის ID=8 წაშლა.
-- ჯერ ვამოწმებთ სტუდენტს და მის ჩარიცხვებს.
SELECT * FROM students WHERE id = 8;
SELECT * FROM enrollments WHERE student_id = 8;

-- თუ არსებობს დაკავშირებული ჩარიცხვები, წავშალოთ ისინი.
DELETE FROM enrollments
WHERE student_id = 8;

DELETE FROM students
WHERE id = 8;

-- 17. კურსის ID=7 წაშლა.
-- ჯერ ვამოწმებთ კურსს და მის ჩარიცხვებს.
SELECT * FROM courses WHERE id = 7;
SELECT * FROM enrollments WHERE course_id = 7;

-- თუ არსებობს დაკავშირებული ჩარიცხვები, წავშალოთ ისინი.
DELETE FROM enrollments
WHERE course_id = 7;

DELETE FROM courses
WHERE id = 7;


-- C. JOIN ოპერაციები

-- 18. INNER JOIN — სტუდენტები და მათ მიერ არჩეული კურსები
SELECT s.name AS student_name,
       c.title AS course_name
FROM students AS s
INNER JOIN enrollments AS e ON s.id = e.student_id
INNER JOIN courses AS c ON c.id = e.course_id;

-- 19. LEFT JOIN — ყველა სტუდენტი, მათ შორის კურსის გარეშე
SELECT s.name AS student_name,
       c.title AS course_name
FROM students AS s
LEFT JOIN enrollments AS e ON s.id = e.student_id
LEFT JOIN courses AS c ON c.id = e.course_id
ORDER BY s.id;

-- 20. RIGHT JOIN — ყველა კურსი, მათ შორის სტუდენტის გარეშე
SELECT s.name AS student_name,
       c.title AS course_name
FROM students AS s
RIGHT JOIN enrollments AS e ON s.id = e.student_id
RIGHT JOIN courses AS c ON c.id = e.course_id
ORDER BY c.id;

-- 21. FULL OUTER JOIN — ყველა სტუდენტი და ყველა კურსი
SELECT s.name AS student_name,
       c.title AS course_name
FROM students AS s
FULL OUTER JOIN enrollments AS e ON s.id = e.student_id
FULL OUTER JOIN courses AS c ON c.id = e.course_id
ORDER BY s.id NULLS LAST, c.id NULLS LAST;

-- 22. სტუდენტი, კურსი, ლექტორი, ჩარიცხვის თარიღი და ქულა
SELECT s.name AS student_name,
       c.title AS course_name,
       c.instructor AS instructor_name,
       e.enrollment_date,
       e.grade
FROM students AS s
JOIN enrollments AS e ON s.id = e.student_id
JOIN courses AS c ON c.id = e.course_id;

-- 23. სტუდენტები, რომლებიც Python Programming-ზე არიან ჩარიცხული
SELECT DISTINCT s.id, s.name
FROM students AS s
JOIN enrollments AS e ON s.id = e.student_id
JOIN courses AS c ON c.id = e.course_id
WHERE c.title = 'Python Programming';

-- 24. ყველა კურსი და მასზე ჩარიცხული სტუდენტების რაოდენობა
SELECT c.id,
       c.title,
       COUNT(e.student_id) AS student_count
FROM courses AS c
LEFT JOIN enrollments AS e ON c.id = e.course_id
GROUP BY c.id, c.title
ORDER BY c.id;


-- =========================================================
-- ნაწილი 2 — ნორმალიზაცია: 1NF, 2NF, 3NF
-- ცალკე schema, რათა ნაწილი 1-ის ცხრილები შენარჩუნდეს.
-- =========================================================

CREATE SCHEMA IF NOT EXISTS normalization;

-- საწყისი არანორმალიზებული ცხრილი (UNF)
CREATE TABLE IF NOT EXISTS normalization.university_registration_unf (
    student_id INTEGER,
    student_name VARCHAR(100),
    student_email VARCHAR(150),
    courses TEXT
);

-- საწყისი მონაცემების დამატება მხოლოდ იმ შემთხვევაში,
-- თუ ცხრილი ცარიელია.
INSERT INTO normalization.university_registration_unf
    (student_id, student_name, student_email, courses)
SELECT v.student_id, v.student_name, v.student_email, v.courses
FROM (VALUES
    (1, 'Nika Beridze', 'nika@gmail.com',
     '101 - Math - Dr. Lomidze - Room 204; 102 - History - Dr. Beridze - Room 110'),
    (2, 'Ana Kapanadze', 'ana@gmail.com',
     '101 - Math - Dr. Lomidze - Room 204; 104 - Python - Dr. Brown - Room 305'),
    (3, 'Giorgi Lomidze', 'giorgi@gmail.com',
     '102 - History - Dr. Beridze - Room 110; 103 - Physics - Dr. Kapanadze - Room 210'),
    (4, 'Mariam Gelashvili', 'mariam@gmail.com',
     '104 - Python - Dr. Brown - Room 305; 105 - Web Development - Dr. Brown - Room 305'),
    (5, 'David Maisuradze', 'david@gmail.com',
     '101 - Math - Dr. Lomidze - Room 204')
) AS v(student_id, student_name, student_email, courses)
WHERE NOT EXISTS (
    SELECT 1 FROM normalization.university_registration_unf
);


-- 1NF: თითოეულ უჯრაში ერთი ატომური მნიშვნელობა.
-- თითო სტუდენტისა და კურსის წყვილი ცალკე ჩანაწერია.

DROP TABLE IF EXISTS normalization.registration_1nf;

CREATE TABLE normalization.registration_1nf (
    student_id INTEGER NOT NULL,
    student_name VARCHAR(100) NOT NULL,
    student_email VARCHAR(150) NOT NULL,
    course_id INTEGER NOT NULL,
    course_title VARCHAR(100) NOT NULL,
    instructor_name VARCHAR(100) NOT NULL,
    instructor_office VARCHAR(50) NOT NULL,
    enrolled_on DATE,
    CONSTRAINT registration_1nf_pk PRIMARY KEY (student_id, course_id)
);

INSERT INTO normalization.registration_1nf
    (student_id, student_name, student_email,
     course_id, course_title, instructor_name, instructor_office,
     enrolled_on)
SELECT
    u.student_id,
    u.student_name,
    u.student_email,
    split_part(trim(course_item), ' - ', 1)::INTEGER AS course_id,
    split_part(trim(course_item), ' - ', 2) AS course_title,
    split_part(trim(course_item), ' - ', 3) AS instructor_name,
    split_part(trim(course_item), ' - ', 4) AS instructor_office,
    NULL::DATE AS enrolled_on
FROM normalization.university_registration_unf AS u
CROSS JOIN LATERAL
    regexp_split_to_table(u.courses, ';\s*') AS course_item;


-- 2NF: ყველა არაძირითადი ველი დამოკიდებულია მთელ გასაღებზე.
-- სტუდენტის, კურსისა და ჩარიცხვის მონაცემები იყოფა ცალკე ცხრილებში.

DROP TABLE IF EXISTS normalization.enrollments_2nf;
DROP TABLE IF EXISTS normalization.courses_2nf;
DROP TABLE IF EXISTS normalization.students_2nf;

CREATE TABLE normalization.students_2nf (
    student_id INTEGER PRIMARY KEY,
    student_name VARCHAR(100) NOT NULL,
    student_email VARCHAR(150) NOT NULL
);

CREATE TABLE normalization.courses_2nf (
    course_id INTEGER PRIMARY KEY,
    course_title VARCHAR(100) NOT NULL,
    instructor_name VARCHAR(100) NOT NULL,
    instructor_office VARCHAR(50) NOT NULL
);

CREATE TABLE normalization.enrollments_2nf (
    student_id INTEGER NOT NULL,
    course_id INTEGER NOT NULL,
    enrolled_on DATE,
    PRIMARY KEY (student_id, course_id),
    FOREIGN KEY (student_id)
        REFERENCES normalization.students_2nf(student_id),
    FOREIGN KEY (course_id)
        REFERENCES normalization.courses_2nf(course_id)
);

INSERT INTO normalization.students_2nf
    (student_id, student_name, student_email)
SELECT DISTINCT student_id, student_name, student_email
FROM normalization.registration_1nf;

INSERT INTO normalization.courses_2nf
    (course_id, course_title, instructor_name, instructor_office)
SELECT DISTINCT course_id, course_title, instructor_name, instructor_office
FROM normalization.registration_1nf;

INSERT INTO normalization.enrollments_2nf
    (student_id, course_id, enrolled_on)
SELECT student_id, course_id, enrolled_on
FROM normalization.registration_1nf;


-- 3NF: ლექტორის მონაცემები ცალკე instructors ცხრილში გადადის.
-- courses ცხრილში instructor_name და instructor_office
-- ჩანაცვლდება instructor_id-ით.

CREATE TABLE normalization.instructors (
    instructor_id SERIAL PRIMARY KEY,
    instructor_name VARCHAR(100) NOT NULL UNIQUE,
    instructor_office VARCHAR(50) NOT NULL
);

INSERT INTO normalization.instructors (instructor_name, instructor_office)
SELECT DISTINCT instructor_name, instructor_office
FROM normalization.courses_2nf
ORDER BY instructor_name;

-- 3NF კურსების ცხრილი
CREATE TABLE normalization.courses_3nf (
    course_id INTEGER PRIMARY KEY,
    course_title VARCHAR(100) NOT NULL,
    instructor_id INTEGER NOT NULL,
    CONSTRAINT courses_3nf_instructor_fk
        FOREIGN KEY (instructor_id)
        REFERENCES normalization.instructors(instructor_id)
);

INSERT INTO normalization.courses_3nf
    (course_id, course_title, instructor_id)
SELECT c.course_id,
       c.course_title,
       i.instructor_id
FROM normalization.courses_2nf AS c
JOIN normalization.instructors AS i
  ON i.instructor_name = c.instructor_name
 AND i.instructor_office = c.instructor_office;


-- საბოლოო 3NF შედეგის შემოწმება
SELECT * FROM normalization.students_2nf ORDER BY student_id;
SELECT * FROM normalization.instructors ORDER BY instructor_id;
SELECT * FROM normalization.courses_3nf ORDER BY course_id;
SELECT * FROM normalization.enrollments_2nf ORDER BY student_id, course_id;

-- კურსები ლექტორების სახელებითა და ოთახებით
SELECT c.course_id,
       c.course_title,
       i.instructor_name,
       i.instructor_office
FROM normalization.courses_3nf AS c
JOIN normalization.instructors AS i
  ON c.instructor_id = i.instructor_id
ORDER BY c.course_id;
