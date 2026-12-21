namespace GIUGermanyConnect.Web.Models.Db;

public partial class CourseIssue
{
    public int IssueId { get; set; }

    public int StudentId { get; set; }

    public int CourseId { get; set; }

    public string Category { get; set; } = null!;

    public string Description { get; set; } = null!;

    public string Status { get; set; } = "Open";

    public DateTime ReportedAt { get; set; }
}
