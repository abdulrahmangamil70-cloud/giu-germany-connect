// Component 2 member (cooperation agreements + professor visits).

using System.ComponentModel.DataAnnotations;
using System.Data;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace GIUGermanyConnect.Web.Models.ViewModels;

// ---------------------------------------------------------- agreements list
public record AgreementRow(int Id, string Title, string University, string Type, DateOnly Start, DateOnly End,
                           string Status, string Coordinator, bool IsMine);

public class AgreementsViewModel
{
    public List<AgreementRow> Agreements { get; set; } = new();
    public bool MineOnly { get; set; }
    public static readonly string[] Statuses = { "Pending", "Active", "Suspended", "Expired", "Terminated" };
}

public class CreateMobilityAgreementViewModel
{
    [Required, StringLength(200), Display(Name = "Agreement title")]
    public string Title { get; set; } = "";

    [StringLength(500)]
    public string? Scope { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Start date")]
    public DateTime? StartDate { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "End date")]
    public DateTime? EndDate { get; set; }

    [Required(ErrorMessage = "Choose the partner university."), Display(Name = "Partner university")]
    public int? PartnerUniId { get; set; }

    [StringLength(500), Display(Name = "Exchange terms")]
    public string? ExchangeTerms { get; set; }

    [StringLength(500), Display(Name = "Double-degree terms")]
    public string? DoubleDegreeTerms { get; set; }

    [Required, Range(1, 1000, ErrorMessage = "Seat quota must be at least 1."), Display(Name = "Seat quota")]
    public int? SeatQuota { get; set; }

    [StringLength(300), Display(Name = "Tuition arrangement")]
    public string? TuitionArrangement { get; set; }

    public IEnumerable<SelectListItem> Universities { get; set; } = [];
}

// ------------------------------------------------- expiring / partner history
public class ExpiringAgreementsViewModel
{
    [Range(1, 3650)]
    public int Days { get; set; } = 90;
    public DataTable Rows { get; set; } = new();
}

public class PartnerHistoryViewModel
{
    public int? UniId { get; set; }
    public string? UniversityName { get; set; }
    public IEnumerable<SelectListItem> Universities { get; set; } = [];
    public DataTable? Rows { get; set; }
}

// ----------------------------------------------------------------- visits
public class ScheduleVisitViewModel
{
    [Required(ErrorMessage = "Choose the visiting professor."), Display(Name = "Partner professor")]
    public int? PartnerProfId { get; set; }

    [Required(ErrorMessage = "Choose the host faculty."), Display(Name = "Host faculty")]
    public int? HostFacultyId { get; set; }

    [Display(Name = "Under agreement (optional)")]
    public int? AgreementId { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Start date")]
    public DateTime? StartDate { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "End date")]
    public DateTime? EndDate { get; set; }

    [StringLength(300)]
    public string? Purpose { get; set; }

    [StringLength(300), Display(Name = "Travel arrangements")]
    public string? TravelArr { get; set; }

    [StringLength(300), Display(Name = "Accommodation")]
    public string? AccommodationArr { get; set; }

    public IEnumerable<SelectListItem> Professors { get; set; } = [];
    public IEnumerable<SelectListItem> Faculties { get; set; } = [];
    public IEnumerable<SelectListItem> Agreements { get; set; } = [];
}

public class AgendaItemForm
{
    public int VisitId { get; set; }

    [Required, Display(Name = "Activity type")]
    public string ActivityType { get; set; } = "Lecture";

    [Required, StringLength(200)]
    public string Title { get; set; } = "";

    [Required, Display(Name = "Date and time")]
    public DateTime? DateTime { get; set; }

    [StringLength(100)]
    public string? Location { get; set; }

    [StringLength(100)]
    public string? Audience { get; set; }

    public static readonly string[] Types = { "Lecture", "Meeting", "Workshop", "Seminar", "Lab Visit", "Other" };
}

public class VisitAgendaViewModel
{
    public int VisitId { get; set; }
    public string Professor { get; set; } = "";
    public string Faculty { get; set; } = "";
    public DateOnly Start { get; set; }
    public DateOnly End { get; set; }
    public string Status { get; set; } = "";
    public string? Purpose { get; set; }
    public DataTable Agenda { get; set; } = new();
    /// <summary>Coordinators may add items; partner professors only view.</summary>
    public bool CanEdit { get; set; }
    public AgendaItemForm NewItem { get; set; } = new();
}

// ------------------------------------------------------- partner professor
public record VisitRow(int Id, DateOnly Start, DateOnly End, string Status, string Faculty, string? Agreement,
                       string? Purpose, int AgendaItems);

public class RequestVisitViewModel
{
    [Required(ErrorMessage = "Choose the agreement the visit belongs to."), Display(Name = "Cooperation agreement")]
    public int? AgreementId { get; set; }

    [Required(ErrorMessage = "Choose the GIU faculty you want to visit."), Display(Name = "Host faculty")]
    public int? HostFacultyId { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Start date")]
    public DateTime? StartDate { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "End date")]
    public DateTime? EndDate { get; set; }

    [StringLength(300)]
    public string? Purpose { get; set; }

    public IEnumerable<SelectListItem> Agreements { get; set; } = [];
    public IEnumerable<SelectListItem> Faculties { get; set; } = [];
}
