using System;
using System.Collections.Generic;
using GIUGermanyConnect.Web.Models.Db;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Data;

public partial class GiuConnectContext : DbContext
{
    public GiuConnectContext(DbContextOptions<GiuConnectContext> options)
        : base(options)
    {
    }

    public virtual DbSet<AgendaItem> AgendaItems { get; set; }

    public virtual DbSet<Application> Applications { get; set; }

    public virtual DbSet<ApplicationDocument> ApplicationDocuments { get; set; }

    public virtual DbSet<CompanyRep> CompanyReps { get; set; }

    public virtual DbSet<CooperationAgreement> CooperationAgreements { get; set; }

    public virtual DbSet<Course> Courses { get; set; }

    public virtual DbSet<CourseEquivalency> CourseEquivalencies { get; set; }

    public virtual DbSet<Department> Departments { get; set; }

    public virtual DbSet<Faculty> Faculties { get; set; }

    public virtual DbSet<Field> Fields { get; set; }

    public virtual DbSet<FundingOpportunity> FundingOpportunities { get; set; }

    public virtual DbSet<GeneralMoU> GeneralMoUs { get; set; }

    public virtual DbSet<Giu> Gius { get; set; }

    public virtual DbSet<GiuAcademic> GiuAcademics { get; set; }

    public virtual DbSet<GiuParticipate> GiuParticipates { get; set; }

    public virtual DbSet<Interview> Interviews { get; set; }

    public virtual DbSet<Interviewer> Interviewers { get; set; }

    public virtual DbSet<MobAgrSemester> MobAgrSemesters { get; set; }

    public virtual DbSet<Mobility> Mobilities { get; set; }

    public virtual DbSet<MobilityAgreement> MobilityAgreements { get; set; }

    public virtual DbSet<MobilityProgram> MobilityPrograms { get; set; }

    public virtual DbSet<Notification> Notifications { get; set; }

    public virtual DbSet<OppLanguageReq> OppLanguageReqs { get; set; }

    public virtual DbSet<OppRelevantDate> OppRelevantDates { get; set; }

    public virtual DbSet<Opportunity> Opportunities { get; set; }

    public virtual DbSet<Participation> Participations { get; set; }

    public virtual DbSet<PartnerDepartment> PartnerDepartments { get; set; }

    public virtual DbSet<PartnerProfessor> PartnerProfessors { get; set; }

    public virtual DbSet<PartnerProgram> PartnerPrograms { get; set; }

    public virtual DbSet<PartnerUniversity> PartnerUniversities { get; set; }

    public virtual DbSet<Person> People { get; set; }

    public virtual DbSet<PpParticipate> PpParticipates { get; set; }

    public virtual DbSet<ProfessorVisit> ProfessorVisits { get; set; }

    public virtual DbSet<Program> Programs { get; set; }

    public virtual DbSet<ProgramParticipation> ProgramParticipations { get; set; }

    public virtual DbSet<ProjectDeadline> ProjectDeadlines { get; set; }

    public virtual DbSet<ResearchAgreement> ResearchAgreements { get; set; }

    public virtual DbSet<ResearchArea> ResearchAreas { get; set; }

    public virtual DbSet<ResearchOutput> ResearchOutputs { get; set; }

    public virtual DbSet<ResearchProject> ResearchProjects { get; set; }

    public virtual DbSet<ShortProgram> ShortPrograms { get; set; }

    public virtual DbSet<Skill> Skills { get; set; }

    public virtual DbSet<Student> Students { get; set; }

    public virtual DbSet<StudentInterest> StudentInterests { get; set; }

    public virtual DbSet<SystemAdmin> SystemAdmins { get; set; }

    public virtual DbSet<ThesisTopic> ThesisTopics { get; set; }

    public virtual DbSet<TopicProvider> TopicProviders { get; set; }

    public virtual DbSet<University> Universities { get; set; }

    public virtual DbSet<UserAccount> UserAccounts { get; set; }

    public virtual DbSet<VisitOutcome> VisitOutcomes { get; set; }

    public virtual DbSet<VwPartnerOpportunity> VwPartnerOpportunities { get; set; }

    public virtual DbSet<VwPartnerProject> VwPartnerProjects { get; set; }

    public virtual DbSet<VwPartnerVisit> VwPartnerVisits { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<AgendaItem>(entity =>
        {
            entity.HasKey(e => new { e.VisitId, e.SeqNo });

            entity.ToTable("Agenda_Item");

            entity.Property(e => e.VisitId).HasColumnName("visit_id");
            entity.Property(e => e.SeqNo).HasColumnName("seq_no");
            entity.Property(e => e.ActivityType)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("activity_type");
            entity.Property(e => e.Audience)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("audience");
            entity.Property(e => e.DateTime)
                .HasColumnType("datetime")
                .HasColumnName("date_time");
            entity.Property(e => e.Location)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("location");
            entity.Property(e => e.Title)
                .HasMaxLength(200)
                .IsUnicode(false)
                .HasColumnName("title");

            entity.HasOne(d => d.Visit).WithMany(p => p.AgendaItems)
                .HasForeignKey(d => d.VisitId)
                .HasConstraintName("FK_Agenda_Item_Professor_Visit");
        });

        modelBuilder.Entity<Application>(entity =>
        {
            entity.HasKey(e => e.AppId);

            entity.ToTable("Application");

            entity.Property(e => e.AppId).HasColumnName("app_id");
            entity.Property(e => e.AppDate)
                .HasDefaultValueSql("(CONVERT([date],getdate()))")
                .HasColumnName("app_date");
            entity.Property(e => e.DecisionDate).HasColumnName("decision_date");
            entity.Property(e => e.Info)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("info");
            entity.Property(e => e.OppId).HasColumnName("opp_id");
            entity.Property(e => e.Status)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("Pending")
                .HasColumnName("status");
            entity.Property(e => e.StudentId).HasColumnName("student_id");

            entity.HasOne(d => d.Opp).WithMany(p => p.Applications)
                .HasForeignKey(d => d.OppId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Application_Opportunity");

            entity.HasOne(d => d.Student).WithMany(p => p.Applications)
                .HasForeignKey(d => d.StudentId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Application_Student");
        });

        modelBuilder.Entity<ApplicationDocument>(entity =>
        {
            entity.HasKey(e => new { e.AppId, e.DocType });

            entity.ToTable("Application_Document");

            entity.Property(e => e.AppId).HasColumnName("app_id");
            entity.Property(e => e.DocType)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("doc_type");
            entity.Property(e => e.FileRef)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("file_ref");
            entity.Property(e => e.UploadDate)
                .HasDefaultValueSql("(CONVERT([date],getdate()))")
                .HasColumnName("upload_date");

            entity.HasOne(d => d.App).WithMany(p => p.ApplicationDocuments)
                .HasForeignKey(d => d.AppId)
                .HasConstraintName("FK_Application_Document_Application");
        });

        modelBuilder.Entity<CompanyRep>(entity =>
        {
            entity.HasKey(e => e.PersonId);

            entity.ToTable("Company_Rep");

            entity.Property(e => e.PersonId)
                .ValueGeneratedNever()
                .HasColumnName("person_id");
            entity.Property(e => e.CompanyName)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("company_name");
            entity.Property(e => e.Location)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("location");
            entity.Property(e => e.Position)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("position");
            entity.Property(e => e.Sector)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("sector");

            entity.HasOne(d => d.Person).WithOne(p => p.CompanyRep)
                .HasForeignKey<CompanyRep>(d => d.PersonId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Company_Rep_Person");
        });

        modelBuilder.Entity<CooperationAgreement>(entity =>
        {
            entity.HasKey(e => e.AgreementId);

            entity.ToTable("Cooperation_Agreement");

            entity.Property(e => e.AgreementId).HasColumnName("agreement_id");
            entity.Property(e => e.CoordinatorId).HasColumnName("coordinator_id");
            entity.Property(e => e.EndDate).HasColumnName("end_date");
            entity.Property(e => e.PartnerUniId).HasColumnName("partner_uni_id");
            entity.Property(e => e.Scope)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("scope");
            entity.Property(e => e.StartDate).HasColumnName("start_date");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Active")
                .HasColumnName("status");
            entity.Property(e => e.Title)
                .HasMaxLength(200)
                .IsUnicode(false)
                .HasColumnName("title");

            entity.HasOne(d => d.Coordinator).WithMany(p => p.CooperationAgreements)
                .HasForeignKey(d => d.CoordinatorId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Cooperation_Agreement_GIU_Academic");

            entity.HasOne(d => d.PartnerUni).WithMany(p => p.CooperationAgreements)
                .HasForeignKey(d => d.PartnerUniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Cooperation_Agreement_Partner_University");
        });

        modelBuilder.Entity<Course>(entity =>
        {
            entity.ToTable("Course");

            entity.HasIndex(e => e.Code, "UQ_Course_code").IsUnique();

            entity.Property(e => e.CourseId).HasColumnName("course_id");
            entity.Property(e => e.Code)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("code");
            entity.Property(e => e.CreditHours).HasColumnName("credit_hours");
            entity.Property(e => e.Level).HasColumnName("level");
            entity.Property(e => e.ProgramId).HasColumnName("program_id");
            entity.Property(e => e.Title)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("title");

            entity.HasOne(d => d.Program).WithMany(p => p.Courses)
                .HasForeignKey(d => d.ProgramId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Course_Program");

            entity.HasMany(d => d.Courses).WithMany(p => p.PrereqCourses)
                .UsingEntity<Dictionary<string, object>>(
                    "Prerequisite",
                    r => r.HasOne<Course>().WithMany()
                        .HasForeignKey("CourseId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Prerequisite_Course"),
                    l => l.HasOne<Course>().WithMany()
                        .HasForeignKey("PrereqCourseId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Prerequisite_PrereqCourse"),
                    j =>
                    {
                        j.HasKey("CourseId", "PrereqCourseId");
                        j.ToTable("Prerequisite");
                        j.IndexerProperty<int>("CourseId").HasColumnName("course_id");
                        j.IndexerProperty<int>("PrereqCourseId").HasColumnName("prereq_course_id");
                    });

            entity.HasMany(d => d.PrereqCourses).WithMany(p => p.Courses)
                .UsingEntity<Dictionary<string, object>>(
                    "Prerequisite",
                    r => r.HasOne<Course>().WithMany()
                        .HasForeignKey("PrereqCourseId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Prerequisite_PrereqCourse"),
                    l => l.HasOne<Course>().WithMany()
                        .HasForeignKey("CourseId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Prerequisite_Course"),
                    j =>
                    {
                        j.HasKey("CourseId", "PrereqCourseId");
                        j.ToTable("Prerequisite");
                        j.IndexerProperty<int>("CourseId").HasColumnName("course_id");
                        j.IndexerProperty<int>("PrereqCourseId").HasColumnName("prereq_course_id");
                    });
        });

        modelBuilder.Entity<CourseEquivalency>(entity =>
        {
            entity.HasKey(e => new { e.PartId, e.HostCourseTitle });

            entity.ToTable("Course_Equivalency");

            entity.Property(e => e.PartId).HasColumnName("part_id");
            entity.Property(e => e.HostCourseTitle)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("host_course_title");
            entity.Property(e => e.ApprovalStatus)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Pending")
                .HasColumnName("approval_status");
            entity.Property(e => e.GiuCourseId).HasColumnName("giu_course_id");
            entity.Property(e => e.HostCredits)
                .HasColumnType("decimal(4, 1)")
                .HasColumnName("host_credits");
            entity.Property(e => e.TransferredCredits)
                .HasColumnType("decimal(4, 1)")
                .HasColumnName("transferred_credits");

            entity.HasOne(d => d.GiuCourse).WithMany(p => p.CourseEquivalencies)
                .HasForeignKey(d => d.GiuCourseId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Course_Equivalency_Course");

            entity.HasOne(d => d.Part).WithMany(p => p.CourseEquivalencies)
                .HasForeignKey(d => d.PartId)
                .HasConstraintName("FK_Course_Equivalency_Mobility");
        });

        modelBuilder.Entity<Department>(entity =>
        {
            entity.HasKey(e => e.DeptId);

            entity.ToTable("Department");

            entity.Property(e => e.DeptId).HasColumnName("dept_id");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.FacultyId).HasColumnName("faculty_id");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");

            entity.HasOne(d => d.Faculty).WithMany(p => p.Departments)
                .HasForeignKey(d => d.FacultyId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Department_Faculty");
        });

        modelBuilder.Entity<Faculty>(entity =>
        {
            entity.ToTable("Faculty");

            entity.HasIndex(e => e.Name, "UQ_Faculty_name").IsUnique();

            entity.Property(e => e.FacultyId).HasColumnName("faculty_id");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");
        });

        modelBuilder.Entity<Field>(entity =>
        {
            entity.ToTable("Field");

            entity.HasIndex(e => e.Name, "UQ_Field_name").IsUnique();

            entity.Property(e => e.FieldId).HasColumnName("field_id");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("name");
        });

        modelBuilder.Entity<FundingOpportunity>(entity =>
        {
            entity.HasKey(e => e.FundId);

            entity.ToTable("Funding_Opportunity");

            entity.Property(e => e.FundId).HasColumnName("fund_id");
            entity.Property(e => e.Agency)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("agency");
            entity.Property(e => e.Amount)
                .HasColumnType("decimal(12, 2)")
                .HasColumnName("amount");
            entity.Property(e => e.Deadline).HasColumnName("deadline");
            entity.Property(e => e.EligibilityConditions)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("eligibility_conditions");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Open")
                .HasColumnName("status");
            entity.Property(e => e.Type)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("type");

            entity.HasMany(d => d.Parts).WithMany(p => p.Funds)
                .UsingEntity<Dictionary<string, object>>(
                    "FundSupportsMobility",
                    r => r.HasOne<Mobility>().WithMany()
                        .HasForeignKey("PartId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Fund_Supports_Mobility_Mobility"),
                    l => l.HasOne<FundingOpportunity>().WithMany()
                        .HasForeignKey("FundId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Fund_Supports_Mobility_Funding_Opportunity"),
                    j =>
                    {
                        j.HasKey("FundId", "PartId");
                        j.ToTable("Fund_Supports_Mobility");
                        j.IndexerProperty<int>("FundId").HasColumnName("fund_id");
                        j.IndexerProperty<int>("PartId").HasColumnName("part_id");
                    });
        });

        modelBuilder.Entity<GeneralMoU>(entity =>
        {
            entity.HasKey(e => e.AgreementId);

            entity.ToTable("General_MoU");

            entity.Property(e => e.AgreementId)
                .ValueGeneratedNever()
                .HasColumnName("agreement_id");
            entity.Property(e => e.CollabScope)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("collab_scope");
            entity.Property(e => e.Intent)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("intent");
            entity.Property(e => e.RenewalTerms)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("renewal_terms");

            entity.HasOne(d => d.Agreement).WithOne(p => p.GeneralMoU)
                .HasForeignKey<GeneralMoU>(d => d.AgreementId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_General_MoU_Cooperation_Agreement");
        });

        modelBuilder.Entity<Giu>(entity =>
        {
            entity.HasKey(e => e.UniId);

            entity.ToTable("GIU");

            entity.Property(e => e.UniId)
                .ValueGeneratedNever()
                .HasColumnName("uni_id");

            entity.HasOne(d => d.Uni).WithOne(p => p.Giu)
                .HasForeignKey<Giu>(d => d.UniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_GIU_University");
        });

        modelBuilder.Entity<GiuAcademic>(entity =>
        {
            entity.HasKey(e => e.PersonId);

            entity.ToTable("GIU_Academic");

            entity.Property(e => e.PersonId)
                .ValueGeneratedNever()
                .HasColumnName("person_id");
            entity.Property(e => e.AcademicRank)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("academic_rank");
            entity.Property(e => e.DeptId).HasColumnName("dept_id");

            entity.HasOne(d => d.Dept).WithMany(p => p.GiuAcademics)
                .HasForeignKey(d => d.DeptId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_GIU_Academic_Department");

            entity.HasOne(d => d.Person).WithOne(p => p.GiuAcademic)
                .HasForeignKey<GiuAcademic>(d => d.PersonId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_GIU_Academic_Person");

            entity.HasMany(d => d.Areas).WithMany(p => p.Academics)
                .UsingEntity<Dictionary<string, object>>(
                    "GiuInterest",
                    r => r.HasOne<ResearchArea>().WithMany()
                        .HasForeignKey("AreaId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_GIU_Interest_Research_Area"),
                    l => l.HasOne<GiuAcademic>().WithMany()
                        .HasForeignKey("AcademicId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_GIU_Interest_GIU_Academic"),
                    j =>
                    {
                        j.HasKey("AcademicId", "AreaId");
                        j.ToTable("GIU_Interest");
                        j.IndexerProperty<int>("AcademicId").HasColumnName("academic_id");
                        j.IndexerProperty<int>("AreaId").HasColumnName("area_id");
                    });
        });

        modelBuilder.Entity<GiuParticipate>(entity =>
        {
            entity.HasKey(e => new { e.AcademicId, e.ProjectId });

            entity.ToTable("GIU_Participates");

            entity.Property(e => e.AcademicId).HasColumnName("academic_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Role)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("role");

            entity.HasOne(d => d.Academic).WithMany(p => p.GiuParticipates)
                .HasForeignKey(d => d.AcademicId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_GIU_Participates_GIU_Academic");

            entity.HasOne(d => d.Project).WithMany(p => p.GiuParticipates)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_GIU_Participates_Research_Project");
        });

        modelBuilder.Entity<Interview>(entity =>
        {
            entity.ToTable("Interview");

            entity.Property(e => e.InterviewId).HasColumnName("interview_id");
            entity.Property(e => e.AppId).HasColumnName("app_id");
            entity.Property(e => e.Date).HasColumnName("date");
            entity.Property(e => e.LocationMode)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("location_mode");
            entity.Property(e => e.Notes)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("notes");
            entity.Property(e => e.Outcome)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasDefaultValue("Scheduled")
                .HasColumnName("outcome");
            entity.Property(e => e.Time)
                .HasPrecision(0)
                .HasColumnName("time");

            entity.HasOne(d => d.App).WithMany(p => p.Interviews)
                .HasForeignKey(d => d.AppId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Interview_Application");
        });

        modelBuilder.Entity<Interviewer>(entity =>
        {
            entity.ToTable("Interviewer");

            entity.HasIndex(e => e.PersonId, "UQ_Interviewer_person").IsUnique();

            entity.Property(e => e.InterviewerId).HasColumnName("interviewer_id");
            entity.Property(e => e.PersonId).HasColumnName("person_id");
            entity.Property(e => e.Role)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("role");

            entity.HasOne(d => d.Person).WithOne(p => p.Interviewer)
                .HasForeignKey<Interviewer>(d => d.PersonId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Interviewer_Person");

            entity.HasMany(d => d.Interviews).WithMany(p => p.Interviewers)
                .UsingEntity<Dictionary<string, object>>(
                    "ConductsInterview",
                    r => r.HasOne<Interview>().WithMany()
                        .HasForeignKey("InterviewId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Conducts_Interview_Interview"),
                    l => l.HasOne<Interviewer>().WithMany()
                        .HasForeignKey("InterviewerId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Conducts_Interview_Interviewer"),
                    j =>
                    {
                        j.HasKey("InterviewerId", "InterviewId");
                        j.ToTable("Conducts_Interview");
                        j.IndexerProperty<int>("InterviewerId").HasColumnName("interviewer_id");
                        j.IndexerProperty<int>("InterviewId").HasColumnName("interview_id");
                    });
        });

        modelBuilder.Entity<MobAgrSemester>(entity =>
        {
            entity.HasKey(e => new { e.AgreementId, e.Semester });

            entity.ToTable("Mob_Agr_Semester");

            entity.Property(e => e.AgreementId).HasColumnName("agreement_id");
            entity.Property(e => e.Semester)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("semester");

            entity.HasOne(d => d.Agreement).WithMany(p => p.MobAgrSemesters)
                .HasForeignKey(d => d.AgreementId)
                .HasConstraintName("FK_Mob_Agr_Semester_Mobility_Agreement");
        });

        modelBuilder.Entity<Mobility>(entity =>
        {
            entity.HasKey(e => e.PartId);

            entity.ToTable("Mobility");

            entity.Property(e => e.PartId)
                .ValueGeneratedNever()
                .HasColumnName("part_id");
            entity.Property(e => e.DuringStatus)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("during_status");
            entity.Property(e => e.FinalOutcome)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("final_outcome");
            entity.Property(e => e.HostUniId).HasColumnName("host_uni_id");
            entity.Property(e => e.PostStatus)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("post_status");
            entity.Property(e => e.PreTravelStatus)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("pre_travel_status");

            entity.HasOne(d => d.HostUni).WithMany(p => p.Mobilities)
                .HasForeignKey(d => d.HostUniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Mobility_University");

            entity.HasOne(d => d.Part).WithOne(p => p.Mobility)
                .HasForeignKey<Mobility>(d => d.PartId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Mobility_Participation");
        });

        modelBuilder.Entity<MobilityAgreement>(entity =>
        {
            entity.HasKey(e => e.AgreementId);

            entity.ToTable("Mobility_Agreement");

            entity.Property(e => e.AgreementId)
                .ValueGeneratedNever()
                .HasColumnName("agreement_id");
            entity.Property(e => e.DoubleDegreeTerms)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("double_degree_terms");
            entity.Property(e => e.ExchangeTerms)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("exchange_terms");
            entity.Property(e => e.SeatQuota).HasColumnName("seat_quota");
            entity.Property(e => e.TuitionArrangement)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("tuition_arrangement");

            entity.HasOne(d => d.Agreement).WithOne(p => p.MobilityAgreement)
                .HasForeignKey<MobilityAgreement>(d => d.AgreementId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Mobility_Agreement_Cooperation_Agreement");

            entity.HasMany(d => d.Programs).WithMany(p => p.Agreements)
                .UsingEntity<Dictionary<string, object>>(
                    "MobAgrProgram",
                    r => r.HasOne<Program>().WithMany()
                        .HasForeignKey("ProgramId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Mob_Agr_Program_Program"),
                    l => l.HasOne<MobilityAgreement>().WithMany()
                        .HasForeignKey("AgreementId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Mob_Agr_Program_Mobility_Agreement"),
                    j =>
                    {
                        j.HasKey("AgreementId", "ProgramId");
                        j.ToTable("Mob_Agr_Program");
                        j.IndexerProperty<int>("AgreementId").HasColumnName("agreement_id");
                        j.IndexerProperty<int>("ProgramId").HasColumnName("program_id");
                    });
        });

        modelBuilder.Entity<MobilityProgram>(entity =>
        {
            entity.HasKey(e => e.OppId);

            entity.ToTable("Mobility_Program");

            entity.Property(e => e.OppId)
                .ValueGeneratedNever()
                .HasColumnName("opp_id");
            entity.Property(e => e.Duration)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("duration");
            entity.Property(e => e.HostUniId).HasColumnName("host_uni_id");
            entity.Property(e => e.MobilityType)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("mobility_type");
            entity.Property(e => e.SendingUniId).HasColumnName("sending_uni_id");

            entity.HasOne(d => d.HostUni).WithMany(p => p.MobilityProgramHostUnis)
                .HasForeignKey(d => d.HostUniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Mobility_Program_Host_University");

            entity.HasOne(d => d.Opp).WithOne(p => p.MobilityProgram)
                .HasForeignKey<MobilityProgram>(d => d.OppId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Mobility_Program_Opportunity");

            entity.HasOne(d => d.SendingUni).WithMany(p => p.MobilityProgramSendingUnis)
                .HasForeignKey(d => d.SendingUniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Mobility_Program_Sending_University");
        });

        modelBuilder.Entity<Notification>(entity =>
        {
            entity.HasKey(e => e.NotifId);

            entity.ToTable("Notification");

            entity.Property(e => e.NotifId).HasColumnName("notif_id");
            entity.Property(e => e.Category)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("category");
            entity.Property(e => e.Message)
                .HasMaxLength(1000)
                .IsUnicode(false)
                .HasColumnName("message");
            entity.Property(e => e.ReadStatus).HasColumnName("read_status");
            entity.Property(e => e.RecipientId).HasColumnName("recipient_id");
            entity.Property(e => e.Timestamp)
                .HasDefaultValueSql("(getdate())")
                .HasColumnType("datetime")
                .HasColumnName("timestamp");
            entity.Property(e => e.Urgency)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("Normal")
                .HasColumnName("urgency");

            entity.HasOne(d => d.Recipient).WithMany(p => p.Notifications)
                .HasForeignKey(d => d.RecipientId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Notification_Person");
        });

        modelBuilder.Entity<OppLanguageReq>(entity =>
        {
            entity.HasKey(e => new { e.OppId, e.LanguageReq });

            entity.ToTable("Opp_Language_Req");

            entity.Property(e => e.OppId).HasColumnName("opp_id");
            entity.Property(e => e.LanguageReq)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("language_req");

            entity.HasOne(d => d.Opp).WithMany(p => p.OppLanguageReqs)
                .HasForeignKey(d => d.OppId)
                .HasConstraintName("FK_Opp_Language_Req_Opportunity");
        });

        modelBuilder.Entity<OppRelevantDate>(entity =>
        {
            entity.HasKey(e => new { e.OppId, e.RelevantDate });

            entity.ToTable("Opp_Relevant_Date");

            entity.Property(e => e.OppId).HasColumnName("opp_id");
            entity.Property(e => e.RelevantDate).HasColumnName("relevant_date");

            entity.HasOne(d => d.Opp).WithMany(p => p.OppRelevantDates)
                .HasForeignKey(d => d.OppId)
                .HasConstraintName("FK_Opp_Relevant_Date_Opportunity");
        });

        modelBuilder.Entity<Opportunity>(entity =>
        {
            entity.HasKey(e => e.OppId);

            entity.ToTable("Opportunity");

            entity.Property(e => e.OppId).HasColumnName("opp_id");
            entity.Property(e => e.AgreementId).HasColumnName("agreement_id");
            entity.Property(e => e.AppCloseDate).HasColumnName("app_close_date");
            entity.Property(e => e.AppOpenDate).HasColumnName("app_open_date");
            entity.Property(e => e.Capacity).HasColumnName("capacity");
            entity.Property(e => e.Description)
                .HasMaxLength(1000)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.LocationMode)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("location_mode");
            entity.Property(e => e.OfferedByRepId).HasColumnName("offered_by_rep_id");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Open")
                .HasColumnName("status");
            entity.Property(e => e.Title)
                .HasMaxLength(200)
                .IsUnicode(false)
                .HasColumnName("title");
            entity.Property(e => e.Type)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("type");

            entity.HasOne(d => d.Agreement).WithMany(p => p.Opportunities)
                .HasForeignKey(d => d.AgreementId)
                .HasConstraintName("FK_Opportunity_Cooperation_Agreement");

            entity.HasOne(d => d.OfferedByRep).WithMany(p => p.Opportunities)
                .HasForeignKey(d => d.OfferedByRepId)
                .HasConstraintName("FK_Opportunity_Company_Rep");

            entity.HasMany(d => d.Courses).WithMany(p => p.Opps)
                .UsingEntity<Dictionary<string, object>>(
                    "OppPrereqCourse",
                    r => r.HasOne<Course>().WithMany()
                        .HasForeignKey("CourseId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Prereq_Course_Course"),
                    l => l.HasOne<Opportunity>().WithMany()
                        .HasForeignKey("OppId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Prereq_Course_Opportunity"),
                    j =>
                    {
                        j.HasKey("OppId", "CourseId");
                        j.ToTable("Opp_Prereq_Course");
                        j.IndexerProperty<int>("OppId").HasColumnName("opp_id");
                        j.IndexerProperty<int>("CourseId").HasColumnName("course_id");
                    });

            entity.HasMany(d => d.Fields).WithMany(p => p.Opps)
                .UsingEntity<Dictionary<string, object>>(
                    "OppField",
                    r => r.HasOne<Field>().WithMany()
                        .HasForeignKey("FieldId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Field_Field"),
                    l => l.HasOne<Opportunity>().WithMany()
                        .HasForeignKey("OppId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Field_Opportunity"),
                    j =>
                    {
                        j.HasKey("OppId", "FieldId");
                        j.ToTable("Opp_Field");
                        j.IndexerProperty<int>("OppId").HasColumnName("opp_id");
                        j.IndexerProperty<int>("FieldId").HasColumnName("field_id");
                    });

            entity.HasMany(d => d.Programs).WithMany(p => p.Opps)
                .UsingEntity<Dictionary<string, object>>(
                    "OppEligibleProgram",
                    r => r.HasOne<Program>().WithMany()
                        .HasForeignKey("ProgramId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Eligible_Program_Program"),
                    l => l.HasOne<Opportunity>().WithMany()
                        .HasForeignKey("OppId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Eligible_Program_Opportunity"),
                    j =>
                    {
                        j.HasKey("OppId", "ProgramId");
                        j.ToTable("Opp_Eligible_Program");
                        j.IndexerProperty<int>("OppId").HasColumnName("opp_id");
                        j.IndexerProperty<int>("ProgramId").HasColumnName("program_id");
                    });

            entity.HasMany(d => d.Skills).WithMany(p => p.Opps)
                .UsingEntity<Dictionary<string, object>>(
                    "OppSkill",
                    r => r.HasOne<Skill>().WithMany()
                        .HasForeignKey("SkillId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Skill_Skill"),
                    l => l.HasOne<Opportunity>().WithMany()
                        .HasForeignKey("OppId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Opp_Skill_Opportunity"),
                    j =>
                    {
                        j.HasKey("OppId", "SkillId");
                        j.ToTable("Opp_Skill");
                        j.IndexerProperty<int>("OppId").HasColumnName("opp_id");
                        j.IndexerProperty<int>("SkillId").HasColumnName("skill_id");
                    });
        });

        modelBuilder.Entity<Participation>(entity =>
        {
            entity.HasKey(e => e.PartId);

            entity.ToTable("Participation");

            entity.HasIndex(e => e.AppId, "UQ_Participation_app").IsUnique();

            entity.Property(e => e.PartId).HasColumnName("part_id");
            entity.Property(e => e.AppId).HasColumnName("app_id");
            entity.Property(e => e.EndDate).HasColumnName("end_date");
            entity.Property(e => e.StartDate).HasColumnName("start_date");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Planned")
                .HasColumnName("status");

            entity.HasOne(d => d.App).WithOne(p => p.Participation)
                .HasForeignKey<Participation>(d => d.AppId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Participation_Application");
        });

        modelBuilder.Entity<PartnerDepartment>(entity =>
        {
            entity.HasKey(e => e.PdeptId);

            entity.ToTable("Partner_Department");

            entity.Property(e => e.PdeptId).HasColumnName("pdept_id");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");
            entity.Property(e => e.PartnerUniId).HasColumnName("partner_uni_id");

            entity.HasOne(d => d.PartnerUni).WithMany(p => p.PartnerDepartments)
                .HasForeignKey(d => d.PartnerUniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Partner_Department_Partner_University");
        });

        modelBuilder.Entity<PartnerProfessor>(entity =>
        {
            entity.HasKey(e => e.PersonId);

            entity.ToTable("Partner_Professor");

            entity.Property(e => e.PersonId)
                .ValueGeneratedNever()
                .HasColumnName("person_id");
            entity.Property(e => e.PdeptId).HasColumnName("pdept_id");
            entity.Property(e => e.Title)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("title");

            entity.HasOne(d => d.Pdept).WithMany(p => p.PartnerProfessors)
                .HasForeignKey(d => d.PdeptId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Partner_Professor_Partner_Department");

            entity.HasOne(d => d.Person).WithOne(p => p.PartnerProfessor)
                .HasForeignKey<PartnerProfessor>(d => d.PersonId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Partner_Professor_Person");

            entity.HasMany(d => d.Areas).WithMany(p => p.PartnerProfs)
                .UsingEntity<Dictionary<string, object>>(
                    "PpInterest",
                    r => r.HasOne<ResearchArea>().WithMany()
                        .HasForeignKey("AreaId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_PP_Interest_Research_Area"),
                    l => l.HasOne<PartnerProfessor>().WithMany()
                        .HasForeignKey("PartnerProfId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_PP_Interest_Partner_Professor"),
                    j =>
                    {
                        j.HasKey("PartnerProfId", "AreaId");
                        j.ToTable("PP_Interest");
                        j.IndexerProperty<int>("PartnerProfId").HasColumnName("partner_prof_id");
                        j.IndexerProperty<int>("AreaId").HasColumnName("area_id");
                    });
        });

        modelBuilder.Entity<PartnerProgram>(entity =>
        {
            entity.HasKey(e => e.PprogId);

            entity.ToTable("Partner_Program");

            entity.Property(e => e.PprogId).HasColumnName("pprog_id");
            entity.Property(e => e.DegreeLevel)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("degree_level");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");
            entity.Property(e => e.PdeptId).HasColumnName("pdept_id");

            entity.HasOne(d => d.Pdept).WithMany(p => p.PartnerPrograms)
                .HasForeignKey(d => d.PdeptId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Partner_Program_Partner_Department");

            entity.HasMany(d => d.Fields).WithMany(p => p.Pprogs)
                .UsingEntity<Dictionary<string, object>>(
                    "PartnerProgramField",
                    r => r.HasOne<Field>().WithMany()
                        .HasForeignKey("FieldId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Partner_Program_Field_Field"),
                    l => l.HasOne<PartnerProgram>().WithMany()
                        .HasForeignKey("PprogId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Partner_Program_Field_Program"),
                    j =>
                    {
                        j.HasKey("PprogId", "FieldId");
                        j.ToTable("Partner_Program_Field");
                        j.IndexerProperty<int>("PprogId").HasColumnName("pprog_id");
                        j.IndexerProperty<int>("FieldId").HasColumnName("field_id");
                    });
        });

        modelBuilder.Entity<PartnerUniversity>(entity =>
        {
            entity.HasKey(e => e.UniId);

            entity.ToTable("Partner_University");

            entity.Property(e => e.UniId)
                .ValueGeneratedNever()
                .HasColumnName("uni_id");
            entity.Property(e => e.ContactInfo)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("contact_info");
            entity.Property(e => e.PartnershipStatus)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Active")
                .HasColumnName("partnership_status");

            entity.HasOne(d => d.Uni).WithOne(p => p.PartnerUniversity)
                .HasForeignKey<PartnerUniversity>(d => d.UniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Partner_University_University");
        });

        modelBuilder.Entity<Person>(entity =>
        {
            entity.ToTable("Person");

            entity.HasIndex(e => e.Email, "UQ_Person_email").IsUnique();

            entity.Property(e => e.PersonId).HasColumnName("person_id");
            entity.Property(e => e.AccountStatus)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasDefaultValue("Active")
                .HasColumnName("account_status");
            entity.Property(e => e.Email)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("email");
            entity.Property(e => e.FullName)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("full_name");
            entity.Property(e => e.Phone)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("phone");
        });

        modelBuilder.Entity<PpParticipate>(entity =>
        {
            entity.HasKey(e => new { e.PartnerProfId, e.ProjectId });

            entity.ToTable("PP_Participates");

            entity.Property(e => e.PartnerProfId).HasColumnName("partner_prof_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Role)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("role");

            entity.HasOne(d => d.PartnerProf).WithMany(p => p.PpParticipates)
                .HasForeignKey(d => d.PartnerProfId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PP_Participates_Partner_Professor");

            entity.HasOne(d => d.Project).WithMany(p => p.PpParticipates)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_PP_Participates_Research_Project");
        });

        modelBuilder.Entity<ProfessorVisit>(entity =>
        {
            entity.HasKey(e => e.VisitId);

            entity.ToTable("Professor_Visit");

            entity.Property(e => e.VisitId).HasColumnName("visit_id");
            entity.Property(e => e.AccommodationArr)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("accommodation_arr");
            entity.Property(e => e.AgreementId).HasColumnName("agreement_id");
            entity.Property(e => e.CoordinatorId).HasColumnName("coordinator_id");
            entity.Property(e => e.EndDate).HasColumnName("end_date");
            entity.Property(e => e.FollowUpReport)
                .HasMaxLength(1000)
                .IsUnicode(false)
                .HasColumnName("follow_up_report");
            entity.Property(e => e.HostFacultyId).HasColumnName("host_faculty_id");
            entity.Property(e => e.PartnerProfId).HasColumnName("partner_prof_id");
            entity.Property(e => e.Purpose)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("purpose");
            entity.Property(e => e.StartDate).HasColumnName("start_date");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Requested")
                .HasColumnName("status");
            entity.Property(e => e.TravelArr)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("travel_arr");

            entity.HasOne(d => d.Agreement).WithMany(p => p.ProfessorVisits)
                .HasForeignKey(d => d.AgreementId)
                .HasConstraintName("FK_Professor_Visit_Cooperation_Agreement");

            entity.HasOne(d => d.Coordinator).WithMany(p => p.ProfessorVisits)
                .HasForeignKey(d => d.CoordinatorId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Professor_Visit_GIU_Academic");

            entity.HasOne(d => d.HostFaculty).WithMany(p => p.ProfessorVisits)
                .HasForeignKey(d => d.HostFacultyId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Professor_Visit_Faculty");

            entity.HasOne(d => d.PartnerProf).WithMany(p => p.ProfessorVisits)
                .HasForeignKey(d => d.PartnerProfId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Professor_Visit_Partner_Professor");
        });

        modelBuilder.Entity<Program>(entity =>
        {
            entity.ToTable("Program");

            entity.Property(e => e.ProgramId).HasColumnName("program_id");
            entity.Property(e => e.DegreeLevel)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("degree_level");
            entity.Property(e => e.DeptId).HasColumnName("dept_id");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");
            entity.Property(e => e.TotalCreditHours).HasColumnName("total_credit_hours");

            entity.HasOne(d => d.Dept).WithMany(p => p.Programs)
                .HasForeignKey(d => d.DeptId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Program_Department");

            entity.HasMany(d => d.Fields).WithMany(p => p.Programs)
                .UsingEntity<Dictionary<string, object>>(
                    "ProgramField",
                    r => r.HasOne<Field>().WithMany()
                        .HasForeignKey("FieldId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Program_Field_Field"),
                    l => l.HasOne<Program>().WithMany()
                        .HasForeignKey("ProgramId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Program_Field_Program"),
                    j =>
                    {
                        j.HasKey("ProgramId", "FieldId");
                        j.ToTable("Program_Field");
                        j.IndexerProperty<int>("ProgramId").HasColumnName("program_id");
                        j.IndexerProperty<int>("FieldId").HasColumnName("field_id");
                    });
        });

        modelBuilder.Entity<ProgramParticipation>(entity =>
        {
            entity.HasKey(e => e.PartId);

            entity.ToTable("Program_Participation");

            entity.Property(e => e.PartId)
                .ValueGeneratedNever()
                .HasColumnName("part_id");
            entity.Property(e => e.PaymentStatus)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Pending")
                .HasColumnName("payment_status");
            entity.Property(e => e.TravelStatus)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Not Booked")
                .HasColumnName("travel_status");
            entity.Property(e => e.VisaStatus)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Pending")
                .HasColumnName("visa_status");

            entity.HasOne(d => d.Part).WithOne(p => p.ProgramParticipation)
                .HasForeignKey<ProgramParticipation>(d => d.PartId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Program_Participation_Participation");
        });

        modelBuilder.Entity<ProjectDeadline>(entity =>
        {
            entity.HasKey(e => new { e.ProjectId, e.Deadline });

            entity.ToTable("Project_Deadline");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Deadline).HasColumnName("deadline");

            entity.HasOne(d => d.Project).WithMany(p => p.ProjectDeadlines)
                .HasForeignKey(d => d.ProjectId)
                .HasConstraintName("FK_Project_Deadline_Research_Project");
        });

        modelBuilder.Entity<ResearchAgreement>(entity =>
        {
            entity.HasKey(e => e.AgreementId);

            entity.ToTable("Research_Agreement");

            entity.Property(e => e.AgreementId)
                .ValueGeneratedNever()
                .HasColumnName("agreement_id");
            entity.Property(e => e.FundingFramework)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("funding_framework");
            entity.Property(e => e.IpTerms)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("ip_terms");

            entity.HasOne(d => d.Agreement).WithOne(p => p.ResearchAgreement)
                .HasForeignKey<ResearchAgreement>(d => d.AgreementId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Research_Agreement_Cooperation_Agreement");

            entity.HasMany(d => d.Areas).WithMany(p => p.Agreements)
                .UsingEntity<Dictionary<string, object>>(
                    "ResAgrArea",
                    r => r.HasOne<ResearchArea>().WithMany()
                        .HasForeignKey("AreaId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Res_Agr_Area_Research_Area"),
                    l => l.HasOne<ResearchAgreement>().WithMany()
                        .HasForeignKey("AgreementId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Res_Agr_Area_Research_Agreement"),
                    j =>
                    {
                        j.HasKey("AgreementId", "AreaId");
                        j.ToTable("Res_Agr_Area");
                        j.IndexerProperty<int>("AgreementId").HasColumnName("agreement_id");
                        j.IndexerProperty<int>("AreaId").HasColumnName("area_id");
                    });
        });

        modelBuilder.Entity<ResearchArea>(entity =>
        {
            entity.HasKey(e => e.AreaId);

            entity.ToTable("Research_Area");

            entity.HasIndex(e => e.Name, "UQ_Research_Area_name").IsUnique();

            entity.Property(e => e.AreaId).HasColumnName("area_id");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.FieldId).HasColumnName("field_id");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");

            entity.HasOne(d => d.Field).WithMany(p => p.ResearchAreas)
                .HasForeignKey(d => d.FieldId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Research_Area_Field");
        });

        modelBuilder.Entity<ResearchOutput>(entity =>
        {
            entity.HasKey(e => e.OutputId);

            entity.ToTable("Research_Output");

            entity.Property(e => e.OutputId).HasColumnName("output_id");
            entity.Property(e => e.Date).HasColumnName("date");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Reference)
                .HasMaxLength(200)
                .IsUnicode(false)
                .HasColumnName("reference");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Draft")
                .HasColumnName("status");
            entity.Property(e => e.Title)
                .HasMaxLength(200)
                .IsUnicode(false)
                .HasColumnName("title");
            entity.Property(e => e.Type)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("type");

            entity.HasOne(d => d.Project).WithMany(p => p.ResearchOutputs)
                .HasForeignKey(d => d.ProjectId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Research_Output_Research_Project");
        });

        modelBuilder.Entity<ResearchProject>(entity =>
        {
            entity.HasKey(e => e.ProjectId);

            entity.ToTable("Research_Project");

            entity.Property(e => e.ProjectId).HasColumnName("project_id");
            entity.Property(e => e.Description)
                .HasMaxLength(1000)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.EndDate).HasColumnName("end_date");
            entity.Property(e => e.ResAgreementId).HasColumnName("res_agreement_id");
            entity.Property(e => e.StartDate).HasColumnName("start_date");
            entity.Property(e => e.Status)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasDefaultValue("Proposed")
                .HasColumnName("status");
            entity.Property(e => e.Title)
                .HasMaxLength(200)
                .IsUnicode(false)
                .HasColumnName("title");

            entity.HasOne(d => d.ResAgreement).WithMany(p => p.ResearchProjects)
                .HasForeignKey(d => d.ResAgreementId)
                .HasConstraintName("FK_Research_Project_Research_Agreement");

            entity.HasMany(d => d.Areas).WithMany(p => p.Projects)
                .UsingEntity<Dictionary<string, object>>(
                    "ProjectArea",
                    r => r.HasOne<ResearchArea>().WithMany()
                        .HasForeignKey("AreaId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Project_Area_Research_Area"),
                    l => l.HasOne<ResearchProject>().WithMany()
                        .HasForeignKey("ProjectId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Project_Area_Research_Project"),
                    j =>
                    {
                        j.HasKey("ProjectId", "AreaId");
                        j.ToTable("Project_Area");
                        j.IndexerProperty<int>("ProjectId").HasColumnName("project_id");
                        j.IndexerProperty<int>("AreaId").HasColumnName("area_id");
                    });

            entity.HasMany(d => d.Funds).WithMany(p => p.Projects)
                .UsingEntity<Dictionary<string, object>>(
                    "ProjectTargetsFund",
                    r => r.HasOne<FundingOpportunity>().WithMany()
                        .HasForeignKey("FundId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Project_Targets_Fund_Funding_Opportunity"),
                    l => l.HasOne<ResearchProject>().WithMany()
                        .HasForeignKey("ProjectId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Project_Targets_Fund_Research_Project"),
                    j =>
                    {
                        j.HasKey("ProjectId", "FundId");
                        j.ToTable("Project_Targets_Fund");
                        j.IndexerProperty<int>("ProjectId").HasColumnName("project_id");
                        j.IndexerProperty<int>("FundId").HasColumnName("fund_id");
                    });
        });

        modelBuilder.Entity<ShortProgram>(entity =>
        {
            entity.HasKey(e => e.OppId);

            entity.ToTable("Short_Program");

            entity.Property(e => e.OppId)
                .ValueGeneratedNever()
                .HasColumnName("opp_id");
            entity.Property(e => e.Duration)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("duration");
            entity.Property(e => e.HostUniId).HasColumnName("host_uni_id");
            entity.Property(e => e.HostingArrangements)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("hosting_arrangements");
            entity.Property(e => e.Location)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("location");

            entity.HasOne(d => d.HostUni).WithMany(p => p.ShortPrograms)
                .HasForeignKey(d => d.HostUniId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Short_Program_University");

            entity.HasOne(d => d.Opp).WithOne(p => p.ShortProgram)
                .HasForeignKey<ShortProgram>(d => d.OppId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Short_Program_Opportunity");
        });

        modelBuilder.Entity<Skill>(entity =>
        {
            entity.ToTable("Skill");

            entity.HasIndex(e => e.Name, "UQ_Skill_name").IsUnique();

            entity.Property(e => e.SkillId).HasColumnName("skill_id");
            entity.Property(e => e.Category)
                .HasMaxLength(50)
                .IsUnicode(false)
                .HasColumnName("category");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("name");
        });

        modelBuilder.Entity<Student>(entity =>
        {
            entity.HasKey(e => e.PersonId);

            entity.ToTable("Student");

            entity.HasIndex(e => e.StudentNo, "UQ_Student_student_no").IsUnique();

            entity.Property(e => e.PersonId)
                .ValueGeneratedNever()
                .HasColumnName("person_id");
            entity.Property(e => e.CurrentSemester).HasColumnName("current_semester");
            entity.Property(e => e.Cv)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("cv");
            entity.Property(e => e.Gpa)
                .HasColumnType("decimal(3, 2)")
                .HasColumnName("gpa");
            entity.Property(e => e.LanguageLevel)
                .HasMaxLength(30)
                .IsUnicode(false)
                .HasColumnName("language_level");
            entity.Property(e => e.ProgramId).HasColumnName("program_id");
            entity.Property(e => e.StudentNo)
                .HasMaxLength(20)
                .IsUnicode(false)
                .HasColumnName("student_no");

            entity.HasOne(d => d.Person).WithOne(p => p.Student)
                .HasForeignKey<Student>(d => d.PersonId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Student_Person");

            entity.HasOne(d => d.Program).WithMany(p => p.Students)
                .HasForeignKey(d => d.ProgramId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Student_Program");

            entity.HasMany(d => d.Courses).WithMany(p => p.Students)
                .UsingEntity<Dictionary<string, object>>(
                    "CompletedCourse",
                    r => r.HasOne<Course>().WithMany()
                        .HasForeignKey("CourseId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Completed_Course_Course"),
                    l => l.HasOne<Student>().WithMany()
                        .HasForeignKey("StudentId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Completed_Course_Student"),
                    j =>
                    {
                        j.HasKey("StudentId", "CourseId");
                        j.ToTable("Completed_Course");
                        j.IndexerProperty<int>("StudentId").HasColumnName("student_id");
                        j.IndexerProperty<int>("CourseId").HasColumnName("course_id");
                    });

            entity.HasMany(d => d.Skills).WithMany(p => p.Students)
                .UsingEntity<Dictionary<string, object>>(
                    "StudentSkill",
                    r => r.HasOne<Skill>().WithMany()
                        .HasForeignKey("SkillId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Student_Skill_Skill"),
                    l => l.HasOne<Student>().WithMany()
                        .HasForeignKey("StudentId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Student_Skill_Student"),
                    j =>
                    {
                        j.HasKey("StudentId", "SkillId");
                        j.ToTable("Student_Skill");
                        j.IndexerProperty<int>("StudentId").HasColumnName("student_id");
                        j.IndexerProperty<int>("SkillId").HasColumnName("skill_id");
                    });
        });

        modelBuilder.Entity<StudentInterest>(entity =>
        {
            entity.HasKey(e => new { e.PersonId, e.Interest });

            entity.ToTable("Student_Interest");

            entity.Property(e => e.PersonId).HasColumnName("person_id");
            entity.Property(e => e.Interest)
                .HasMaxLength(100)
                .IsUnicode(false)
                .HasColumnName("interest");

            entity.HasOne(d => d.Person).WithMany(p => p.StudentInterests)
                .HasForeignKey(d => d.PersonId)
                .HasConstraintName("FK_Student_Interest_Student");
        });

        modelBuilder.Entity<SystemAdmin>(entity =>
        {
            entity.HasKey(e => e.PersonId);

            entity.ToTable("System_Admin");

            entity.Property(e => e.PersonId)
                .ValueGeneratedNever()
                .HasColumnName("person_id");

            entity.HasOne(d => d.Person).WithOne(p => p.SystemAdmin)
                .HasForeignKey<SystemAdmin>(d => d.PersonId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_System_Admin_Person");
        });

        modelBuilder.Entity<ThesisTopic>(entity =>
        {
            entity.HasKey(e => e.OppId);

            entity.ToTable("Thesis_Topic");

            entity.Property(e => e.OppId)
                .ValueGeneratedNever()
                .HasColumnName("opp_id");
            entity.Property(e => e.AccommodationInfo)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("accommodation_info");
            entity.Property(e => e.CoSupervisorId).HasColumnName("co_supervisor_id");
            entity.Property(e => e.ExpectedOutcomes)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("expected_outcomes");
            entity.Property(e => e.FundingInfo)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("funding_info");
            entity.Property(e => e.ProviderId).HasColumnName("provider_id");
            entity.Property(e => e.SupervisorId).HasColumnName("supervisor_id");
            entity.Property(e => e.TravelInfo)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("travel_info");

            entity.HasOne(d => d.CoSupervisor).WithMany(p => p.ThesisTopics)
                .HasForeignKey(d => d.CoSupervisorId)
                .HasConstraintName("FK_Thesis_Topic_CoSupervisor");

            entity.HasOne(d => d.Opp).WithOne(p => p.ThesisTopic)
                .HasForeignKey<ThesisTopic>(d => d.OppId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Thesis_Topic_Opportunity");

            entity.HasOne(d => d.Provider).WithMany(p => p.ThesisTopics)
                .HasForeignKey(d => d.ProviderId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Thesis_Topic_Topic_Provider");

            entity.HasOne(d => d.Supervisor).WithMany(p => p.ThesisTopics)
                .HasForeignKey(d => d.SupervisorId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Thesis_Topic_Supervisor");

            entity.HasMany(d => d.Areas).WithMany(p => p.Opps)
                .UsingEntity<Dictionary<string, object>>(
                    "ThesisArea",
                    r => r.HasOne<ResearchArea>().WithMany()
                        .HasForeignKey("AreaId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Thesis_Area_Research_Area"),
                    l => l.HasOne<ThesisTopic>().WithMany()
                        .HasForeignKey("OppId")
                        .OnDelete(DeleteBehavior.ClientSetNull)
                        .HasConstraintName("FK_Thesis_Area_Thesis_Topic"),
                    j =>
                    {
                        j.HasKey("OppId", "AreaId");
                        j.ToTable("Thesis_Area");
                        j.IndexerProperty<int>("OppId").HasColumnName("opp_id");
                        j.IndexerProperty<int>("AreaId").HasColumnName("area_id");
                    });
        });

        modelBuilder.Entity<TopicProvider>(entity =>
        {
            entity.HasKey(e => e.PersonId);

            entity.ToTable("Topic_Provider");

            entity.Property(e => e.PersonId)
                .ValueGeneratedNever()
                .HasColumnName("person_id");

            entity.HasOne(d => d.Person).WithOne(p => p.TopicProvider)
                .HasForeignKey<TopicProvider>(d => d.PersonId)
                .OnDelete(DeleteBehavior.ClientSetNull)
                .HasConstraintName("FK_Topic_Provider_Person");
        });

        modelBuilder.Entity<University>(entity =>
        {
            entity.HasKey(e => e.UniId);

            entity.ToTable("University");

            entity.HasIndex(e => e.Name, "UQ_University_name").IsUnique();

            entity.Property(e => e.UniId).HasColumnName("uni_id");
            entity.Property(e => e.City)
                .HasMaxLength(60)
                .IsUnicode(false)
                .HasColumnName("city");
            entity.Property(e => e.Country)
                .HasMaxLength(60)
                .IsUnicode(false)
                .HasColumnName("country");
            entity.Property(e => e.Description)
                .HasMaxLength(500)
                .IsUnicode(false)
                .HasColumnName("description");
            entity.Property(e => e.Name)
                .HasMaxLength(150)
                .IsUnicode(false)
                .HasColumnName("name");
        });

        modelBuilder.Entity<UserAccount>(entity =>
        {
            entity.HasKey(e => e.PersonId);

            entity.ToTable("User_Account");

            entity.Property(e => e.PersonId)
                .ValueGeneratedNever()
                .HasColumnName("person_id");
            entity.Property(e => e.CreatedAt)
                .HasDefaultValueSql("(getdate())")
                .HasColumnType("datetime")
                .HasColumnName("created_at");
            entity.Property(e => e.PasswordHash)
                .HasMaxLength(512)
                .IsUnicode(false)
                .HasColumnName("password_hash");
            entity.Property(e => e.ProfilePicture)
                .HasMaxLength(300)
                .IsUnicode(false)
                .HasColumnName("profile_picture");

            entity.HasOne(d => d.Person).WithOne(p => p.UserAccount)
                .HasForeignKey<UserAccount>(d => d.PersonId)
                .HasConstraintName("FK_User_Account_Person");
        });

        modelBuilder.Entity<VisitOutcome>(entity =>
        {
            entity.HasKey(e => new { e.VisitId, e.Outcome });

            entity.ToTable("Visit_Outcome");

            entity.Property(e => e.VisitId).HasColumnName("visit_id");
            entity.Property(e => e.Outcome)
                .HasMaxLength(200)
                .IsUnicode(false)
                .HasColumnName("outcome");

            entity.HasOne(d => d.Visit).WithMany(p => p.VisitOutcomes)
                .HasForeignKey(d => d.VisitId)
                .HasConstraintName("FK_Visit_Outcome_Professor_Visit");
        });

        modelBuilder.Entity<VwPartnerOpportunity>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("vw_PartnerOpportunity");

            entity.Property(e => e.OppId).HasColumnName("opp_id");
            entity.Property(e => e.PartnerUniId).HasColumnName("partner_uni_id");
        });

        modelBuilder.Entity<VwPartnerProject>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("vw_PartnerProject");

            entity.Property(e => e.PartnerUniId).HasColumnName("partner_uni_id");
            entity.Property(e => e.ProjectId).HasColumnName("project_id");
        });

        modelBuilder.Entity<VwPartnerVisit>(entity =>
        {
            entity
                .HasNoKey()
                .ToView("vw_PartnerVisit");

            entity.Property(e => e.PartnerUniId).HasColumnName("partner_uni_id");
            entity.Property(e => e.VisitId).HasColumnName("visit_id");
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
