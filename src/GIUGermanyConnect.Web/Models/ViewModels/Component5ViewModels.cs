// Component 5 member (research, notifications, reports).

using System.ComponentModel.DataAnnotations;
using System.Data;
using Microsoft.AspNetCore.Mvc.Rendering;

namespace GIUGermanyConnect.Web.Models.ViewModels;

public record ProjectRow(int Id, string Title, string Status, DateOnly Start, DateOnly? End, string MyRole, string? Agreement, int Partners);

public class CreateResearchProjectViewModel
{
    [Required, StringLength(200)]
    public string Title { get; set; } = "";

    [StringLength(1000)]
    public string? Description { get; set; }

    [Required, DataType(DataType.Date), Display(Name = "Start date")]
    public DateTime? StartDate { get; set; }

    [DataType(DataType.Date), Display(Name = "End date (optional)")]
    public DateTime? EndDate { get; set; }

    [Display(Name = "Research agreement (optional)")]
    public int? ResAgreementId { get; set; }

    public IEnumerable<SelectListItem> Agreements { get; set; } = [];
}

public class JoinProjectViewModel
{
    [Required(ErrorMessage = "Choose a project."), Display(Name = "Research project")]
    public int? ProjectId { get; set; }

    [Required, StringLength(50), Display(Name = "My role")]
    public string Role { get; set; } = "Co-Investigator";

    public IEnumerable<SelectListItem> Projects { get; set; } = [];
    /// <summary>dbo.ViewMyResearchProjects(@me)</summary>
    public DataTable MyProjects { get; set; } = new();
}

public class NotificationsViewModel
{
    public bool UnreadOnly { get; set; }
    public int UnreadCount { get; set; }
    /// <summary>dbo.ViewMyNotifications(@me, @unread_only)</summary>
    public DataTable Rows { get; set; } = new();
}

public class SendNotificationViewModel
{
    [Required(ErrorMessage = "Choose who receives the notification."), Display(Name = "Recipient")]
    public int? RecipientId { get; set; }

    [Required, StringLength(500)]
    public string Message { get; set; } = "";

    [Required]
    public string Category { get; set; } = "General";

    [Required]
    public string Urgency { get; set; } = "Normal";

    public IEnumerable<SelectListItem> People { get; set; } = [];
    public static readonly string[] Categories = { "General", "Deadline", "Status Change", "Offer", "Approval", "Visit Agenda" };
    public static readonly string[] Urgencies = { "Low", "Normal", "High", "Urgent" };
}
