
using GIUGermanyConnect.Web.Models.Db;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Data;

public partial class GiuConnectContext
{
    public virtual DbSet<CourseRating> CourseRatings { get; set; }

    public virtual DbSet<CourseIssue> CourseIssues { get; set; }

    public virtual DbSet<CourseSelfRating> CourseSelfRatings { get; set; }

    public virtual DbSet<CourseGrade> CourseGrades { get; set; }

    public virtual DbSet<DoctorRating> DoctorRatings { get; set; }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<CourseRating>(entity =>
        {
            entity.ToTable("Course_Rating");
            entity.HasKey(e => new { e.StudentId, e.CourseId });
            entity.Property(e => e.StudentId).HasColumnName("student_id");
            entity.Property(e => e.CourseId).HasColumnName("course_id");
            entity.Property(e => e.Rating).HasColumnName("rating");
            entity.Property(e => e.RatedAt).HasColumnName("rated_at");
        });

        modelBuilder.Entity<CourseIssue>(entity =>
        {
            entity.ToTable("Course_Issue");
            entity.HasKey(e => e.IssueId);
            entity.Property(e => e.IssueId).HasColumnName("issue_id").ValueGeneratedOnAdd();
            entity.Property(e => e.StudentId).HasColumnName("student_id");
            entity.Property(e => e.CourseId).HasColumnName("course_id");
            entity.Property(e => e.Category).HasColumnName("category").HasMaxLength(30).IsUnicode(false);
            entity.Property(e => e.Description).HasColumnName("description").HasMaxLength(1000);
            entity.Property(e => e.Status).HasColumnName("status").HasMaxLength(20).IsUnicode(false);
            entity.Property(e => e.ReportedAt).HasColumnName("reported_at");
        });

        modelBuilder.Entity<CourseSelfRating>(entity =>
        {
            entity.ToTable("Course_Self_Rating");
            entity.HasKey(e => new { e.StudentId, e.CourseId });
            entity.Property(e => e.StudentId).HasColumnName("student_id");
            entity.Property(e => e.CourseId).HasColumnName("course_id");
            entity.Property(e => e.Score).HasColumnName("score");
            entity.Property(e => e.RatedAt).HasColumnName("rated_at");
        });

        modelBuilder.Entity<CourseGrade>(entity =>
        {
            entity.ToTable("Course_Grade");
            entity.HasKey(e => new { e.StudentId, e.CourseId });
            entity.Property(e => e.StudentId).HasColumnName("student_id");
            entity.Property(e => e.CourseId).HasColumnName("course_id");
            entity.Property(e => e.Semester).HasColumnName("semester");
            entity.Property(e => e.Grade).HasColumnName("grade").HasColumnType("decimal(3, 2)");
        });

        modelBuilder.Entity<DoctorRating>(entity =>
        {
            entity.ToTable("Doctor_Rating");
            entity.HasKey(e => new { e.PersonId, e.DoctorKey });
            entity.Property(e => e.PersonId).HasColumnName("person_id");
            entity.Property(e => e.DoctorKey).HasColumnName("doctor_key").HasMaxLength(50).IsUnicode(false);
            entity.Property(e => e.Rating).HasColumnName("rating");
            entity.Property(e => e.RatedAt).HasColumnName("rated_at");
        });
    }
}
