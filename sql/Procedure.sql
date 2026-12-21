use GIUGermanyConnect;
go

-- vw_PartnerOpportunity
create or alter view dbo.vw_PartnerOpportunity
as
    select ca.partner_uni_id, o.opp_id
    from Opportunity o
    inner join Cooperation_Agreement ca on ca.agreement_id = o.agreement_id
    union
    select sp.host_uni_id, sp.opp_id
    from Short_Program sp
    inner join Partner_University pu on pu.uni_id = sp.host_uni_id
    union
    select mp.host_uni_id, mp.opp_id
    from Mobility_Program mp
    inner join Partner_University pu on pu.uni_id = mp.host_uni_id
    union
    select mp.sending_uni_id, mp.opp_id
    from Mobility_Program mp
    inner join Partner_University pu on pu.uni_id = mp.sending_uni_id;
go

-- vw_PartnerVisit
create or alter view dbo.vw_PartnerVisit
as
    select ca.partner_uni_id, v.visit_id
    from Professor_Visit v
    inner join Cooperation_Agreement ca on ca.agreement_id = v.agreement_id
    union
    select pd.partner_uni_id, v.visit_id
    from Professor_Visit v
    inner join Partner_Professor pp  on pp.person_id = v.partner_prof_id
    inner join Partner_Department pd on pd.pdept_id = pp.pdept_id;
go

-- vw_PartnerProject
create or alter view dbo.vw_PartnerProject
as
    select ca.partner_uni_id, rp.project_id
    from Research_Project rp
    inner join Cooperation_Agreement ca on ca.agreement_id = rp.res_agreement_id
    union
    select pd.partner_uni_id, ppp.project_id
    from PP_Participates ppp
    inner join Partner_Professor pp  on pp.person_id = ppp.partner_prof_id
    inner join Partner_Department pd on pd.pdept_id = pp.pdept_id;
go

-- GetRemainingCapacity
create or alter function dbo.GetRemainingCapacity (@opp_id int)
returns int
as
begin
    declare @capacity int, @accepted int;
    select @capacity = capacity from Opportunity where opp_id = @opp_id;
    if @capacity is null
        return null;
    select @accepted = count(*)
    from Application
    where opp_id = @opp_id and status = 'Accepted';
    return case when @capacity - @accepted < 0 then 0 else @capacity - @accepted end;
end;
go

-- CheckEligibility
create or alter function dbo.CheckEligibility (@student_id int, @opp_id int)
returns bit
as
begin
    declare @program_id int;
    select @program_id = program_id from Student where person_id = @student_id;
    if @program_id is null
        return 0;
    if not exists (select 1 from Opportunity where opp_id = @opp_id)
        return 0;
    -- program check
    if exists (select 1 from Opp_Eligible_Program where opp_id = @opp_id)
       and not exists (select 1 from Opp_Eligible_Program
                       where opp_id = @opp_id and program_id = @program_id)
        return 0;
    -- prerequisite courses check
    if exists (select 1
               from Opp_Prereq_Course oc
               where oc.opp_id = @opp_id
                 and not exists (select 1 from Completed_Course cc
                                 where cc.student_id = @student_id
                                   and cc.course_id = oc.course_id))
        return 0;
    -- required skills check
    if exists (select 1
               from Opp_Skill os
               where os.opp_id = @opp_id
                 and not exists (select 1 from Student_Skill ss
                                 where ss.student_id = @student_id
                                   and ss.skill_id = os.skill_id))
        return 0;
    return 1;
end;
go

-- HasAcceptedThesis
create or alter function dbo.HasAcceptedThesis (@student_id int)
returns bit
as
begin
    if exists (select 1
               from Application a
               inner join Thesis_Topic t on t.opp_id = a.opp_id
               where a.student_id = @student_id
                 and a.status = 'Accepted')
        return 1;
    return 0;
end;
go

-- NotifyApplicationStatus
create or alter procedure dbo.NotifyApplicationStatus
    @app_id int
as
begin
    set nocount on;
    begin try
        declare @student_id int, @status varchar(20), @title varchar(200), @message varchar(1000);
        select @student_id = a.student_id, @status = a.status, @title = o.title
        from Application a
        inner join Opportunity o on o.opp_id = a.opp_id
        where a.app_id = @app_id;
        if @student_id is null
        begin
            print 'application ' + isnull(cast(@app_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end
        set @message = concat('The status of your application #', @app_id, ' for "', @title,
                              '" is now: ', @status, '.');
        insert into Notification (message, [timestamp], category, urgency, read_status, recipient_id)
        values (@message, getdate(), 'Status Change',
                case when @status in ('Accepted','Rejected') then 'High' else 'Normal' end,
                0, @student_id);
        print concat('sent notification to student ', @student_id, ': ', @message);
    end try
    begin catch
        print 'something went wrrong while sending notification: ' + error_message();
    end catch
end;
go

-- ViewPersonInfo
create or alter function dbo.ViewPersonInfo (@person_id int)
returns table
as
return
(
    select  p.person_id,
            p.full_name,
            p.email,
            p.phone,
            p.account_status,
            case when s.person_id  is not null then 'Student'
                 when g.person_id  is not null then 'GIU Academic'
                 when pp.person_id is not null then 'Partner Professor'
                 when c.person_id  is not null then 'Company Representative'
                 when sa.person_id is not null then 'System Admin'            --new
                 else 'No role' end                 as role,
            s.student_no, s.current_semester, s.gpa, s.language_level, s.cv,
            pr.name                                 as program_name,
            g.academic_rank,
            d.name                                  as department_name,
            pp.title,
            pd.name                                 as partner_department,
            pu.name                                 as partner_university,
            c.company_name, c.sector, c.position, c.location,
            case when tp.person_id is not null then 1 else 0 end as is_topic_provider,
            iv.interviewer_id,
            iv.role                                 as interviewer_role,
            case when ua.person_id is not null then 1 else 0 end as has_login,          --new
            ua.profile_picture                                                           --new
    from Person p
    left join Student s             on s.person_id = p.person_id
    left join Program pr            on pr.program_id = s.program_id
    left join GIU_Academic g        on g.person_id = p.person_id
    left join Department d          on d.dept_id = g.dept_id
    left join Partner_Professor pp  on pp.person_id = p.person_id
    left join Partner_Department pd on pd.pdept_id = pp.pdept_id
    left join University pu         on pu.uni_id = pd.partner_uni_id
    left join Company_Rep c         on c.person_id = p.person_id
    left join Topic_Provider tp     on tp.person_id = p.person_id
    left join Interviewer iv        on iv.person_id = p.person_id
    left join System_Admin sa       on sa.person_id = p.person_id
    left join User_Account ua       on ua.person_id = p.person_id
    where p.person_id = @person_id
);
go




-- AddStudent
create or alter procedure dbo.AddStudent
    @full_name varchar(150), @email varchar(150), @phone varchar(30),
    @student_no varchar(20), @current_semester int, @gpa decimal(3,2),
    @language_level varchar(30), @cv varchar(300), @program_id int
as
begin
    set nocount on;
    begin try
        declare @person_id int;
        if @full_name is null or ltrim(rtrim(@full_name)) = '' or @email is null or @student_no is null
        begin print 'full name, email, and student number are required.'; return; end
        if @email not like '%_@_%._%'
        begin print 'the email address "' + @email + '" isn''t valid'; return; end
        if exists (select 1 from Person where email = @email)
        begin print 'a person with the email "' + @email + '" allready exists.'; return; end
        if exists (select 1 from Student where student_no = @student_no)
        begin print 'student number "' + @student_no + '" is allready used.'; return; end
        if not exists (select 1 from Program where program_id = @program_id)
        begin print 'program ' + isnull(cast(@program_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @current_semester is null or @current_semester not between 1 and 10
        begin print 'current semester should be between 1 and 14'; return; end
        if @gpa is not null and @gpa not between 0.70 and 5.00
        begin print 'GPA must be between 0.00 and 5.00.'; return; end
        begin transaction;
            insert into Person (full_name, email, phone, account_status)
            values (@full_name, @email, @phone, 'Active');
            set @person_id = scope_identity();
            insert into Student (person_id, student_no, current_semester, gpa, language_level, cv, program_id)
            values (@person_id, @student_no, @current_semester, @gpa, @language_level, @cv, @program_id);
        commit transaction;
        print 'student added! New person ID: ' + cast(@person_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while adding the student: ' + error_message();
    end catch
end;
go

-- AddGIUAcademic
create or alter procedure dbo.AddGIUAcademic
    @full_name varchar(150), @email varchar(150), @phone varchar(30),
    @academic_rank varchar(50), @dept_id int
as
begin
    set nocount on;
    begin try
        declare @person_id int;
        if @full_name is null or ltrim(rtrim(@full_name)) = '' or @email is null or @academic_rank is null
        begin print 'full name, email, and academic rank are required'; return; end
        if @email not like '%_@_%._%'
        begin print 'the email address "' + @email + '" isn''t valid.'; return; end
        if exists (select 1 from Person where email = @email)
        begin print 'a person with the email "' + @email + '" allready exists.'; return; end
        if not exists (select 1 from Department where dept_id = @dept_id)
        begin print 'department ' + isnull(cast(@dept_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        begin transaction;
            insert into Person (full_name, email, phone, account_status)
            values (@full_name, @email, @phone, 'Active');
            set @person_id = scope_identity();
            insert into GIU_Academic (person_id, academic_rank, dept_id)
            values (@person_id, @academic_rank, @dept_id);
        commit transaction;
        print 'GIU academic added! New person ID: ' + cast(@person_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while adding the academic: ' + error_message();
    end catch
end;
go

-- AddPartnerProfessor
create or alter procedure dbo.AddPartnerProfessor
    @full_name varchar(150), @email varchar(150), @phone varchar(30),
    @title varchar(50), @pdept_id int
as
begin
    set nocount on;
    begin try
        declare @person_id int;
        if @full_name is null or ltrim(rtrim(@full_name)) = '' or @email is null
        begin print 'full name and email are required.'; return; end
        if @email not like '%_@_%._%'
        begin print 'the email address "' + @email + '" isn''t valid'; return; end
        if exists (select 1 from Person where email = @email)
        begin print 'a person with the email "' + @email + '" allready exists.'; return; end
        if not exists (select 1 from Partner_Department where pdept_id = @pdept_id)
        begin print 'partner department ' + isnull(cast(@pdept_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        begin transaction;
            insert into Person (full_name, email, phone, account_status)
            values (@full_name, @email, @phone, 'Active');
            set @person_id = scope_identity();
            insert into Partner_Professor (person_id, title, pdept_id)
            values (@person_id, @title, @pdept_id);
        commit transaction;
        print 'partner professor added! New person ID: ' + cast(@person_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while adding the partner professor: ' + error_message();
    end catch
end;
go

-- AddCompanyRep
create or alter procedure dbo.AddCompanyRep
    @full_name varchar(150), @email varchar(150), @phone varchar(30),
    @company_name varchar(150), @sector varchar(100), @position varchar(100), @location varchar(100)
as
begin
    set nocount on;
    begin try
        declare @person_id int;
        if @full_name is null or ltrim(rtrim(@full_name)) = '' or @email is null
           or @company_name is null or ltrim(rtrim(@company_name)) = ''
        begin print 'full name, email, and company name are required.'; return; end
        if @email not like '%_@_%._%'
        begin print 'the email address "' + @email + '" isn''t valid.'; return; end
        if exists (select 1 from Person where email = @email)
        begin print 'a person with the email "' + @email + '" allready exists'; return; end
        begin transaction;
            insert into Person (full_name, email, phone, account_status)
            values (@full_name, @email, @phone, 'Active');
            set @person_id = scope_identity();
            insert into Company_Rep (person_id, company_name, sector, position, location)
            values (@person_id, @company_name, @sector, @position, @location);
        commit transaction;
        print 'company representative added! New person ID: ' + cast(@person_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrrong while adding the company rep: ' + error_message();
    end catch
end;
go

-- UpdatePersonContact
create or alter procedure dbo.UpdatePersonContact
    @person_id int, @email varchar(150), @phone varchar(30)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Person where person_id = @person_id)
        begin print 'person ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @email is null and @phone is null
        begin print 'nothing to update—provide a new email or phone number.'; return; end
        if @email is not null and @email not like '%_@_%._%'
        begin print 'the email address "' + @email + '" isn''t valid'; return; end
        if @email is not null and exists (select 1 from Person where email = @email and person_id <> @person_id)
        begin print 'the email "' + @email + '" is allready used by someone else.'; return; end
        update Person
        set email = isnull(@email, email),
            phone = isnull(@phone, phone)
        where person_id = @person_id;
        print 'updated contact details for person ' + cast(@person_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while updating contact details: ' + error_message();
    end catch
end;
go

-- UpdateAccountStatus
create or alter procedure dbo.UpdateAccountStatus
    @person_id int, @account_status varchar(20)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Person where person_id = @person_id)
        begin print 'person ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @account_status is null or @account_status not in ('Active','Inactive','Suspended')
        begin print 'account status must be Active, Inactive, or Suspended.'; return; end
        if exists (select 1 from Person where person_id = @person_id and account_status = @account_status)
        begin print 'person ' + cast(@person_id as varchar(10)) + '''s account is allready ' + @account_status ; return; end
        update Person set account_status = @account_status where person_id = @person_id;
        print 'account for person ' + cast(@person_id as varchar(10)) + ' is now ' + @account_status + '.';
    end try
    begin catch
        print 'something went wrong while updating account status: ' + error_message();
    end catch
end;
go

-- RegisterTopicProvider
create or alter procedure dbo.RegisterTopicProvider
    @person_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Person where person_id = @person_id)
        begin print 'person ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from GIU_Academic where person_id = @person_id)
           and not exists (select 1 from Partner_Professor where person_id = @person_id)
           and not exists (select 1 from Company_Rep where person_id = @person_id)
        begin print 'only a GIU academic, partner professor, or company rep can be a topic provider'; return; end
        if exists (select 1 from Topic_Provider where person_id = @person_id)
        begin print 'person ' + cast(@person_id as varchar(10)) + ' is allready registered as a topic provider.'; return; end
        insert into Topic_Provider (person_id) values (@person_id);
        print 'person ' + cast(@person_id as varchar(10)) + ' can now submit thesis topics.';
    end try
    begin catch
        print 'something went wrong while registering topic provider: ' + error_message();
    end catch
end;
go

-- RegisterInterviewer
create or alter procedure dbo.RegisterInterviewer
    @person_id int, @role varchar(100)
as
begin
    set nocount on;
    begin try
        declare @interviewer_id int;
        if not exists (select 1 from Person where person_id = @person_id)
        begin print 'person ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from GIU_Academic where person_id = @person_id)
           and not exists (select 1 from Partner_Professor where person_id = @person_id)
           and not exists (select 1 from Company_Rep where person_id = @person_id)
        begin print 'only a GIU academic, partner professor, or company rep can be an interviewer.'; return; end
        if @role is null or ltrim(rtrim(@role)) = ''
        begin print 'enter an interviewer role first'; return; end
        if exists (select 1 from Interviewer where person_id = @person_id)
        begin print 'person ' + cast(@person_id as varchar(10)) + ' is allready registered as an interviewer.'; return; end
        insert into Interviewer (role, person_id) values (@role, @person_id);
        set @interviewer_id = scope_identity();
        print 'interviewer registered! New interviewer ID: ' + cast(@interviewer_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while registering interviewer: ' + error_message();
    end catch
end;
go

-- AddFaculty
create or alter procedure dbo.AddFaculty
    @name varchar(150), @description varchar(500)
as
begin
    set nocount on;
    begin try
        declare @faculty_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a faculty name first.'; return; end
        if exists (select 1 from Faculty where name = @name)
        begin print 'a faculty named "' + @name + '" allready exists'; return; end
        insert into Faculty (name, description) values (@name, @description);
        set @faculty_id = scope_identity();
        print 'faculty added! New faculty ID: ' + cast(@faculty_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while adding the faculty: ' + error_message();
    end catch
end;
go

-- AddDepartment
create or alter procedure dbo.AddDepartment
    @name varchar(150), @description varchar(500), @faculty_id int
as
begin
    set nocount on;
    begin try
        declare @dept_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a department name first.'; return; end
        if not exists (select 1 from Faculty where faculty_id = @faculty_id)
        begin print 'faculty ' + isnull(cast(@faculty_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Department where name = @name and faculty_id = @faculty_id)
        begin print 'department "' + @name + '" allready exists in this faculty.'; return; end
        insert into Department (name, description, faculty_id) values (@name, @description, @faculty_id);
        set @dept_id = scope_identity();
        print 'department added! New dept_id: ' + cast(@dept_id as varchar(10));
    end try
    begin catch
        print 'something went wrrong while adding the department: ' + error_message();
    end catch
end;
go

-- AddProgram
create or alter procedure dbo.AddProgram
    @name varchar(150), @degree_level varchar(30), @total_credit_hours int,
    @description varchar(500), @dept_id int
as
begin
    set nocount on;
    begin try
        declare @program_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a program name first.'; return; end
        if @degree_level is null or @degree_level not in ('Bachelor','Master','PhD')
        begin print 'degree level must be Bachelor, Master, or PhD'; return; end
        if @total_credit_hours is null or @total_credit_hours <= 0
        begin print 'total credit hours must be greater than 0.'; return; end
        if not exists (select 1 from Department where dept_id = @dept_id)
        begin print 'department ' + isnull(cast(@dept_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Program where name = @name and dept_id = @dept_id)
        begin print 'program "' + @name + '" allready exists in this department.'; return; end
        insert into Program (name, degree_level, total_credit_hours, description, dept_id)
        values (@name, @degree_level, @total_credit_hours, @description, @dept_id);
        set @program_id = scope_identity();
        print 'program added! New program_id: ' + cast(@program_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while adding the program: ' + error_message();
    end catch
end;
go

-- ClassifyProgram
create or alter procedure dbo.ClassifyProgram
    @program_id int, @field_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Program where program_id = @program_id)
        begin print 'program ' + isnull(cast(@program_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Field where field_id = @field_id)
        begin print 'field ' + isnull(cast(@field_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Program_Field where program_id = @program_id and field_id = @field_id)
        begin print 'this program is allready under that field'; return; end
        insert into Program_Field (program_id, field_id) values (@program_id, @field_id);
        print 'classified program ' + cast(@program_id as varchar(10)) + ' under field ' + cast(@field_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while classifying the program: ' + error_message();
    end catch
end;
go

-- AddCourse
create or alter procedure dbo.AddCourse
    @code varchar(20), @title varchar(150), @credit_hours int, @level int, @program_id int
as
begin
    set nocount on;
    begin try
        declare @course_id int;
        if @code is null or ltrim(rtrim(@code)) = '' or @title is null or ltrim(rtrim(@title)) = ''
        begin print 'course code and title are required.'; return; end
        if exists (select 1 from Course where code = @code)
        begin print 'a course with code "' + @code + '" allready exists.'; return; end
        if @credit_hours is null or @credit_hours <= 0
        begin print 'credit hours must be greater than 0'; return; end
        if @level is null or @level not between 1 and 10
        begin print 'course level should be between 1 and 10.'; return; end
        if not exists (select 1 from Program where program_id = @program_id)
        begin print 'program ' + isnull(cast(@program_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        insert into Course (code, title, credit_hours, level, program_id)
        values (@code, @title, @credit_hours, @level, @program_id);
        set @course_id = scope_identity();
        print 'course added! New course_id: ' + cast(@course_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while adding the course: ' + error_message();
    end catch
end;
go

-- AddPrerequisite
create or alter procedure dbo.AddPrerequisite
    @course_id int, @prereq_course_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Course where course_id = @course_id)
        begin print 'course ' + isnull(cast(@course_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Course where course_id = @prereq_course_id)
        begin print 'prerequisite course ' + isnull(cast(@prereq_course_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @course_id = @prereq_course_id
        begin print 'a course can''t be a prerequisite of itself.'; return; end
        if exists (select 1 from Prerequisite where course_id = @course_id and prereq_course_id = @prereq_course_id)
        begin print 'this prerequisite is allready recorded'; return; end
        if exists (select 1 from Prerequisite where course_id = @prereq_course_id and prereq_course_id = @course_id)
        begin print 'circular prerequisite—the second course allready requires the first one.'; return; end
        insert into Prerequisite (course_id, prereq_course_id) values (@course_id, @prereq_course_id);
        print 'added course ' + cast(@prereq_course_id as varchar(10)) + ' as a prerequisite for course ' + cast(@course_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrrong while adding the prerequisite: ' + error_message();
    end catch
end;
go

-- AddField
create or alter procedure dbo.AddField
    @name varchar(100), @description varchar(500)
as
begin
    set nocount on;
    begin try
        declare @field_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a field name first.'; return; end
        if exists (select 1 from Field where name = @name)
        begin print 'a field named "' + @name + '" allready exists.'; return; end
        insert into Field (name, description) values (@name, @description);
        set @field_id = scope_identity();
        print 'field added! New field_id: ' + cast(@field_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while adding the field: ' + error_message();
    end catch
end;
go

-- AddResearchArea
create or alter procedure dbo.AddResearchArea
    @name varchar(150), @description varchar(500), @field_id int
as
begin
    set nocount on;
    begin try
        declare @area_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a research area name first'; return; end
        if not exists (select 1 from Field where field_id = @field_id)
        begin print 'field ' + isnull(cast(@field_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Research_Area where name = @name)
        begin print 'a research area named "' + @name + '" allready exists.'; return; end
        insert into Research_Area (name, description, field_id) values (@name, @description, @field_id);
        set @area_id = scope_identity();
        print 'research area added! New area_id: ' + cast(@area_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while adding the research area: ' + error_message();
    end catch
end;
go

-- AddSkill
create or alter procedure dbo.AddSkill
    @name varchar(100), @category varchar(50), @description varchar(500)
as
begin
    set nocount on;
    begin try
        declare @skill_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a skill name first.'; return; end
        if exists (select 1 from Skill where name = @name)
        begin print 'a skill named "' + @name + '" allready exists.'; return; end
        insert into Skill (name, category, description) values (@name, @category, @description);
        set @skill_id = scope_identity();
        print 'skill added! New skill_id: ' + cast(@skill_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while adding the skill: ' + error_message();
    end catch
end;
go

-- AddPartnerUniversity
create or alter procedure dbo.AddPartnerUniversity
    @name varchar(150), @country varchar(60), @city varchar(60), @description varchar(500),
    @partnership_status varchar(30), @contact_info varchar(300)
as
begin
    set nocount on;
    begin try
        declare @uni_id int;
        if @name is null or ltrim(rtrim(@name)) = '' or @country is null or ltrim(rtrim(@country)) = ''
        begin print 'university name and country are required'; return; end
        if exists (select 1 from University where name = @name)
        begin print 'a university named "' + @name + '" allready exists.'; return; end
        set @partnership_status = isnull(@partnership_status, 'Active');
        if @partnership_status not in ('Prospective','Active','Suspended','Terminated')
        begin print 'partnership status must be Prospective, Active, Suspended, or Terminated.'; return; end
        begin transaction;
            insert into University (name, country, city, description)
            values (@name, @country, @city, @description);
            set @uni_id = scope_identity();
            insert into Partner_University (uni_id, partnership_status, contact_info)
            values (@uni_id, @partnership_status, @contact_info);
        commit transaction;
        print 'partner university added! New uni_id: ' + cast(@uni_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while adding the partner university: ' + error_message();
    end catch
end;
go

-- AddPartnerDepartment
create or alter procedure dbo.AddPartnerDepartment
    @name varchar(150), @description varchar(500), @partner_uni_id int
as
begin
    set nocount on;
    begin try
        declare @pdept_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a department name first.'; return; end
        if not exists (select 1 from Partner_University where uni_id = @partner_uni_id)
        begin print 'partner university ' + isnull(cast(@partner_uni_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Partner_Department where name = @name and partner_uni_id = @partner_uni_id)
        begin print 'department "' + @name + '" allready exists at this university'; return; end
        insert into Partner_Department (name, description, partner_uni_id)
        values (@name, @description, @partner_uni_id);
        set @pdept_id = scope_identity();
        print 'partner department added! New pdept_id: ' + cast(@pdept_id as varchar(10));
    end try
    begin catch
        print 'something went wrrong while adding the partner department: ' + error_message();
    end catch
end;
go

-- AddPartnerProgram
create or alter procedure dbo.AddPartnerProgram
    @name varchar(150), @degree_level varchar(30), @description varchar(500),
    @pdept_id int, @field_id int
as
begin
    set nocount on;
    begin try
        declare @pprog_id int;
        if @name is null or ltrim(rtrim(@name)) = ''
        begin print 'enter a program name first.'; return; end
        if @degree_level is null or @degree_level not in ('Bachelor','Master','PhD')
        begin print 'degree level must be Bachelor, Master, or PhD.'; return; end
        if not exists (select 1 from Partner_Department where pdept_id = @pdept_id)
        begin print 'partner department ' + isnull(cast(@pdept_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Field where field_id = @field_id)
        begin print 'field ' + isnull(cast(@field_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Partner_Program where name = @name and pdept_id = @pdept_id)
        begin print 'program "' + @name + '" allready exists in this partner department'; return; end
        begin transaction;
            insert into Partner_Program (name, degree_level, description, pdept_id)
            values (@name, @degree_level, @description, @pdept_id);
            set @pprog_id = scope_identity();
            insert into Partner_Program_Field (pprog_id, field_id) values (@pprog_id, @field_id);
        commit transaction;
        print 'partner program added and classified! New pprog_id: ' + cast(@pprog_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while adding the partner program: ' + error_message();
    end catch
end;
go

-- GetUserStatsByRole
create or alter function dbo.GetUserStatsByRole ()
returns table
as
return
(
    select 'Student' as role,
           count(*) as number_of_persons,
           isnull(sum(case when p.account_status = 'Active' then 1 else 0 end), 0) as active_accounts
    from Student x inner join Person p on p.person_id = x.person_id
    union all
    select 'GIU Academic', count(*),
           isnull(sum(case when p.account_status = 'Active' then 1 else 0 end), 0)
    from GIU_Academic x inner join Person p on p.person_id = x.person_id
    union all
    select 'Partner Professor', count(*),
           isnull(sum(case when p.account_status = 'Active' then 1 else 0 end), 0)
    from Partner_Professor x inner join Person p on p.person_id = x.person_id
    union all
    select 'Company Representative', count(*),
           isnull(sum(case when p.account_status = 'Active' then 1 else 0 end), 0)
    from Company_Rep x inner join Person p on p.person_id = x.person_id
);
go

-- SendNotification
create or alter procedure dbo.SendNotification
    @recipient_id int, @message varchar(500), @category varchar(30), @urgency varchar(20)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Person where person_id = @recipient_id)
        begin print 'recipient ' + isnull(cast(@recipient_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @message is null or ltrim(rtrim(@message)) = ''
        begin print 'the notification message is empty'; return; end
        if @category is null or @category not in ('Deadline','Status Change','Offer','Approval','Visit Agenda','General')
        begin print 'category must be Deadline, Status Change, Offer, Approval, Visit Agenda, or General.'; return; end
        set @urgency = isnull(@urgency, 'Normal');
        if @urgency not in ('Low','Normal','High','Urgent')
        begin print 'urgency must be Low, Normal, High, or Urgent.'; return; end
        insert into Notification (message, [timestamp], category, urgency, read_status, recipient_id)
        values (@message, getdate(), @category, @urgency, 0, @recipient_id);
        print 'sent notification to person ' + cast(@recipient_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while sending notification: ' + error_message();
    end catch
end;
go

-- CreateMobilityAgreement
create or alter procedure dbo.CreateMobilityAgreement
    @title varchar(200), @scope varchar(500), @start_date date, @end_date date,
    @partner_uni_id int, @coordinator_id int, @exchange_terms varchar(500),
    @double_degree_terms varchar(500), @seat_quota int, @tuition_arrangement varchar(300)
as
begin
    set nocount on;
    begin try
        declare @agreement_id int, @today date = cast(getdate() as date);
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter an agreement title first.'; return; end
        if @start_date is null or @end_date is null or @end_date < @start_date
        begin print 'provide both start and end dates, and make sure the end date isn''t before the start date'; return; end
        if not exists (select 1 from Partner_University where uni_id = @partner_uni_id)
        begin print 'partner university ' + isnull(cast(@partner_uni_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from GIU_Academic where person_id = @coordinator_id)
        begin print 'coordinator ' + isnull(cast(@coordinator_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        if @seat_quota is null or @seat_quota <= 0
        begin print 'seat quota must be greater than 0.'; return; end
        if @exchange_terms is null and @double_degree_terms is null
        begin print 'provide exchange terms or double-degree terms'; return; end
        begin transaction;
            insert into Cooperation_Agreement (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
            values (@title, @scope, @start_date, @end_date,
                    case when @start_date > @today then 'Pending'
                         when @end_date < @today then 'Expired' else 'Active' end,
                    @partner_uni_id, @coordinator_id);
            set @agreement_id = scope_identity();
            insert into Mobility_Agreement (agreement_id, exchange_terms, double_degree_terms, seat_quota, tuition_arrangement)
            values (@agreement_id, @exchange_terms, @double_degree_terms, @seat_quota, @tuition_arrangement);
        commit transaction;
        print 'mobility agreement created! New agreement_id: ' + cast(@agreement_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrrong while creating the mobility agreement: ' + error_message();
    end catch
end;
go

-- CreateResearchAgreement
create or alter procedure dbo.CreateResearchAgreement
    @title varchar(200), @scope varchar(500), @start_date date, @end_date date,
    @partner_uni_id int, @coordinator_id int, @ip_terms varchar(500), @funding_framework varchar(300)
as
begin
    set nocount on;
    begin try
        declare @agreement_id int, @today date = cast(getdate() as date);
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter an agreement title first.'; return; end
        if @start_date is null or @end_date is null or @end_date < @start_date
        begin print 'provide both start and end dates, and make sure the end date isn''t before the start date.'; return; end
        if not exists (select 1 from Partner_University where uni_id = @partner_uni_id)
        begin print 'partner university ' + isnull(cast(@partner_uni_id as varchar(10)), 'NULL') + ' doesn''t exist'; return; end
        if not exists (select 1 from GIU_Academic where person_id = @coordinator_id)
        begin print 'coordinator ' + isnull(cast(@coordinator_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        begin transaction;
            insert into Cooperation_Agreement (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
            values (@title, @scope, @start_date, @end_date,
                    case when @start_date > @today then 'Pending'
                         when @end_date < @today then 'Expired' else 'Active' end,
                    @partner_uni_id, @coordinator_id);
            set @agreement_id = scope_identity();
            insert into Research_Agreement (agreement_id, ip_terms, funding_framework)
            values (@agreement_id, @ip_terms, @funding_framework);
        commit transaction;
        print 'research agreement created! New agreement_id: ' + cast(@agreement_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while creating the research agreement: ' + error_message();
    end catch
end;
go

-- CreateGeneralMoU
create or alter procedure dbo.CreateGeneralMoU
    @title varchar(200), @scope varchar(500), @start_date date, @end_date date,
    @partner_uni_id int, @coordinator_id int, @intent varchar(500),
    @collab_scope varchar(500), @renewal_terms varchar(300)
as
begin
    set nocount on;
    begin try
        declare @agreement_id int, @today date = cast(getdate() as date);
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter an agreement title first.'; return; end
        if @start_date is null or @end_date is null or @end_date < @start_date
        begin print 'provide both start and end dates, and make sure the end date isn''t before the start date'; return; end
        if not exists (select 1 from Partner_University where uni_id = @partner_uni_id)
        begin print 'partner university ' + isnull(cast(@partner_uni_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from GIU_Academic where person_id = @coordinator_id)
        begin print 'coordinator ' + isnull(cast(@coordinator_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        begin transaction;
            insert into Cooperation_Agreement (title, scope, start_date, end_date, status, partner_uni_id, coordinator_id)
            values (@title, @scope, @start_date, @end_date,
                    case when @start_date > @today then 'Pending'
                         when @end_date < @today then 'Expired' else 'Active' end,
                    @partner_uni_id, @coordinator_id);
            set @agreement_id = scope_identity();
            insert into General_MoU (agreement_id, intent, collab_scope, renewal_terms)
            values (@agreement_id, @intent, @collab_scope, @renewal_terms);
        commit transaction;
        print 'general MoU created! New agreement_id: ' + cast(@agreement_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while creating the general MoU: ' + error_message();
    end catch
end;
go

-- AddAgreementProgram
create or alter procedure dbo.AddAgreementProgram
    @agreement_id int, @program_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Mobility_Agreement where agreement_id = @agreement_id)
        begin print 'agreement ' + isnull(cast(@agreement_id as varchar(10)), 'NULL') + ' isn''t a mobility agreement.'; return; end
        if not exists (select 1 from Program where program_id = @program_id)
        begin print 'program ' + isnull(cast(@program_id as varchar(10)), 'NULL') + ' doesn''t exist'; return; end
        if exists (select 1 from Mob_Agr_Program where agreement_id = @agreement_id and program_id = @program_id)
        begin print 'this program is allready eligible under the agreement.'; return; end
        insert into Mob_Agr_Program (agreement_id, program_id) values (@agreement_id, @program_id);
        print 'added program ' + cast(@program_id as varchar(10)) + ' to mobility agreement ' + cast(@agreement_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while adding the agreement program: ' + error_message();
    end catch
end;
go

-- AddAgreementSemester
create or alter procedure dbo.AddAgreementSemester
    @agreement_id int, @semester varchar(30)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Mobility_Agreement where agreement_id = @agreement_id)
        begin print 'agreement ' + isnull(cast(@agreement_id as varchar(10)), 'NULL') + ' isn''t a mobility agreement.'; return; end
        if @semester is null or ltrim(rtrim(@semester)) = ''
        begin print 'enter a semester first.'; return; end
        if exists (select 1 from Mob_Agr_Semester where agreement_id = @agreement_id and semester = @semester)
        begin print 'semester "' + @semester + '" is allready eligible under this agreement'; return; end
        insert into Mob_Agr_Semester (agreement_id, semester) values (@agreement_id, @semester);
        print 'added semester "' + @semester + '" to mobility agreement ' + cast(@agreement_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while adding the agreement semester: ' + error_message();
    end catch
end;
go

-- AddAgreementResearchArea
create or alter procedure dbo.AddAgreementResearchArea
    @agreement_id int, @area_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Research_Agreement where agreement_id = @agreement_id)
        begin print 'agreement ' + isnull(cast(@agreement_id as varchar(10)), 'NULL') + ' isn''t a research agreement.'; return; end
        if not exists (select 1 from Research_Area where area_id = @area_id)
        begin print 'research area ' + isnull(cast(@area_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Res_Agr_Area where agreement_id = @agreement_id and area_id = @area_id)
        begin print 'this research area is allready covered by the agreement'; return; end
        insert into Res_Agr_Area (agreement_id, area_id) values (@agreement_id, @area_id);
        print 'added research area ' + cast(@area_id as varchar(10)) + ' to research agreement ' + cast(@agreement_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrrong while adding the agreement research area: ' + error_message();
    end catch
end;
go

-- UpdateAgreementStatus
create or alter procedure dbo.UpdateAgreementStatus
    @agreement_id int, @status varchar(30)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Cooperation_Agreement where agreement_id = @agreement_id)
        begin print 'agreement ' + isnull(cast(@agreement_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @status is null or @status not in ('Pending','Active','Suspended','Expired','Terminated')
        begin print 'status must be Pending, Active, Suspended, Expired, or Terminated.'; return; end
        if @status = 'Active' and exists (select 1 from Cooperation_Agreement
                                          where agreement_id = @agreement_id and end_date < cast(getdate() as date))
        begin print 'the agreement end date has passed, so it can''t be set to Active'; return; end
        update Cooperation_Agreement set status = @status where agreement_id = @agreement_id;
        print 'agreement ' + cast(@agreement_id as varchar(10)) + ' status updated to ' + @status + '.';
    end try
    begin catch
        print 'something went wrong while updating agreement status: ' + error_message();
    end catch
end;
go

-- GetExpiringAgreements
create or alter function dbo.GetExpiringAgreements (@days_ahead int)
returns table
as
return
(
    select  ca.agreement_id,
            ca.title as agreement,
            u.name   as partner_university,
            case when ma.agreement_id is not null then 'Mobility Agreement'
                 when ra.agreement_id is not null then 'Research Agreement'
                 when mo.agreement_id is not null then 'General MoU'
                 else 'Cooperation Agreement' end as type,
            ca.end_date,
            datediff(day, cast(getdate() as date), ca.end_date) as days_remaining
    from Cooperation_Agreement ca
    inner join University u          on u.uni_id = ca.partner_uni_id
    left join Mobility_Agreement ma  on ma.agreement_id = ca.agreement_id
    left join Research_Agreement ra  on ra.agreement_id = ca.agreement_id
    left join General_MoU mo         on mo.agreement_id = ca.agreement_id
    where ca.status in ('Active','Pending','Suspended')
      and ca.end_date between cast(getdate() as date)
                          and dateadd(day, @days_ahead, cast(getdate() as date))
);
go

-- ViewPartnerHistory
create or alter function dbo.ViewPartnerHistory (@partner_uni_id int)
returns table
as
return
(
    -- the agreements themselves
    select ca.agreement_id, ca.title as agreement_title,
           case when ma.agreement_id is not null then 'Mobility Agreement'
                when ra.agreement_id is not null then 'Research Agreement'
                when mo.agreement_id is not null then 'General MoU'
                else 'Cooperation Agreement' end as activity_type,
           ca.title as activity_title, ca.start_date, ca.end_date, ca.status
    from Cooperation_Agreement ca
    left join Mobility_Agreement ma on ma.agreement_id = ca.agreement_id
    left join Research_Agreement ra on ra.agreement_id = ca.agreement_id
    left join General_MoU mo        on mo.agreement_id = ca.agreement_id
    where ca.partner_uni_id = @partner_uni_id
    union all
    -- opportunities carried out under the agreements
    select ca.agreement_id, ca.title, o.type, o.title, o.app_open_date, o.app_close_date, o.status
    from Cooperation_Agreement ca
    inner join Opportunity o on o.agreement_id = ca.agreement_id
    where ca.partner_uni_id = @partner_uni_id
    union all
    -- professor visits carried out under the agreements
    select ca.agreement_id, ca.title, 'Professor Visit',
           concat(p.full_name, ' - ', v.purpose), v.start_date, v.end_date, v.status
    from Cooperation_Agreement ca
    inner join Professor_Visit v on v.agreement_id = ca.agreement_id
    inner join Person p          on p.person_id = v.partner_prof_id
    where ca.partner_uni_id = @partner_uni_id
    union all
    -- research projects carried out under the agreements
    select ca.agreement_id, ca.title, 'Research Project', rp.title, rp.start_date, rp.end_date, rp.status
    from Cooperation_Agreement ca
    inner join Research_Project rp on rp.res_agreement_id = ca.agreement_id
    where ca.partner_uni_id = @partner_uni_id
);
go
-- GetAgreementSeatUsage
create or alter function dbo.GetAgreementSeatUsage (@agreement_id int)
returns decimal(5,2)
as
begin
    declare @quota int, @used int, @pct decimal(10,2);
    select @quota = seat_quota from Mobility_Agreement where agreement_id = @agreement_id;
    if @quota is null or @quota = 0
        return null;
    select @used = count(*)
    from Application a
    inner join Opportunity o on o.opp_id = a.opp_id
    where o.agreement_id = @agreement_id
      and a.status = 'Accepted';
    set @pct = 100.0 * @used / @quota;
    if @pct > 999.99 set @pct = 999.99;
    return cast(@pct as decimal(5,2));
end;
go

-- ScheduleProfessorVisit
create or alter procedure dbo.ScheduleProfessorVisit
    @partner_prof_id int, @host_faculty_id int, @coordinator_id int, @agreement_id int,
    @start_date date, @end_date date, @purpose varchar(300),
    @travel_arr varchar(300), @accommodation_arr varchar(300)
as
begin
    set nocount on;
    begin try
        declare @visit_id int, @prof_uni int, @agr_uni int, @agr_status varchar(30);
        select @prof_uni = pd.partner_uni_id
        from Partner_Professor pp inner join Partner_Department pd on pd.pdept_id = pp.pdept_id
        where pp.person_id = @partner_prof_id;
        if @prof_uni is null
        begin print 'ID ' + isnull(cast(@partner_prof_id as varchar(10)), 'NULL') + ' isn''t registered as a partner professor.'; return; end
        if not exists (select 1 from Faculty where faculty_id = @host_faculty_id)
        begin print 'faculty ' + isnull(cast(@host_faculty_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from GIU_Academic where person_id = @coordinator_id)
        begin print 'coordinator ' + isnull(cast(@coordinator_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        if @start_date is null or @end_date is null or @end_date < @start_date
        begin print 'please provide both start and end dates, and make sure the end date isn''t before the start date.'; return; end
        if @start_date < cast(getdate() as date)
        begin print 'a visit can''t be scheduled in the past.'; return; end
        if @agreement_id is not null
        begin
            select @agr_uni = partner_uni_id, @agr_status = status
            from Cooperation_Agreement where agreement_id = @agreement_id;
            if @agr_uni is null
            begin print 'we couldn''t find an agreement with ID ' + cast(@agreement_id as varchar(10)) + '.'; return; end
            if @agr_uni <> @prof_uni
            begin print 'that agreement isn''t with the professor''s university.'; return; end
            if @agr_status in ('Expired','Terminated')
            begin print 'the agreement is ' + @agr_status + ', so visits can''t be scheduled under it.'; return; end
        end
        if exists (select 1 from Professor_Visit
                   where partner_prof_id = @partner_prof_id
                     and status <> 'Cancelled'
                     and start_date <= @end_date and end_date >= @start_date)
        begin print 'the professor allready has a visit overlapping these dates.'; return; end
        insert into Professor_Visit (start_date, end_date, purpose, travel_arr, accommodation_arr, status,
                                     follow_up_report, partner_prof_id, host_faculty_id, coordinator_id, agreement_id)
        values (@start_date, @end_date, @purpose, @travel_arr, @accommodation_arr, 'Scheduled',
                null, @partner_prof_id, @host_faculty_id, @coordinator_id, @agreement_id);
        set @visit_id = scope_identity();
        print 'professor visit scheduled! New visit ID: ' + cast(@visit_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while scheduling the visit: ' + error_message();
    end catch
end;
go

-- AddAgendaItem
create or alter procedure dbo.AddAgendaItem
    @visit_id int, @activity_type varchar(30), @title varchar(200),
    @date_time datetime, @location varchar(100), @audience varchar(100)
as
begin
    set nocount on;
    begin try
        declare @seq_no int, @vstart date, @vend date, @vstatus varchar(30);
        select @vstart = start_date, @vend = end_date, @vstatus = status
        from Professor_Visit where visit_id = @visit_id;
        if @vstart is null
        begin print 'visit ' + isnull(cast(@visit_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @vstatus in ('Completed','Cancelled')
        begin print 'the visit is ' + @vstatus + ', its agenda can''t be changed'; return; end
        if @activity_type is null or @activity_type not in ('Lecture','Meeting','Workshop','Seminar','Lab Visit','Other')
        begin print 'activity type must be one of Lecture, Meeting, Workshop, Seminar, Lab Visit, or Other.'; return; end
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter an activity title first.'; return; end
        if @date_time is null or cast(@date_time as date) not between @vstart and @vend
        begin print 'the activity date must fall between the visit dates ('
                    + convert(varchar(10), @vstart, 120) + ' to ' + convert(varchar(10), @vend, 120) + ').'; return; end
        begin transaction;
            select @seq_no = isnull(max(seq_no), 0) + 1
            from Agenda_Item with (updlock, holdlock)
            where visit_id = @visit_id;
            insert into Agenda_Item (visit_id, seq_no, activity_type, title, date_time, location, audience)
            values (@visit_id, @seq_no, @activity_type, @title, @date_time, @location, @audience);
        commit transaction;
        print 'added agenda item to visit ' + cast(@visit_id as varchar(10)) + ' (seq_no: ' + cast(@seq_no as varchar(10)) + ')';
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while adding the agenda item: ' + error_message();
    end catch
end;
go

-- NotifyVisitAgenda
create or alter procedure dbo.NotifyVisitAgenda
    @visit_id int
as
begin
    set nocount on;
    begin try
        declare @prof int, @coord int, @vstart date, @vend date, @agenda varchar(8000), @message varchar(1000);
        select @prof = partner_prof_id, @coord = coordinator_id, @vstart = start_date, @vend = end_date
        from Professor_Visit where visit_id = @visit_id;
        if @prof is null
        begin print 'visit ' + isnull(cast(@visit_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Agenda_Item where visit_id = @visit_id)
        begin print 'visit ' + cast(@visit_id as varchar(10)) + ' has no agenda items yet'; return; end
        select @agenda = string_agg(cast(concat(seq_no, '. ', activity_type, ': ', title, ' (',
                                    convert(varchar(16), date_time, 120), ', ', isnull(location, 'TBA'), ')')
                                    as varchar(8000)), '; ') within group (order by seq_no)
        from Agenda_Item where visit_id = @visit_id;
        set @message = left(concat('Agenda of visit #', @visit_id, ' (', convert(varchar(10), @vstart, 120),
                                   ' to ', convert(varchar(10), @vend, 120), '): ', @agenda), 1000);
        insert into Notification (message, [timestamp], category, urgency, read_status, recipient_id)
        values (@message, getdate(), 'Visit Agenda', 'Normal', 0, @prof),
               (@message, getdate(), 'Visit Agenda', 'Normal', 0, @coord);
        print 'sent agenda notification to visiting professor ' + cast(@prof as varchar(10))
              + ' and coordinator ' + cast(@coord as varchar(10)) + ': ' + @message;
    end try
    begin catch
        print 'something went wrrong while sending the agenda notification: ' + error_message();
    end catch
end;
go

-- UpdateVisitStatus
create or alter procedure dbo.UpdateVisitStatus
    @visit_id int, @status varchar(30)
as
begin
    set nocount on;
    begin try
        declare @current varchar(30);
        select @current = status from Professor_Visit where visit_id = @visit_id;
        if @current is null
        begin print 'visit ' + isnull(cast(@visit_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @status is null or @status not in ('Requested','Scheduled','Ongoing','Completed','Cancelled')
        begin print 'status must be Requested, Scheduled, Ongoing, Completed, or Cancelled.'; return; end
        if @current in ('Completed','Cancelled')
        begin print 'the visit is allready ' + @current + ' and can''t be changed.'; return; end
        update Professor_Visit set status = @status where visit_id = @visit_id;
        print 'visit ' + cast(@visit_id as varchar(10)) + ' status updated from ' + @current + ' to ' + @status;
    end try
    begin catch
        print 'something went wrong while updating the visit status: ' + error_message();
    end catch
end;
go

-- CompleteProfessorVisit
create or alter procedure dbo.CompleteProfessorVisit
    @visit_id int, @follow_up_report varchar(1000)
as
begin
    set nocount on;
    begin try
        declare @current varchar(30);
        select @current = status from Professor_Visit where visit_id = @visit_id;
        if @current is null
        begin print 'visit ' + isnull(cast(@visit_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @current = 'Cancelled'
        begin print 'a cancelled visit can''t be completed.'; return; end
        if @current = 'Completed'
        begin print 'visit ' + cast(@visit_id as varchar(10)) + ' is allready completed.'; return; end
        if @follow_up_report is null or ltrim(rtrim(@follow_up_report)) = ''
        begin print 'a follow-up report is required to close a visit'; return; end
        update Professor_Visit
        set status = 'Completed', follow_up_report = @follow_up_report
        where visit_id = @visit_id;
        print 'visit ' + cast(@visit_id as varchar(10)) + ' marked as Completed with its follow-up report.';
    end try
    begin catch
        print 'something went wrong while completing the visit: ' + error_message();
    end catch
end;
go

-- AddVisitOutcome
create or alter procedure dbo.AddVisitOutcome
    @visit_id int, @outcome varchar(200)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Professor_Visit where visit_id = @visit_id)
        begin print 'visit ' + isnull(cast(@visit_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @outcome is null or ltrim(rtrim(@outcome)) = ''
        begin print 'please enter the outcome text.'; return; end
        if exists (select 1 from Visit_Outcome where visit_id = @visit_id and outcome = @outcome)
        begin print 'this outcome is allready recorded for the visit.'; return; end
        insert into Visit_Outcome (visit_id, outcome) values (@visit_id, @outcome);
        print 'recorded outcome for visit ' + cast(@visit_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while adding the outcome: ' + error_message();
    end catch
end;
go

-- ViewVisitsInPeriod
create or alter function dbo.ViewVisitsInPeriod (@start_date date, @end_date date)
returns table
as
return
(
    select  v.visit_id,
            p.full_name as professor,
            u.name      as university,
            f.name      as host_faculty,
            v.start_date,
            v.end_date,
            v.status,
            (select count(*) from Agenda_Item a where a.visit_id = v.visit_id) as number_of_agenda_items
    from Professor_Visit v
    inner join Person p              on p.person_id = v.partner_prof_id
    inner join Partner_Professor pp  on pp.person_id = v.partner_prof_id
    inner join Partner_Department pd on pd.pdept_id = pp.pdept_id
    inner join University u          on u.uni_id = pd.partner_uni_id
    inner join Faculty f             on f.faculty_id = v.host_faculty_id
    where v.start_date <= @end_date
      and v.end_date   >= @start_date
);
go

-- GetFacultyDashboard
create or alter function dbo.GetFacultyDashboard (@faculty_id int)
returns table
as
return
(
    select  f.faculty_id,
            f.name as faculty,
            (select count(*)
             from Student s
             inner join Program pr   on pr.program_id = s.program_id
             inner join Department d on d.dept_id = pr.dept_id
             where d.faculty_id = f.faculty_id) as number_of_students,
            (select count(*)
             from Application a
             inner join Student s    on s.person_id = a.student_id
             inner join Program pr   on pr.program_id = s.program_id
             inner join Department d on d.dept_id = pr.dept_id
             where d.faculty_id = f.faculty_id) as number_of_applications,
            (select count(*)
             from Application a
             inner join Student s    on s.person_id = a.student_id
             inner join Program pr   on pr.program_id = s.program_id
             inner join Department d on d.dept_id = pr.dept_id
             where d.faculty_id = f.faculty_id and a.status = 'Accepted') as accepted_applications,
            (select count(*)
             from Participation pa
             inner join Application a on a.app_id = pa.app_id
             inner join Student s     on s.person_id = a.student_id
             inner join Program pr    on pr.program_id = s.program_id
             inner join Department d  on d.dept_id = pr.dept_id
             where d.faculty_id = f.faculty_id and pa.status in ('Planned','Ongoing')) as active_participations,
            (select count(*)
             from Professor_Visit v
             where v.host_faculty_id = f.faculty_id) as professor_visits,
            (select count(distinct gp.project_id)
             from GIU_Participates gp
             inner join GIU_Academic ga on ga.person_id = gp.academic_id
             inner join Department d    on d.dept_id = ga.dept_id
             where d.faculty_id = f.faculty_id) as research_projects
    from Faculty f
    where f.faculty_id = @faculty_id
);
go

-- GetPartnerDashboard
create or alter function dbo.GetPartnerDashboard ()
returns table
as
return
(
    select  pu.uni_id,
            u.name as partner_university,
            pu.partnership_status,
            (select count(*) from Cooperation_Agreement ca
             where ca.partner_uni_id = pu.uni_id and ca.status = 'Active') as active_agreements,
            (select count(*) from dbo.vw_PartnerOpportunity vo
             where vo.partner_uni_id = pu.uni_id) as opportunities,
            (select count(distinct a.student_id)
             from dbo.vw_PartnerOpportunity vo
             inner join Application a on a.opp_id = vo.opp_id
             where vo.partner_uni_id = pu.uni_id and a.status = 'Accepted') as accepted_students,
            (select count(*) from dbo.vw_PartnerVisit vv
             where vv.partner_uni_id = pu.uni_id) as visits,
            (select count(*) from dbo.vw_PartnerProject vp
             where vp.partner_uni_id = pu.uni_id) as research_projects
    from Partner_University pu
    inner join University u on u.uni_id = pu.uni_id
);
go

-- GetTopPartners
create or alter function dbo.GetTopPartners (@top_n int)
returns table
as
return
(
    select top (case when @top_n > 0 then @top_n else 0 end)
            rank() over (order by d.accepted_students desc) as partner_rank,
            d.uni_id,
            d.partner_university,
            d.accepted_students
    from dbo.GetPartnerDashboard() d
    order by d.accepted_students desc, d.partner_university
);
go

-- RankPartnersByActivity
create or alter function dbo.RankPartnersByActivity ()
returns table
as
return
(
    select  x.uni_id,
            x.partner_university,
            x.total_activities,
            rank() over (order by x.total_activities desc) as activity_rank
    from (
        select pu.uni_id,
               u.name as partner_university,
               (select count(*) from Cooperation_Agreement ca where ca.partner_uni_id = pu.uni_id)
             + (select count(*) from dbo.vw_PartnerOpportunity vo where vo.partner_uni_id = pu.uni_id)
             + (select count(*) from dbo.vw_PartnerVisit vv where vv.partner_uni_id = pu.uni_id)
             + (select count(*) from dbo.vw_PartnerProject vp where vp.partner_uni_id = pu.uni_id) as total_activities
        from Partner_University pu
        inner join University u on u.uni_id = pu.uni_id
    ) x
);
go

-- GetMobilityTrend
create or alter function dbo.GetMobilityTrend ()
returns table
as
return
(
    select  y.mobility_year as [year],
            y.number_of_mobilities,
            y.number_of_mobilities - lag(y.number_of_mobilities) over (order by y.mobility_year) as change_from_previous_year
    from (
        select year(pa.start_date) as mobility_year, count(*) as number_of_mobilities
        from Mobility m
        inner join Participation pa   on pa.part_id = m.part_id
        inner join Application a      on a.app_id = pa.app_id
        inner join Mobility_Program mp on mp.opp_id = a.opp_id
        inner join GIU g              on g.uni_id = mp.sending_uni_id
        where pa.status <> 'Cancelled'
        group by year(pa.start_date)
    ) y
);
go

-- CreateShortProgram
create or alter procedure dbo.CreateShortProgram
    @title varchar(200), @description varchar(1000), @app_open_date date, @app_close_date date,
    @capacity int, @location_mode varchar(30), @agreement_id int, @duration varchar(50),
    @location varchar(100), @hosting_arrangements varchar(300), @host_uni_id int
as
begin
    set nocount on;
    begin try
        declare @opp_id int;
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter a title for the short program.'; return; end
        if @app_open_date is null or @app_close_date is null or @app_close_date < @app_open_date
        begin print 'provide both application dates, and make sure the closing date isn''t before the opening date.'; return; end
        if @capacity is null or @capacity <= 0
        begin print 'capacity needs to be at least 1'; return; end
        if @location_mode is null or @location_mode not in ('Germany','Egypt','Hybrid','Online')
        begin print 'location mode must be one of Germany, Egypt, Hybrid, or Online.'; return; end
        if @agreement_id is not null and not exists (select 1 from Cooperation_Agreement where agreement_id = @agreement_id)
        begin print 'we couldn''t find an agreement with ID ' + cast(@agreement_id as varchar(10)) + '.'; return; end
        if not exists (select 1 from University where uni_id = @host_uni_id)
        begin print 'host university ' + isnull(cast(@host_uni_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        begin transaction;
            insert into Opportunity (title, description, type, status, app_open_date, app_close_date,
                                     capacity, location_mode, agreement_id, offered_by_rep_id)
            values (@title, @description, 'Short Program', 'Open', @app_open_date, @app_close_date,
                    @capacity, @location_mode, @agreement_id, null);
            set @opp_id = scope_identity();
            insert into Short_Program (opp_id, duration, location, hosting_arrangements, host_uni_id)
            values (@opp_id, @duration, @location, @hosting_arrangements, @host_uni_id);
        commit transaction;
        print 'short program created! Opportunity ID: ' + cast(@opp_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while creating the short program: ' + error_message();
    end catch
end;
go

-- CreateMobilityProgram
create or alter procedure dbo.CreateMobilityProgram
    @title varchar(200), @description varchar(1000), @app_open_date date, @app_close_date date,
    @capacity int, @location_mode varchar(30), @agreement_id int, @mobility_type varchar(50),
    @duration varchar(50), @sending_uni_id int, @host_uni_id int
as
begin
    set nocount on;
    begin try
        declare @opp_id int;
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter a title for the mobility program.'; return; end
        if @app_open_date is null or @app_close_date is null or @app_close_date < @app_open_date
        begin print 'provide both application dates, and make sure the closing date isn''t before the opening date.'; return; end
        if @capacity is null or @capacity <= 0
        begin print 'capacity needs to be at least 1.'; return; end
        if @location_mode is null or @location_mode not in ('Germany','Egypt','Hybrid','Online')
        begin print 'location mode must be one of Germany, Egypt, Hybrid, or Online.'; return; end
        if @mobility_type is null or @mobility_type not in ('Exchange','Double Degree')
        begin print 'mobility type must be Exchange or Double Degree'; return; end
        if @agreement_id is not null and not exists (select 1 from Mobility_Agreement where agreement_id = @agreement_id)
        begin print 'agreement ' + cast(@agreement_id as varchar(10)) + ' isn''t a mobility agreement.'; return; end
        if not exists (select 1 from University where uni_id = @sending_uni_id)
        begin print 'sending university ' + isnull(cast(@sending_uni_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from University where uni_id = @host_uni_id)
        begin print 'host university ' + isnull(cast(@host_uni_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @sending_uni_id = @host_uni_id
        begin print 'the sending and host universities have to be different.'; return; end
        begin transaction;
            insert into Opportunity (title, description, type, status, app_open_date, app_close_date,
                                     capacity, location_mode, agreement_id, offered_by_rep_id)
            values (@title, @description, 'Mobility Program', 'Open', @app_open_date, @app_close_date,
                    @capacity, @location_mode, @agreement_id, null);
            set @opp_id = scope_identity();
            insert into Mobility_Program (opp_id, mobility_type, duration, sending_uni_id, host_uni_id)
            values (@opp_id, @mobility_type, @duration, @sending_uni_id, @host_uni_id);
        commit transaction;
        print 'mobility program created! Opportunity ID: ' + cast(@opp_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrrong while creating the mobility program: ' + error_message();
    end catch
end;
go

-- AddOpportunityField
create or alter procedure dbo.AddOpportunityField
    @opp_id int, @field_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Opportunity where opp_id = @opp_id)
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Field where field_id = @field_id)
        begin print 'field ' + isnull(cast(@field_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Opp_Field where opp_id = @opp_id and field_id = @field_id)
        begin print 'this opportunity is allready under that field.'; return; end
        insert into Opp_Field (opp_id, field_id) values (@opp_id, @field_id);
        print 'linked opportunity ' + cast(@opp_id as varchar(10)) + ' to field ' + cast(@field_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while adding the field: ' + error_message();
    end catch
end;
go

-- AddEligibleProgram
create or alter procedure dbo.AddEligibleProgram
    @opp_id int, @program_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Opportunity where opp_id = @opp_id)
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Program where program_id = @program_id)
        begin print 'program ' + isnull(cast(@program_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Opp_Eligible_Program where opp_id = @opp_id and program_id = @program_id)
        begin print 'this program is allready eligible for the opportunity.'; return; end
        insert into Opp_Eligible_Program (opp_id, program_id) values (@opp_id, @program_id);
        print 'program ' + cast(@program_id as varchar(10)) + ' is now eligible for opportunity ' + cast(@opp_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while adding the eligible program: ' + error_message();
    end catch
end;
go

-- AddOpportunityPrerequisite
create or alter procedure dbo.AddOpportunityPrerequisite
    @opp_id int, @course_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Opportunity where opp_id = @opp_id)
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Course where course_id = @course_id)
        begin print 'course ' + isnull(cast(@course_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Opp_Prereq_Course where opp_id = @opp_id and course_id = @course_id)
        begin print 'this course is allready a prerequisite for the opportunity'; return; end
        insert into Opp_Prereq_Course (opp_id, course_id) values (@opp_id, @course_id);
        print 'added course ' + cast(@course_id as varchar(10)) + ' as a prerequisite for opportunity ' + cast(@opp_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while adding the prerequisite: ' + error_message();
    end catch
end;
go

-- AddRequiredSkill
create or alter procedure dbo.AddRequiredSkill
    @opp_id int, @skill_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Opportunity where opp_id = @opp_id)
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Skill where skill_id = @skill_id)
        begin print 'skill ' + isnull(cast(@skill_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Opp_Skill where opp_id = @opp_id and skill_id = @skill_id)
        begin print 'this skill is allready required for the opportunity.'; return; end
        insert into Opp_Skill (opp_id, skill_id) values (@opp_id, @skill_id);
        print 'skill ' + cast(@skill_id as varchar(10)) + ' is now required for opportunity ' + cast(@opp_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while adding the required skill: ' + error_message();
    end catch
end;
go

-- AddLanguageRequirement
create or alter procedure dbo.AddLanguageRequirement
    @opp_id int, @language_req varchar(50)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Opportunity where opp_id = @opp_id)
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @language_req is null or ltrim(rtrim(@language_req)) = ''
        begin print 'enter a language requirement first.'; return; end
        if exists (select 1 from Opp_Language_Req where opp_id = @opp_id and language_req = @language_req)
        begin print 'this language requirement is allready recorded.'; return; end
        insert into Opp_Language_Req (opp_id, language_req) values (@opp_id, @language_req);
        print 'added language requirement "' + @language_req + '" to opportunity ' + cast(@opp_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while adding the language requirement: ' + error_message();
    end catch
end;
go

-- AddRelevantDate
create or alter procedure dbo.AddRelevantDate
    @opp_id int, @relevant_date date
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Opportunity where opp_id = @opp_id)
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @relevant_date is null
        begin print 'please provide a date.'; return; end
        if exists (select 1 from Opp_Relevant_Date where opp_id = @opp_id and relevant_date = @relevant_date)
        begin print 'that date is allready recorded for the opportunity'; return; end
        insert into Opp_Relevant_Date (opp_id, relevant_date) values (@opp_id, @relevant_date);
        print 'added date ' + convert(varchar(10), @relevant_date, 120) + ' to opportunity ' + cast(@opp_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while adding the date: ' + error_message();
    end catch
end;
go

-- UpdateOpportunityStatus
create or alter procedure dbo.UpdateOpportunityStatus
    @opp_id int, @status varchar(30)
as
begin
    set nocount on;
    begin try
        declare @current varchar(30), @close date;
        select @current = status, @close = app_close_date from Opportunity where opp_id = @opp_id;
        if @current is null
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @status is null or @status not in ('Open','Closed','Cancelled')
        begin print 'status must be Open, Closed, or Cancelled.'; return; end
        if @current = @status
        begin print 'opportunity ' + cast(@opp_id as varchar(10)) + ' is allready ' + @status + '.'; return; end
        if @current = 'Cancelled'
        begin print 'a cancelled opportunity can''t be reopened or closed.'; return; end
        if @status = 'Open' and @close < cast(getdate() as date)
        begin print 'the closing date has passed—extend it before reopening the opportunity'; return; end
        update Opportunity set status = @status where opp_id = @opp_id;
        print 'opportunity ' + cast(@opp_id as varchar(10)) + ' status changed from ' + @current + ' to ' + @status + '.';
    end try
    begin catch
        print 'something went wrong while updating the opportunity status: ' + error_message();
    end catch
end;
go

-- ViewOpportunityApplications
create or alter function dbo.ViewOpportunityApplications (@opp_id int)
returns table
as
return
(
    select  a.app_id,
            p.full_name as student_name,
            pr.name     as program,
            s.gpa,
            a.app_date,
            a.status,
            (select count(*) from Application_Document d where d.app_id = a.app_id) as uploaded_documents
    from Application a
    inner join Student s  on s.person_id = a.student_id
    inner join Person p   on p.person_id = s.person_id
    inner join Program pr on pr.program_id = s.program_id
    where a.opp_id = @opp_id
);
go

-- ScheduleInterview
create or alter procedure dbo.ScheduleInterview
    @app_id int, @date date, @time time, @location_mode varchar(30)
as
begin
    set nocount on;
    begin try
        declare @interview_id int, @app_status varchar(20);
        select @app_status = status from Application where app_id = @app_id;
        if @app_status is null
        begin print 'application ' + isnull(cast(@app_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @app_status <> 'Pending'
        begin print 'interviews can only be scheduled for pending applications (current status: ' + @app_status + ').'; return; end
        if @date is null or @time is null
        begin print 'both interview date and time are required'; return; end
        if @date < cast(getdate() as date)
        begin print 'an interview can''t be scheduled in the past.'; return; end
        if @location_mode is null or @location_mode not in ('Online','On-site','Hybrid')
        begin print 'location mode must be Online, On-site, or Hybrid.'; return; end
        if exists (select 1 from Interview where app_id = @app_id and [date] = @date and [time] = @time)
        begin print 'there''s allready an interview scheduled for this application at that date and time.'; return; end
        insert into Interview ([date], [time], location_mode, outcome, notes, app_id)
        values (@date, @time, @location_mode, 'Scheduled', null, @app_id);
        set @interview_id = scope_identity();
        print 'interview scheduled! New interview ID: ' + cast(@interview_id as varchar(10));
    end try
    begin catch
        print 'something went wrong while scheduling the interview: ' + error_message();
    end catch
end;
go

-- AssignInterviewer
create or alter procedure dbo.AssignInterviewer
    @interview_id int, @interviewer_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Interview where interview_id = @interview_id)
        begin print 'interview ' + isnull(cast(@interview_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Interviewer where interviewer_id = @interviewer_id)
        begin print 'interviewer ' + isnull(cast(@interviewer_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Conducts_Interview where interview_id = @interview_id and interviewer_id = @interviewer_id)
        begin print 'this interviewer is allready assigned to the interview'; return; end
        insert into Conducts_Interview (interviewer_id, interview_id) values (@interviewer_id, @interview_id);
        print 'assigned interviewer ' + cast(@interviewer_id as varchar(10)) + ' to interview ' + cast(@interview_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while assigning the interviewer: ' + error_message();
    end catch
end;
go

-- DecideApplication
create or alter procedure dbo.DecideApplication
    @app_id int, @status varchar(20)
as
begin
    set nocount on;
    begin try
        declare @current varchar(20), @opp_id int, @student_id int, @type varchar(30);
        select @current = a.status, @opp_id = a.opp_id, @student_id = a.student_id, @type = o.type
        from Application a inner join Opportunity o on o.opp_id = a.opp_id
        where a.app_id = @app_id;
        if @current is null
        begin print 'application ' + isnull(cast(@app_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @status is null or @status not in ('Accepted','Rejected')
        begin print 'the decision must be Accepted or Rejected.'; return; end
        if @current <> 'Pending'
        begin print 'application ' + cast(@app_id as varchar(10)) + ' allready has a final status (' + @current + ').'; return; end
        if @status = 'Accepted'
        begin
            if dbo.GetRemainingCapacity(@opp_id) <= 0
            begin print 'can''t accept—opportunity ' + cast(@opp_id as varchar(10)) + ' is full'; return; end
            if @type = 'Thesis Topic' and dbo.HasAcceptedThesis(@student_id) = 1
            begin print 'can''t accept—student ' + cast(@student_id as varchar(10)) + ' allready holds an accepted thesis.'; return; end
        end
        update Application
        set status = @status, decision_date = cast(getdate() as date)
        where app_id = @app_id;
        print 'application ' + cast(@app_id as varchar(10)) + ' is now ' + @status + '.';
        exec dbo.NotifyApplicationStatus @app_id = @app_id;
    end try
    begin catch
        print 'something went wrrong while deciding on the application: ' + error_message();
    end catch
end;
go

-- CreateParticipation
create or alter procedure dbo.CreateParticipation
    @app_id int, @start_date date, @end_date date
as
begin
    set nocount on;
    begin try
        declare @part_id int, @app_status varchar(20), @opp_id int, @type varchar(30),
                @host_uni int, @today date = cast(getdate() as date);
        select @app_status = a.status, @opp_id = a.opp_id, @type = o.type
        from Application a inner join Opportunity o on o.opp_id = a.opp_id
        where a.app_id = @app_id;
        if @app_status is null
        begin print 'application ' + isnull(cast(@app_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @app_status <> 'Accepted'
        begin print 'participation can only be created for an accepted application (current status: ' + @app_status + ').'; return; end
        if @type not in ('Short Program','Mobility Program')
        begin print 'participations only exist for short programs and mobility programs, not ' + @type + 's'; return; end
        if exists (select 1 from Participation where app_id = @app_id)
        begin print 'a participation record allready exists for application ' + cast(@app_id as varchar(10)) + '.'; return; end
        if @start_date is null or @end_date is null or @end_date < @start_date
        begin print 'provide both start and end dates, and make sure the end date isn''t before the start date.'; return; end
        begin transaction;
            insert into Participation (status, start_date, end_date, app_id)
            values (case when @start_date > @today then 'Planned'
                         when @end_date < @today then 'Completed' else 'Ongoing' end,
                    @start_date, @end_date, @app_id);
            set @part_id = scope_identity();
            if @type = 'Mobility Program'
            begin
                select @host_uni = host_uni_id from Mobility_Program where opp_id = @opp_id;
                insert into Mobility (part_id, pre_travel_status, during_status, post_status, final_outcome, host_uni_id)
                values (@part_id, 'Pending', 'Not Started', 'Not Started', null, @host_uni);
            end
            else
            begin
                insert into Program_Participation (part_id, payment_status, visa_status, travel_status)
                values (@part_id, 'Pending', 'Pending', 'Not Booked');
            end
        commit transaction;
        print case when @type = 'Mobility Program' then 'Mobility' else 'Program participation' end
              + ' created! New part_id: ' + cast(@part_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while creating participation: ' + error_message();
    end catch
end;
go

-- UpdateMobilityStatus
create or alter procedure dbo.UpdateMobilityStatus
    @part_id int, @pre_travel_status varchar(50), @during_status varchar(50),
    @post_status varchar(50), @final_outcome varchar(300)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Mobility where part_id = @part_id)
        begin print 'participation ' + isnull(cast(@part_id as varchar(10)), 'NULL') + ' isn''t a mobility.'; return; end
        if @pre_travel_status is null and @during_status is null and @post_status is null and @final_outcome is null
        begin print 'nothing to update—provide at least one status or outcome.'; return; end
        update Mobility
        set pre_travel_status = isnull(@pre_travel_status, pre_travel_status),
            during_status     = isnull(@during_status, during_status),
            post_status       = isnull(@post_status, post_status),
            final_outcome     = isnull(@final_outcome, final_outcome)
        where part_id = @part_id;
        print 'updated mobility status for ' + cast(@part_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while updating mobility status: ' + error_message();
    end catch
end;
go

-- UpdateProgramParticipation
create or alter procedure dbo.UpdateProgramParticipation
    @part_id int, @payment_status varchar(30), @visa_status varchar(30), @travel_status varchar(30)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Program_Participation where part_id = @part_id)
        begin print 'participation ' + isnull(cast(@part_id as varchar(10)), 'NULL') + ' isn''t a program participation.'; return; end
        if @payment_status is not null and @payment_status not in ('Pending','Paid','Waived','Refunded')
        begin print 'payment status must be Pending, Paid, Waived, or Refunded.'; return; end
        if @visa_status is not null and @visa_status not in ('Not Required','Pending','Applied','Approved','Rejected')
        begin print 'visa status must be Not Required, Pending, Applied, Approved, or Rejected'; return; end
        if @travel_status is not null and @travel_status not in ('Not Booked','Booked','Travelled','Returned','Cancelled')
        begin print 'travel status must be Not Booked, Booked, Travelled, Returned, or Cancelled.'; return; end
        update Program_Participation
        set payment_status = isnull(@payment_status, payment_status),
            visa_status    = isnull(@visa_status, visa_status),
            travel_status  = isnull(@travel_status, travel_status)
        where part_id = @part_id;
        print 'updated program participation ' + cast(@part_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while updating program participation: ' + error_message();
    end catch
end;
go

-- RecordCourseEquivalency
create or alter procedure dbo.RecordCourseEquivalency
    @part_id int, @host_course_title varchar(150), @host_credits decimal(4,1),
    @transferred_credits decimal(4,1), @giu_course_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Mobility where part_id = @part_id)
        begin print 'participation ' + isnull(cast(@part_id as varchar(10)), 'NULL') + ' isn''t a mobility.'; return; end
        if @host_course_title is null or ltrim(rtrim(@host_course_title)) = ''
        begin print 'enter the host course title first.'; return; end
        if @host_credits is null or @host_credits <= 0
        begin print 'host credits must be greater than 0'; return; end
        if @transferred_credits is null or @transferred_credits < 0
        begin print 'transferred credits can''t be negative.'; return; end
        if not exists (select 1 from Course where course_id = @giu_course_id)
        begin print 'GIU course ' + isnull(cast(@giu_course_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Course_Equivalency where part_id = @part_id and host_course_title = @host_course_title)
        begin print '"' + @host_course_title + '" is allready recorded for this mobility.'; return; end
        insert into Course_Equivalency (part_id, host_course_title, host_credits, transferred_credits, approval_status, giu_course_id)
        values (@part_id, @host_course_title, @host_credits, @transferred_credits, 'Pending', @giu_course_id);
        print 'recorded course equivalency "' + @host_course_title + '" for mobility ' + cast(@part_id as varchar(10)) + ' (Pending)';
    end try
    begin catch
        print 'something went wrong while recording the course equivalency: ' + error_message();
    end catch
end;
go

-- DecideCourseEquivalency
create or alter procedure dbo.DecideCourseEquivalency
    @part_id int, @host_course_title varchar(150), @approval_status varchar(30)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Course_Equivalency where part_id = @part_id and host_course_title = @host_course_title)
        begin print 'no course equivalency "' + isnull(@host_course_title, 'NULL') + '" found for mobility ' + isnull(cast(@part_id as varchar(10)), 'NULL') + '.'; return; end
        if @approval_status is null or @approval_status not in ('Approved','Rejected')
        begin print 'the decision must be Approved or Rejected.'; return; end
        update Course_Equivalency
        set approval_status = @approval_status
        where part_id = @part_id and host_course_title = @host_course_title;
        print 'course equivalency "' + @host_course_title + '" for mobility ' + cast(@part_id as varchar(10)) + ' is now ' + @approval_status ;
    end try
    begin catch
        print 'something went wrong while deciding on the equivalency: ' + error_message();
    end catch
end;
go

-- GetTransferredCredits
create or alter function dbo.GetTransferredCredits (@part_id int)
returns decimal(5,1)
as
begin
    if not exists (select 1 from Mobility where part_id = @part_id)
        return null;
    return (select isnull(sum(transferred_credits), 0)
            from Course_Equivalency
            where part_id = @part_id and approval_status = 'Approved');
end;
go

-- LinkFundingToMobility
create or alter procedure dbo.LinkFundingToMobility
    @fund_id int, @part_id int
as
begin
    set nocount on;
    begin try
        declare @type varchar(30);
        select @type = type from Funding_Opportunity where fund_id = @fund_id;
        if @type is null
        begin print 'funding opportunity ' + isnull(cast(@fund_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Mobility where part_id = @part_id)
        begin print 'participation ' + isnull(cast(@part_id as varchar(10)), 'NULL') + ' isn''t a mobility.'; return; end
        if @type = 'Research Grant'
        begin print 'a research grant can''t support student mobility'; return; end
        if exists (select 1 from Fund_Supports_Mobility where fund_id = @fund_id and part_id = @part_id)
        begin print 'this funding is allready linked to the mobility.'; return; end
        insert into Fund_Supports_Mobility (fund_id, part_id) values (@fund_id, @part_id);
        print 'funding opportunity ' + cast(@fund_id as varchar(10)) + ' now supports mobility ' + cast(@part_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrrong while linking funding: ' + error_message();
    end catch
end;
go

-- GetOpportunityFillRates
create or alter function dbo.GetOpportunityFillRates ()
returns table
as
return
(
    select  o.opp_id,
            o.title as opportunity,
            o.type,
            o.capacity,
            x.accepted_applications,
            cast(100.0 * x.accepted_applications / o.capacity as decimal(5,2)) as fill_percentage
    from Opportunity o
    cross apply (select count(*) as accepted_applications
                 from Application a
                 where a.opp_id = o.opp_id and a.status = 'Accepted') x
    where o.status = 'Open'
);
go

-- GetApplicationStatsByType
create or alter function dbo.GetApplicationStatsByType ()
returns table
as
return
(
    select  o.type as opportunity_type,
            sum(case when a.status = 'Pending'  then 1 else 0 end) as pending_applications,
            sum(case when a.status = 'Accepted' then 1 else 0 end) as accepted_applications,
            sum(case when a.status = 'Rejected' then 1 else 0 end) as rejected_applications
    from Opportunity o
    left join Application a on a.opp_id = o.opp_id
    group by o.type
);
go

-- NotifyUpcomingDeadlines
create or alter procedure dbo.NotifyUpcomingDeadlines
    @days_ahead int
as
begin
    set nocount on;
    begin try
        declare @today date = cast(getdate() as date), @sent int;
        if @days_ahead is null or @days_ahead < 0
        begin print 'the number of days must be 0 or more.'; return; end
        insert into Notification (message, [timestamp], category, urgency, read_status, recipient_id)
        select left(concat('Reminder: applications for "', o.title, '" (', o.type, ') close on ',
                           convert(varchar(10), o.app_close_date, 120), '. You are eligible to apply.'), 1000),
               getdate(),
               'Deadline',
               case when datediff(day, @today, o.app_close_date) <= 3 then 'High' else 'Normal' end,
               0,
               s.person_id
        from Opportunity o
        cross join Student s
        inner join Person p on p.person_id = s.person_id
        where o.status = 'Open'
          and o.app_open_date <= @today
          and o.app_close_date between @today and dateadd(day, @days_ahead, @today)
          and p.account_status = 'Active'
          and dbo.CheckEligibility(s.person_id, o.opp_id) = 1
          and not exists (select 1 from Application a
                          where a.student_id = s.person_id and a.opp_id = o.opp_id and a.status <> 'Withdrawn');
        set @sent = @@rowcount;
        print 'sent ' + cast(@sent as varchar(10)) + ' deadline reminder(s)';
    end try
    begin catch
        print 'something went wrong while sending deadline reminders: ' + error_message();
    end catch
end;
go

-- DeclareResearchInterest
create or alter procedure dbo.DeclareResearchInterest
    @academic_id int, @area_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from GIU_Academic where person_id = @academic_id)
        begin print 'ID ' + isnull(cast(@academic_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        if not exists (select 1 from Research_Area where area_id = @area_id)
        begin print 'research area ' + isnull(cast(@area_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from GIU_Interest where academic_id = @academic_id and area_id = @area_id)
        begin print 'this research area is allready in your research interests'; return; end
        insert into GIU_Interest (academic_id, area_id) values (@academic_id, @area_id);
        print 'added research area ' + cast(@area_id as varchar(10)) + ' to academic ' + cast(@academic_id as varchar(10)) + '''s interests.';
    end try
    begin catch
        print 'something went wrong while adding the research interest: ' + error_message();
    end catch
end;
go

-- RemoveResearchInterest
create or alter procedure dbo.RemoveResearchInterest
    @academic_id int, @area_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from GIU_Academic where person_id = @academic_id)
        begin print 'ID ' + isnull(cast(@academic_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        if not exists (select 1 from GIU_Interest where academic_id = @academic_id and area_id = @area_id)
        begin print 'research area ' + isnull(cast(@area_id as varchar(10)), 'NULL') + ' isn''t in your research interests.'; return; end
        delete from GIU_Interest where academic_id = @academic_id and area_id = @area_id;
        print 'removed research area ' + cast(@area_id as varchar(10)) + ' from academic ' + cast(@academic_id as varchar(10)) + '''s interests';
    end try
    begin catch
        print 'something went wrong while removing the research interest: ' + error_message();
    end catch
end;
go

-- ViewSupervisedTopics
create or alter function dbo.ViewSupervisedTopics (@supervisor_id int)
returns table
as
return
(
    select  t.opp_id,
            o.title      as topic,
            cp.full_name as co_supervisor,
            o.capacity,
            (select count(*) from Application a
             where a.opp_id = t.opp_id and a.status <> 'Withdrawn') as number_of_applications,
            (select count(*) from Application a
             where a.opp_id = t.opp_id and a.status = 'Accepted')   as accepted_students
    from Thesis_Topic t
    inner join Opportunity o on o.opp_id = t.opp_id
    left join Person cp      on cp.person_id = t.co_supervisor_id
    where t.supervisor_id = @supervisor_id
);
go

-- FindPartnerCollaborators
create or alter function dbo.FindPartnerCollaborators (@academic_id int)
returns table
as
return
(
    select  pp.person_id as partner_prof_id,
            p.full_name  as partner_professor,
            u.name       as partner_university,
            count(*)     as shared_research_areas
    from GIU_Interest gi
    inner join PP_Interest pi        on pi.area_id = gi.area_id
    inner join Partner_Professor pp  on pp.person_id = pi.partner_prof_id
    inner join Person p              on p.person_id = pp.person_id
    inner join Partner_Department pd on pd.pdept_id = pp.pdept_id
    inner join University u          on u.uni_id = pd.partner_uni_id
    where gi.academic_id = @academic_id
    group by pp.person_id, p.full_name, u.name
);
go

-- FindCoSupervisors
create or alter function dbo.FindCoSupervisors (@opp_id int)
returns table
as
return
(
    select  rank() over (order by count(*) desc) as candidate_rank,
            pp.person_id as partner_prof_id,
            p.full_name  as partner_professor,
            u.name       as partner_university,
            count(*)     as shared_research_areas
    from Thesis_Area ta
    inner join PP_Interest pi        on pi.area_id = ta.area_id
    inner join Partner_Professor pp  on pp.person_id = pi.partner_prof_id
    inner join Person p              on p.person_id = pp.person_id
    inner join Partner_Department pd on pd.pdept_id = pp.pdept_id
    inner join University u          on u.uni_id = pd.partner_uni_id
    where ta.opp_id = @opp_id
    group by pp.person_id, p.full_name, u.name
);
go

-- ViewTopicApplicants
create or alter function dbo.ViewTopicApplicants (@opp_id int)
returns table
as
return
(
    select  a.app_id,
            p.full_name as applicant,
            pr.name     as program,
            s.gpa,
            s.language_level,
            a.status    as application_status,
            (select count(*)
             from Opp_Skill os
             inner join Student_Skill ss on ss.skill_id = os.skill_id and ss.student_id = s.person_id
             where os.opp_id = a.opp_id) as required_skills_met
    from Application a
    inner join Thesis_Topic t on t.opp_id = a.opp_id
    inner join Student s      on s.person_id = a.student_id
    inner join Person p       on p.person_id = s.person_id
    inner join Program pr     on pr.program_id = s.program_id
    where a.opp_id = @opp_id
);
go

-- EvaluateInterview
create or alter procedure dbo.EvaluateInterview
    @interview_id int, @outcome varchar(50), @notes varchar(500)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Interview where interview_id = @interview_id)
        begin print 'interview ' + isnull(cast(@interview_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @outcome is null or @outcome not in ('Passed','Failed','On Hold','No Show')
        begin print 'outcome must be Passed, Failed, On Hold, or No Show.'; return; end
        update Interview
        set outcome = @outcome,
            notes   = isnull(@notes, notes)
        where interview_id = @interview_id;
        print 'outcome for interview ' + cast(@interview_id as varchar(10)) + ' set to ' + @outcome ;
    end try
    begin catch
        print 'something went wrong while evaluating the interview: ' + error_message();
    end catch
end;
go

-- CreateResearchProject
create or alter procedure dbo.CreateResearchProject
    @title varchar(200), @description varchar(1000), @start_date date, @end_date date,
    @res_agreement_id int, @academic_id int
as
begin
    set nocount on;
    begin try
        declare @project_id int;
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter a project title first.'; return; end
        if not exists (select 1 from GIU_Academic where person_id = @academic_id)
        begin print 'ID ' + isnull(cast(@academic_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        if @start_date is null or (@end_date is not null and @end_date < @start_date)
        begin print 'a start date is required, and the end date can''t be before it.'; return; end
        if @res_agreement_id is not null and not exists (select 1 from Research_Agreement where agreement_id = @res_agreement_id)
        begin print 'agreement ' + cast(@res_agreement_id as varchar(10)) + ' isn''t a research agreement'; return; end
        begin transaction;
            insert into Research_Project (title, description, status, start_date, end_date, res_agreement_id)
            values (@title, @description,
                    case when @start_date > cast(getdate() as date) then 'Proposed' else 'Active' end,
                    @start_date, @end_date, @res_agreement_id);
            set @project_id = scope_identity();
            insert into GIU_Participates (academic_id, project_id, role)
            values (@academic_id, @project_id, 'Principal Investigator');
        commit transaction;
        print 'research project created with academic ' + cast(@academic_id as varchar(10))
              + ' as principal investigator (project ID: ' + cast(@project_id as varchar(10)) + ').';
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while creating the project: ' + error_message();
    end catch
end;
go

-- AddProjectArea
create or alter procedure dbo.AddProjectArea
    @project_id int, @area_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Research_Project where project_id = @project_id)
        begin print 'research project ' + isnull(cast(@project_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Research_Area where area_id = @area_id)
        begin print 'research area ' + isnull(cast(@area_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Project_Area where project_id = @project_id and area_id = @area_id)
        begin print 'this research area is allready linked to the project.'; return; end
        insert into Project_Area (project_id, area_id) values (@project_id, @area_id);
        print 'added research area ' + cast(@area_id as varchar(10)) + ' to project ' + cast(@project_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while adding the project area: ' + error_message();
    end catch
end;
go

-- AddGIUParticipant
create or alter procedure dbo.AddGIUParticipant
    @academic_id int, @project_id int, @role varchar(50)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from GIU_Academic where person_id = @academic_id)
        begin print 'ID ' + isnull(cast(@academic_id as varchar(10)), 'NULL') + ' isn''t a GIU academic.'; return; end
        if not exists (select 1 from Research_Project where project_id = @project_id)
        begin print 'research project ' + isnull(cast(@project_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @role is null or ltrim(rtrim(@role)) = ''
        begin print 'enter a role first.'; return; end
        if exists (select 1 from GIU_Participates where academic_id = @academic_id and project_id = @project_id)
        begin print 'academic ' + cast(@academic_id as varchar(10)) + ' is allready on project ' + cast(@project_id as varchar(10)) + '.'; return; end
        insert into GIU_Participates (academic_id, project_id, role) values (@academic_id, @project_id, @role);
        print 'added academic ' + cast(@academic_id as varchar(10)) + ' to project ' + cast(@project_id as varchar(10)) + ' as ' + @role ;
    end try
    begin catch
        print 'something went wrong while adding the participant: ' + error_message();
    end catch
end;
go

-- AddProjectDeadline
create or alter procedure dbo.AddProjectDeadline
    @project_id int, @deadline date
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Research_Project where project_id = @project_id)
        begin print 'research project ' + isnull(cast(@project_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @deadline is null
        begin print 'please provide a deadline date.'; return; end
        if exists (select 1 from Project_Deadline where project_id = @project_id and deadline = @deadline)
        begin print 'that deadline is allready recorded for the project.'; return; end
        insert into Project_Deadline (project_id, deadline) values (@project_id, @deadline);
        print 'added deadline ' + convert(varchar(10), @deadline, 120) + ' to project ' + cast(@project_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while adding the deadline: ' + error_message();
    end catch
end;
go

-- RecordResearchOutput
create or alter procedure dbo.RecordResearchOutput
    @project_id int, @type varchar(30), @title varchar(200), @date date,
    @reference varchar(200), @status varchar(30)
as
begin
    set nocount on;
    begin try
        declare @output_id int;
        if not exists (select 1 from Research_Project where project_id = @project_id)
        begin print 'research project ' + isnull(cast(@project_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @type is null or @type not in ('Publication','Deliverable','Dataset','Report')
        begin print 'output type must be Publication, Deliverable, Dataset, or Report.'; return; end
        if @title is null or ltrim(rtrim(@title)) = ''
        begin print 'enter an output title first.'; return; end
        if @date is null
        begin print 'please provide an output date.'; return; end
        set @status = isnull(@status, 'Draft');
        if @status not in ('Draft','Submitted','Under Review','Accepted','Published','Delivered')
        begin print 'status must be Draft, Submitted, Under Review, Accepted, Published, or Delivered'; return; end
        insert into Research_Output (type, title, [date], reference, status, project_id)
        values (@type, @title, @date, @reference, @status, @project_id);
        set @output_id = scope_identity();
        print 'research output recorded! New output ID: ' + cast(@output_id as varchar(10));
    end try
    begin catch
        print 'something went wrrong while recording the output: ' + error_message();
    end catch
end;
go

-- LinkProjectToFunding
create or alter procedure dbo.LinkProjectToFunding
    @project_id int, @fund_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Research_Project where project_id = @project_id)
        begin print 'research project ' + isnull(cast(@project_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Funding_Opportunity where fund_id = @fund_id)
        begin print 'funding opportunity ' + isnull(cast(@fund_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from Project_Targets_Fund where project_id = @project_id and fund_id = @fund_id)
        begin print 'this project allready targets that funding opportunity.'; return; end
        insert into Project_Targets_Fund (project_id, fund_id) values (@project_id, @fund_id);
        print 'project ' + cast(@project_id as varchar(10)) + ' now targets funding opportunity ' + cast(@fund_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while linking funding: ' + error_message();
    end catch
end;
go

-- ViewProjectOutputs
create or alter function dbo.ViewProjectOutputs (@project_id int)
returns table
as
return
(
    select  ro.output_id,
            ro.type,
            ro.title,
            ro.[date],
            ro.reference,
            ro.status
    from Research_Output ro
    where ro.project_id = @project_id
);
go

-- GetMyProjectDeadlines
create or alter function dbo.GetMyProjectDeadlines (@academic_id int, @days_ahead int)
returns table
as
return
(
    select  rp.project_id,
            rp.title as project,
            d.deadline,
            datediff(day, cast(getdate() as date), d.deadline) as days_remaining
    from GIU_Participates gp
    inner join Research_Project rp on rp.project_id = gp.project_id
    inner join Project_Deadline d  on d.project_id = rp.project_id
    where gp.academic_id = @academic_id
      and d.deadline between cast(getdate() as date)
                         and dateadd(day, @days_ahead, cast(getdate() as date))
);
go

-- ViewMyCoordinatedVisits
create or alter function dbo.ViewMyCoordinatedVisits (@coordinator_id int)
returns table
as
return
(
    select  v.visit_id,
            p.full_name as visiting_professor,
            v.start_date,
            v.end_date,
            v.status,
            (select count(*) from Agenda_Item a where a.visit_id = v.visit_id) as number_of_agenda_items
    from Professor_Visit v
    inner join Person p on p.person_id = v.partner_prof_id
    where v.coordinator_id = @coordinator_id
);
go

-- DeclarePartnerInterest
create or alter procedure dbo.DeclarePartnerInterest
    @partner_prof_id int, @area_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Partner_Professor where person_id = @partner_prof_id)
        begin print 'ID ' + isnull(cast(@partner_prof_id as varchar(10)), 'NULL') + ' isn''t a partner professor.'; return; end
        if not exists (select 1 from Research_Area where area_id = @area_id)
        begin print 'research area ' + isnull(cast(@area_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if exists (select 1 from PP_Interest where partner_prof_id = @partner_prof_id and area_id = @area_id)
        begin print 'this research area is allready in your research interests.'; return; end
        insert into PP_Interest (partner_prof_id, area_id) values (@partner_prof_id, @area_id);
        print 'added research area ' + cast(@area_id as varchar(10)) + ' to partner professor ' + cast(@partner_prof_id as varchar(10)) + '''s interests';
    end try
    begin catch
        print 'something went wrong while adding the research interest: ' + error_message();
    end catch
end;
go

-- FindGIUCollaborators
create or alter function dbo.FindGIUCollaborators (@partner_prof_id int)
returns table
as
return
(
    select  ga.person_id as academic_id,
            p.full_name  as giu_academic,
            d.name       as department,
            count(*)     as shared_research_areas
    from PP_Interest pi
    inner join GIU_Interest gi on gi.area_id = pi.area_id
    inner join GIU_Academic ga on ga.person_id = gi.academic_id
    inner join Person p        on p.person_id = ga.person_id
    inner join Department d    on d.dept_id = ga.dept_id
    where pi.partner_prof_id = @partner_prof_id
    group by ga.person_id, p.full_name, d.name
);
go

-- AcceptCoSupervision
create or alter procedure dbo.AcceptCoSupervision
    @opp_id int, @co_supervisor_id int
as
begin
    set nocount on;
    begin try
        declare @current_co int, @status varchar(30);
        if not exists (select 1 from Thesis_Topic where opp_id = @opp_id)
        begin print 'ID ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' isn''t a thesis topic.'; return; end
        if not exists (select 1 from Partner_Professor where person_id = @co_supervisor_id)
        begin print 'ID ' + isnull(cast(@co_supervisor_id as varchar(10)), 'NULL') + ' isn''t a partner professor.'; return; end
        select @current_co = t.co_supervisor_id, @status = o.status
        from Thesis_Topic t inner join Opportunity o on o.opp_id = t.opp_id
        where t.opp_id = @opp_id;
        if @status = 'Cancelled'
        begin print 'the thesis topic is cancelled'; return; end
        if @current_co = @co_supervisor_id
        begin print 'you allready co-supervise thesis topic ' + cast(@opp_id as varchar(10)) + '.'; return; end
        if @current_co is not null
        begin print 'thesis topic ' + cast(@opp_id as varchar(10)) + ' allready has another co-supervisor.'; return; end
        update Thesis_Topic set co_supervisor_id = @co_supervisor_id where opp_id = @opp_id;
        print 'partner professor ' + cast(@co_supervisor_id as varchar(10)) + ' now co-supervises thesis topic ' + cast(@opp_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while accepting co-supervision: ' + error_message();
    end catch
end;
go

-- ViewCoSupervisedTopics
create or alter function dbo.ViewCoSupervisedTopics (@co_supervisor_id int)
returns table
as
return
(
    select  t.opp_id,
            o.title      as topic,
            sp.full_name as giu_supervisor,
            st.full_name as accepted_student,
            s.student_no
    from Thesis_Topic t
    inner join Opportunity o on o.opp_id = t.opp_id
    inner join Person sp     on sp.person_id = t.supervisor_id
    left join Application a  on a.opp_id = t.opp_id and a.status = 'Accepted'
    left join Student s      on s.person_id = a.student_id
    left join Person st      on st.person_id = a.student_id
    where t.co_supervisor_id = @co_supervisor_id
);
go

-- RequestVisit
create or alter procedure dbo.RequestVisit
    @partner_prof_id int, @agreement_id int, @host_faculty_id int,
    @start_date date, @end_date date, @purpose varchar(300)
as
begin
    set nocount on;
    begin try
        declare @visit_id int, @prof_uni int, @agr_uni int, @agr_status varchar(30), @coordinator int;
        select @prof_uni = pd.partner_uni_id
        from Partner_Professor pp inner join Partner_Department pd on pd.pdept_id = pp.pdept_id
        where pp.person_id = @partner_prof_id;
        if @prof_uni is null
        begin print 'ID ' + isnull(cast(@partner_prof_id as varchar(10)), 'NULL') + ' isn''t a partner professor.'; return; end
        select @agr_uni = partner_uni_id, @agr_status = status, @coordinator = coordinator_id
        from Cooperation_Agreement where agreement_id = @agreement_id;
        if @agr_uni is null
        begin print 'agreement ' + isnull(cast(@agreement_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @agr_uni <> @prof_uni
        begin print 'that agreement isn''t with your university'; return; end
        if @agr_status <> 'Active'
        begin print 'the agreement is ' + @agr_status + '—visits can only be requested under an active agreement.'; return; end
        if not exists (select 1 from Faculty where faculty_id = @host_faculty_id)
        begin print 'faculty ' + isnull(cast(@host_faculty_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @start_date is null or @end_date is null or @end_date < @start_date
        begin print 'provide both start and end dates, and make sure the end date isn''t before the start date.'; return; end
        if @start_date < cast(getdate() as date)
        begin print 'a visit can''t be requested for a past date.'; return; end
        if exists (select 1 from Professor_Visit
                   where partner_prof_id = @partner_prof_id and status <> 'Cancelled'
                     and start_date <= @end_date and end_date >= @start_date)
        begin print 'you allready have a visit overlapping these dates'; return; end
        begin transaction;
            insert into Professor_Visit (start_date, end_date, purpose, travel_arr, accommodation_arr, status,
                                         follow_up_report, partner_prof_id, host_faculty_id, coordinator_id, agreement_id)
            values (@start_date, @end_date, @purpose, null, null, 'Requested',
                    null, @partner_prof_id, @host_faculty_id, @coordinator, @agreement_id);
            set @visit_id = scope_identity();
            insert into Notification (message, [timestamp], category, urgency, read_status, recipient_id)
            values (concat('New visit request #', @visit_id, ' from partner professor ', @partner_prof_id,
                           ' (', convert(varchar(10), @start_date, 120), ' to ', convert(varchar(10), @end_date, 120),
                           ') is waiting for your approval.'),
                    getdate(), 'Approval', 'Normal', 0, @coordinator);
        commit transaction;
        print 'visit requested! New visit ID: ' + cast(@visit_id as varchar(10))
              + ' (coordinator: ' + cast(@coordinator as varchar(10)) + ').';
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrong while requesting the visit: ' + error_message();
    end catch
end;
go

-- ViewVisitAgenda
create or alter function dbo.ViewVisitAgenda (@visit_id int)
returns table
as
return
(
    select  a.seq_no,
            a.activity_type,
            a.title,
            a.date_time,
            a.location,
            a.audience
    from Agenda_Item a
    where a.visit_id = @visit_id
);
go

-- JoinResearchProject
create or alter procedure dbo.JoinResearchProject
    @partner_prof_id int, @project_id int, @role varchar(50)
as
begin
    set nocount on;
    begin try
        declare @status varchar(30);
        select @status = status from Research_Project where project_id = @project_id;
        if not exists (select 1 from Partner_Professor where person_id = @partner_prof_id)
        begin print 'ID ' + isnull(cast(@partner_prof_id as varchar(10)), 'NULL') + ' isn''t a partner professor.'; return; end
        if @status is null
        begin print 'research project ' + isnull(cast(@project_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @status in ('Completed','Cancelled')
        begin print 'the project is ' + @status + ' and can''t be joined'; return; end
        if @role is null or ltrim(rtrim(@role)) = ''
        begin print 'enter a role first.'; return; end
        if exists (select 1 from PP_Participates where partner_prof_id = @partner_prof_id and project_id = @project_id)
        begin print 'you''re allready taking part in project ' + cast(@project_id as varchar(10)) + '.'; return; end
        insert into PP_Participates (partner_prof_id, project_id, role) values (@partner_prof_id, @project_id, @role);
        print 'partner professor ' + cast(@partner_prof_id as varchar(10)) + ' joined project ' + cast(@project_id as varchar(10)) + ' as ' + @role + '.';
    end try
    begin catch
        print 'something went wrong while joining the project: ' + error_message();
    end catch
end;
go

-- ViewMyResearchProjects
create or alter function dbo.ViewMyResearchProjects (@partner_prof_id int)
returns table
as
return
(
    select  rp.project_id,
            rp.title as project,
            ppp.role as my_role,
            rp.status,
            (select string_agg(ra.name, ', ')
             from Project_Area pa inner join Research_Area ra on ra.area_id = pa.area_id
             where pa.project_id = rp.project_id) as research_areas,
            (select count(*) from Research_Output ro where ro.project_id = rp.project_id) as number_of_outputs
    from PP_Participates ppp
    inner join Research_Project rp on rp.project_id = ppp.project_id
    where ppp.partner_prof_id = @partner_prof_id
);
go

-- ViewMyUniversityPrograms
create or alter function dbo.ViewMyUniversityPrograms (@partner_prof_id int)
returns table
as
return
(
    select  pd.name as department,
            pg.name as program,
            pg.degree_level,
            (select string_agg(f.name, ', ')
             from Partner_Program_Field ppf inner join Field f on f.field_id = ppf.field_id
             where ppf.pprog_id = pg.pprog_id) as fields
    from Partner_Professor me
    inner join Partner_Department myd on myd.pdept_id = me.pdept_id
    inner join Partner_Department pd  on pd.partner_uni_id = myd.partner_uni_id
    inner join Partner_Program pg     on pg.pdept_id = pd.pdept_id
    where me.person_id = @partner_prof_id
);
go

-- UpdateCompanyProfile
create or alter procedure dbo.UpdateCompanyProfile
    @person_id int, @company_name varchar(150), @sector varchar(100),
    @position varchar(100), @location varchar(100)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Company_Rep where person_id = @person_id)
        begin print 'ID ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' isn''t a company representative.'; return; end
        if @company_name is not null and ltrim(rtrim(@company_name)) = ''
        begin print 'company name can''t be empty'; return; end
        update Company_Rep
        set company_name = isnull(@company_name, company_name),
            sector       = isnull(@sector, sector),
            position     = isnull(@position, position),
            location     = isnull(@location, location)
        where person_id = @person_id;
        print 'updated company details for representative ' + cast(@person_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrong while updating the company profile: ' + error_message();
    end catch
end;
go

-- OfferPlacement
create or alter procedure dbo.OfferPlacement
    @opp_id int, @offered_by_rep_id int
as
begin
    set nocount on;
    begin try
        declare @status varchar(30), @current_rep int;
        select @status = status, @current_rep = offered_by_rep_id from Opportunity where opp_id = @opp_id;
        if @status is null
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if not exists (select 1 from Company_Rep where person_id = @offered_by_rep_id)
        begin print 'ID ' + isnull(cast(@offered_by_rep_id as varchar(10)), 'NULL') + ' isn''t a company representative.'; return; end
        if @status = 'Cancelled'
        begin print 'a cancelled opportunity can''t be offered as a placement.'; return; end
        if @current_rep = @offered_by_rep_id
        begin print 'you allready offer opportunity ' + cast(@opp_id as varchar(10)) + ' as a placement'; return; end
        if @current_rep is not null
        begin print 'opportunity ' + cast(@opp_id as varchar(10)) + ' is allready offered by another company representative.'; return; end
        update Opportunity set offered_by_rep_id = @offered_by_rep_id where opp_id = @opp_id;
        print 'opportunity ' + cast(@opp_id as varchar(10)) + ' is now offered as an industry placement by rep ' + cast(@offered_by_rep_id as varchar(10)) + '.';
    end try
    begin catch
        print 'something went wrrong while offering the placement: ' + error_message();
    end catch
end;
go

-- ViewMyPlacements
create or alter function dbo.ViewMyPlacements (@offered_by_rep_id int)
returns table
as
return
(
    select  o.opp_id,
            o.title as opportunity,
            o.status,
            o.capacity,
            (select count(*) from Application a
             where a.opp_id = o.opp_id and a.status <> 'Withdrawn') as applications,
            (select count(*) from Application a
             where a.opp_id = o.opp_id and a.status = 'Accepted')   as accepted_students
    from Opportunity o
    where o.offered_by_rep_id = @offered_by_rep_id
);
go

-- ViewPlacementApplicants
create or alter function dbo.ViewPlacementApplicants (@opp_id int, @offered_by_rep_id int)
returns table
as
return
(
    select  a.app_id,
            p.full_name as applicant,
            pr.name     as program,
            s.gpa,
            (select string_agg(sk.name, ', ')
             from Student_Skill ss inner join Skill sk on sk.skill_id = ss.skill_id
             where ss.student_id = s.person_id) as skills,
            a.status    as application_status
    from Opportunity o
    inner join Application a on a.opp_id = o.opp_id
    inner join Student s     on s.person_id = a.student_id
    inner join Person p      on p.person_id = s.person_id
    inner join Program pr    on pr.program_id = s.program_id
    where o.opp_id = @opp_id
      and o.offered_by_rep_id = @offered_by_rep_id
);
go

-- GetSkillMatch
create or alter function dbo.GetSkillMatch (@student_id int, @opp_id int)
returns decimal(5,2)
as
begin
    declare @required int, @matched int;
    if not exists (select 1 from Student where person_id = @student_id)
       or not exists (select 1 from Opportunity where opp_id = @opp_id)
        return null;
    select @required = count(*) from Opp_Skill where opp_id = @opp_id;
    if @required = 0
        return 100.00;
    select @matched = count(*)
    from Opp_Skill os
    inner join Student_Skill ss on ss.skill_id = os.skill_id
    where os.opp_id = @opp_id and ss.student_id = @student_id;
    return cast(100.0 * @matched / @required as decimal(5,2));
end;
go

-- ClosePlacement
create or alter procedure dbo.ClosePlacement
    @opp_id int, @offered_by_rep_id int
as
begin
    set nocount on;
    begin try
        declare @status varchar(30), @rep int;
        select @status = status, @rep = offered_by_rep_id from Opportunity where opp_id = @opp_id;
        if @status is null
        begin print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @rep is null or @rep <> @offered_by_rep_id
        begin print 'opportunity ' + cast(@opp_id as varchar(10)) + ' isn''t one of your placements.'; return; end
        if @status <> 'Open'
        begin print 'the placement is allready ' + @status ; return; end
        update Opportunity set status = 'Closed' where opp_id = @opp_id;
        print 'placement ' + cast(@opp_id as varchar(10)) + ' is now closed to new applications.';
    end try
    begin catch
        print 'something went wrong while closing the placement: ' + error_message();
    end catch
end;
go

-- SubmitThesisTopic 
create or alter procedure dbo.SubmitThesisTopic
    @provider_id int, @title varchar(200), @description varchar(1000),
    @app_open_date date, @app_close_date date, @capacity int, @location_mode varchar(30),
    @agreement_id int, @expected_outcomes varchar(500), @funding_info varchar(300),
    @travel_info varchar(300), @accommodation_info varchar(300),
    @supervisor_id int, @co_supervisor_id int
as
begin
    set nocount on;
    begin try
        declare @opp_id int, @rep int;

        if not exists (select 1 from Topic_Provider where person_id = @provider_id)
        begin
            print 'ID ' + isnull(cast(@provider_id as varchar(10)), 'NULL') + ' isn''t registered as a topic provider.';
            return;
        end

        if @title is null or ltrim(rtrim(@title)) = ''
        begin
            print 'enter a title for the thesis topic.';
            return;
        end

        if @app_open_date is null or @app_close_date is null or @app_close_date < @app_open_date
        begin
            print 'provide both application dates, and make sure the closing date isn''t before the opening date.';
            return;
        end

        if @capacity is null or @capacity <= 0
        begin
            print 'capacity needs to be at least 1.';
            return;
        end

        if @location_mode is null or @location_mode not in ('Germany','Egypt','Hybrid','Online')
        begin
            print 'location mode must be one of those Germany, Egypt, Hybrid, or Online.';
            return;
        end

        if @agreement_id is not null and not exists (select 1 from Cooperation_Agreement where agreement_id = @agreement_id)
        begin
            print 'we couldn''t find a cooperation agreement with ID ' + cast(@agreement_id as varchar(10)) + '.';
            return;
        end

        if not exists (select 1 from GIU_Academic where person_id = @supervisor_id)
        begin
            print 'supervisor ID ' + isnull(cast(@supervisor_id as varchar(10)), 'NULL') + ' isn''t listed as a GIU academic.';
            return;
        end

        if @co_supervisor_id is not null and not exists (select 1 from Partner_Professor where person_id = @co_supervisor_id)
        begin
            print 'co-supervisor ID ' + isnull(cast(@co_supervisor_id as varchar(10)), 'NULL') + ' isn''t listed as a partner professor.';
            return;
        end

        -- If a company rep submits a topic, treat it as an industry placement from that company
        select @rep = person_id from Company_Rep where person_id = @provider_id;

        begin transaction;
            insert into Opportunity (title, description, type, status, app_open_date, app_close_date,
                                     capacity, location_mode, agreement_id, offered_by_rep_id)
            values (@title, @description, 'Thesis Topic', 'Open', @app_open_date, @app_close_date,
                    @capacity, @location_mode, @agreement_id, @rep);

            set @opp_id = scope_identity();

            insert into Thesis_Topic (opp_id, expected_outcomes, funding_info, travel_info, accommodation_info,
                                      provider_id, supervisor_id, co_supervisor_id)
            values (@opp_id, @expected_outcomes, @funding_info, @travel_info, @accommodation_info,
                    @provider_id, @supervisor_id, @co_supervisor_id);
        commit transaction;

        print 'Your thesis topic is in! Opportunity ID: ' + cast(@opp_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        print 'something went wrrong while submitting the topic: ' + error_message();
    end catch
end;
go

-- AddThesisArea 
create or alter procedure dbo.AddThesisArea
    @opp_id int, @area_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Thesis_Topic where opp_id = @opp_id)
        begin
            print 'opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' isn''t a thesis topic';
            return;
        end

        if not exists (select 1 from Research_Area where area_id = @area_id)
        begin
            print 'research area ' + isnull(cast(@area_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end

        if exists (select 1 from Thesis_Area where opp_id = @opp_id and area_id = @area_id)
        begin
            print 'this thesis topic is already linked to that research area.';
            return;
        end

        insert into Thesis_Area (opp_id, area_id) values (@opp_id, @area_id);
        print 'linked thesis topic ' + cast(@opp_id as varchar(10)) + ' to research area ' + cast(@area_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while adding the research area: ' + error_message();
    end catch
end;
go

-- UpdateThesisTopic 

create or alter procedure dbo.UpdateThesisTopic
    @opp_id int, @description varchar(1000), @capacity int, @app_close_date date
as
begin
    set nocount on;
    begin try
        declare @open date, @accepted int;

        if not exists (select 1 from Thesis_Topic where opp_id = @opp_id)
        begin
            print 'Opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' isn''t a thesis topic.';
            return;
        end

        if @description is null and @capacity is null and @app_close_date is null
        begin
            print 'Nothing to update. please provide a new description or capacity or closing date.';
            return;
        end

        select @open = app_open_date from Opportunity where opp_id = @opp_id;
        select @accepted = count(*) from Application where opp_id = @opp_id and status = 'Accepted';

        if @capacity is not null and @capacity <= 0
        begin
            print 'Capacity needs to be at least 1';
            return;
        end

        if @capacity is not null and @capacity < @accepted
        begin
            print 'You can''t lower capacity below ' + cast(@accepted as varchar(10)) + ', since that many students are already accepted.';
            return;
        end

        if @app_close_date is not null and @app_close_date < @open
        begin
            print 'The closing date can''t be earlier than the opening date (' + convert(varchar(10), @open, 120) + ')';
            return;
        end

        update Opportunity
        set description    = isnull(@description, description),
            capacity       = isnull(@capacity, capacity),
            app_close_date = isnull(@app_close_date, app_close_date)
        where opp_id = @opp_id;

        print 'thesis topic ' + cast(@opp_id as varchar(10)) + ' has been updated.';
    end try
    begin catch
        print 'something went wrong while updating the topic: ' + error_message();
    end catch
end;
go

-- ViewMySubmittedTopics 
create or alter function dbo.ViewMySubmittedTopics (@provider_id int)
returns table
as
return
(
    select  t.opp_id,
            o.title      as topic,
            o.status,
            sp.full_name as supervisor,
            cp.full_name as co_supervisor,
            (select count(*) from Application a
             where a.opp_id = t.opp_id and a.status <> 'withdrawn') as applications,
            (select count(*) from Application a
             where a.opp_id = t.opp_id and a.status = 'Accepted')   as accepted_students
    from Thesis_Topic t
    inner join Opportunity o on o.opp_id = t.opp_id
    inner join Person sp     on sp.person_id = t.supervisor_id
    left join Person cp      on cp.person_id = t.co_supervisor_id
    where t.provider_id = @provider_id
);
go

-- ViewTopicsWithoutCoSupervisor 
create or alter function dbo.ViewTopicsWithoutCoSupervisor ()
returns table
as
return
(
    select  t.opp_id,
            o.title      as topic,
            pv.full_name as provider,
            sp.full_name as supervisor,
            (select string_agg(ra.name, ', ')
             from Thesis_Area ta inner join Research_Area ra on ra.area_id = ta.area_id
             where ta.opp_id = t.opp_id) as research_areas
    from Thesis_Topic t
    inner join Opportunity o on o.opp_id = t.opp_id
    inner join Person pv     on pv.person_id = t.provider_id
    inner join Person sp     on sp.person_id = t.supervisor_id
    where t.co_supervisor_id is null
      and o.status <> 'cancelled'
);
go


-- ViewMyProfile 
create or alter function dbo.ViewMyProfile (@person_id int)
returns table
as
return
(
    select  p.person_id,
            p.full_name,
            p.email,
            p.phone,
            p.account_status,
            s.student_no,
            s.current_semester,
            s.gpa,
            s.language_level,
            s.cv,
            pr.name         as program,
            pr.degree_level,
            d.name          as department,
            f.name          as faculty
    from Student s
    inner join Person p     on p.person_id = s.person_id
    inner join Program pr   on pr.program_id = s.program_id
    inner join Department d on d.dept_id = pr.dept_id
    inner join Faculty f    on f.faculty_id = d.faculty_id
    where s.person_id = @person_id
);
go

-- ViewMyFields 
create or alter function dbo.ViewMyFields (@person_id int)
returns table
as
return
(
    select  f.field_id,
            f.name as field_name,
            f.description
    from Student s
    inner join Program_Field pf on pf.program_id = s.program_id
    inner join Field f          on f.field_id = pf.field_id
    where s.person_id = @person_id
);
go

-- UpdateStudentProfile 

create or alter procedure dbo.UpdateStudentProfile
    @person_id int, @current_semester int, @language_level varchar(30), @cv varchar(300)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Student where person_id = @person_id)
        begin
            print 'ID ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' isn''t registered as a student';
            return;
        end

        if @current_semester is null and @language_level is null and @cv is null
        begin
            print 'Nothing to update. please enter a new semester, language level, or CV.';
            return;
        end

        if @current_semester is not null and @current_semester not between 1 and 10
        begin
            print 'current semester should be between 1 and 14';
            return;
        end

        update Student
        set current_semester = isnull(@current_semester, current_semester),
            language_level   = isnull(@language_level, language_level),
            cv               = isnull(@cv, cv)
        where person_id = @person_id;

        print 'Updated profile for student ' + cast(@person_id as varchar(10)) ;
    end try
    begin catch
        print 'something went wrong while updating the profile: ' + error_message();
    end catch
end;
go

-- AddInterest 
create or alter procedure dbo.AddInterest
    @person_id int, @interest varchar(100)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Student where person_id = @person_id)
        begin
            print 'ID ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' isn''t registered as a student.';
            return;
        end

        if @interest is null or ltrim(rtrim(@interest)) = ''
        begin
            print 'please enter an interest first.';
            return;
        end

        if exists (select 1 from Student_Interest where person_id = @person_id and interest = @interest)
        begin
            print '"' + @interest + '" is already saved in your interests.';
            return;
        end

        insert into Student_Interest (person_id, interest) values (@person_id, @interest);
        print 'Added "' + @interest + '" to student ' + cast(@person_id as varchar(10)) + '''s interests.';
    end try
    begin catch
        print 'Something went wrong while adding the interest: ' + error_message();
    end catch
end;
go

-- AddCompletedCourse 
create or alter procedure dbo.AddCompletedCourse
    @student_id int, @course_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Student where person_id = @student_id)
        begin
            print 'ID ' + isnull(cast(@student_id as varchar(10)), 'NULL') + ' isn''t registered as a student.';
            return;
        end

        if not exists (select 1 from Course where course_id = @course_id)
        begin
            print 'Course ' + isnull(cast(@course_id as varchar(10)), 'NULL') + ' doesn''t exist';
            return;
        end

        if exists (select 1 from Completed_Course where student_id = @student_id and course_id = @course_id)
        begin
            print 'You''ve already marked this course as completed.';
            return;
        end

        insert into Completed_Course (student_id, course_id) values (@student_id, @course_id);
        print 'Marked course ' + cast(@course_id as varchar(10)) + ' as completed for student ' + cast(@student_id as varchar(10)) ;
    end try
    begin catch
        print 'Something went wrong while recording the course: ' + error_message();
    end catch
end;
go

-- AddMySkill 
create or alter procedure dbo.AddMySkill
    @student_id int, @skill_id int
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from Student where person_id = @student_id)
        begin
            print 'ID ' + isnull(cast(@student_id as varchar(10)), 'NULL') + ' isn''t registered as a student.';
            return;
        end

        if not exists (select 1 from Skill where skill_id = @skill_id)
        begin
            print 'Skill ' + isnull(cast(@skill_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end

        if exists (select 1 from Student_Skill where student_id = @student_id and skill_id = @skill_id)
        begin
            print 'This skill is already on your profile.';
            return;
        end

        insert into Student_Skill (student_id, skill_id) values (@student_id, @skill_id);
        print 'Added skill ' + cast(@skill_id as varchar(10)) + ' for student ' + cast(@student_id as varchar(10)) + '.';
    end try
    begin catch
        print 'Something went wrong while adding the skill: ' + error_message();
    end catch
end;
go

-- BrowseOpenOpportunities 
create or alter function dbo.BrowseOpenOpportunities (@type varchar(30))
returns table
as
return
(
    select  o.opp_id,
            o.title          as opportunity,
            o.type,
            o.location_mode,
            o.app_close_date as closing_date,
            dbo.GetRemainingCapacity(o.opp_id) as remaining_seats
    from Opportunity o
    where o.status = 'open'
      and cast(getdate() as date) between o.app_open_date and o.app_close_date
      and (@type is null or o.type = @type)
);
go

-- ViewOpportunityDetails 
create or alter function dbo.ViewOpportunityDetails (@opp_id int)
returns table
as
return
(
    select  o.opp_id,
            o.title,
            o.description,
            o.type,
            o.status,
            o.app_open_date,
            o.app_close_date,
            o.capacity,
            dbo.GetRemainingCapacity(o.opp_id) as remaining_seats,
            o.location_mode,
            ca.title                           as agreement,
            cr.company_name                    as offered_by_company,
            -- Thesis topic details
            t.expected_outcomes,
            t.funding_info,
            t.travel_info,
            t.accommodation_info,
            sup.full_name                      as supervisor,
            cos.full_name                      as co_supervisor,
            -- Short or mobility program details
            coalesce(sp.duration, mp.duration) as duration,
            sp.location,
            sp.hosting_arrangements,
            mp.mobility_type,
            snd.name                           as sending_university,
            coalesce(hs.name, hm.name)         as host_university,
            -- Requirements & key dates
            (select string_agg(f.name, ', ')
             from Opp_Field x inner join Field f on f.field_id = x.field_id
             where x.opp_id = o.opp_id) as fields,
            (select string_agg(pr.name, ', ')
             from Opp_Eligible_Program x inner join Program pr on pr.program_id = x.program_id
             where x.opp_id = o.opp_id) as eligible_programs,
            (select string_agg(concat(c.code, ' ', c.title), ', ')
             from Opp_Prereq_Course x inner join Course c on c.course_id = x.course_id
             where x.opp_id = o.opp_id) as prerequisite_courses,
            (select string_agg(sk.name, ', ')
             from Opp_Skill x inner join Skill sk on sk.skill_id = x.skill_id
             where x.opp_id = o.opp_id) as required_skills,
            (select string_agg(x.language_req, ', ')
             from Opp_Language_Req x
             where x.opp_id = o.opp_id) as language_requirements,
            (select string_agg(convert(varchar(10), x.relevant_date, 120), ', ')
             from Opp_Relevant_Date x
             where x.opp_id = o.opp_id) as relevant_dates
    from Opportunity o
    left join Cooperation_Agreement ca on ca.agreement_id = o.agreement_id
    left join Company_Rep cr           on cr.person_id = o.offered_by_rep_id
    left join Thesis_Topic t           on t.opp_id = o.opp_id
    left join Person sup               on sup.person_id = t.supervisor_id
    left join Person cos               on cos.person_id = t.co_supervisor_id
    left join Short_Program sp         on sp.opp_id = o.opp_id
    left join University hs            on hs.uni_id = sp.host_uni_id
    left join Mobility_Program mp      on mp.opp_id = o.opp_id
    left join University snd           on snd.uni_id = mp.sending_uni_id
    left join University hm            on hm.uni_id = mp.host_uni_id
    where o.opp_id = @opp_id
);
go

-- ViewEligibleOpportunities 
create or alter function dbo.ViewEligibleOpportunities (@student_id int)
returns table
as
return
(
    select  o.opp_id,
            o.title          as opportunity,
            o.type,
            o.location_mode,
            o.app_close_date as closing_date,
            dbo.GetRemainingCapacity(o.opp_id) as remaining_seats
    from Opportunity o
    where o.status = 'open'
      and cast(getdate() as date) between o.app_open_date and o.app_close_date
      and dbo.CheckEligibility(@student_id, o.opp_id) = 1
);
go

-- ViewMissingRequirements 
create or alter function dbo.ViewMissingRequirements (@student_id int, @opp_id int)
returns table
as
return
(
    select  'course' as requirement_type,
            concat(c.code, ' - ', c.title) as missing_requirement
    from Opp_Prereq_Course oc
    inner join Course c on c.course_id = oc.course_id
    where oc.opp_id = @opp_id
      and exists (select 1 from Student where person_id = @student_id)
      and not exists (select 1 from Completed_Course cc
                      where cc.student_id = @student_id and cc.course_id = oc.course_id)
    union all
    select  'skill',
            sk.name
    from Opp_Skill os
    inner join Skill sk on sk.skill_id = os.skill_id
    where os.opp_id = @opp_id
      and exists (select 1 from Student where person_id = @student_id)
      and not exists (select 1 from Student_Skill ss
                      where ss.student_id = @student_id and ss.skill_id = os.skill_id)
);
go

 -- RecommendThesisTopics 

create or alter function dbo.RecommendThesisTopics (@student_id int)
returns table
as
return
(
    select  rank() over (order by fm.matched_fields + sm.matched_skills desc) as recommendation_rank,
            o.opp_id,
            o.title          as thesis_topic,
            o.app_close_date as closing_date,
            fm.matched_fields,
            sm.matched_skills,
            fm.matched_fields + sm.matched_skills as match_score
    from Opportunity o
    inner join Thesis_Topic t on t.opp_id = o.opp_id
    cross apply (
        select count(*) as matched_fields
        from (select x.field_id from Opp_Field x where x.opp_id = o.opp_id
              union
              select ra.field_id
              from Thesis_Area ta inner join Research_Area ra on ra.area_id = ta.area_id
              where ta.opp_id = o.opp_id) tf
        inner join Program_Field pf on pf.field_id = tf.field_id
        inner join Student s        on s.program_id = pf.program_id
        where s.person_id = @student_id
    ) fm
    cross apply (
        select count(*) as matched_skills
        from Opp_Skill os
        inner join Student_Skill ss on ss.skill_id = os.skill_id
        where os.opp_id = o.opp_id and ss.student_id = @student_id
    ) sm
    where o.status = 'open'
      and cast(getdate() as date) between o.app_open_date and o.app_close_date
      and fm.matched_fields + sm.matched_skills > 0
);
go

-- SubmitApplication 
create or alter procedure dbo.SubmitApplication
    @student_id int, @opp_id int, @info varchar(500)
as
begin
    set nocount on;
    begin try
        declare @app_id int, @status varchar(30), @open date, @close date, @type varchar(30),
                @account varchar(20), @today date = cast(getdate() as date);

        select @account = p.account_status
        from Student s inner join Person p on p.person_id = s.person_id
        where s.person_id = @student_id;

        if @account is null
        begin
            print 'ID ' + isnull(cast(@student_id as varchar(10)), 'NULL') + ' isn''t registered as a student.';
            return;
        end

        if @account <> 'Active'
        begin
            print 'Your account is currently ' + @account + '—only active students can submit applications.';
            return;
        end

        select @status = status, @open = app_open_date, @close = app_close_date, @type = type
        from Opportunity where opp_id = @opp_id;

        if @status is null
        begin
            print 'Opportunity ' + isnull(cast(@opp_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end

        if @status <> 'Open' or @today not between @open and @close
        begin
            print 'Applications aren''t open right now for opportunity ' + cast(@opp_id as varchar(10))
                + ' (window: ' + convert(varchar(10), @open, 120) + ' to ' + convert(varchar(10), @close, 120)
                + ', status: ' + @status + ').';
            return;
        end

        if exists (select 1 from Application where student_id = @student_id and opp_id = @opp_id and status <> 'Withdrawn')
        begin
            print 'You''ve already applied to opportunity ' + cast(@opp_id as varchar(10)) + '.';
            return;
        end

        if dbo.CheckEligibility(@student_id, @opp_id) = 0
        begin
            print 'You don''t meet the eligibility requirements for oportunity ' + cast(@opp_id as varchar(10))
                + ' yet (check ViewMissingRequirements to see what''s needed).';
            return;
        end

        if @type = 'Thesis Topic' and dbo.HasAcceptedThesis(@student_id) = 1
        begin
            print 'You already have an accepted thesis topic, so you can''t apply to another one.';
            return;
        end

        if dbo.GetRemainingCapacity(@opp_id) <= 0
        begin
            print 'All seats for opportunity ' + cast(@opp_id as varchar(10)) + ' are full.';
            return;
        end

        insert into Application (app_date, status, decision_date, info, student_id, opp_id)
        values (@today, 'Pending', null, @info, @student_id, @opp_id);

        set @app_id = scope_identity();
        print 'Application submitted! Application ID: ' + cast(@app_id as varchar(10));
    end try
    begin catch
        print 'Something went wrong while submitting your application: ' + error_message();
    end catch
end;
go

-- UploadApplicationDocument 
create or alter procedure dbo.UploadApplicationDocument
    @app_id int, @doc_type varchar(50), @file_ref varchar(300)
as
begin
    set nocount on;
    begin try
        declare @status varchar(20);
        select @status = status from Application where app_id = @app_id;

        if @status is null
        begin
            print 'Application ' + isnull(cast(@app_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end

        if @status <> 'Pending'
        begin
            print 'You can only upload documents while an application is pending (current status: ' + @status + ')';
            return;
        end

        if @doc_type is null or @doc_type not in ('CV','Transcript','Motivation Letter','Language Certificate','Recommendation Letter','Passport','Other')
        begin
            print 'Document type must be one of: CV, Transcript, Motivation Letter, Language Certificate, Recommendation Letter, Passport, or Other.';
            return;
        end

        if @file_ref is null or ltrim(rtrim(@file_ref)) = ''
        begin
            print 'Please include a file reference.';
            return;
        end

        if exists (select 1 from Application_Document where app_id = @app_id and doc_type = @doc_type)
        begin
            print 'A ' + @doc_type + ' has already been uploaded for application ' + cast(@app_id as varchar(10)) ;
            return;
        end

        insert into Application_Document (app_id, doc_type, file_ref, upload_date)
        values (@app_id, @doc_type, @file_ref, cast(getdate() as date));

        print 'Uploaded ' + @doc_type + ' for application ' + cast(@app_id as varchar(10)) ;
    end try
    begin catch
        print 'Something went wrong while uploading the document: ' + error_message();
    end catch
end;
go

-- WithdrawApplication
create or alter procedure dbo.WithdrawApplication
    @app_id int, @student_id int
as
begin
    set nocount on;
    begin try
        declare @status varchar(20), @owner int;
        select @status = status, @owner = student_id from Application where app_id = @app_id;

        if @status is null
        begin
            print 'Application ' + isnull(cast(@app_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end

        if @owner <> @student_id or @student_id is null
        begin
            print 'Application ' + cast(@app_id as varchar(10)) + ' doesn''t belong to student ' + isnull(cast(@student_id as varchar(10)), 'NULL') + '.';
            return;
        end

        if @status <> 'Pending'
        begin
            print 'Only pending applications can be withdrawn (current status: ' + @status + ')';
            return;
        end

        update Application set status = 'Withdrawn' where app_id = @app_id;
        print 'Application ' + cast(@app_id as varchar(10)) + ' has been withdrawn.';
    end try
    begin catch
        print 'Something went wrong while withdrawing the application: ' + error_message();
    end catch
end;
go

-- ViewMyApplications 
create or alter function dbo.ViewMyApplications (@student_id int)
returns table
as
return
(
    select  a.app_id,
            o.title as opportunity,
            o.type,
            a.app_date,
            a.status,
            a.decision_date,
            ni.next_interview
    from Application a
    inner join Opportunity o on o.opp_id = a.opp_id
    outer apply (
        select top (1) cast(i.[date] as datetime) + cast(i.[time] as datetime) as next_interview
        from Interview i
        where i.app_id = a.app_id
          and i.[date] >= cast(getdate() as date)
          and i.outcome = 'Scheduled'
        order by i.[date], i.[time]
    ) ni
    where a.student_id = @student_id
);
go

-- ViewMyInterviews 
create or alter function dbo.ViewMyInterviews (@student_id int)
returns table
as
return
(
    select  i.interview_id,
            o.title as opportunity,
            i.[date] as interview_date,
            i.[time] as interview_time,
            i.location_mode as mode,
            i.outcome,
            case when i.[date] >= cast(getdate() as date) then 'Upcoming' else 'Past' end as timing
    from Interview i
    inner join Application a on a.app_id = i.app_id
    inner join Opportunity o on o.opp_id = a.opp_id
    where a.student_id = @student_id
);
go

-- 8.17 HasAcceptedThesis: defined in section 0 (shared objects). 

-- ViewMyParticipations 
create or alter function dbo.ViewMyParticipations (@student_id int)
returns table
as
return
(
    select  pa.part_id,
            o.title as opportunity,
            case when m.part_id is not null then 'Mobility'
                 when pp.part_id is not null then 'Program Participation'
                 else 'Participation' end as participation_type,
            pa.start_date,
            pa.end_date,
            pa.status as current_status
    from Participation pa
    inner join Application a           on a.app_id = pa.app_id
    inner join Opportunity o           on o.opp_id = a.opp_id
    left join Mobility m               on m.part_id = pa.part_id
    left join Program_Participation pp on pp.part_id = pa.part_id
    where a.student_id = @student_id
);
go

-- ViewMyCourseEquivalencies 
create or alter function dbo.ViewMyCourseEquivalencies (@student_id int)
returns table
as
return
(
    select  ce.part_id,
            ce.host_course_title as host_course,
            ce.host_credits,
            concat(c.code, ' - ', c.title) as giu_course,
            ce.transferred_credits,
            ce.approval_status
    from Course_Equivalency ce
    inner join Participation pa on pa.part_id = ce.part_id
    inner join Application a    on a.app_id = pa.app_id
    inner join Course c         on c.course_id = ce.giu_course_id
    where a.student_id = @student_id
);
go

-- BrowseFunding 
create or alter function dbo.BrowseFunding (@type varchar(30))
returns table
as
return
(
    select  f.fund_id,
            f.name,
            f.agency,
            f.type,
            f.amount,
            f.deadline,
            f.eligibility_conditions,
            f.status
    from Funding_Opportunity f
    where f.status = 'open'
      and (f.deadline is null or f.deadline >= cast(getdate() as date))
      and (@type is null or f.type = @type)
);
go

-- 8.21 NotifyApplicationStatus: defined in section 0 (shared objects).



-- ViewMyNotifications 
create or alter function dbo.ViewMyNotifications (@recipient_id int, @unread_only bit)
returns table
as
return
(
    select  n.notif_id,
            n.message,
            n.[timestamp],
            n.category,
            n.urgency,
            n.read_status
    from Notification n
    where n.recipient_id = @recipient_id
      and (isnull(@unread_only, 0) = 0 or n.read_status = 0)
);
go

-- GetUnreadCount 
create or alter function dbo.GetUnreadCount (@recipient_id int)
returns int
as
begin
    if not exists (select 1 from Person where person_id = @recipient_id)
        return null;
    return (select count(*) from Notification
            where recipient_id = @recipient_id and read_status = 0);
end;
go

-- MarkNotificationRead 
create or alter procedure dbo.MarkNotificationRead
    @notif_id int, @recipient_id int
as
begin
    set nocount on;
    begin try
        declare @owner int, @read bit;
        select @owner = recipient_id, @read = read_status from Notification where notif_id = @notif_id;

        if @owner is null
        begin
            print 'notification ' + isnull(cast(@notif_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end

        if @recipient_id is null or @owner <> @recipient_id
        begin
            print 'Notification ' + cast(@notif_id as varchar(10)) + ' doesn''t belong to user ' + isnull(cast(@recipient_id as varchar(10)), 'NULL') + '.';
            return;
        end

        if @read = 1
        begin
            print 'Notification ' + cast(@notif_id as varchar(10)) + ' is allready marked as read.';
            return;
        end

        update Notification set read_status = 1 where notif_id = @notif_id;
        print 'Marked notification ' + cast(@notif_id as varchar(10)) + ' as read';
    end try
    begin catch
        print 'Something went wrong while updating the notification: ' + error_message();
    end catch
end;
go

-- MarkAllNotificationsRead 
create or alter procedure dbo.MarkAllNotificationsRead
    @recipient_id int
as
begin
    set nocount on;
    begin try
        declare @updated int;

        if not exists (select 1 from Person where person_id = @recipient_id)
        begin
            print 'user ' + isnull(cast(@recipient_id as varchar(10)), 'NULL') + ' doesn''t exist.';
            return;
        end

        update Notification
        set read_status = 1
        where recipient_id = @recipient_id and read_status = 0;

        set @updated = @@rowcount;
        print 'marked ' + cast(@updated as varchar(10)) + ' notification(s) as read for user ' + cast(@recipient_id as varchar(10)) + '.';
    end try
    begin catch
        print 'Something went wrong while marking notifications as read: ' + error_message();
    end catch
end;
go



















-- RegisterSystemAdmin
create or alter procedure dbo.RegisterSystemAdmin
    @full_name      varchar(150),
    @email          varchar(150),
    @phone          varchar(30),
    @password_hash  varchar(512),
    @new_person_id  int output
as
begin
    set nocount on;
    set @new_person_id = null;
    begin try
        if @full_name is null or ltrim(rtrim(@full_name)) = '' or @email is null or ltrim(rtrim(@email)) = ''
        begin print 'full name and email are required.'; return; end
        if @email not like '%_@_%._%'
        begin print 'the email address "' + @email + '" isn''t valid. Use the format name@domain.com'; return; end
        if exists (select 1 from Person where email = @email)
        begin print 'an account with the email "' + @email + '" allready exists. Log in instead or use another email.'; return; end
        if @password_hash is null or len(@password_hash) = 0
        begin print 'a password is required.'; return; end

        begin transaction;
            insert into Person (full_name, email, phone, account_status)
            values (@full_name, @email, @phone, 'Active');
            set @new_person_id = scope_identity();
            insert into System_Admin (person_id) values (@new_person_id);
            insert into User_Account (person_id, password_hash) values (@new_person_id, @password_hash);
        commit transaction;
        print 'system admin account created! New person ID: ' + cast(@new_person_id as varchar(10));
    end try
    begin catch
        if @@trancount > 0 rollback transaction;
        set @new_person_id = null;
        print 'something went wrrong while registering the admin: ' + error_message();
    end catch
end;
go


-- SetAccountPassword
create or alter procedure dbo.SetAccountPassword
    @person_id      int,
    @password_hash  varchar(512),
    @success        bit output
as
begin
    set nocount on;
    set @success = 0;
    begin try
        if not exists (select 1 from Person where person_id = @person_id)
        begin print 'person ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' doesn''t exist.'; return; end
        if @password_hash is null or len(@password_hash) = 0
        begin print 'a password is required'; return; end

        if exists (select 1 from User_Account where person_id = @person_id)
            update User_Account set password_hash = @password_hash where person_id = @person_id;
        else
            insert into User_Account (person_id, password_hash) values (@person_id, @password_hash);

        set @success = 1;
        print 'password set for person ' + cast(@person_id as varchar(10)) ;
    end try
    begin catch
        set @success = 0;
        print 'something went wrong while setting the password: ' + error_message();
    end catch
end;
go

-- UserLogin
create or alter procedure dbo.UserLogin
    @email varchar(150)
as
begin
    set nocount on;
    select  p.person_id,
            p.full_name,
            p.email,
            p.account_status,
            ua.password_hash,
            ua.profile_picture,
            cast(case when sa.person_id is not null then 1 else 0 end as bit) as is_system_admin,
            cast(case when s.person_id  is not null then 1 else 0 end as bit) as is_student,
            cast(case when g.person_id  is not null then 1 else 0 end as bit) as is_giu_academic,
            cast(case when pp.person_id is not null then 1 else 0 end as bit) as is_partner_professor,
            cast(case when c.person_id  is not null then 1 else 0 end as bit) as is_company_rep,
            cast(case when tp.person_id is not null then 1 else 0 end as bit) as is_topic_provider,
            iv.interviewer_id
    from Person p
    left join User_Account ua      on ua.person_id = p.person_id
    left join System_Admin sa      on sa.person_id = p.person_id
    left join Student s            on s.person_id  = p.person_id
    left join GIU_Academic g       on g.person_id  = p.person_id
    left join Partner_Professor pp on pp.person_id = p.person_id
    left join Company_Rep c        on c.person_id  = p.person_id
    left join Topic_Provider tp    on tp.person_id = p.person_id
    left join Interviewer iv       on iv.person_id = p.person_id
    where p.email = @email;
end;
go

-- UpdateProfilePicture
create or alter procedure dbo.UpdateProfilePicture
    @person_id        int,
    @profile_picture  varchar(300)
as
begin
    set nocount on;
    begin try
        if not exists (select 1 from User_Account where person_id = @person_id)
        begin print 'person ' + isnull(cast(@person_id as varchar(10)), 'NULL') + ' has no account'; return; end
        update User_Account set profile_picture = @profile_picture where person_id = @person_id;
        print 'profile picture updated.';
    end try
    begin catch
        print 'something went wrong while updating the profile picture: ' + error_message();
    end catch
end;
go

print 'all stored procedures and functions are ready to go.';
go