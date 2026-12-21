USE GIUGermanyConnect;
GO

IF OBJECT_ID('dbo.Course_Rating', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Course_Rating (
        student_id  INT       NOT NULL,
        course_id   INT       NOT NULL,
        rating      INT       NOT NULL,
        rated_at    DATETIME2 NOT NULL CONSTRAINT DF_Course_Rating_rated_at DEFAULT SYSDATETIME(),
        CONSTRAINT PK_Course_Rating PRIMARY KEY (student_id, course_id),
        CONSTRAINT FK_Course_Rating_Student FOREIGN KEY (student_id) REFERENCES dbo.Student(person_id),
        CONSTRAINT FK_Course_Rating_Course  FOREIGN KEY (course_id)  REFERENCES dbo.Course(course_id),
        CONSTRAINT CK_Course_Rating_value   CHECK (rating BETWEEN 1 AND 5)
    );
END
GO

IF OBJECT_ID('dbo.Course_Issue', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Course_Issue (
        issue_id     INT IDENTITY(1,1) NOT NULL,
        student_id   INT           NOT NULL,
        course_id    INT           NOT NULL,
        category     VARCHAR(30)   NOT NULL,
        description  NVARCHAR(1000) NOT NULL,
        status       VARCHAR(20)   NOT NULL CONSTRAINT DF_Course_Issue_status DEFAULT 'Open',
        reported_at  DATETIME2     NOT NULL CONSTRAINT DF_Course_Issue_reported_at DEFAULT SYSDATETIME(),
        CONSTRAINT PK_Course_Issue PRIMARY KEY (issue_id),
        CONSTRAINT FK_Course_Issue_Student FOREIGN KEY (student_id) REFERENCES dbo.Student(person_id),
        CONSTRAINT FK_Course_Issue_Course  FOREIGN KEY (course_id)  REFERENCES dbo.Course(course_id),
        CONSTRAINT CK_Course_Issue_category CHECK (category IN ('Wrong content','Broken file','Wrong information','Other')),
        CONSTRAINT CK_Course_Issue_status   CHECK (status IN ('Open','Resolved')),
        CONSTRAINT CK_Course_Issue_text     CHECK (LEN(description) >= 10)
    );
END
GO

IF OBJECT_ID('dbo.Course_Self_Rating', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Course_Self_Rating (
        student_id  INT       NOT NULL,
        course_id   INT       NOT NULL,
        score       INT       NOT NULL,
        rated_at    DATETIME2 NOT NULL CONSTRAINT DF_Course_Self_Rating_rated_at DEFAULT SYSDATETIME(),
        CONSTRAINT PK_Course_Self_Rating PRIMARY KEY (student_id, course_id),
        CONSTRAINT FK_Course_Self_Rating_Student FOREIGN KEY (student_id) REFERENCES dbo.Student(person_id),
        CONSTRAINT FK_Course_Self_Rating_Course  FOREIGN KEY (course_id)  REFERENCES dbo.Course(course_id),
        CONSTRAINT CK_Course_Self_Rating_score   CHECK (score BETWEEN 1 AND 5)
    );
END
GO

IF OBJECT_ID('dbo.Doctor_Rating', 'U') IS NULL
BEGIN
    CREATE TABLE dbo.Doctor_Rating (
        person_id   INT         NOT NULL,
        doctor_key  VARCHAR(50) NOT NULL,
        rating      INT         NOT NULL,
        rated_at    DATETIME2   NOT NULL CONSTRAINT DF_Doctor_Rating_rated_at DEFAULT SYSDATETIME(),
        CONSTRAINT PK_Doctor_Rating PRIMARY KEY (person_id, doctor_key),
        CONSTRAINT FK_Doctor_Rating_Person FOREIGN KEY (person_id) REFERENCES dbo.Person(person_id),
        CONSTRAINT CK_Doctor_Rating_value  CHECK (rating BETWEEN 1 AND 5)
    );
END
GO

PRINT 'Course feedback tables are ready (Course_Rating, Course_Issue, Course_Self_Rating, Doctor_Rating).';
GO
