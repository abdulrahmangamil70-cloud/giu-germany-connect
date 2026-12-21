USE master;
GO
IF DB_ID('GIUGermanyConnect') IS NOT NULL
BEGIN
    ALTER DATABASE GIUGermanyConnect SET SINGLE_USER WITH ROLLBACK IMMEDIATE;
    DROP DATABASE GIUGermanyConnect;
END
GO



CREATE DATABASE GIUGermanyConnect;
GO
USE GIUGermanyConnect;
GO
  -- 1. ACADEMIC STRUCTURE
CREATE TABLE Faculty (
    faculty_id   INT IDENTITY(1,1) NOT NULL,
    name         VARCHAR(150) NOT NULL,
    description  VARCHAR(500) NULL,
    CONSTRAINT PK_Faculty PRIMARY KEY (faculty_id),
    CONSTRAINT UQ_Faculty_name UNIQUE (name)
);
CREATE TABLE Department (
    dept_id      INT IDENTITY(1,1) NOT NULL,
    name         VARCHAR(150) NOT NULL,
    description  VARCHAR(500) NULL,
    faculty_id   INT NOT NULL,
    CONSTRAINT PK_Department PRIMARY KEY (dept_id),
    CONSTRAINT FK_Department_Faculty FOREIGN KEY (faculty_id) REFERENCES Faculty(faculty_id)
);
CREATE TABLE Program (
    program_id          INT IDENTITY(1,1) NOT NULL,
    name                VARCHAR(150) NOT NULL,
    degree_level        VARCHAR(30)  NOT NULL,
    total_credit_hours  INT NOT NULL,
    description         VARCHAR(500) NULL,
    dept_id             INT NOT NULL,
    CONSTRAINT PK_Program PRIMARY KEY (program_id),
    CONSTRAINT FK_Program_Department FOREIGN KEY (dept_id) REFERENCES Department(dept_id),
    CONSTRAINT CK_Program_degree_level CHECK (degree_level IN ('Bachelor','Master','PhD')),
    CONSTRAINT CK_Program_credit_hours CHECK (total_credit_hours > 0)
);
CREATE TABLE Course (
    course_id     INT IDENTITY(1,1) NOT NULL,
    code          VARCHAR(20)  NOT NULL,
    title         VARCHAR(150) NOT NULL,
    credit_hours  INT NOT NULL,
    level         INT NOT NULL,
    program_id    INT NOT NULL,
    CONSTRAINT PK_Course PRIMARY KEY (course_id),
    CONSTRAINT UQ_Course_code UNIQUE (code),
    CONSTRAINT FK_Course_Program FOREIGN KEY (program_id) REFERENCES Program(program_id),
    CONSTRAINT CK_Course_credit_hours CHECK (credit_hours > 0),
    CONSTRAINT CK_Course_level CHECK (level BETWEEN 1 AND 10)
);
CREATE TABLE Prerequisite (
    course_id         INT NOT NULL,
    prereq_course_id  INT NOT NULL,
    CONSTRAINT PK_Prerequisite PRIMARY KEY (course_id, prereq_course_id),
    CONSTRAINT FK_Prerequisite_Course FOREIGN KEY (course_id) REFERENCES Course(course_id),
    CONSTRAINT FK_Prerequisite_PrereqCourse FOREIGN KEY (prereq_course_id) REFERENCES Course(course_id),
    CONSTRAINT CK_Prerequisite_not_self CHECK (course_id <> prereq_course_id)
);
CREATE TABLE Field (
    field_id     INT IDENTITY(1,1) NOT NULL,
    name         VARCHAR(100) NOT NULL,
    description  VARCHAR(500) NULL,
    CONSTRAINT PK_Field PRIMARY KEY (field_id),
    CONSTRAINT UQ_Field_name UNIQUE (name)
);
CREATE TABLE Research_Area (
    area_id      INT IDENTITY(1,1) NOT NULL,
    name         VARCHAR(150) NOT NULL,
    description  VARCHAR(500) NULL,
    field_id     INT NOT NULL,
    CONSTRAINT PK_Research_Area PRIMARY KEY (area_id),
    CONSTRAINT UQ_Research_Area_name UNIQUE (name),
    CONSTRAINT FK_Research_Area_Field FOREIGN KEY (field_id) REFERENCES Field(field_id)
);
CREATE TABLE Skill (
    skill_id     INT IDENTITY(1,1) NOT NULL,
    name         VARCHAR(100) NOT NULL,
    category     VARCHAR(50)  NULL,
    description  VARCHAR(500) NULL,
    CONSTRAINT PK_Skill PRIMARY KEY (skill_id),
    CONSTRAINT UQ_Skill_name UNIQUE (name)
);
CREATE TABLE Program_Field (
    program_id  INT NOT NULL,
    field_id    INT NOT NULL,
    CONSTRAINT PK_Program_Field PRIMARY KEY (program_id, field_id),
    CONSTRAINT FK_Program_Field_Program FOREIGN KEY (program_id) REFERENCES Program(program_id),
    CONSTRAINT FK_Program_Field_Field FOREIGN KEY (field_id) REFERENCES Field(field_id)
);
  -- 2. UNIVERSITIES AND PARTNERS
CREATE TABLE University (
    uni_id       INT IDENTITY(1,1) NOT NULL,
    name         VARCHAR(150) NOT NULL,
    country      VARCHAR(60)  NOT NULL,
    city         VARCHAR(60)  NULL,
    description  VARCHAR(500) NULL,
    CONSTRAINT PK_University PRIMARY KEY (uni_id),
    CONSTRAINT UQ_University_name UNIQUE (name)
);
CREATE TABLE GIU (
    uni_id  INT NOT NULL,
    CONSTRAINT PK_GIU PRIMARY KEY (uni_id),
    CONSTRAINT FK_GIU_University FOREIGN KEY (uni_id) REFERENCES University(uni_id)
);
CREATE TABLE Partner_University (
    uni_id              INT NOT NULL,
    partnership_status  VARCHAR(30)  NOT NULL DEFAULT 'Active',
    contact_info        VARCHAR(300) NULL,
    CONSTRAINT PK_Partner_University PRIMARY KEY (uni_id),
    CONSTRAINT FK_Partner_University_University FOREIGN KEY (uni_id) REFERENCES University(uni_id),
);
CREATE TABLE Partner_Department (
    pdept_id        INT IDENTITY(1,1) NOT NULL,
    name            VARCHAR(150) NOT NULL,
    description     VARCHAR(500) NULL,
    partner_uni_id  INT NOT NULL,
    CONSTRAINT PK_Partner_Department PRIMARY KEY (pdept_id),
    CONSTRAINT FK_Partner_Department_Partner_University FOREIGN KEY (partner_uni_id) REFERENCES Partner_University(uni_id)
);
CREATE TABLE Partner_Program (
    pprog_id      INT IDENTITY(1,1) NOT NULL,
    name          VARCHAR(150) NOT NULL,
    degree_level  VARCHAR(30)  NOT NULL,
    description   VARCHAR(500) NULL,
    pdept_id      INT NOT NULL,
    CONSTRAINT PK_Partner_Program PRIMARY KEY (pprog_id),
    CONSTRAINT FK_Partner_Program_Partner_Department FOREIGN KEY (pdept_id) REFERENCES Partner_Department(pdept_id),
    CONSTRAINT CK_Partner_Program_degree_level CHECK (degree_level IN ('Bachelor','Master','PhD'))
);
CREATE TABLE Partner_Program_Field (
    pprog_id  INT NOT NULL,
    field_id  INT NOT NULL,
    CONSTRAINT PK_Partner_Program_Field PRIMARY KEY (pprog_id, field_id),
    CONSTRAINT FK_Partner_Program_Field_Program FOREIGN KEY (pprog_id) REFERENCES Partner_Program(pprog_id),
    CONSTRAINT FK_Partner_Program_Field_Field FOREIGN KEY (field_id) REFERENCES Field(field_id)
);
   -- 3. PERSONS AND ROLES
CREATE TABLE Person (
    person_id       INT IDENTITY(1,1) NOT NULL,
    full_name       VARCHAR(150) NOT NULL,
    email           VARCHAR(150) NOT NULL,
    phone           VARCHAR(30)  NULL,
    account_status  VARCHAR(20)  NOT NULL DEFAULT 'Active',
    CONSTRAINT PK_Person PRIMARY KEY (person_id),
    CONSTRAINT UQ_Person_email UNIQUE (email),
    CONSTRAINT CK_Person_account_status CHECK (account_status IN ('Active','Inactive','Suspended'))
);

CREATE TABLE System_Admin (
    person_id  INT NOT NULL,
    CONSTRAINT PK_System_Admin PRIMARY KEY (person_id),
    CONSTRAINT FK_System_Admin_Person FOREIGN KEY (person_id) REFERENCES Person(person_id)
);

CREATE TABLE User_Account (
    person_id        INT          NOT NULL,
    password_hash    VARCHAR(512) NOT NULL,
    profile_picture  VARCHAR(300) NULL,          -- bonus: path of the uploaded picture
    created_at       DATETIME     NOT NULL DEFAULT GETDATE(),
    CONSTRAINT PK_User_Account PRIMARY KEY (person_id),
    CONSTRAINT FK_User_Account_Person FOREIGN KEY (person_id) REFERENCES Person(person_id) ON DELETE CASCADE
);

CREATE TABLE Student (
    person_id         INT NOT NULL,
    student_no        VARCHAR(20)   NOT NULL,
    current_semester  INT           NOT NULL,
    gpa               DECIMAL(3,2)  NULL,
    language_level    VARCHAR(30)   NULL,
    cv                VARCHAR(300)  NULL,
    program_id        INT NOT NULL,
    CONSTRAINT PK_Student PRIMARY KEY (person_id),
    CONSTRAINT UQ_Student_student_no UNIQUE (student_no),
    CONSTRAINT FK_Student_Person FOREIGN KEY (person_id) REFERENCES Person(person_id),
    CONSTRAINT FK_Student_Program FOREIGN KEY (program_id) REFERENCES Program(program_id),
    CONSTRAINT CK_Student_semester CHECK (current_semester BETWEEN 1 AND 10),
    CONSTRAINT CK_Student_gpa CHECK (gpa BETWEEN 0.70 AND 5.00)
);
CREATE TABLE Student_Interest (
    person_id  INT NOT NULL,
    interest   VARCHAR(100) NOT NULL,
    CONSTRAINT PK_Student_Interest PRIMARY KEY (person_id, interest),
    CONSTRAINT FK_Student_Interest_Student FOREIGN KEY (person_id) REFERENCES Student(person_id) ON DELETE CASCADE
);
CREATE TABLE GIU_Academic (
    person_id      INT NOT NULL,
    academic_rank  VARCHAR(50) NOT NULL,
    dept_id        INT NOT NULL,
    CONSTRAINT PK_GIU_Academic PRIMARY KEY (person_id),
    CONSTRAINT FK_GIU_Academic_Person FOREIGN KEY (person_id) REFERENCES Person(person_id),
    CONSTRAINT FK_GIU_Academic_Department FOREIGN KEY (dept_id) REFERENCES Department(dept_id)
);
CREATE TABLE Partner_Professor (
    person_id  INT NOT NULL,
    title      VARCHAR(50) NULL,
    pdept_id   INT NOT NULL,
    CONSTRAINT PK_Partner_Professor PRIMARY KEY (person_id),
    CONSTRAINT FK_Partner_Professor_Person FOREIGN KEY (person_id) REFERENCES Person(person_id),
    CONSTRAINT FK_Partner_Professor_Partner_Department FOREIGN KEY (pdept_id) REFERENCES Partner_Department(pdept_id)
);
CREATE TABLE Company_Rep (
    person_id     INT NOT NULL,
    company_name  VARCHAR(150) NOT NULL,
    sector        VARCHAR(100) NULL,
    position      VARCHAR(100) NULL,
    location      VARCHAR(100) NULL,
    CONSTRAINT PK_Company_Rep PRIMARY KEY (person_id),
    CONSTRAINT FK_Company_Rep_Person FOREIGN KEY (person_id) REFERENCES Person(person_id)
);
-- Union category of GIU academics, partner professors and company representatives 
CREATE TABLE Topic_Provider (
    person_id  INT NOT NULL,
    CONSTRAINT PK_Topic_Provider PRIMARY KEY (person_id),
    CONSTRAINT FK_Topic_Provider_Person FOREIGN KEY (person_id) REFERENCES Person(person_id)
);
-- Union category of GIU academics, partner professors and company representatives 
CREATE TABLE Interviewer (
    interviewer_id  INT IDENTITY(1,1) NOT NULL,
    role            VARCHAR(100) NOT NULL,
    person_id       INT NOT NULL,
    CONSTRAINT PK_Interviewer PRIMARY KEY (interviewer_id),
    CONSTRAINT UQ_Interviewer_person UNIQUE (person_id),
    CONSTRAINT FK_Interviewer_Person FOREIGN KEY (person_id) REFERENCES Person(person_id)
);
CREATE TABLE Notification (
    notif_id      INT IDENTITY(1,1) NOT NULL,
    message       VARCHAR(1000) NOT NULL,
    [timestamp]   DATETIME      NOT NULL DEFAULT GETDATE(),
    category      VARCHAR(30)   NOT NULL,
    urgency       VARCHAR(20)   NOT NULL DEFAULT 'Normal',
    read_status   BIT           NOT NULL DEFAULT 0,
    recipient_id  INT NOT NULL,
    CONSTRAINT PK_Notification PRIMARY KEY (notif_id),
    CONSTRAINT FK_Notification_Person FOREIGN KEY (recipient_id) REFERENCES Person(person_id),
    CONSTRAINT CK_Notification_category CHECK (category IN ('Deadline','Status Change','Offer','Approval','Visit Agenda', 'General')),
    CONSTRAINT CK_Notification_urgency CHECK (urgency IN ('Low','Normal','High','Urgent'))
);
CREATE TABLE Completed_Course (
    student_id  INT NOT NULL,
    course_id   INT NOT NULL,
    CONSTRAINT PK_Completed_Course PRIMARY KEY (student_id, course_id),
    CONSTRAINT FK_Completed_Course_Student FOREIGN KEY (student_id) REFERENCES Student(person_id),
    CONSTRAINT FK_Completed_Course_Course FOREIGN KEY (course_id) REFERENCES Course(course_id)
);
CREATE TABLE Student_Skill (
    student_id  INT NOT NULL,
    skill_id    INT NOT NULL,
    CONSTRAINT PK_Student_Skill PRIMARY KEY (student_id, skill_id),
    CONSTRAINT FK_Student_Skill_Student FOREIGN KEY (student_id) REFERENCES Student(person_id),
    CONSTRAINT FK_Student_Skill_Skill FOREIGN KEY (skill_id) REFERENCES Skill(skill_id)
);
CREATE TABLE GIU_Interest (
    academic_id  INT NOT NULL,
    area_id      INT NOT NULL,
    CONSTRAINT PK_GIU_Interest PRIMARY KEY (academic_id, area_id),
    CONSTRAINT FK_GIU_Interest_GIU_Academic FOREIGN KEY (academic_id) REFERENCES GIU_Academic(person_id),
    CONSTRAINT FK_GIU_Interest_Research_Area FOREIGN KEY (area_id) REFERENCES Research_Area(area_id)
);
CREATE TABLE PP_Interest (
    partner_prof_id  INT NOT NULL,
    area_id          INT NOT NULL,
    CONSTRAINT PK_PP_Interest PRIMARY KEY (partner_prof_id, area_id),
    CONSTRAINT FK_PP_Interest_Partner_Professor FOREIGN KEY (partner_prof_id) REFERENCES Partner_Professor(person_id),
    CONSTRAINT FK_PP_Interest_Research_Area FOREIGN KEY (area_id) REFERENCES Research_Area(area_id)
);
   -- 4. COOPERATION AGREEMENTS
CREATE TABLE Cooperation_Agreement (
    agreement_id    INT IDENTITY(1,1) NOT NULL,
    title           VARCHAR(200) NOT NULL,
    scope           VARCHAR(500) NULL,
    start_date      DATE NOT NULL,
    end_date        DATE NOT NULL,
    status          VARCHAR(30) NOT NULL DEFAULT 'Active',
    partner_uni_id  INT NOT NULL,
    coordinator_id  INT NOT NULL,
    CONSTRAINT PK_Cooperation_Agreement PRIMARY KEY (agreement_id),
    CONSTRAINT FK_Cooperation_Agreement_Partner_University FOREIGN KEY (partner_uni_id) REFERENCES Partner_University(uni_id),
    CONSTRAINT FK_Cooperation_Agreement_GIU_Academic FOREIGN KEY (coordinator_id) REFERENCES GIU_Academic(person_id),
    CONSTRAINT CK_Cooperation_Agreement_dates CHECK (end_date >= start_date),
    CONSTRAINT CK_Cooperation_Agreement_status CHECK (status IN ('Pending','Active','Suspended','Expired','Terminated'))
);
CREATE TABLE Mobility_Agreement (
    agreement_id         INT NOT NULL,
    exchange_terms       VARCHAR(500) NULL,
    double_degree_terms  VARCHAR(500) NULL,
    seat_quota           INT NOT NULL,
    tuition_arrangement  VARCHAR(300) NULL,
    CONSTRAINT PK_Mobility_Agreement PRIMARY KEY (agreement_id),
    CONSTRAINT FK_Mobility_Agreement_Cooperation_Agreement FOREIGN KEY (agreement_id) REFERENCES Cooperation_Agreement(agreement_id),
    CONSTRAINT CK_Mobility_Agreement_seat_quota CHECK (seat_quota > 0)
);
CREATE TABLE Mob_Agr_Semester (
    agreement_id  INT NOT NULL,
    semester      VARCHAR(30) NOT NULL,
    CONSTRAINT PK_Mob_Agr_Semester PRIMARY KEY (agreement_id, semester),
    CONSTRAINT FK_Mob_Agr_Semester_Mobility_Agreement FOREIGN KEY (agreement_id) REFERENCES Mobility_Agreement(agreement_id) ON DELETE CASCADE
);
CREATE TABLE Mob_Agr_Program (
    agreement_id  INT NOT NULL,
    program_id    INT NOT NULL,
    CONSTRAINT PK_Mob_Agr_Program PRIMARY KEY (agreement_id, program_id),
    CONSTRAINT FK_Mob_Agr_Program_Mobility_Agreement FOREIGN KEY (agreement_id) REFERENCES Mobility_Agreement(agreement_id),
    CONSTRAINT FK_Mob_Agr_Program_Program FOREIGN KEY (program_id) REFERENCES Program(program_id)
);
CREATE TABLE Research_Agreement (
    agreement_id       INT NOT NULL,
    ip_terms           VARCHAR(500) NULL,
    funding_framework  VARCHAR(300) NULL,
    CONSTRAINT PK_Research_Agreement PRIMARY KEY (agreement_id),
    CONSTRAINT FK_Research_Agreement_Cooperation_Agreement FOREIGN KEY (agreement_id) REFERENCES Cooperation_Agreement(agreement_id)
);
CREATE TABLE Res_Agr_Area (
    agreement_id  INT NOT NULL,
    area_id       INT NOT NULL,
    CONSTRAINT PK_Res_Agr_Area PRIMARY KEY (agreement_id, area_id),
    CONSTRAINT FK_Res_Agr_Area_Research_Agreement FOREIGN KEY (agreement_id) REFERENCES Research_Agreement(agreement_id),
    CONSTRAINT FK_Res_Agr_Area_Research_Area FOREIGN KEY (area_id) REFERENCES Research_Area(area_id)
);
CREATE TABLE General_MoU (
    agreement_id   INT NOT NULL,
    intent         VARCHAR(500) NULL,
    collab_scope   VARCHAR(500) NULL,
    renewal_terms  VARCHAR(300) NULL,
    CONSTRAINT PK_General_MoU PRIMARY KEY (agreement_id),
    CONSTRAINT FK_General_MoU_Cooperation_Agreement FOREIGN KEY (agreement_id) REFERENCES Cooperation_Agreement(agreement_id)
);
--   5. OPPORTUNITIES
CREATE TABLE Opportunity (
    opp_id             INT IDENTITY(1,1) NOT NULL,
    title              VARCHAR(200)  NOT NULL,
    description        VARCHAR(1000) NULL,
    type               VARCHAR(30)   NOT NULL,
    status             VARCHAR(30)   NOT NULL DEFAULT 'Open',
    app_open_date      DATE NOT NULL,
    app_close_date     DATE NOT NULL,
    capacity           INT  NOT NULL,
    location_mode      VARCHAR(30)   NOT NULL,
    agreement_id       INT NULL,
    offered_by_rep_id  INT NULL,
    CONSTRAINT PK_Opportunity PRIMARY KEY (opp_id),
    CONSTRAINT FK_Opportunity_Cooperation_Agreement FOREIGN KEY (agreement_id) REFERENCES Cooperation_Agreement(agreement_id),
    CONSTRAINT FK_Opportunity_Company_Rep FOREIGN KEY (offered_by_rep_id) REFERENCES Company_Rep(person_id),
    CONSTRAINT CK_Opportunity_type CHECK (type IN ('Thesis Topic','Short Program','Mobility Program')),
    CONSTRAINT CK_Opportunity_status CHECK (status IN ('Open','Closed','Cancelled')),
    CONSTRAINT CK_Opportunity_dates CHECK (app_close_date >= app_open_date),
    CONSTRAINT CK_Opportunity_capacity CHECK (capacity > 0),
    CONSTRAINT CK_Opportunity_location_mode CHECK (location_mode IN ('Germany','Egypt','Hybrid','Online'))
);
CREATE TABLE Opp_Language_Req (
    opp_id        INT NOT NULL,
    language_req  VARCHAR(50) NOT NULL,
    CONSTRAINT PK_Opp_Language_Req PRIMARY KEY (opp_id, language_req),
    CONSTRAINT FK_Opp_Language_Req_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id) ON DELETE CASCADE
);
CREATE TABLE Opp_Relevant_Date (
    opp_id         INT NOT NULL,
    relevant_date  DATE NOT NULL,
    CONSTRAINT PK_Opp_Relevant_Date PRIMARY KEY (opp_id, relevant_date),
    CONSTRAINT FK_Opp_Relevant_Date_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id) ON DELETE CASCADE
);
CREATE TABLE Opp_Field (
    opp_id    INT NOT NULL,
    field_id  INT NOT NULL,
    CONSTRAINT PK_Opp_Field PRIMARY KEY (opp_id, field_id),
    CONSTRAINT FK_Opp_Field_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT FK_Opp_Field_Field FOREIGN KEY (field_id) REFERENCES Field(field_id)
);
CREATE TABLE Opp_Eligible_Program (
    opp_id      INT NOT NULL,
    program_id  INT NOT NULL,
    CONSTRAINT PK_Opp_Eligible_Program PRIMARY KEY (opp_id, program_id),
    CONSTRAINT FK_Opp_Eligible_Program_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT FK_Opp_Eligible_Program_Program FOREIGN KEY (program_id) REFERENCES Program(program_id)
);
CREATE TABLE Opp_Prereq_Course (
    opp_id     INT NOT NULL,
    course_id  INT NOT NULL,
    CONSTRAINT PK_Opp_Prereq_Course PRIMARY KEY (opp_id, course_id),
    CONSTRAINT FK_Opp_Prereq_Course_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT FK_Opp_Prereq_Course_Course FOREIGN KEY (course_id) REFERENCES Course(course_id)
);
CREATE TABLE Opp_Skill (
    opp_id    INT NOT NULL,
    skill_id  INT NOT NULL,
    CONSTRAINT PK_Opp_Skill PRIMARY KEY (opp_id, skill_id),
    CONSTRAINT FK_Opp_Skill_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT FK_Opp_Skill_Skill FOREIGN KEY (skill_id) REFERENCES Skill(skill_id)
);
CREATE TABLE Thesis_Topic (
    opp_id              INT NOT NULL,
    expected_outcomes   VARCHAR(500) NULL,
    funding_info        VARCHAR(300) NULL,
    travel_info         VARCHAR(300) NULL,
    accommodation_info  VARCHAR(300) NULL,
    provider_id         INT NOT NULL,
    supervisor_id       INT NOT NULL,
    co_supervisor_id    INT NULL,
    CONSTRAINT PK_Thesis_Topic PRIMARY KEY (opp_id),
    CONSTRAINT FK_Thesis_Topic_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT FK_Thesis_Topic_Topic_Provider FOREIGN KEY (provider_id) REFERENCES Topic_Provider(person_id),
    CONSTRAINT FK_Thesis_Topic_Supervisor FOREIGN KEY (supervisor_id) REFERENCES GIU_Academic(person_id),
    CONSTRAINT FK_Thesis_Topic_CoSupervisor FOREIGN KEY (co_supervisor_id) REFERENCES Partner_Professor(person_id)
);
CREATE TABLE Thesis_Area (
    opp_id   INT NOT NULL,
    area_id  INT NOT NULL,
    CONSTRAINT PK_Thesis_Area PRIMARY KEY (opp_id, area_id),
    CONSTRAINT FK_Thesis_Area_Thesis_Topic FOREIGN KEY (opp_id) REFERENCES Thesis_Topic(opp_id),
    CONSTRAINT FK_Thesis_Area_Research_Area FOREIGN KEY (area_id) REFERENCES Research_Area(area_id)
);
CREATE TABLE Short_Program (
    opp_id                INT NOT NULL,
    duration              VARCHAR(50)  NULL,
    location              VARCHAR(100) NULL,
    hosting_arrangements  VARCHAR(300) NULL,
    host_uni_id           INT NOT NULL,
    CONSTRAINT PK_Short_Program PRIMARY KEY (opp_id),
    CONSTRAINT FK_Short_Program_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT FK_Short_Program_University FOREIGN KEY (host_uni_id) REFERENCES University(uni_id)
);
CREATE TABLE Mobility_Program (
    opp_id          INT NOT NULL,
    mobility_type   VARCHAR(50) NOT NULL,
    duration        VARCHAR(50) NULL,
    sending_uni_id  INT NOT NULL,
    host_uni_id     INT NOT NULL,
    CONSTRAINT PK_Mobility_Program PRIMARY KEY (opp_id),
    CONSTRAINT FK_Mobility_Program_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT FK_Mobility_Program_Sending_University FOREIGN KEY (sending_uni_id) REFERENCES University(uni_id),
    CONSTRAINT FK_Mobility_Program_Host_University FOREIGN KEY (host_uni_id) REFERENCES University(uni_id),
    CONSTRAINT CK_Mobility_Program_unis CHECK (sending_uni_id <> host_uni_id),
    CONSTRAINT CK_Mobility_Program_type CHECK (mobility_type IN ('Exchange','Double Degree'))
);
   -- 6. APPLICATIONS AND INTERVIEWS
CREATE TABLE Application (
    app_id         INT IDENTITY(1,1) NOT NULL,
    app_date       DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    status         VARCHAR(20) NOT NULL DEFAULT 'Pending',
    decision_date  DATE NULL,
    info           VARCHAR(500) NULL,
    student_id     INT NOT NULL,
    opp_id         INT NOT NULL,
    CONSTRAINT PK_Application PRIMARY KEY (app_id),
    CONSTRAINT FK_Application_Student FOREIGN KEY (student_id) REFERENCES Student(person_id),
    CONSTRAINT FK_Application_Opportunity FOREIGN KEY (opp_id) REFERENCES Opportunity(opp_id),
    CONSTRAINT CK_Application_status CHECK (status IN ('Pending','Accepted','Rejected','Withdrawn')),
    CONSTRAINT CK_Application_decision_date CHECK (decision_date IS NULL OR decision_date >= app_date)
);
CREATE TABLE Application_Document (
    app_id       INT NOT NULL,
    doc_type     VARCHAR(50)  NOT NULL,
    file_ref     VARCHAR(300) NOT NULL,
    upload_date  DATE NOT NULL DEFAULT CAST(GETDATE() AS DATE),
    CONSTRAINT PK_Application_Document PRIMARY KEY (app_id, doc_type),
    CONSTRAINT FK_Application_Document_Application FOREIGN KEY (app_id) REFERENCES Application(app_id) ON DELETE CASCADE,
    CONSTRAINT CK_Application_Document_type CHECK (doc_type IN ('CV','Transcript','Motivation Letter','Language Certificate','Recommendation Letter','Passport','Other'))
);
CREATE TABLE Interview (
    interview_id   INT IDENTITY(1,1) NOT NULL,
    [date]         DATE NOT NULL,
    [time]         TIME(0) NOT NULL,
    location_mode  VARCHAR(30) NOT NULL,
    outcome        VARCHAR(50) NOT NULL DEFAULT 'Scheduled',
    notes          VARCHAR(500) NULL,
    app_id         INT NOT NULL,
    CONSTRAINT PK_Interview PRIMARY KEY (interview_id),
    CONSTRAINT FK_Interview_Application FOREIGN KEY (app_id) REFERENCES Application(app_id),
    CONSTRAINT CK_Interview_outcome CHECK (outcome IN ('Scheduled','Passed','Failed','On Hold','No Show'))
);
CREATE TABLE Conducts_Interview (
    interviewer_id  INT NOT NULL,
    interview_id    INT NOT NULL,
    CONSTRAINT PK_Conducts_Interview PRIMARY KEY (interviewer_id, interview_id),
    CONSTRAINT FK_Conducts_Interview_Interviewer FOREIGN KEY (interviewer_id) REFERENCES Interviewer(interviewer_id),
    CONSTRAINT FK_Conducts_Interview_Interview FOREIGN KEY (interview_id) REFERENCES Interview(interview_id)
);
 --  7. PARTICIPATION AND MOBILITY
CREATE TABLE Participation (
    part_id     INT IDENTITY(1,1) NOT NULL,
    status      VARCHAR(30) NOT NULL DEFAULT 'Planned',
    start_date  DATE NOT NULL,
    end_date    DATE NOT NULL,
    app_id      INT NOT NULL,
    CONSTRAINT PK_Participation PRIMARY KEY (part_id),
    CONSTRAINT UQ_Participation_app UNIQUE (app_id),
    CONSTRAINT FK_Participation_Application FOREIGN KEY (app_id) REFERENCES Application(app_id),
    CONSTRAINT CK_Participation_dates CHECK (end_date >= start_date),
    CONSTRAINT CK_Participation_status CHECK (status IN ('Planned','Ongoing','Completed','Cancelled'))
);
CREATE TABLE Mobility (
    part_id            INT NOT NULL,
    pre_travel_status  VARCHAR(50)  NULL,
    during_status      VARCHAR(50)  NULL,
    post_status        VARCHAR(50)  NULL,
    final_outcome      VARCHAR(300) NULL,
    host_uni_id        INT NOT NULL,
    CONSTRAINT PK_Mobility PRIMARY KEY (part_id),
    CONSTRAINT FK_Mobility_Participation FOREIGN KEY (part_id) REFERENCES Participation(part_id),
    CONSTRAINT FK_Mobility_University FOREIGN KEY (host_uni_id) REFERENCES University(uni_id)
);
CREATE TABLE Program_Participation (
    part_id         INT NOT NULL,
    payment_status  VARCHAR(30) NOT NULL DEFAULT 'Pending',
    visa_status     VARCHAR(30) NOT NULL DEFAULT 'Pending',
    travel_status   VARCHAR(30) NOT NULL DEFAULT 'Not Booked',
    CONSTRAINT PK_Program_Participation PRIMARY KEY (part_id),
    CONSTRAINT FK_Program_Participation_Participation FOREIGN KEY (part_id) REFERENCES Participation(part_id),
    CONSTRAINT CK_Program_Participation_payment CHECK (payment_status IN ('Pending','Paid','Waived','Refunded')),
    CONSTRAINT CK_Program_Participation_visa CHECK (visa_status IN ('Not Required','Pending','Applied','Approved','Rejected')),
    CONSTRAINT CK_Program_Participation_travel CHECK (travel_status IN ('Not Booked','Booked','Travelled','Returned','Cancelled'))
);
CREATE TABLE Course_Equivalency (
    part_id              INT NOT NULL,
    host_course_title    VARCHAR(150) NOT NULL,
    host_credits         DECIMAL(4,1) NOT NULL,
    transferred_credits  DECIMAL(4,1) NOT NULL,
    approval_status      VARCHAR(30)  NOT NULL DEFAULT 'Pending',
    giu_course_id        INT NOT NULL,
    CONSTRAINT PK_Course_Equivalency PRIMARY KEY (part_id, host_course_title),
    CONSTRAINT FK_Course_Equivalency_Mobility FOREIGN KEY (part_id) REFERENCES Mobility(part_id) ON DELETE CASCADE,
    CONSTRAINT FK_Course_Equivalency_Course FOREIGN KEY (giu_course_id) REFERENCES Course(course_id),
    CONSTRAINT CK_Course_Equivalency_credits CHECK (host_credits > 0 AND transferred_credits >= 0),
    CONSTRAINT CK_Course_Equivalency_status CHECK (approval_status IN ('Pending','Approved','Rejected'))
);
 --   8. VISITS, RESEARCH AND FUNDING
CREATE TABLE Professor_Visit (
    visit_id           INT IDENTITY(1,1) NOT NULL,
    start_date         DATE NOT NULL,
    end_date           DATE NOT NULL,
    purpose            VARCHAR(300)  NULL,
    travel_arr         VARCHAR(300)  NULL,
    accommodation_arr  VARCHAR(300)  NULL,
    status             VARCHAR(30)   NOT NULL DEFAULT 'Requested',
    follow_up_report   VARCHAR(1000) NULL,
    partner_prof_id    INT NOT NULL,
    host_faculty_id    INT NOT NULL,
    coordinator_id     INT NOT NULL,
    agreement_id       INT NULL,
    CONSTRAINT PK_Professor_Visit PRIMARY KEY (visit_id),
    CONSTRAINT FK_Professor_Visit_Partner_Professor FOREIGN KEY (partner_prof_id) REFERENCES Partner_Professor(person_id),
    CONSTRAINT FK_Professor_Visit_Faculty FOREIGN KEY (host_faculty_id) REFERENCES Faculty(faculty_id),
    CONSTRAINT FK_Professor_Visit_GIU_Academic FOREIGN KEY (coordinator_id) REFERENCES GIU_Academic(person_id),
    CONSTRAINT FK_Professor_Visit_Cooperation_Agreement FOREIGN KEY (agreement_id) REFERENCES Cooperation_Agreement(agreement_id),
    CONSTRAINT CK_Professor_Visit_dates CHECK (end_date >= start_date),
    CONSTRAINT CK_Professor_Visit_status CHECK (status IN ('Requested','Scheduled','Ongoing','Completed','Cancelled'))
);
CREATE TABLE Visit_Outcome (
    visit_id  INT NOT NULL,
    outcome   VARCHAR(200) NOT NULL,
    CONSTRAINT PK_Visit_Outcome PRIMARY KEY (visit_id, outcome),
    CONSTRAINT FK_Visit_Outcome_Professor_Visit FOREIGN KEY (visit_id) REFERENCES Professor_Visit(visit_id) ON DELETE CASCADE
);
CREATE TABLE Agenda_Item (
    visit_id       INT NOT NULL,
    seq_no         INT NOT NULL,
    activity_type  VARCHAR(30)  NOT NULL,
    title          VARCHAR(200) NOT NULL,
    date_time      DATETIME     NOT NULL,
    location       VARCHAR(100) NULL,
    audience       VARCHAR(100) NULL,
    CONSTRAINT PK_Agenda_Item PRIMARY KEY (visit_id, seq_no),
    CONSTRAINT FK_Agenda_Item_Professor_Visit FOREIGN KEY (visit_id) REFERENCES Professor_Visit(visit_id) ON DELETE CASCADE,
    CONSTRAINT CK_Agenda_Item_seq CHECK (seq_no > 0),
    CONSTRAINT CK_Agenda_Item_activity_type CHECK (activity_type IN ('Lecture','Meeting','Workshop','Seminar','Lab Visit','Other'))
);
CREATE TABLE Research_Project (
    project_id        INT IDENTITY(1,1) NOT NULL,
    title             VARCHAR(200)  NOT NULL,
    description       VARCHAR(1000) NULL,
    status            VARCHAR(30)   NOT NULL DEFAULT 'Proposed',
    start_date        DATE NOT NULL,
    end_date          DATE NULL,
    res_agreement_id  INT NULL,
    CONSTRAINT PK_Research_Project PRIMARY KEY (project_id),
    CONSTRAINT FK_Research_Project_Research_Agreement FOREIGN KEY (res_agreement_id) REFERENCES Research_Agreement(agreement_id),
    CONSTRAINT CK_Research_Project_dates CHECK (end_date IS NULL OR end_date >= start_date),
    CONSTRAINT CK_Research_Project_status CHECK (status IN ('Proposed','Active','Completed','Cancelled'))
);
CREATE TABLE Project_Deadline (
    project_id  INT NOT NULL,
    deadline    DATE NOT NULL,
    CONSTRAINT PK_Project_Deadline PRIMARY KEY (project_id, deadline),
    CONSTRAINT FK_Project_Deadline_Research_Project FOREIGN KEY (project_id) REFERENCES Research_Project(project_id) ON DELETE CASCADE
);
CREATE TABLE Project_Area (
    project_id  INT NOT NULL,
    area_id     INT NOT NULL,
    CONSTRAINT PK_Project_Area PRIMARY KEY (project_id, area_id),
    CONSTRAINT FK_Project_Area_Research_Project FOREIGN KEY (project_id) REFERENCES Research_Project(project_id),
    CONSTRAINT FK_Project_Area_Research_Area FOREIGN KEY (area_id) REFERENCES Research_Area(area_id)
);
CREATE TABLE GIU_Participates (
    academic_id  INT NOT NULL,
    project_id   INT NOT NULL,
    role         VARCHAR(50) NOT NULL,
    CONSTRAINT PK_GIU_Participates PRIMARY KEY (academic_id, project_id),
    CONSTRAINT FK_GIU_Participates_GIU_Academic FOREIGN KEY (academic_id) REFERENCES GIU_Academic(person_id),
    CONSTRAINT FK_GIU_Participates_Research_Project FOREIGN KEY (project_id) REFERENCES Research_Project(project_id)
);
CREATE TABLE PP_Participates (
    partner_prof_id  INT NOT NULL,
    project_id       INT NOT NULL,
    role             VARCHAR(50) NOT NULL,
    CONSTRAINT PK_PP_Participates PRIMARY KEY (partner_prof_id, project_id),
    CONSTRAINT FK_PP_Participates_Partner_Professor FOREIGN KEY (partner_prof_id) REFERENCES Partner_Professor(person_id),
    CONSTRAINT FK_PP_Participates_Research_Project FOREIGN KEY (project_id) REFERENCES Research_Project(project_id)
);
CREATE TABLE Research_Output (
    output_id   INT IDENTITY(1,1) NOT NULL,
    type        VARCHAR(30)  NOT NULL,
    title       VARCHAR(200) NOT NULL,
    [date]      DATE NOT NULL,
    reference   VARCHAR(200) NULL,
    status      VARCHAR(30)  NOT NULL DEFAULT 'Draft',
    project_id  INT NOT NULL,
    CONSTRAINT PK_Research_Output PRIMARY KEY (output_id),
    CONSTRAINT FK_Research_Output_Research_Project FOREIGN KEY (project_id) REFERENCES Research_Project(project_id),
    CONSTRAINT CK_Research_Output_type CHECK (type IN ('Publication','Deliverable','Dataset','Report')),
    CONSTRAINT CK_Research_Output_status CHECK (status IN ('Draft','Submitted','Under Review','Accepted','Published','Delivered'))
);
CREATE TABLE Funding_Opportunity (
    fund_id                 INT IDENTITY(1,1) NOT NULL,
    name                    VARCHAR(150) NOT NULL,
    agency                  VARCHAR(150) NULL,
    type                    VARCHAR(30)  NOT NULL,
    amount                  DECIMAL(12,2) NULL,
    deadline                DATE NULL,
    eligibility_conditions  VARCHAR(500) NULL,
    status                  VARCHAR(30)  NOT NULL DEFAULT 'Open',
    CONSTRAINT PK_Funding_Opportunity PRIMARY KEY (fund_id),
    CONSTRAINT CK_Funding_Opportunity_type CHECK (type IN ('Research Grant','Mobility Fund','Scholarship')),
    CONSTRAINT CK_Funding_Opportunity_amount CHECK (amount IS NULL OR amount >= 0),
    CONSTRAINT CK_Funding_Opportunity_status CHECK (status IN ('Open','Closed','Awarded'))
);
CREATE TABLE Project_Targets_Fund (
    project_id  INT NOT NULL,
    fund_id     INT NOT NULL,
    CONSTRAINT PK_Project_Targets_Fund PRIMARY KEY (project_id, fund_id),
    CONSTRAINT FK_Project_Targets_Fund_Research_Project FOREIGN KEY (project_id) REFERENCES Research_Project(project_id),
    CONSTRAINT FK_Project_Targets_Fund_Funding_Opportunity FOREIGN KEY (fund_id) REFERENCES Funding_Opportunity(fund_id)
);
CREATE TABLE Fund_Supports_Mobility (
    fund_id  INT NOT NULL,
    part_id  INT NOT NULL,
    CONSTRAINT PK_Fund_Supports_Mobility PRIMARY KEY (fund_id, part_id),
    CONSTRAINT FK_Fund_Supports_Mobility_Funding_Opportunity FOREIGN KEY (fund_id) REFERENCES Funding_Opportunity(fund_id),
    CONSTRAINT FK_Fund_Supports_Mobility_Mobility FOREIGN KEY (part_id) REFERENCES Mobility(part_id)
);
GO
