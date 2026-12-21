/* =====================================================================
   Dates are relative to the day the script runs (@t = today), so open
   opportunities, upcoming deadlines and visits stay valid whenever the
   scripts are executed.
   ===================================================================== */
USE GIUGermanyConnect;
GO
SET NOCOUNT ON;
DECLARE @t DATE = CAST(GETDATE() AS DATE);
/* ---------------------------- Faculty ---------------------------- */
SET IDENTITY_INSERT Faculty ON;
INSERT INTO Faculty (faculty_id, name, description) VALUES
(1, 'Informatics and Computer Science', 'Faculty of computer science, digital media and software engineering'),
(2, 'Engineering', 'Faculty of mechatronics and electrical engineering'),
(3, 'Business Informatics and Management', 'Faculty combining business administration and information systems'),
(4, 'Applied Arts and Design', 'Faculty of graphic and product design');
SET IDENTITY_INSERT Faculty OFF;
/* --------------------------- Department -------------------------- */
SET IDENTITY_INSERT Department ON;
INSERT INTO Department (dept_id, name, description, faculty_id) VALUES
(1, 'Computer Science', 'Software, data and intelligent systems', 1),
(2, 'Digital Media Engineering', 'Computer graphics, games and media technology', 1),
(3, 'Mechatronics', 'Robotics, control and automation', 2),
(4, 'Electrical Engineering', 'Electronics, power and embedded systems', 2),
(5, 'Business Informatics', 'Information systems and business processes', 3),
(6, 'Graphic Design', 'Visual communication and design', 4);
SET IDENTITY_INSERT Department OFF;
/* ---------------------------- Program ---------------------------- */
SET IDENTITY_INSERT Program ON;
INSERT INTO Program (program_id, name, degree_level, total_credit_hours, description, dept_id) VALUES
(1, 'B.Sc. Computer Science', 'Bachelor', 180, 'Bachelor program in computer science', 1),
(2, 'B.Sc. Digital Media Engineering', 'Bachelor', 180, 'Bachelor program in digital media engineering', 2),
(3, 'B.Sc. Mechatronics', 'Bachelor', 180, 'Bachelor program in mechatronics engineering', 3),
(4, 'B.Sc. Electrical Engineering', 'Bachelor', 180, 'Bachelor program in electrical engineering', 4),
(5, 'B.Sc. Business Informatics', 'Bachelor', 180, 'Bachelor program in business informatics', 5),
(6, 'M.Sc. Computer Science', 'Master', 120, 'Master program in computer science', 1),
(7, 'B.A. Graphic Design', 'Bachelor', 180, 'Bachelor program in graphic design', 6);
SET IDENTITY_INSERT Program OFF;
/* ----------------------------- Field ----------------------------- */
SET IDENTITY_INSERT Field ON;
INSERT INTO Field (field_id, name, description) VALUES
(1, 'Computer Science', 'Computing, software and data'),
(2, 'Artificial Intelligence', 'Machine learning and intelligent systems'),
(3, 'Mechatronics', 'Mechanical, electronic and control engineering'),
(4, 'Electrical Engineering', 'Electronics, power and signal processing'),
(5, 'Business Informatics', 'Information systems for business'),
(6, 'Design', 'Visual and interaction design');
SET IDENTITY_INSERT Field OFF;
INSERT INTO Program_Field (program_id, field_id) VALUES
(1,1),(1,2),(2,1),(2,6),(3,3),(3,4),(4,4),(5,5),(5,1),(6,1),(6,2),(7,6);
/* ----------------------------- Course ---------------------------- */
SET IDENTITY_INSERT Course ON;
INSERT INTO Course (course_id, code, title, credit_hours, level, program_id) VALUES
(1,  'CSEN401',  'Databases I', 6, 4, 1),
(2,  'CSEN301',  'Data Structures and Algorithms', 6, 3, 1),
(3,  'CSEN102',  'Introduction to Programming', 6, 1, 1),
(4,  'CSEN901',  'Machine Learning', 6, 7, 1),
(5,  'CSEN503',  'Computer Networks', 6, 5, 1),
(6,  'DMET501',  'Computer Graphics', 6, 5, 2),
(7,  'MCTR601',  'Robotics', 6, 6, 3),
(8,  'MCTR401',  'Control Systems', 6, 4, 3),
(9,  'ELCT401',  'Electronics', 6, 4, 4),
(10, 'BINF402',  'Business Process Management', 6, 4, 5),
(11, 'CSEN1001', 'Advanced Databases', 6, 8, 6),
(12, 'GD201',    'Visual Communication', 6, 2, 7);
SET IDENTITY_INSERT Course OFF;
INSERT INTO Prerequisite (course_id, prereq_course_id) VALUES
(1,3),(2,3),(4,2),(5,2),(11,1),(7,8);
/* -------------------------- Research Area ------------------------ */
SET IDENTITY_INSERT Research_Area ON;
INSERT INTO Research_Area (area_id, name, description, field_id) VALUES
(1, 'Database Systems', 'Data management, query processing and storage', 1),
(2, 'Cybersecurity', 'Network and system security', 1),
(3, 'Machine Learning', 'Statistical learning and deep learning', 2),
(4, 'Natural Language Processing', 'Text and speech processing', 2),
(5, 'Robotics', 'Robot perception, planning and control', 3),
(6, 'Embedded Systems', 'Microcontrollers and low-power devices', 4),
(7, 'Process Mining', 'Analysis of business process event logs', 5),
(8, 'Human-Computer Interaction', 'User interfaces and usability', 6);
SET IDENTITY_INSERT Research_Area OFF;
/* ------------------------------ Skill ---------------------------- */
SET IDENTITY_INSERT Skill ON;
INSERT INTO Skill (skill_id, name, category, description) VALUES
(1, 'SQL', 'Technical', 'Relational database querying'),
(2, 'Python', 'Technical', 'Python programming'),
(3, 'Java', 'Technical', 'Java programming'),
(4, 'Machine Learning', 'Technical', 'Building and evaluating ML models'),
(5, 'C/C++', 'Technical', 'Systems and embedded programming'),
(6, 'Academic Writing', 'Academic', 'Writing scientific reports and papers'),
(7, 'MATLAB', 'Technical', 'Numerical computing and simulation'),
(8, 'Data Analysis', 'Academic', 'Statistical analysis of data');
SET IDENTITY_INSERT Skill OFF;
/* --------------------------- Universities ------------------------ */
SET IDENTITY_INSERT University ON;
INSERT INTO University (uni_id, name, country, city, description) VALUES
(1, 'German International University', 'Egypt', 'New Administrative Capital', 'GIU - operator of the portal'),
(2, 'Ulm University', 'Germany', 'Ulm', 'Partner for exchanges, winter schools and research'),
(3, 'Technical University of Berlin', 'Germany', 'Berlin', 'Partner for summer schools and exchanges'),
(4, 'University of Stuttgart', 'Germany', 'Stuttgart', 'Partner for double degrees and AI research'),
(5, 'Technical University of Munich', 'Germany', 'Munich', 'Prospective partner'),
(6, 'German University in Cairo', 'Egypt', 'New Cairo', 'Partner for joint activities and exchanges'),
(7, 'German International University Berlin', 'Germany', 'Berlin', 'GIU Berlin campus (Am Borsigturm 162, 13507 Berlin) offering German-accredited Engineering, Management and Design programs');
SET IDENTITY_INSERT University OFF;
INSERT INTO GIU (uni_id) VALUES (1);
INSERT INTO Partner_University (uni_id, partnership_status, contact_info) VALUES
(2, 'Active', 'international.office@uni-ulm.example'),
(3, 'Active', 'partnerships@tu-berlin.example'),
(4, 'Active', 'exchange@uni-stuttgart.example'),
(5, 'Prospective', 'global@tum.example'),
(6, 'Active', 'international.office@guc.example'),
(7, 'Active', 'Admission@giu-berlin.de | +49 30 43660386-10');
SET IDENTITY_INSERT Partner_Department ON;
INSERT INTO Partner_Department (pdept_id, name, description, partner_uni_id) VALUES
(1, 'Institute of Databases and Information Systems', 'Data management research', 2),
(2, 'Institute of Measurement, Control and Microtechnology', 'Control and robotics', 2),
(3, 'Faculty of Electrical Engineering and Computer Science', 'EECS at TU Berlin', 3),
(4, 'Institute for Artificial Intelligence', 'AI and NLP research', 4),
(5, 'Department of Informatics', 'Informatics at TUM', 5),
(6, 'Engineering & Technology', 'Media Engineering, Information Engineering, Mechatronics & Architecture', 7),
(7, 'Business & Management', 'Management, Finance & Economics, Accounting and Marketing', 7),
(8, 'Design', 'Bachelor and Master programs in Design', 7);
SET IDENTITY_INSERT Partner_Department OFF;
SET IDENTITY_INSERT Partner_Program ON;
INSERT INTO Partner_Program (pprog_id, name, degree_level, description, pdept_id) VALUES
(1, 'M.Sc. Computer Science', 'Master', 'Master in computer science at Ulm', 1),
(2, 'M.Sc. Electrical Engineering', 'Master', 'Master in electrical engineering at Ulm', 2),
(3, 'B.Sc. Computer Engineering', 'Bachelor', 'Bachelor in computer engineering at TU Berlin', 3),
(4, 'M.Sc. Artificial Intelligence', 'Master', 'Master in AI at Stuttgart', 4),
(5, 'M.Sc. Informatics', 'Master', 'Master in informatics at TUM', 5);
SET IDENTITY_INSERT Partner_Program OFF;
INSERT INTO Partner_Program_Field (pprog_id, field_id) VALUES
(1,1),(1,2),(2,4),(2,3),(3,1),(3,4),(4,2),(5,1);
/* ------------------------------ Persons -------------------------- */
SET IDENTITY_INSERT Person ON;
INSERT INTO Person (person_id, full_name, email, phone, account_status) VALUES-- Students
(1,  'Ahmed Hassan',      'ahmed.hassan@student.giu-uni.de',   '01001000001', 'Active'),
(2,  'Mariam Adel',       'mariam.adel@student.giu-uni.de',    '01001000002', 'Active'),
(3,  'Youssef Khaled',    'youssef.khaled@student.giu-uni.de', '01001000003', 'Active'),
(4,  'Nour Ibrahim',      'nour.ibrahim@student.giu-uni.de',   '01001000004', 'Active'),
(5,  'Omar Tarek',        'omar.tarek@student.giu-uni.de',     '01001000005', 'Active'),
(6,  'Salma Mostafa',     'salma.mostafa@student.giu-uni.de',  '01001000006', 'Active'),
(7,  'Karim Fathy',       'karim.fathy@student.giu-uni.de',    '01001000007', 'Active'),
(8,  'Laila Samir',       'laila.samir@student.giu-uni.de',    '01001000008', 'Active'),-- GIU academics
(9,  'Dr. Mona Farouk',   'mona.farouk@giu-uni.de',   '01002000009', 'Active'),
(10, 'Prof. Hany Mahmoud','hany.mahmoud@giu-uni.de',  '01002000010', 'Active'),
(11, 'Dr. Rania Saleh',   'rania.saleh@giu-uni.de',   '01002000011', 'Active'),
(12, 'Dr. Tamer Nabil',   'tamer.nabil@giu-uni.de',   '01002000012', 'Active'),
(13, 'Dr. Heba Lotfy',    'heba.lotfy@giu-uni.de',    '01002000013', 'Active'),-- Partner professors
(14, 'Klaus Weber',       'klaus.weber@uni-ulm.example',        '+49731000014', 'Active'),
(15, 'Anna Schmidt',      'anna.schmidt@uni-ulm.example',       '+49731000015', 'Active'),
(16, 'Jonas Becker',      'jonas.becker@tu-berlin.example',     '+49303000016', 'Active'),
(17, 'Lena Fischer',      'lena.fischer@uni-stuttgart.example', '+49711000017', 'Active'),-- Company representatives
(18, 'Markus Wagner',     'markus.wagner@siemens.example',  '+20223000018', 'Active'),
(19, 'Sara El-Sayed',     'sara.elsayed@valeo.example',     '+20235000019', 'Active'),
(20, 'Thomas Keller',     'thomas.keller@bosch.example',    '+49711000020', 'Active'),-- An inactive student account
(21, 'Hana Wael',         'hana.wael@student.giu-uni.de',  '01001000021', 'Inactive');
SET IDENTITY_INSERT Person OFF;
INSERT INTO Student (person_id, student_no, current_semester, gpa, language_level, cv, program_id) VALUES
(1,  '13-1001', 7, 1.30, 'B2', 'cv/ahmed_hassan.pdf',    1),
(2,  '13-1002', 7, 1.70, 'C1', 'cv/mariam_adel.pdf',     1),
(3,  '13-1003', 6, 2.30, 'B1', 'cv/youssef_khaled.pdf',  3),
(4,  '13-1004', 5, 1.90, 'B2', 'cv/nour_ibrahim.pdf',    2),
(5,  '13-1005', 8, 2.70, 'A2', 'cv/omar_tarek.pdf',      5),
(6,  '13-1006', 2, 1.10, 'C1', 'cv/salma_mostafa.pdf',   6),
(7,  '13-1007', 7, 3.10, 'B1', 'cv/karim_fathy.pdf',     4),
(8,  '13-1008', 6, 1.50, 'B2', 'cv/laila_samir.pdf',     1),
(21, '13-1021', 3, 2.00, 'B1', 'cv/hana_wael.pdf',       1);
INSERT INTO Student_Interest (person_id, interest) VALUES
(1,'Data Engineering'),(1,'Machine Learning'),(2,'Cloud Computing'),(3,'Robotics'),
(4,'Game Development'),(5,'ERP Systems'),(6,'Natural Language Processing'),(8,'Databases');
INSERT INTO GIU_Academic (person_id, academic_rank, dept_id) VALUES
(9,  'Associate Professor', 1),
(10, 'Professor',           1),
(11, 'Assistant Professor', 3),
(12, 'Associate Professor', 5),
(13, 'Assistant Professor', 4);
INSERT INTO Partner_Professor (person_id, title, pdept_id) VALUES
(14, 'Prof. Dr.', 1),
(15, 'Prof. Dr.', 2),
(16, 'Dr.-Ing.',  3),
(17, 'Prof. Dr.', 4);
INSERT INTO Company_Rep (person_id, company_name, sector, position, location) VALUES
(18, 'Siemens Egypt', 'Industrial Automation', 'Talent Acquisition Lead', 'Cairo'),
(19, 'Valeo Egypt',   'Automotive', 'University Relations Manager', 'Smart Village'),
(20, 'Bosch',         'Engineering and Technology', 'R&D Manager', 'Stuttgart');
INSERT INTO Topic_Provider (person_id) VALUES (9),(10),(11),(14),(18);
SET IDENTITY_INSERT Interviewer ON;
INSERT INTO Interviewer (interviewer_id, role, person_id) VALUES
(1, 'Thesis Supervisor', 9),
(2, 'Program Coordinator', 12),
(3, 'Partner Professor', 14),
(4, 'Industry Interviewer', 18);
SET IDENTITY_INSERT Interviewer OFF;
INSERT INTO Completed_Course (student_id, course_id) VALUES
(1,3),(1,2),(1,1),(1,5),
(2,3),(2,2),(2,1),
(3,8),
(4,3),(4,6),
(5,10),
(6,3),(6,2),(6,1),
(7,9),
(8,3),(8,2),(8,1),(8,4);
INSERT INTO Student_Skill (student_id, skill_id) VALUES
(1,1),(1,2),(1,3),(1,8),
(2,1),(2,2),(2,3),
(3,5),(3,7),
(4,2),(4,3),
(5,1),(5,8),
(6,1),(6,2),(6,4),(6,8),
(7,5),(7,7),
(8,1),(8,2),(8,4);
INSERT INTO GIU_Interest (academic_id, area_id) VALUES
(9,1),(9,3),(10,3),(10,4),(10,1),(11,5),(11,6),(12,7),(12,1),(13,6);
INSERT INTO PP_Interest (partner_prof_id, area_id) VALUES
(14,1),(14,7),(14,3),(15,5),(15,6),(16,2),(16,6),(16,1),(17,3),(17,4);
/* ---------------------- Cooperation agreements ------------------- */
SET IDENTITY_INSERT Cooperation_Agreement ON;
INSERT INTO Cooperation_Agreement (agreement_id, title, scope, start_date, end_date, status, partner_uni_id, coordinator_id) VALUES
(1, 'GIU - Ulm Student Exchange Agreement', 'Semester exchange and winter schools for bachelor and master students', DATEADD(DAY,-400,@t), DATEADD(DAY,20,@t),   'Active',  2, 12),
(2, 'GIU - Ulm Joint Research Agreement',   'Joint research in data management and process mining',                DATEADD(DAY,-300,@t), DATEADD(DAY,700,@t),  'Active',  2, 10),
(3, 'GIU - TU Berlin Memorandum of Understanding', 'General academic cooperation and summer schools',             DATEADD(DAY,-500,@t), DATEADD(DAY,45,@t),   'Active',  3, 9),
(4, 'GIU - Stuttgart Double Degree Agreement', 'Double degree in computer science',                               DATEADD(DAY,-200,@t), DATEADD(DAY,900,@t),  'Active',  4, 12),
(5, 'GIU - Stuttgart AI Research Agreement', 'Joint research in machine learning and NLP',                        DATEADD(DAY,-100,@t), DATEADD(DAY,1000,@t), 'Active',  4, 10),
(6, 'GIU - TU Berlin Exchange Agreement (previous cycle)', 'Electrical engineering exchange',                      DATEADD(DAY,-1500,@t), DATEADD(DAY,-30,@t), 'Expired', 3, 12);
SET IDENTITY_INSERT Cooperation_Agreement OFF;
INSERT INTO Mobility_Agreement (agreement_id, exchange_terms, double_degree_terms, seat_quota, tuition_arrangement) VALUES
(1, 'One-semester exchange with full credit recognition', NULL, 10, 'Tuition paid at home university only'),
(4, NULL, 'Two semesters at Stuttgart leading to both degrees', 5, 'Tuition waived at host university'),
(6, 'One-semester exchange for electrical engineering', NULL, 6, 'Tuition paid at home university only');
INSERT INTO Mob_Agr_Semester (agreement_id, semester) VALUES
(1,'Winter'),(1,'Summer'),(4,'Winter'),(6,'Summer');
INSERT INTO Mob_Agr_Program (agreement_id, program_id) VALUES
(1,1),(1,6),(4,1),(4,6),(6,4);
INSERT INTO Research_Agreement (agreement_id, ip_terms, funding_framework) VALUES
(2, 'Shared intellectual property between both universities', 'DAAD joint project funding'),
(5, 'IP owned jointly; publication rights for both parties', 'BMBF and DAAD research grants');
INSERT INTO Res_Agr_Area (agreement_id, area_id) VALUES
(2,1),(2,7),(5,3),(5,4);
INSERT INTO General_MoU (agreement_id, intent, collab_scope, renewal_terms) VALUES
(3, 'Strengthen academic cooperation between GIU and TU Berlin', 'Summer schools, visiting professors and joint events', 'Automatic renewal for three years unless terminated');
/* --------------------------- Opportunities ----------------------- */
SET IDENTITY_INSERT Opportunity ON;
INSERT INTO Opportunity (opp_id, title, description, type, status, app_open_date, app_close_date, capacity, location_mode, agreement_id, offered_by_rep_id) VALUES
(1,  'Query Optimization for Cloud-Native Databases', 'Bachelor thesis on cost-based query optimization in distributed databases', 'Thesis Topic', 'Open',   DATEADD(DAY,-15,@t),  DATEADD(DAY,5,@t),    2, 'Germany', 2,    NULL),
(2,  'Deep Learning for Arabic Text Classification',   'Bachelor thesis on transformer models for Arabic text',                     'Thesis Topic', 'Open',   DATEADD(DAY,-10,@t),  DATEADD(DAY,20,@t),   1, 'Hybrid',  5,    NULL),
(3,  'Predictive Maintenance with Industrial IoT',     'Industry thesis on failure prediction from sensor data',                    'Thesis Topic', 'Open',   DATEADD(DAY,-20,@t),  DATEADD(DAY,12,@t),   2, 'Egypt',   NULL, 18),
(4,  'Autonomous Robot Navigation using ROS',          'Bachelor thesis on path planning for mobile robots',                        'Thesis Topic', 'Open',   DATEADD(DAY,-5,@t),   DATEADD(DAY,30,@t),   1, 'Germany', 2,    NULL),
(5,  'Process Mining on ERP Event Logs',               'Bachelor thesis on discovering processes from ERP data',                    'Thesis Topic', 'Closed', DATEADD(DAY,-90,@t),  DATEADD(DAY,-30,@t),  1, 'Online',  2,    NULL),
(6,  'Ulm Winter School on Data Science',              'Two-week winter school on data science at Ulm University',                  'Short Program', 'Open',  DATEADD(DAY,-10,@t),  DATEADD(DAY,8,@t),    3, 'Germany', 1,    NULL),
(7,  'Berlin Summer School on Embedded Systems',       'Three-week summer school on embedded systems at TU Berlin',                 'Short Program', 'Open',  DATEADD(DAY,-3,@t),   DATEADD(DAY,40,@t),   2, 'Germany', 3,    NULL),
(8,  'GIU Industry 4.0 Workshop',                      'Three-day workshop at GIU with industry partners',                          'Short Program', 'Closed',DATEADD(DAY,-120,@t), DATEADD(DAY,-60,@t),  20,'Egypt',   NULL, 20),
(9,  'Ulm Exchange Semester',                          'One-semester exchange at Ulm University',                                   'Mobility Program', 'Open',   DATEADD(DAY,-30,@t),  DATEADD(DAY,15,@t),  4, 'Germany', 1, NULL),
(10, 'Stuttgart Double Degree in Computer Science',    'Two semesters at Stuttgart leading to a double degree',                     'Mobility Program', 'Open',   DATEADD(DAY,-25,@t),  DATEADD(DAY,3,@t),   2, 'Germany', 4, NULL),
(11, 'TU Berlin Exchange Semester (previous cycle)',   'One-semester exchange in electrical engineering at TU Berlin',              'Mobility Program', 'Closed', DATEADD(DAY,-700,@t), DATEADD(DAY,-640,@t),3, 'Germany', 6, NULL);
SET IDENTITY_INSERT Opportunity OFF;
INSERT INTO Opp_Field (opp_id, field_id) VALUES
(1,1),(2,2),(3,3),(3,1),(4,3),(5,5),(6,1),(6,2),(7,4),(8,3),(9,1),(10,1),(10,2),(11,4);
INSERT INTO Opp_Eligible_Program (opp_id, program_id) VALUES
(1,1),(1,6),(2,1),(2,6),(3,3),(3,4),(3,1),(4,3),(5,5),
(6,1),(6,2),(6,5),(6,6),(7,4),(7,3),(9,1),(9,6),(10,1),(11,4);
INSERT INTO Opp_Prereq_Course (opp_id, course_id) VALUES
(1,1),(2,2),(2,4),(3,8),(4,8),(9,2),(10,1),(10,2);
INSERT INTO Opp_Skill (opp_id, skill_id) VALUES
(1,1),(1,2),(2,2),(2,4),(3,7),(4,5),(4,7),(6,2),(7,5),(10,1),(10,2);
INSERT INTO Opp_Language_Req (opp_id, language_req) VALUES
(1,'English B2'),(2,'English C1'),(6,'English B2'),(7,'English B2'),
(9,'German A2'),(9,'English B2'),(10,'German B1');
INSERT INTO Opp_Relevant_Date (opp_id, relevant_date) VALUES
(6, DATEADD(DAY,30,@t)),(7, DATEADD(DAY,70,@t)),(9, DATEADD(DAY,60,@t)),(10, DATEADD(DAY,90,@t));
INSERT INTO Thesis_Topic (opp_id, expected_outcomes, funding_info, travel_info, accommodation_info, provider_id, supervisor_id, co_supervisor_id) VALUES
(1, 'Prototype optimizer and benchmark report', 'DAAD scholarship available', 'Flight covered by scholarship', 'Student dorm in Ulm', 9, 9, 14),
(2, 'Trained model and evaluation on Arabic datasets', NULL, 'One research visit to Stuttgart', NULL, 10, 10, 17),
(3, 'Failure prediction model deployed on a test line', 'Monthly stipend from Siemens', NULL, NULL, 18, 12, NULL),
(4, 'Working navigation stack on a mobile robot', 'Partial travel grant', 'Flight to Ulm', 'University guest house', 11, 11, NULL),
(5, 'Process models and conformance report', NULL, NULL, NULL, 14, 12, 14);
INSERT INTO Thesis_Area (opp_id, area_id) VALUES
(1,1),(2,3),(2,4),(3,3),(3,6),(4,5),(4,6),(5,7);
INSERT INTO Short_Program (opp_id, duration, location, hosting_arrangements, host_uni_id) VALUES
(6, '2 weeks', 'Ulm, Germany',   'Accommodation in the university guest house', 2),
(7, '3 weeks', 'Berlin, Germany','Shared student apartments arranged by TU Berlin', 3),
(8, '3 days',  'GIU Campus',     'No accommodation needed', 1);
INSERT INTO Mobility_Program (opp_id, mobility_type, duration, sending_uni_id, host_uni_id) VALUES
(9,  'Exchange',      '1 semester',  1, 2),
(10, 'Double Degree', '2 semesters', 1, 4),
(11, 'Exchange',      '1 semester',  1, 3);
/* --------------------------- Applications ------------------------ */
SET IDENTITY_INSERT Application ON;
INSERT INTO Application (app_id, app_date, status, decision_date, info, student_id, opp_id) VALUES
(1,  DATEADD(DAY,-10,@t),  'Accepted', DATEADD(DAY,-5,@t),   'Interested in query processing', 1, 1),
(2,  DATEADD(DAY,-9,@t),   'Pending',  NULL,                 'Strong database background',     2, 1),
(3,  DATEADD(DAY,-8,@t),   'Pending',  NULL,                 'Completed Machine Learning',     8, 2),
(4,  DATEADD(DAY,-7,@t),   'Rejected', DATEADD(DAY,-2,@t),   'Master student applying',        6, 2),
(5,  DATEADD(DAY,-12,@t),  'Accepted', DATEADD(DAY,-6,@t),   'Experience with sensors',        3, 3),
(6,  DATEADD(DAY,-8,@t),   'Accepted', DATEADD(DAY,-4,@t),   'Winter school application',      1, 6),
(7,  DATEADD(DAY,-7,@t),   'Pending',  NULL,                 'Winter school application',      8, 6),
(8,  DATEADD(DAY,-6,@t),   'Accepted', DATEADD(DAY,-3,@t),   'Winter school application',      4, 6),
(9,  DATEADD(DAY,-25,@t),  'Accepted', DATEADD(DAY,-15,@t),  'Exchange semester application',  2, 9),
(10, DATEADD(DAY,-20,@t),  'Accepted', DATEADD(DAY,-12,@t),  'Exchange semester application',  8, 9),
(11, DATEADD(DAY,-20,@t),  'Pending',  NULL,                 'Double degree application',      6, 10),
(12, DATEADD(DAY,-680,@t), 'Accepted', DATEADD(DAY,-660,@t), 'Exchange application',           7, 11),
(13, DATEADD(DAY,-80,@t),  'Accepted', DATEADD(DAY,-40,@t),  'Process mining thesis',          5, 5),
(14, DATEADD(DAY,-100,@t), 'Accepted', DATEADD(DAY,-70,@t),  'Workshop registration',          5, 8),
(15, DATEADD(DAY,-2,@t),   'Pending',  NULL,                 'Summer school application',      7, 7),
(16, DATEADD(DAY,-110,@t), 'Rejected', DATEADD(DAY,-75,@t),  'Workshop registration',          3, 8),
(17, DATEADD(DAY,-690,@t), 'Accepted', DATEADD(DAY,-655,@t), 'Exchange application',           4, 11);
SET IDENTITY_INSERT Application OFF;
INSERT INTO Application_Document (app_id, doc_type, file_ref, upload_date) VALUES
(1, 'CV',                   'docs/app1_cv.pdf',          DATEADD(DAY,-10,@t)),
(1, 'Transcript',           'docs/app1_transcript.pdf',  DATEADD(DAY,-10,@t)),
(2, 'CV',                   'docs/app2_cv.pdf',          DATEADD(DAY,-9,@t)),
(3, 'CV',                   'docs/app3_cv.pdf',          DATEADD(DAY,-8,@t)),
(3, 'Motivation Letter',    'docs/app3_motivation.pdf',  DATEADD(DAY,-8,@t)),
(6, 'CV',                   'docs/app6_cv.pdf',          DATEADD(DAY,-8,@t)),
(7, 'CV',                   'docs/app7_cv.pdf',          DATEADD(DAY,-7,@t)),
(9, 'Transcript',           'docs/app9_transcript.pdf',  DATEADD(DAY,-25,@t)),
(9, 'Language Certificate', 'docs/app9_german_a2.pdf',   DATEADD(DAY,-25,@t)),
(10,'CV',                   'docs/app10_cv.pdf',         DATEADD(DAY,-20,@t)),
(11,'CV',                   'docs/app11_cv.pdf',         DATEADD(DAY,-20,@t)),
(11,'Motivation Letter',    'docs/app11_motivation.pdf', DATEADD(DAY,-20,@t));
/* ---------------------------- Interviews ------------------------- */
SET IDENTITY_INSERT Interview ON;
INSERT INTO Interview (interview_id, [date], [time], location_mode, outcome, notes, app_id) VALUES
(1, DATEADD(DAY,-7,@t),  '10:00', 'Online',  'Passed',    'Very good knowledge of SQL and indexing', 1),
(2, DATEADD(DAY,2,@t),   '11:30', 'Online',  'Scheduled', NULL, 2),
(3, DATEADD(DAY,-17,@t), '09:00', 'On-site', 'Passed',    'Motivated, good German basics', 9),
(4, DATEADD(DAY,3,@t),   '13:00', 'Online',  'Scheduled', NULL, 11);
SET IDENTITY_INSERT Interview OFF;
INSERT INTO Conducts_Interview (interviewer_id, interview_id) VALUES
(1,1),(3,1),(1,2),(2,3),(2,4);
/* --------------------- Participation and mobility ---------------- */
SET IDENTITY_INSERT Participation ON;
INSERT INTO Participation (part_id, status, start_date, end_date, app_id) VALUES
(1, 'Planned',   DATEADD(DAY,30,@t),   DATEADD(DAY,44,@t),   6),
(2, 'Planned',   DATEADD(DAY,60,@t),   DATEADD(DAY,200,@t),  9),
(3, 'Completed', DATEADD(DAY,-600,@t), DATEADD(DAY,-450,@t), 12),
(4, 'Completed', DATEADD(DAY,-65,@t),  DATEADD(DAY,-63,@t),  14),
(5, 'Completed', DATEADD(DAY,-590,@t), DATEADD(DAY,-440,@t), 17);
SET IDENTITY_INSERT Participation OFF;
INSERT INTO Mobility (part_id, pre_travel_status, during_status, post_status, final_outcome, host_uni_id) VALUES
(2, 'Visa Approved', 'Not Started', 'Not Started', NULL, 2),
(3, 'Completed', 'Completed', 'Credits Recognized', 'Successfully completed the exchange semester', 3),
(5, 'Completed', 'Completed', 'Credits Recognized', 'Successfully completed the exchange semester', 3);
INSERT INTO Program_Participation (part_id, payment_status, visa_status, travel_status) VALUES
(1, 'Paid',   'Approved',     'Booked'),
(4, 'Waived', 'Not Required', 'Not Booked');
INSERT INTO Course_Equivalency (part_id, host_course_title, host_credits, transferred_credits, approval_status, giu_course_id) VALUES
(2, 'Machine Learning Foundations', 6.0, 6.0, 'Pending',  4),
(3, 'Embedded Systems Lab',         6.0, 6.0, 'Approved', 9),
(3, 'Control Engineering',          5.0, 5.0, 'Approved', 8),
(3, 'Intercultural Communication',  3.0, 0.0, 'Rejected', 12),
(5, 'Power Electronics',            6.0, 6.0, 'Approved', 9);
/* -------------------------- Professor visits --------------------- */
SET IDENTITY_INSERT Professor_Visit ON;
INSERT INTO Professor_Visit (visit_id, start_date, end_date, purpose, travel_arr, accommodation_arr, status, follow_up_report, partner_prof_id, host_faculty_id, coordinator_id, agreement_id) VALUES
(1, DATEADD(DAY,10,@t),  DATEADD(DAY,14,@t),  'Guest lectures on database systems and thesis co-supervision', 'Flight booked by GIU', 'Hotel near campus', 'Scheduled', NULL, 14, 1, 9, 2),
(2, DATEADD(DAY,-60,@t), DATEADD(DAY,-55,@t), 'Workshop on embedded systems', 'Flight booked by TU Berlin', 'GIU guest house', 'Completed', 'Visit completed; strong interest from students in embedded systems.', 16, 2, 13, 3),
(3, DATEADD(DAY,25,@t),  DATEADD(DAY,30,@t),  'Joint research planning on NLP', NULL, NULL, 'Requested', NULL, 17, 1, 10, 5),
(4, DATEADD(DAY,40,@t),  DATEADD(DAY,42,@t),  'Robotics lab collaboration', 'Flight booked by GIU', 'Hotel near campus', 'Scheduled', NULL, 15, 2, 11, 2),
(5, DATEADD(DAY,-3,@t),  DATEADD(DAY,-1,@t),  'Short research stay on process mining', 'Flight booked by Ulm University', 'GIU guest house', 'Ongoing', NULL, 14, 1, 9, 2);
SET IDENTITY_INSERT Professor_Visit OFF;
INSERT INTO Visit_Outcome (visit_id, outcome) VALUES
(2, 'Joint workshop held with 40 students'),
(2, 'Agreed on two co-supervised theses');
INSERT INTO Agenda_Item (visit_id, seq_no, activity_type, title, date_time, location, audience) VALUES
(1, 1, 'Lecture',  'Modern Query Processing',        DATEADD(HOUR,10,CAST(DATEADD(DAY,10,@t) AS DATETIME)), 'Hall A1',     'Bachelor students'),
(1, 2, 'Meeting',  'Thesis co-supervision meeting',  DATEADD(HOUR,12,CAST(DATEADD(DAY,11,@t) AS DATETIME)), 'Room C3.201', 'Thesis supervisors'),
(2, 1, 'Workshop', 'Embedded Systems Hands-on',      DATEADD(HOUR,9, CAST(DATEADD(DAY,-59,@t) AS DATETIME)), 'Lab B2',     'Engineering students'),
(4, 1, 'Lecture',  'Introduction to Mobile Robotics',DATEADD(HOUR,11,CAST(DATEADD(DAY,40,@t) AS DATETIME)), 'Hall B1',     'Mechatronics students');
/* ------------------------- Research projects --------------------- */
SET IDENTITY_INSERT Research_Project ON;
INSERT INTO Research_Project (project_id, title, description, status, start_date, end_date, res_agreement_id) VALUES
(1, 'Scalable Data Management for Smart Cities', 'Storage and query processing for city sensor data', 'Active',   DATEADD(DAY,-200,@t), DATEADD(DAY,500,@t), 2),
(2, 'Arabic NLP with Large Language Models',     'Adapting language models to Arabic dialects',     'Active',   DATEADD(DAY,-80,@t),  DATEADD(DAY,600,@t), 5),
(3, 'Low-Power Embedded Sensing',                'Energy-efficient sensor nodes',                   'Proposed', DATEADD(DAY,30,@t),   DATEADD(DAY,400,@t), NULL);
SET IDENTITY_INSERT Research_Project OFF;
INSERT INTO Project_Deadline (project_id, deadline) VALUES
(1, DATEADD(DAY,15,@t)),(1, DATEADD(DAY,120,@t)),(2, DATEADD(DAY,40,@t)),(3, DATEADD(DAY,25,@t));
INSERT INTO Project_Area (project_id, area_id) VALUES
(1,1),(1,7),(2,3),(2,4),(3,6);
INSERT INTO GIU_Participates (academic_id, project_id, role) VALUES
(9,1,'Principal Investigator'),(12,1,'Researcher'),(10,2,'Principal Investigator'),
(13,3,'Principal Investigator'),(11,3,'Researcher');
INSERT INTO PP_Participates (partner_prof_id, project_id, role) VALUES
(14,1,'Co-Principal Investigator'),(17,2,'Co-Principal Investigator'),(16,3,'Researcher');
SET IDENTITY_INSERT Research_Output ON;
INSERT INTO Research_Output (output_id, type, title, [date], reference, status, project_id) VALUES
(1, 'Deliverable', 'D1.1 Requirements Report',               DATEADD(DAY,-120,@t), 'D1.1',                     'Delivered', 1),
(2, 'Publication', 'Adaptive Indexing for IoT Data Streams', DATEADD(DAY,-60,@t),  'DOI:10.1000/giu.2026.001', 'Published', 1),
(3, 'Dataset',     'Arabic News Corpus v1',                  DATEADD(DAY,-20,@t),  'DATASET-ANC-01',           'Published', 2);
SET IDENTITY_INSERT Research_Output OFF;
/* ------------------------------ Funding -------------------------- */
SET IDENTITY_INSERT Funding_Opportunity ON;
INSERT INTO Funding_Opportunity (fund_id, name, agency, type, amount, deadline, eligibility_conditions, status) VALUES
(1, 'DAAD Joint Research Grant',      'DAAD',               'Research Grant', 50000.00,  DATEADD(DAY,60,@t),  'Joint GIU and German partner projects', 'Open'),
(2, 'Erasmus+ Mobility Fund',         'European Commission','Mobility Fund',  15000.00,  DATEADD(DAY,30,@t),  'Students on an approved exchange',      'Open'),
(3, 'GIU Excellence Scholarship',     'GIU',                'Scholarship',    5000.00,   DATEADD(DAY,20,@t),  'GPA of 1.7 or better',                  'Open'),
(4, 'BMBF Research Call',             'BMBF',               'Research Grant', 100000.00, DATEADD(DAY,-30,@t), 'German-Egyptian research consortia',    'Closed'),
(5, 'DAAD Short-Term Scholarship',    'DAAD',               'Scholarship',    2000.00,   DATEADD(DAY,50,@t),  'Short programs and mobilities in Germany','Open');
SET IDENTITY_INSERT Funding_Opportunity OFF;
INSERT INTO Project_Targets_Fund (project_id, fund_id) VALUES (1,1),(2,4);
INSERT INTO Fund_Supports_Mobility (fund_id, part_id) VALUES (2,3),(5,5);
/* --------------------------- Notifications ----------------------- */
SET IDENTITY_INSERT Notification ON;
INSERT INTO Notification (notif_id, message, [timestamp], category, urgency, read_status, recipient_id) VALUES
(1, 'Your application to "Query Optimization for Cloud-Native Databases" was accepted.', DATEADD(DAY,-5,GETDATE()), 'Status Change', 'High',   1, 1),
(2, 'Reminder: the Ulm Winter School closes in a few days.',                              DATEADD(DAY,-1,GETDATE()), 'Deadline',      'Normal', 0, 1),
(3, 'Your interview for the thesis topic is scheduled.',                                   DATEADD(DAY,-2,GETDATE()), 'Status Change', 'Normal', 0, 2),
(4, 'The agenda of your visit to GIU is available.',                                       DATEADD(DAY,-1,GETDATE()), 'Visit Agenda',  'Normal', 0, 14),
(5, 'A new application was submitted to your thesis topic.',                               DATEADD(DAY,-9,GETDATE()), 'Approval',       'Low',    1, 9),
(6, 'New double degree offer in Stuttgart is open for applications.',                      DATEADD(DAY,-3,GETDATE()), 'Offer',         'Normal', 0, 8);
SET IDENTITY_INSERT Notification OFF;
PRINT 'Sample data inserted successfully into all tables.';
GO