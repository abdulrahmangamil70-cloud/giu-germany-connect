
namespace GIUGermanyConnect.Web.Models.ViewModels;

public class CourseCardRow
{
    public int CourseId { get; set; }
    public string Code { get; set; } = "";
    public string Title { get; set; } = "";
    public int CreditHours { get; set; }
    public int Level { get; set; }
    public double Average { get; set; }
    public int RatingCount { get; set; }
    public int MyRating { get; set; }
}

public class MyIssueRow
{
    public int IssueId { get; set; }
    public string CourseText { get; set; } = "";
    public string Category { get; set; } = "";
    public string Description { get; set; } = "";
    public string Status { get; set; } = "";
    public DateTime ReportedAt { get; set; }
}

public class CourseFeedbackViewModel
{
    public List<CourseCardRow> Courses { get; set; } = new();
    public List<MyIssueRow> MyIssues { get; set; } = new();
    public string[] Categories { get; set; } = Array.Empty<string>();
}

public class AdminIssueRow
{
    public int IssueId { get; set; }
    public string CourseText { get; set; } = "";
    public string StudentName { get; set; } = "";
    public string Category { get; set; } = "";
    public string Description { get; set; } = "";
    public string Status { get; set; } = "";
    public DateTime ReportedAt { get; set; }
}

public class CourseRatingSummaryRow
{
    public string CourseText { get; set; } = "";
    public double Average { get; set; }
    public int Count { get; set; }
}

public class CourseIssuesViewModel
{
    public string Filter { get; set; } = "";
    public List<AdminIssueRow> Issues { get; set; } = new();
    public List<CourseRatingSummaryRow> Ratings { get; set; } = new();
}
