namespace GIUGermanyConnect.Web.Models.Db;

public partial class CourseRating
{
    public int StudentId { get; set; }

    public int CourseId { get; set; }

    public int Rating { get; set; }

    public DateTime RatedAt { get; set; }
}
