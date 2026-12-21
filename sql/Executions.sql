/* =====================================================================
   GIU Germany Connect - Milestone 2 - Executions.sql
   One example execution of every stored procedure (EXEC) and function
   (SELECT), using the data from Insertions.sql.
   Run after Tables.sql, Insertions.sql and Procedures.sql, from top to
   bottom (each section is one batch; later sections rely on earlier ones).
   Messages printed by procedures appear in the Messages tab.
   ===================================================================== */
USE GIUGermanyConnect;
GO
/* =====================================================================
   1. SYSTEM ADMIN
   ===================================================================== */
DECLARE @today DATE = CAST(GETDATE() AS DATE);-- 1.1 ViewPersonInfo (one person of each role)
SELECT * FROM dbo.ViewPersonInfo(1);
SELECT * FROM dbo.ViewPersonInfo(9);
SELECT * FROM dbo.ViewPersonInfo(14);
SELECT * FROM dbo.ViewPersonInfo(18);-- 1.2 AddStudent
EXEC dbo.AddStudent @full_name = 'Yara Hesham', @email = 'yara.hesham@student.giu-uni.de', @phone = '01001000022',
     @student_no = '13-1022', @current_semester = 3, @gpa = 1.80, @language_level = 'B1',
     @cv = 'cv/yara_hesham.pdf', @program_id = 1;-- 1.3 AddGIUAcademic
EXEC dbo.AddGIUAcademic @full_name = 'Dr. Ali Mansour', @email = 'ali.mansour@giu-uni.de', @phone = '01002000023',
     @academic_rank = 'Assistant Professor', @dept_id = 2;-- 1.4 AddPartnerProfessor
EXEC dbo.AddPartnerProfessor @full_name = 'Julia Hoffmann', @email = 'julia.hoffmann@tum.example', @phone = '+4989000024',
     @title = 'Prof. Dr.', @pdept_id = 5;-- 1.5 AddCompanyRep
EXEC dbo.AddCompanyRep @full_name = 'Mahmoud Saad', @email = 'mahmoud.saad@vodafone.example', @phone = '+20220000025',
     @company_name = 'Vodafone Egypt', @sector = 'Telecommunications', @position = 'HR Business Partner',
     @location = 'Smart Village';-- 1.6 UpdatePersonContact
EXEC dbo.UpdatePersonContact @person_id = 3, @email = 'youssef.k@student.giu-uni.de', @phone = '01009999993';
-- 1.7 UpdateAccountStatus (activate the inactive student 21)
EXEC dbo.UpdateAccountStatus @person_id = 21, @account_status = 'Active';-- 1.8 RegisterTopicProvider (partner professor Lena Fischer)
EXEC dbo.RegisterTopicProvider @person_id = 17;-- 1.9 RegisterInterviewer
EXEC dbo.RegisterInterviewer @person_id = 10, @role = 'Thesis Supervisor';-- 1.10 AddFaculty
EXEC dbo.AddFaculty @name = 'Pharmacy and Biotechnology', @description = 'Faculty of pharmaceutical sciences and biotechnology';-- 1.11 AddDepartment (faculty 4 - Applied Arts and Design)
EXEC dbo.AddDepartment @name = 'Product Design', @description = 'Industrial and product design', @faculty_id = 4;-- 1.12 AddProgram (department 5 - Business Informatics)
EXEC dbo.AddProgram @name = 'M.Sc. Business Informatics', @degree_level = 'Master', @total_credit_hours = 120,
     @description = 'Master program in business informatics', @dept_id = 5;-- 1.13 ClassifyProgram (Electrical Engineering program under the Mechatronics field)
EXEC dbo.ClassifyProgram @program_id = 4, @field_id = 3;-- 1.14 AddCourse
EXEC dbo.AddCourse @code = 'CSEN1101', @title = 'Cloud Computing', @credit_hours = 6, @level = 8, @program_id = 6;-- 1.15 AddPrerequisite (Computer Graphics requires Introduction to Programming)
EXEC dbo.AddPrerequisite @course_id = 6, @prereq_course_id = 3;-- 1.16 AddField
EXEC dbo.AddField @name = 'Biotechnology', @description = 'Biological systems and pharmaceutical technology';-- 1.17 AddResearchArea
EXEC dbo.AddResearchArea @name = 'Computer Vision', @description = 'Image and video understanding', @field_id = 2;-- 1.18 AddSkill
EXEC dbo.AddSkill @name = 'Docker', @category = 'Technical', @description = 'Containerisation of applications';-- 1.19 AddPartnerUniversity
EXEC dbo.AddPartnerUniversity @name = 'Karlsruhe Institute of Technology', @country = 'Germany', @city = 'Karlsruhe',
     @description = 'Prospective partner for engineering exchanges', @partnership_status = 'Prospective',
     @contact_info = 'international@kit.example';-- 1.20 AddPartnerDepartment (Technical University of Munich)
EXEC dbo.AddPartnerDepartment @name = 'Department of Electrical and Computer Engineering',
     @description = 'ECE at TUM', @partner_uni_id = 5;-- 1.21 AddPartnerProgram (Ulm Institute of Databases, classified under Computer Science)
EXEC dbo.AddPartnerProgram @name = 'B.Sc. Software Engineering', @degree_level = 'Bachelor',
     @description = 'Bachelor in software engineering at Ulm', @pdept_id = 1, @field_id = 1;-- 1.22 GetUserStatsByRole
SELECT * FROM dbo.GetUserStatsByRole();-- 1.23 SendNotification
EXEC dbo.SendNotification @recipient_id = 2, @message = 'Please upload your language certificate for the Ulm exchange.',
     @category = 'General', @urgency = 'Normal';
GO
/* =====================================================================
   2. COOPERATION COORDINATOR (GIU ACADEMIC)
   ===================================================================== */
DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @end3y DATE = DATEADD(YEAR, 3, @today);
DECLARE @end5y DATE = DATEADD(YEAR, 5, @today);
DECLARE @v_start DATE = DATEADD(DAY, 30, @today);
DECLARE @v_end   DATE = DATEADD(DAY, 33, @today);
DECLARE @item_time DATETIME = DATEADD(HOUR, 10, CAST(DATEADD(DAY, 12, @today) AS DATETIME));
DECLARE @period_end DATE = DATEADD(DAY, 60, @today);-- 2.1 CreateMobilityAgreement (with TU Munich)
EXEC dbo.CreateMobilityAgreement @title = 'GIU - TUM Student Exchange Agreement', @scope = 'Semester exchange in informatics',
     @start_date = @today, @end_date = @end3y, @partner_uni_id = 5, @coordinator_id = 12,
     @exchange_terms = 'One-semester exchange with full credit recognition', @double_degree_terms = NULL,
     @seat_quota = 4, @tuition_arrangement = 'Tuition paid at home university only';-- 2.2 CreateResearchAgreement (with TU Berlin)
EXEC dbo.CreateResearchAgreement @title = 'GIU - TU Berlin Embedded Systems Research Agreement',
     @scope = 'Joint research on low-power embedded systems', @start_date = @today, @end_date = @end3y,
     @partner_uni_id = 3, @coordinator_id = 13, @ip_terms = 'Joint ownership of results',
     @funding_framework = 'DAAD joint project funding';-- 2.3 CreateGeneralMoU (with TU Munich)
EXEC dbo.CreateGeneralMoU @title = 'GIU - TUM Memorandum of Understanding', @scope = 'General academic cooperation',
     @start_date = @today, @end_date = @end5y, @partner_uni_id = 5, @coordinator_id = 9,
     @intent = 'Build a long-term partnership in informatics', @collab_scope = 'Visits, summer schools and joint supervision',
     @renewal_terms = 'Renewable every five years by mutual agreement';-- 2.4 AddAgreementProgram (Digital Media Engineering under the Ulm exchange agreement)
EXEC dbo.AddAgreementProgram @agreement_id = 1, @program_id = 2;-- 2.5 AddAgreementSemester
EXEC dbo.AddAgreementSemester @agreement_id = 4, @semester = 'Summer';-- 2.6 AddAgreementResearchArea (Cybersecurity under the Ulm research agreement)
EXEC dbo.AddAgreementResearchArea @agreement_id = 2, @area_id = 2;-- 2.7 UpdateAgreementStatus (expired agreement 6 is terminated)
EXEC dbo.UpdateAgreementStatus @agreement_id = 6, @status = 'Terminated';-- 2.8 GetExpiringAgreements (next 60 days)
SELECT * FROM dbo.GetExpiringAgreements(60) ORDER BY days_remaining;-- 2.9 ViewPartnerHistory (Ulm University)
SELECT * FROM dbo.ViewPartnerHistory(2) ORDER BY agreement_id, start_date;-- 2.10 GetAgreementSeatUsage (Ulm exchange agreement)
SELECT dbo.GetAgreementSeatUsage(1) AS seat_usage_percentage;-- 2.11 ScheduleProfessorVisit (Jonas Becker, TU Berlin)
EXEC dbo.ScheduleProfessorVisit @partner_prof_id = 16, @host_faculty_id = 2, @coordinator_id = 13, @agreement_id = 3,
     @start_date = @v_start, @end_date = @v_end, @purpose = 'Guest lectures on embedded systems',
     @travel_arr = 'Flight booked by GIU', @accommodation_arr = 'GIU guest house';-- 2.12 AddAgendaItem (visit 1)
EXEC dbo.AddAgendaItem @visit_id = 1, @activity_type = 'Workshop', @title = 'Hands-on Query Tuning',
     @date_time = @item_time, @location = 'Lab C1', @audience = 'Master students';-- 2.13 NotifyVisitAgenda
EXEC dbo.NotifyVisitAgenda @visit_id = 1;-- 2.14 UpdateVisitStatus (requested visit 3 is scheduled)
EXEC dbo.UpdateVisitStatus @visit_id = 3, @status = 'Scheduled';-- 2.15 CompleteProfessorVisit (ongoing visit 5)
EXEC dbo.CompleteProfessorVisit @visit_id = 5,
     @follow_up_report = 'Two joint thesis topics defined and a shared dataset agreed for process mining research.';-- 2.16 AddVisitOutcome
EXEC dbo.AddVisitOutcome @visit_id = 5, @outcome = 'Joint paper draft started';-- 2.17 ViewVisitsInPeriod (today to 60 days ahead)
SELECT * FROM dbo.ViewVisitsInPeriod(@today, @period_end) ORDER BY start_date;-- 2.18 GetFacultyDashboard (Informatics and Computer Science)
SELECT * FROM dbo.GetFacultyDashboard(1);-- 2.19 GetPartnerDashboard
SELECT * FROM dbo.GetPartnerDashboard();-- 2.20 GetTopPartners
SELECT * FROM dbo.GetTopPartners(3) ORDER BY partner_rank;
-- 2.21 RankPartnersByActivity
SELECT * FROM dbo.RankPartnersByActivity() ORDER BY activity_rank;-- 2.22 GetMobilityTrend
SELECT * FROM dbo.GetMobilityTrend() ORDER BY [year];
GO
/* =====================================================================
   3. PROGRAM COORDINATOR (GIU ACADEMIC)
   ===================================================================== */
DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @close30 DATE = DATEADD(DAY, 30, @today);
DECLARE @open_y DATE = DATEADD(DAY, -1, @today);
DECLARE @close25 DATE = DATEADD(DAY, 25, @today);
DECLARE @rel_date DATE = DATEADD(DAY, 45, @today);
DECLARE @int_date DATE = DATEADD(DAY, 4, @today);
DECLARE @int_time TIME = '10:30';
DECLARE @new_interview INT;
DECLARE @p_start1 DATE = DATEADD(DAY, 30, @today), @p_end1 DATE = DATEADD(DAY, 44, @today);
DECLARE @p_start2 DATE = DATEADD(DAY, 60, @today), @p_end2 DATE = DATEADD(DAY, 200, @today);
DECLARE @new_part INT;-- 3.1 CreateShortProgram (hosted by the University of Stuttgart)
EXEC dbo.CreateShortProgram @title = 'Stuttgart AI Summer School', @description = 'Two-week summer school on applied AI',
     @app_open_date = @today, @app_close_date = @close30, @capacity = 10, @location_mode = 'Germany',
     @agreement_id = 4, @duration = '2 weeks', @location = 'Stuttgart, Germany',
     @hosting_arrangements = 'Accommodation in the university guest house', @host_uni_id = 4;-- 3.2 CreateMobilityProgram (GIU to Ulm)
EXEC dbo.CreateMobilityProgram @title = 'Ulm Master Exchange Semester', @description = 'One-semester exchange for master students',
     @app_open_date = @open_y, @app_close_date = @close25, @capacity = 2, @location_mode = 'Germany',
     @agreement_id = 1, @mobility_type = 'Exchange', @duration = '1 semester', @sending_uni_id = 1, @host_uni_id = 2;-- 3.3 AddOpportunityField
EXEC dbo.AddOpportunityField @opp_id = 7, @field_id = 3;-- 3.4 AddEligibleProgram
EXEC dbo.AddEligibleProgram @opp_id = 7, @program_id = 1;-- 3.5 AddOpportunityPrerequisite
EXEC dbo.AddOpportunityPrerequisite @opp_id = 6, @course_id = 3;-- 3.6 AddRequiredSkill
EXEC dbo.AddRequiredSkill @opp_id = 9, @skill_id = 1;-- 3.7 AddLanguageRequirement
EXEC dbo.AddLanguageRequirement @opp_id = 3, @language_req = 'English B2';-- 3.8 AddRelevantDate
EXEC dbo.AddRelevantDate @opp_id = 9, @relevant_date = @rel_date;-- 3.9 UpdateOpportunityStatus
EXEC dbo.UpdateOpportunityStatus @opp_id = 4, @status = 'Closed';-- 3.10 ViewOpportunityApplications (Ulm Winter School)
SELECT * FROM dbo.ViewOpportunityApplications(6);-- 3.11 ScheduleInterview (pending application 7)
EXEC dbo.ScheduleInterview @app_id = 7, @date = @int_date, @time = @int_time, @location_mode = 'Online';-- 3.12 AssignInterviewer (to the interview just scheduled)
SELECT @new_interview = MAX(interview_id) FROM Interview WHERE app_id = 7;
EXEC dbo.AssignInterviewer @interview_id = @new_interview, @interviewer_id = 2;-- 3.13 DecideApplication (accept two pending applications; the student is notified)
EXEC dbo.DecideApplication @app_id = 7, @status = 'Accepted';
EXEC dbo.DecideApplication @app_id = 2, @status = 'Accepted';-- 3.14 GetRemainingCapacity
SELECT dbo.GetRemainingCapacity(6) AS remaining_seats_winter_school,
       dbo.GetRemainingCapacity(9) AS remaining_seats_ulm_exchange;-- 3.15 CreateParticipation (a program participation and a mobility)
EXEC dbo.CreateParticipation @app_id = 8,  @start_date = @p_start1, @end_date = @p_end1;
EXEC dbo.CreateParticipation @app_id = 10, @start_date = @p_start2, @end_date = @p_end2;-- 3.16 UpdateMobilityStatus
EXEC dbo.UpdateMobilityStatus @part_id = 2, @pre_travel_status = 'Flight Booked', @during_status = NULL,
     @post_status = NULL, @final_outcome = NULL;-- 3.17 UpdateProgramParticipation (the participation created for application 8)
SELECT @new_part = part_id FROM Participation WHERE app_id = 8;
EXEC dbo.UpdateProgramParticipation @part_id = @new_part, @payment_status = 'Paid', @visa_status = 'Applied',
     @travel_status = 'Booked';-- 3.18 RecordCourseEquivalency
EXEC dbo.RecordCourseEquivalency @part_id = 2, @host_course_title = 'Distributed Systems', @host_credits = 6.0,
     @transferred_credits = 6.0, @giu_course_id = 5;-- 3.19 DecideCourseEquivalency
EXEC dbo.DecideCourseEquivalency @part_id = 2, @host_course_title = 'Machine Learning Foundations',
     @approval_status = 'Approved';
-- 3.20 GetTransferredCredits
SELECT dbo.GetTransferredCredits(3) AS approved_credits_mobility_3,
       dbo.GetTransferredCredits(2) AS approved_credits_mobility_2;-- 3.21 LinkFundingToMobility
EXEC dbo.LinkFundingToMobility @fund_id = 2, @part_id = 2;-- 3.22 GetOpportunityFillRates
SELECT * FROM dbo.GetOpportunityFillRates() ORDER BY fill_percentage DESC;-- 3.23 GetApplicationStatsByType
SELECT * FROM dbo.GetApplicationStatsByType();-- 3.24 NotifyUpcomingDeadlines (opportunities closing in the next 14 days)
EXEC dbo.NotifyUpcomingDeadlines @days_ahead = 14;
GO
/* =====================================================================
   4. GIU ACADEMIC
   ===================================================================== */
DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @proj_end DATE = DATEADD(DAY, 365, @today);
DECLARE @deadline DATE = DATEADD(DAY, 10, @today);-- 4.1 DeclareResearchInterest
EXEC dbo.DeclareResearchInterest @academic_id = 9, @area_id = 7;-- 4.2 RemoveResearchInterest
EXEC dbo.RemoveResearchInterest @academic_id = 10, @area_id = 1;-- 4.3 ViewSupervisedTopics
SELECT * FROM dbo.ViewSupervisedTopics(9);-- 4.4 FindPartnerCollaborators
SELECT * FROM dbo.FindPartnerCollaborators(9) ORDER BY shared_research_areas DESC;-- 4.5 FindCoSupervisors (thesis topic 4 has no co-supervisor yet)
SELECT * FROM dbo.FindCoSupervisors(4) ORDER BY candidate_rank;-- 4.6 ViewTopicApplicants
SELECT * FROM dbo.ViewTopicApplicants(1);-- 4.7 CheckEligibility (eligible case and not-eligible case)
SELECT dbo.CheckEligibility(1, 1)  AS student1_opp1_eligible,
       dbo.CheckEligibility(4, 10) AS student4_opp10_eligible;-- 4.8 EvaluateInterview
EXEC dbo.EvaluateInterview @interview_id = 2, @outcome = 'Passed', @notes = 'Good understanding of indexing and query plans';-- 4.9 CreateResearchProject (academic 10 becomes principal investigator)
EXEC dbo.CreateResearchProject @title = 'Federated Learning for Healthcare Data',
     @description = 'Privacy-preserving machine learning across hospitals', @start_date = @today,
     @end_date = @proj_end, @res_agreement_id = 5, @academic_id = 10;-- 4.10 AddProjectArea
EXEC dbo.AddProjectArea @project_id = 3, @area_id = 2;-- 4.11 AddGIUParticipant
EXEC dbo.AddGIUParticipant @academic_id = 12, @project_id = 2, @role = 'Researcher';-- 4.12 AddProjectDeadline
EXEC dbo.AddProjectDeadline @project_id = 2, @deadline = @deadline;-- 4.13 RecordResearchOutput
EXEC dbo.RecordResearchOutput @project_id = 2, @type = 'Publication', @title = 'Dialect-Aware Arabic Text Classification',
     @date = @today, @reference = 'DOI:10.1000/giu.2026.002', @status = 'Submitted';-- 4.14 LinkProjectToFunding
EXEC dbo.LinkProjectToFunding @project_id = 2, @fund_id = 1;-- 4.15 ViewProjectOutputs (ordered by date)
SELECT * FROM dbo.ViewProjectOutputs(1) ORDER BY [date];-- 4.16 GetMyProjectDeadlines (next 30 days)
SELECT * FROM dbo.GetMyProjectDeadlines(9, 30) ORDER BY deadline;-- 4.17 ViewMyCoordinatedVisits
SELECT * FROM dbo.ViewMyCoordinatedVisits(9) ORDER BY start_date;
GO
/* =====================================================================
   5. PARTNER PROFESSOR
   ===================================================================== */
DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @rv_start DATE = DATEADD(DAY, 60, @today);
DECLARE @rv_end   DATE = DATEADD(DAY, 64, @today);-- 5.1 DeclarePartnerInterest
EXEC dbo.DeclarePartnerInterest @partner_prof_id = 15, @area_id = 3;-- 5.2 FindGIUCollaborators
SELECT * FROM dbo.FindGIUCollaborators(14) ORDER BY shared_research_areas DESC;-- 5.3 AcceptCoSupervision
EXEC dbo.AcceptCoSupervision @opp_id = 4, @co_supervisor_id = 15;-- 5.4 ViewCoSupervisedTopics
SELECT * FROM dbo.ViewCoSupervisedTopics(14);-- 5.5 RequestVisit (coordinator taken from agreement 5)
EXEC dbo.RequestVisit @partner_prof_id = 17, @agreement_id = 5, @host_faculty_id = 1,
     @start_date = @rv_start, @end_date = @rv_end, @purpose = 'Supervision meetings for joint theses';-- 5.6 ViewVisitAgenda (ordered by sequence number)
SELECT * FROM dbo.ViewVisitAgenda(1) ORDER BY seq_no;-- 5.7 JoinResearchProject
EXEC dbo.JoinResearchProject @partner_prof_id = 15, @project_id = 3, @role = 'Researcher';-- 5.8 ViewMyResearchProjects
SELECT * FROM dbo.ViewMyResearchProjects(14);-- 5.9 ViewMyUniversityPrograms
SELECT * FROM dbo.ViewMyUniversityPrograms(14);
GO
/* =====================================================================
   6. COMPANY REPRESENTATIVE
   ===================================================================== */-- 6.1 UpdateCompanyProfile (NULL keeps the current value)
EXEC dbo.UpdateCompanyProfile @person_id = 19, @company_name = NULL, @sector = 'Automotive Software',
     @position = 'Head of University Relations', @location = NULL;-- 6.2 OfferPlacement
EXEC dbo.OfferPlacement @opp_id = 7, @offered_by_rep_id = 20;-- 6.3 ViewMyPlacements
SELECT * FROM dbo.ViewMyPlacements(18);-- 6.4 ViewPlacementApplicants
SELECT * FROM dbo.ViewPlacementApplicants(3, 18);-- 6.5 GetSkillMatch
SELECT dbo.GetSkillMatch(3, 3)  AS student3_opp3_match,
       dbo.GetSkillMatch(4, 10) AS student4_opp10_match;-- 6.6 ClosePlacement
EXEC dbo.ClosePlacement @opp_id = 3, @offered_by_rep_id = 18;
GO
/* =====================================================================
   7. TOPIC PROVIDER
   ===================================================================== */
DECLARE @today DATE = CAST(GETDATE() AS DATE);
DECLARE @t_close DATE = DATEADD(DAY, 30, @today);
DECLARE @t_new_close DATE = DATEADD(DAY, 25, @today);-- 7.1 SubmitThesisTopic
EXEC dbo.SubmitThesisTopic @provider_id = 11, @title = 'Vision-Based Grasping for Industrial Robots',
     @description = 'Bachelor thesis on camera-guided robotic grasping', @app_open_date = @today,
     @app_close_date = @t_close, @capacity = 1, @location_mode = 'Germany', @agreement_id = 2,
     @expected_outcomes = 'Grasping pipeline evaluated on a robot arm', @funding_info = 'Partial DAAD funding',
     @travel_info = 'Flight to Ulm', @accommodation_info = 'Student dorm in Ulm',
     @supervisor_id = 11, @co_supervisor_id = 15;-- 7.2 AddThesisArea
EXEC dbo.AddThesisArea @opp_id = 1, @area_id = 7;-- 7.3 UpdateThesisTopic (NULL keeps the current description)
EXEC dbo.UpdateThesisTopic @opp_id = 2, @description = NULL, @capacity = 2, @app_close_date = @t_new_close;-- 7.4 ViewMySubmittedTopics
SELECT * FROM dbo.ViewMySubmittedTopics(9);-- 7.5 ViewTopicsWithoutCoSupervisor
SELECT * FROM dbo.ViewTopicsWithoutCoSupervisor();
GO
/* =====================================================================
   8. STUDENT
   ===================================================================== */
DECLARE @new_app INT;-- 8.1 ViewMyProfile
SELECT * FROM dbo.ViewMyProfile(1);-- 8.2 ViewMyFields
SELECT * FROM dbo.ViewMyFields(1);-- 8.3 UpdateStudentProfile
EXEC dbo.UpdateStudentProfile @person_id = 8, @current_semester = 7, @language_level = 'C1',
     @cv = 'cv/laila_samir_2026.pdf';-- 8.4 AddInterest
EXEC dbo.AddInterest @person_id = 3, @interest = 'Autonomous Vehicles';-- 8.5 AddCompletedCourse
EXEC dbo.AddCompletedCourse @student_id = 4, @course_id = 1;-- 8.6 AddMySkill
EXEC dbo.AddMySkill @student_id = 4, @skill_id = 1;-- 8.7 BrowseOpenOpportunities
SELECT * FROM dbo.BrowseOpenOpportunities('Thesis Topic') ORDER BY closing_date;
SELECT * FROM dbo.BrowseOpenOpportunities('Mobility Program') ORDER BY closing_date;-- 8.8 ViewOpportunityDetails
SELECT * FROM dbo.ViewOpportunityDetails(1);
SELECT * FROM dbo.ViewOpportunityDetails(9);-- 8.9 ViewEligibleOpportunities
SELECT * FROM dbo.ViewEligibleOpportunities(8) ORDER BY closing_date;-- 8.10 ViewMissingRequirements
SELECT * FROM dbo.ViewMissingRequirements(4, 10);-- 8.11 RecommendThesisTopics
SELECT * FROM dbo.RecommendThesisTopics(8) ORDER BY recommendation_rank;-- 8.12 SubmitApplication (Laila applies to the Stuttgart double degree)
EXEC dbo.SubmitApplication @student_id = 8, @opp_id = 10, @info = 'Interested in the double degree in computer science';-- 8.13 UploadApplicationDocument (for the application just submitted)
SELECT @new_app = MAX(app_id) FROM Application WHERE student_id = 8 AND opp_id = 10;
EXEC dbo.UploadApplicationDocument @app_id = @new_app, @doc_type = 'CV', @file_ref = 'docs/laila_samir_cv.pdf';-- 8.14 WithdrawApplication
EXEC dbo.WithdrawApplication @app_id = 15, @student_id = 7;-- 8.15 ViewMyApplications
SELECT * FROM dbo.ViewMyApplications(6);-- 8.16 ViewMyInterviews
SELECT * FROM dbo.ViewMyInterviews(2) ORDER BY interview_date;-- 8.17 HasAcceptedThesis
SELECT dbo.HasAcceptedThesis(1) AS student1_has_thesis,
       dbo.HasAcceptedThesis(8) AS student8_has_thesis;-- 8.18 ViewMyParticipations
SELECT * FROM dbo.ViewMyParticipations(1);-- 8.19 ViewMyCourseEquivalencies
SELECT * FROM dbo.ViewMyCourseEquivalencies(7);
-- 8.20 BrowseFunding (ordered by deadline)
SELECT * FROM dbo.BrowseFunding('Scholarship') ORDER BY deadline;-- 8.21 NotifyApplicationStatus
EXEC dbo.NotifyApplicationStatus @app_id = 3;
GO
/* =====================================================================
   9. ANY PORTAL USER
   ===================================================================== */-- 9.1 ViewMyNotifications (all, then unread only)
SELECT * FROM dbo.ViewMyNotifications(1, 0) ORDER BY [timestamp] DESC;
SELECT * FROM dbo.ViewMyNotifications(1, 1) ORDER BY [timestamp] DESC;-- 9.2 GetUnreadCount
SELECT dbo.GetUnreadCount(1) AS unread_notifications;-- 9.3 MarkNotificationRead
EXEC dbo.MarkNotificationRead @notif_id = 2, @recipient_id = 1;-- 9.4 MarkAllNotificationsRead
EXEC dbo.MarkAllNotificationsRead @recipient_id = 1;
GO
/* =====================================================================
   10. ERROR HANDLING EXAMPLES
   Invalid input, missing records, duplicates and business rules.
   Each call prints a clear "Error: ..." message instead of failing.
   ===================================================================== */-- duplicate email
EXEC dbo.AddStudent @full_name = 'Ahmed Copy', @email = 'ahmed.hassan@student.giu-uni.de', @phone = NULL,
     @student_no = '13-9999', @current_semester = 1, @gpa = 2.00, @language_level = 'B1', @cv = NULL, @program_id = 1;-- record that does not exist
EXEC dbo.UpdateAccountStatus @person_id = 9999, @account_status = 'Active';-- invalid value
EXEC dbo.UpdateAccountStatus @person_id = 1, @account_status = 'Deleted';-- application already decided
EXEC dbo.DecideApplication @app_id = 1, @status = 'Rejected';-- opportunity is full (Ulm Winter School capacity 3 is reached)
EXEC dbo.SubmitApplication @student_id = 2, @opp_id = 6, @info = 'Late application';
-- student does not meet the requirements
EXEC dbo.SubmitApplication @student_id = 4, @opp_id = 10, @info = 'Not eligible';-- applying twice to the same opportunity
EXEC dbo.SubmitApplication @student_id = 8, @opp_id = 10, @info = 'Second try';-- participation for a thesis topic is not allowed
EXEC dbo.CreateParticipation @app_id = 1, @start_date = '2027-01-01', @end_date = '2027-06-30';-- wrong owner
EXEC dbo.WithdrawApplication @app_id = 3, @student_id = 1;
EXEC dbo.MarkNotificationRead @notif_id = 3, @recipient_id = 1;-- scalar functions return NULL for records that do not exist
SELECT dbo.GetRemainingCapacity(9999) AS no_such_opportunity,
       dbo.GetAgreementSeatUsage(2)   AS not_a_mobility_agreement;
GO