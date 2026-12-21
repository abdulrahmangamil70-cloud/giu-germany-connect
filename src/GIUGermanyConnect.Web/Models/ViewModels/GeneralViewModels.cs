using System.ComponentModel.DataAnnotations;
using System.Data;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace GIUGermanyConnect.Web.Models.ViewModels;

// ----------------------------------------------------------------- Login
public class LoginViewModel
{
    [Required(ErrorMessage = "Enter your email.")]
    [EmailAddress(ErrorMessage = "Enter a valid email, e.g. name@giu-uni.de.")]
    public string Email { get; set; } = "";

    [Required(ErrorMessage = "Enter your password.")]
    [DataType(DataType.Password)]
    public string Password { get; set; } = "";

   
    public string? ReturnUrl { get; set; }
}

// ----------------------------------------------------- Shared person fields
public abstract class NewAccountViewModel
{
    [Required(ErrorMessage = "Full name is required."), StringLength(150)]
    [Display(Name = "Full name")]
    public string FullName { get; set; } = "";

    [Required(ErrorMessage = "Email is required.")]
    [EmailAddress(ErrorMessage = "Enter a valid email, e.g. name@giu-uni.de.")]
    [StringLength(150)]
    public string Email { get; set; } = "";

    [Phone(ErrorMessage = "Enter a valid phone number.")]
    [StringLength(30)]
    public string? Phone { get; set; }

    [Required(ErrorMessage = "Password is required.")]
    [StringLength(100, MinimumLength = 8, ErrorMessage = "The password must be at least 8 characters long.")]
    [DataType(DataType.Password)]
    public string Password { get; set; } = "";

    [Required(ErrorMessage = "Repeat the password.")]
    [Compare(nameof(Password), ErrorMessage = "The two passwords do not match.")]
    [DataType(DataType.Password)]
    [Display(Name = "Confirm password")]
    public string ConfirmPassword { get; set; } = "";
}

public class RegisterAdminViewModel : NewAccountViewModel { }

public class AddStudentViewModel : NewAccountViewModel
{
    [Required(ErrorMessage = "Student number is required."), StringLength(20)]
    [Display(Name = "Student number")]
    public string StudentNo { get; set; } = "";

  
    [Required, Range(1, 10, ErrorMessage = "Semester must be between 1 and 10.")]
    [Display(Name = "Current semester")]
    public int CurrentSemester { get; set; } = 1;

 
    [Range(0.70, 5.00, ErrorMessage = "GPA must be between 0.70 and 5.00.")]
    [Display(Name = "GPA (German scale)")]
    public decimal? Gpa { get; set; }

    [StringLength(30), Display(Name = "Language level")]
    public string? LanguageLevel { get; set; }

    [StringLength(300), Display(Name = "CV (file path or link)")]
    public string? Cv { get; set; }

    [Required(ErrorMessage = "Choose a program."), Display(Name = "Program")]
    public int? ProgramId { get; set; }

    public IEnumerable<SelectListItem> Programs { get; set; } = [];
}

public class AddAcademicViewModel : NewAccountViewModel
{
    [Required(ErrorMessage = "Academic rank is required."), StringLength(50)]
    [Display(Name = "Academic rank")]
    public string AcademicRank { get; set; } = "";

    [Required(ErrorMessage = "Choose a department."), Display(Name = "Department")]
    public int? DeptId { get; set; }

    public IEnumerable<SelectListItem> Departments { get; set; } = [];
}

public class AddPartnerProfessorViewModel : NewAccountViewModel
{
    [StringLength(50), Display(Name = "Title (e.g. Prof. Dr.)")]
    public string? Title { get; set; }

    [Required(ErrorMessage = "Choose a partner department."), Display(Name = "Partner department")]
    public int? PdeptId { get; set; }

    public IEnumerable<SelectListItem> PartnerDepartments { get; set; } = [];
}

public class AddCompanyRepViewModel : NewAccountViewModel
{
    [Required(ErrorMessage = "Company name is required."), StringLength(150)]
    [Display(Name = "Company name")]
    public string CompanyName { get; set; } = "";

    [StringLength(100)] public string? Sector { get; set; }
    [StringLength(100)] public string? Position { get; set; }
    [StringLength(100)] public string? Location { get; set; }
}

// ------------------------------------------------------------ Admin pages
public class PersonListItem
{
    public int PersonId { get; set; }
    public string FullName { get; set; } = "";
    public string Email { get; set; } = "";
    public string AccountStatus { get; set; } = "";
    public List<string> Roles { get; set; } = [];
    public bool HasLogin { get; set; }
}

public class PeopleListViewModel
{
    public string? Search { get; set; }
    public string? Role { get; set; }
    public string? Status { get; set; }
    public List<PersonListItem> People { get; set; } = [];
}

public class ResetPasswordViewModel
{
    public int PersonId { get; set; }

    [Required(ErrorMessage = "Enter the new password.")]
    [StringLength(100, MinimumLength = 8, ErrorMessage = "The password must be at least 8 characters long.")]
    [DataType(DataType.Password)]
    [Display(Name = "New password")]
    public string NewPassword { get; set; } = "";
}

public class PersonDetailsViewModel
{
    /// <summary>The single row returned by dbo.ViewPersonInfo(@person_id).</summary>
    public DataRow Info { get; set; } = null!;
    public bool IsMe { get; set; }

    public string Text(string column) =>
        Info.Table.Columns.Contains(column) && Info[column] is not DBNull ? Convert.ToString(Info[column])! : "—";
    public bool Has(string column) =>
        Info.Table.Columns.Contains(column) && Info[column] is not DBNull;
}

public class AdminHomeViewModel
{
    /// <summary>Rows of dbo.GetUserStatsByRole().</summary>
    public DataTable Stats { get; set; } = new();
    public int TotalPeople { get; set; }
    public int WithoutLogin { get; set; }
}
