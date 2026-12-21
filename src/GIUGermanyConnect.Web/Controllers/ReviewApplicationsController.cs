
// Component 4 - Program Coordinator:
//   view the applications of an opportunity -> Index               (dbo.ViewOpportunityApplications)
//   schedule an interview                    -> ScheduleInterview   (dbo.ScheduleInterview)
//   accept / reject an application           -> Decide              (dbo.DecideApplication - also notifies the student)
//   create the participation record          -> CreateParticipation (dbo.CreateParticipation)

using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

[Authorize(Roles = Roles.ProgramCoordinator)]
public class ReviewApplicationsController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public ReviewApplicationsController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Index(int oppId)
    {
        var vm = await _db.Opportunities.AsNoTracking().Where(o => o.OppId == oppId)
            .Select(o => new ReviewApplicationsViewModel { OppId = o.OppId, Title = o.Title, Type = o.Type, Capacity = o.Capacity })
            .FirstOrDefaultAsync();
        if (vm == null)
        {
            ShowError($"Opportunity {oppId} does not exist.", "Open an opportunity from the Opportunities list.");
            return RedirectToAction("Index", "ManageOpportunities");
        }

        vm.Applications = await _sp.QueryAsync(
            "SELECT * FROM dbo.ViewOpportunityApplications(@opp) ORDER BY app_date", new SqlParameter("@opp", oppId));

        // Interviews and participation per application (plain EF read, used to decide which buttons to show).
        var extras = await _db.Applications.AsNoTracking().Where(a => a.OppId == oppId)
            .Select(a => new
            {
                a.AppId,
                PartId = a.Participation != null ? (int?)a.Participation.PartId : null,
                PartStatus = a.Participation != null ? a.Participation.Status : null,
                Interviews = a.Interviews.OrderBy(i => i.Date).ThenBy(i => i.Time)
                    .Select(i => new { i.Date, i.Time, i.LocationMode, i.Outcome }).ToList()
            })
            .ToListAsync();
        vm.Extras = extras.ToDictionary(e => e.AppId, e => new ApplicationExtras(e.AppId, e.PartId, e.PartStatus,
            e.Interviews.Select(i => $"{i.Date:yyyy-MM-dd} {i.Time:HH\\:mm} · {i.LocationMode} · {i.Outcome}").ToList()));

        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> ScheduleInterview(ScheduleInterviewForm form)
    {
        if (!ModelState.IsValid)
            ShowError("The interview date and time are required.", "Pick a date and a time, then press \"Schedule\".");
        else
            ShowProcResult(await _sp.ExecAsync("dbo.ScheduleInterview",
                new SqlParameter("@app_id", form.AppId),
                new SqlParameter("@date", form.Date!.Value.Date),
                new SqlParameter("@time", System.Data.SqlDbType.Time) { Value = form.Time!.Value },
                new SqlParameter("@location_mode", form.LocationMode)));
        return RedirectToAction(nameof(Index), new { oppId = form.OppId });
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Decide(int appId, int oppId, string decision)
    {
        var result = await _sp.ExecAsync("dbo.DecideApplication",
            new SqlParameter("@app_id", appId),
            new SqlParameter("@status", decision));

        // KEY IDEA 3: DecideApplication also prints the notification text, which can contain any
        // opportunity title - so we verify by reading the status back instead of parsing the message.
        var status = await _db.Applications.AsNoTracking().Where(a => a.AppId == appId).Select(a => a.Status).FirstOrDefaultAsync();
        if (status == decision && (decision == "Accepted" || decision == "Rejected"))
            ShowSuccess($"Application {appId} is now {decision}. The student was notified.");
        else
            ShowProcResult(result, false);
        return RedirectToAction(nameof(Index), new { oppId });
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> CreateParticipation(CreateParticipationForm form)
    {
        if (!ModelState.IsValid)
            ShowError("Start and end dates are required.", "Pick both dates, then press \"Create\".");
        else
            ShowProcResult(await _sp.ExecAsync("dbo.CreateParticipation",
                new SqlParameter("@app_id", form.AppId),
                new SqlParameter("@start_date", form.StartDate!.Value.Date),
                new SqlParameter("@end_date", form.EndDate!.Value.Date)));
        return RedirectToAction(nameof(Index), new { oppId = form.OppId });
    }
}
