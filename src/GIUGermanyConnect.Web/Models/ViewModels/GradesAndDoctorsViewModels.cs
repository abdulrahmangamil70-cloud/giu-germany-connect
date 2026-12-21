
namespace GIUGermanyConnect.Web.Models.ViewModels;

public static class GradeScale
{
    public static readonly string[] Labels = { "Not rated yet", "Struggled", "Weak", "OK", "Good", "Excellent" };
}

public class GradeCourseRow
{
    public int CourseId { get; set; }
    public string Code { get; set; } = "";
    public string Title { get; set; } = "";
    public int CreditHours { get; set; }
    public int Level { get; set; }
    public int Score { get; set; }
    public int Semester { get; set; }
    public decimal? Grade { get; set; }
}

public class GradesViewModel
{
    public string ProgramName { get; set; } = "";
    public int CurrentSemester { get; set; }
    public decimal? Gpa { get; set; }
    public int ProgramCredits { get; set; }
    public int DoneCredits { get; set; }
    public bool HasGrades { get; set; }
    public List<GradeCourseRow> Courses { get; set; } = new();
}

public record DoctorInfo(string Key, string Name, string Subject, string Department, string PhotoFile, string Initials, bool HasEasterEgg);

public class DoctorCardViewModel
{
    public DoctorInfo Doctor { get; set; } = null!;
    public double Average { get; set; }
    public int Count { get; set; }
    public int MyRating { get; set; }
}

public class DoctorsIndexViewModel
{
    public List<DoctorCardViewModel> Doctors { get; set; } = new();
}
