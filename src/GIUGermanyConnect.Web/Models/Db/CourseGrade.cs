namespace GIUGermanyConnect.Web.Models.Db;

public partial class CourseGrade
{
    public int StudentId { get; set; }

    public int CourseId { get; set; }

    public int Semester { get; set; }

    public decimal Grade { get; set; }
}
