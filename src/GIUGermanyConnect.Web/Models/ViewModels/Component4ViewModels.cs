// Component 4 member (interviews, decisions, participations).

using System.ComponentModel.DataAnnotations;
using System.Data;

namespace GIUGermanyConnect.Web.Models.ViewModels;

/// <summary>Extra facts per application that the Milestone 2 function does not return.</summary>
public record ApplicationExtras(int AppId, int? ParticipationId, string? ParticipationStatus, List<string> Interviews);

public class ReviewApplicationsViewModel
{
    public int OppId { get; set; }
    public string Title { get; set; } = "";
    public string Type { get; set; } = "";
    public int Capacity { get; set; }
    /// <summary>dbo.ViewOpportunityApplications(@opp_id)</summary>
    public DataTable Applications { get; set; } = new();
    public Dictionary<int, ApplicationExtras> Extras { get; set; } = new();
    /// <summary>Participations exist only for short and mobility programs (rule inside CreateParticipation).</summary>
    public bool ParticipationAllowed => Type is "Short Program" or "Mobility Program";
    public static readonly string[] InterviewModes = { "Online", "On-site", "Hybrid" };
}

public class ScheduleInterviewForm
{
    public int AppId { get; set; }
    public int OppId { get; set; }

    [Required, DataType(DataType.Date)]
    public DateTime? Date { get; set; }

    [Required]
    public TimeSpan? Time { get; set; }

    [Required]
    public string LocationMode { get; set; } = "Online";
}

public class CreateParticipationForm
{
    public int AppId { get; set; }
    public int OppId { get; set; }

    [Required, DataType(DataType.Date)]
    public DateTime? StartDate { get; set; }

    [Required, DataType(DataType.Date)]
    public DateTime? EndDate { get; set; }
}

public class MyInterviewsViewModel
{
    public DataTable Upcoming { get; set; } = new();
    public DataTable Past { get; set; } = new();
}
