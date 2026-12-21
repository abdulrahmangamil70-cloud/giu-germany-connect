// Component 3 member (opportunities + applications).

using System.ComponentModel.DataAnnotations;
using System.Data;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace GIUGermanyConnect.Web.Models.ViewModels;

public static class OpportunityTypes
{
    public static readonly string[] All = { "Thesis Topic", "Short Program", "Mobility Program" };
    public static readonly string[] LocationModes = { "Germany", "Egypt", "Hybrid", "Online" };
}

// ------------------------------------------------- Program Coordinator
public record OpportunityRow(int Id, string Title, string Type, string Status, DateOnly Open, DateOnly Close,
                             int Capacity, string LocationMode, int EligiblePrograms, int Applications);

public class ManageOpportunitiesViewModel
{
    public string? Type { get; set; }
    public List<OpportunityRow> Opportunities { get; set; } = new();
}

public class CreateShortProgramViewModel
{
    [Required, StringLength(200)]
    public string Title { get; set; } = "";

    [StringLength(1000)]
    public string? Description { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Applications open")]
    public DateTime? AppOpenDate { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Applications close")]
    public DateTime? AppCloseDate { get; set; }

    [Required, Range(1, 1000, ErrorMessage = "Capacity must be at least 1.")]
    public int? Capacity { get; set; }

    [Required, Display(Name = "Location mode")]
    public string LocationMode { get; set; } = "Germany";

    [Display(Name = "Under agreement (optional)")]
    public int? AgreementId { get; set; }

    [StringLength(50), Display(Name = "Duration")]
    public string? Duration { get; set; }

    [StringLength(100), Display(Name = "Location (city / campus)")]
    public string? Location { get; set; }

    [StringLength(300), Display(Name = "Hosting arrangements")]
    public string? HostingArrangements { get; set; }

    [Required(ErrorMessage = "Choose the host university."), Display(Name = "Host university")]
    public int? HostUniId { get; set; }

    public IEnumerable<SelectListItem> Agreements { get; set; } = [];
    public IEnumerable<SelectListItem> Universities { get; set; } = [];
}

public class EligibleProgramsViewModel
{
    public int OppId { get; set; }
    public string Title { get; set; } = "";
    public string Type { get; set; } = "";
    public List<SimpleRow> Current { get; set; } = new();
    public IEnumerable<SelectListItem> Choices { get; set; } = [];
}

// ------------------------------------------------------- Topic Provider
public class SubmitThesisTopicViewModel
{
    [Required, StringLength(200)]
    public string Title { get; set; } = "";

    [StringLength(1000)]
    public string? Description { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Applications open")]
    public DateTime? AppOpenDate { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Applications close")]
    public DateTime? AppCloseDate { get; set; }

    [Required, Range(1, 100, ErrorMessage = "Capacity must be at least 1.")]
    public int? Capacity { get; set; } = 1;

    [Required, Display(Name = "Location mode")]
    public string LocationMode { get; set; } = "Germany";

    [Display(Name = "Under agreement (optional)")]
    public int? AgreementId { get; set; }

    [StringLength(500), Display(Name = "Expected outcomes")]
    public string? ExpectedOutcomes { get; set; }

    [StringLength(300), Display(Name = "Funding")]
    public string? FundingInfo { get; set; }

    [StringLength(300), Display(Name = "Travel")]
    public string? TravelInfo { get; set; }

    [StringLength(300), Display(Name = "Accommodation")]
    public string? AccommodationInfo { get; set; }

    [Required(ErrorMessage = "Choose the GIU supervisor."), Display(Name = "GIU supervisor")]
    public int? SupervisorId { get; set; }

    [Display(Name = "Partner co-supervisor (optional)")]
    public int? CoSupervisorId { get; set; }

    public IEnumerable<SelectListItem> Agreements { get; set; } = [];
    public IEnumerable<SelectListItem> Supervisors { get; set; } = [];
    public IEnumerable<SelectListItem> CoSupervisors { get; set; } = [];
}

// ------------------------------------------------------------- Student
public class BrowseOpportunitiesViewModel
{
    public string? Type { get; set; }
    /// <summary>true = "eligible for me" list (ViewEligibleOpportunities), false = all open (BrowseOpenOpportunities).</summary>
    public bool EligibleOnly { get; set; }
    public DataTable Rows { get; set; } = new();
}

public class OpportunityDetailsViewModel
{
    /// <summary>One row of dbo.ViewOpportunityDetails.</summary>
    public DataRow Details { get; set; } = null!;
    /// <summary>dbo.ViewMissingRequirements for the logged-in student.</summary>
    public DataTable Missing { get; set; } = new();
    /// <summary>My current (not withdrawn) application to this opportunity, if any.</summary>
    public int? MyApplicationId { get; set; }
    public string? MyApplicationStatus { get; set; }
    public bool IsOpen { get; set; }
    public int OppId { get; set; }

    public string Text(string column) =>
        Details.Table.Columns.Contains(column) && Details[column] is not DBNull ? Services.DataFormat.Cell(Details[column]) : "";
}
