USE GIUGermanyConnect;
GO

IF OBJECT_ID('dbo.Course_Grade', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Course_Grade (
        student_id  INT          NOT NULL,
        course_id   INT          NOT NULL,
        semester    INT          NOT NULL,
        grade       DECIMAL(3,2) NOT NULL,
        CONSTRAINT PK_Course_Grade PRIMARY KEY (student_id, course_id),
        CONSTRAINT FK_Course_Grade_Student FOREIGN KEY (student_id) REFERENCES dbo.Student(person_id),
        CONSTRAINT FK_Course_Grade_Course  FOREIGN KEY (course_id)  REFERENCES dbo.Course(course_id),
        CONSTRAINT CK_Course_Grade_semester CHECK (semester BETWEEN 1 AND 10),
        CONSTRAINT CK_Course_Grade_value    CHECK (grade BETWEEN 0.70 AND 5.00)
    );
END
GO

INSERT INTO dbo.Course_Grade (student_id, course_id, semester, grade)
SELECT cc.student_id, cc.course_id, c.[level],
       CASE WHEN x.g < 1.0 THEN 1.0 WHEN x.g > 4.0 THEN 4.0 ELSE x.g END
FROM dbo.Completed_Course cc
JOIN dbo.Course  c ON c.course_id = cc.course_id
JOIN dbo.Student s ON s.person_id = cc.student_id
CROSS APPLY (SELECT CAST(ROUND((ISNULL(s.gpa, 2.5) + ((ABS(CHECKSUM(cc.student_id, cc.course_id)) % 9) - 4) * 0.1) * 10, 0) / 10 AS DECIMAL(3,2)) AS g) x
WHERE NOT EXISTS (SELECT 1 FROM dbo.Course_Grade g WHERE g.student_id = cc.student_id AND g.course_id = cc.course_id);
GO
