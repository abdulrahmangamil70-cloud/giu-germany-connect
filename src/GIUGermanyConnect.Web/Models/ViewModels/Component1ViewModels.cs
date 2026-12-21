// Component 1  (academic catalogue + student profile).

using System.ComponentModel.DataAnnotations;
using System.Data;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace GIUGermanyConnect.Web.Models.ViewModels;


// ------------------------------------------------------------ Admin: catalogue
public record ProgramRow(int Id, string Name, string DegreeLevel, int CreditHours, string Department, string Faculty, int Courses);
public record CourseRow(int Id, string Code, string Title, int CreditHours, int Level, string Program);
public record PartnerUniRow(int Id, string Name, string Country, string? City, string Status, string? Contact);

public class CatalogViewModel
{
    public List<ProgramRow> Programs { get; set; } = new();
    public List<CourseRow> Courses { get; set; } = new();
    public List<PartnerUniRow> Universities { get; set; } = new();
}

public class AddProgramViewModel
{
    [Required, StringLength(150), Display(Name = "Program name")]
    public string Name { get; set; } = "";

    [Required, Display(Name = "Degree level")]
    public string DegreeLevel { get; set; } = "Bachelor";

    [Required, Range(1, 400, ErrorMessage = "Total credit hours must be between 1 and 400."), Display(Name = "Total credit hours")]
    public int? TotalCreditHours { get; set; }

    [StringLength(500)]
    public string? Description { get; set; }

    [Required(ErrorMessage = "Choose the department that owns the program."), Display(Name = "Department")]
    public int? DeptId { get; set; }

    public IEnumerable<SelectListItem> Departments { get; set; } = [];
}

public class AddCourseViewModel
{
    [Required, StringLength(20), Display(Name = "Course code")]
    public string Code { get; set; } = "";

    [Required, StringLength(150), Display(Name = "Course title")]
    public string Title { get; set; } = "";

    [Required, Range(1, 30, ErrorMessage = "Credit hours must be between 1 and 30."), Display(Name = "Credit hours")]
    public int? CreditHours { get; set; }

    [Required, Range(1, 10, ErrorMessage = "Course level must be between 1 and 10."), Display(Name = "Level (1-10)")]
    public int? Level { get; set; }

    [Required(ErrorMessage = "Choose the program the course belongs to."), Display(Name = "Program")]
    public int? ProgramId { get; set; }

    public IEnumerable<SelectListItem> Programs { get; set; } = [];
}

public class AddPartnerUniversityViewModel
{
    [Required, StringLength(150), Display(Name = "University name")]
    public string Name { get; set; } = "";

    [Required, StringLength(60)]
    public string Country { get; set; } = "Germany";

    [StringLength(60)]
    public string? City { get; set; }

    [StringLength(500)]
    public string? Description { get; set; }

    [Required, Display(Name = "Partnership status")]
    public string PartnershipStatus { get; set; } = "Active";

    [StringLength(300), Display(Name = "Contact information")]
    public string? ContactInfo { get; set; }
}

// ------------------------------------------------------------ Student: profile
public record SimpleRow(int Id, string Text, string? Extra = null);

public class StudentProfileViewModel
{
    /// <summary>One row from dbo.ViewMyProfile (null if the function returned nothing).</summary>
    public DataRow? Profile { get; set; }
    public List<SimpleRow> CompletedCourses { get; set; } = new();
    public List<SimpleRow> Skills { get; set; } = new();
    public IEnumerable<SelectListItem> CourseChoices { get; set; } = [];
    public IEnumerable<SelectListItem> SkillChoices { get; set; } = [];
    public UpdateStudentProfileForm Update { get; set; } = new();

    public string Text(string column) =>
        Profile == null || Profile[column] is DBNull ? "—" : Services.DataFormat.Cell(Profile[column]);
}

public class UpdateStudentProfileForm
{
    // All optional: the procedure keeps the current value when a field is left empty (NULL).
    [Range(1, 10, ErrorMessage = "Current semester must be between 1 and 10."), Display(Name = "Current semester")]
    public int? CurrentSemester { get; set; }

    [StringLength(30), Display(Name = "Language level")]
    public string? LanguageLevel { get; set; }

    [StringLength(300), Display(Name = "CV (link or file name)")]
    public string? Cv { get; set; }
}
