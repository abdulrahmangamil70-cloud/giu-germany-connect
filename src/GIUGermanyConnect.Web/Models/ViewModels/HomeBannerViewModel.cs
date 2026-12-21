namespace GIUGermanyConnect.Web.Models.ViewModels;

public record PartnerLogo(string Name, string Slug);

public record HomeGradeRow(string Code, string Title, int CreditHours, int Semester, decimal Grade, bool IsEstimated);

public class HomeBannerViewModel
{
    public int Partners { get; set; }
    public int Countries { get; set; }
    public int Courses { get; set; }
    public List<PartnerLogo> Logos { get; set; } = new();

    public string? StudentNo { get; set; }
    public string? StudentProgram { get; set; }
    public decimal? StudentGpa { get; set; }
    public bool GradesAreEstimated { get; set; }
    public List<HomeGradeRow> StudentGrades { get; set; } = new();
}
