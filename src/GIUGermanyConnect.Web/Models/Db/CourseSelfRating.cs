namespace GIUGermanyConnect.Web.Models.Db;

public partial class CourseSelfRating
{
    public int StudentId { get; set; }

    public int CourseId { get; set; }

    public int Score { get; set; }

    public DateTime RatedAt { get; set; }
}
