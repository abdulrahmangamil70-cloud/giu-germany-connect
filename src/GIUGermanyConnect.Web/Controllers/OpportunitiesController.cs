
// Component 3 - Student:
//   browse open opportunities by type   -> Browse          (dbo.BrowseOpenOpportunities)
//   opportunities I am eligible for     -> Browse?eligibleOnly=true (dbo.ViewEligibleOpportunities)
//   view the details of an opportunity  -> Details         (dbo.ViewOpportunityDetails + dbo.ViewMissingRequirements)
//   apply                               -> Apply           (dbo.SubmitApplication)
//   withdraw a pending application      -> Withdraw        (dbo.WithdrawApplication)
//   my applications                     -> MyApplications  (dbo.ViewMyApplications)
// The student id is always CurrentPersonId.

using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

[Authorize(Roles = Roles.Student)]
public class OpportunitiesController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public OpportunitiesController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Browse(string? type, bool eligibleOnly = false)
    {
        // Only accept a known type (anything else = all types).
        if (type != null && !OpportunityTypes.All.Contains(type)) type = null;

        var rows = eligibleOnly
            ? await _sp.QueryAsync(
                "SELECT * FROM dbo.ViewEligibleOpportunities(@me) WHERE (@type IS NULL OR type = @type) ORDER BY closing_date",
                new SqlParameter("@me", CurrentPersonId), new SqlParameter("@type", System.Data.SqlDbType.VarChar, 30) { Value = type })
            : await _sp.QueryAsync("SELECT * FROM dbo.BrowseOpenOpportunities(@type) ORDER BY closing_date",
                new SqlParameter("@type", System.Data.SqlDbType.VarChar, 30) { Value = type });

        return View(new BrowseOpportunitiesViewModel { Type = type, EligibleOnly = eligibleOnly, Rows = rows });
    }

    public async Task<IActionResult> Details(int id)
    {
        var details = await _sp.QueryAsync("SELECT * FROM dbo.ViewOpportunityDetails(@id)", new SqlParameter("@id", id));
        if (details.Rows.Count == 0)
        {
            ShowError($"Opportunity {id} does not exist.", "Choose an opportunity from the Browse list.");
            return RedirectToAction(nameof(Browse));
        }

        var me = CurrentPersonId;
        var myApp = await _db.Applications.AsNoTracking()
            .Where(a => a.StudentId == me && a.OppId == id && a.Status != "Withdrawn")
            .Select(a => new { a.AppId, a.Status })
            .FirstOrDefaultAsync();

        var row = details.Rows[0];
        var today = DateTime.Today;
        var vm = new OpportunityDetailsViewModel
        {
            OppId = id,
            Details = row,
            // Shows the student what is missing BEFORE they apply (the "steps to correct").
            Missing = await _sp.QueryAsync("SELECT * FROM dbo.ViewMissingRequirements(@me, @id)",
                new SqlParameter("@me", me), new SqlParameter("@id", id)),
            MyApplicationId = myApp?.AppId,
            MyApplicationStatus = myApp?.Status,
            IsOpen = string.Equals(row["status"] as string, "Open", StringComparison.OrdinalIgnoreCase)
                     && row["app_open_date"] is DateTime open && row["app_close_date"] is DateTime close
                     && today >= open && today <= close
        };
        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Apply(int oppId, string? info)
    {
        var result = await _sp.ExecAsync("dbo.SubmitApplication",
            new SqlParameter("@student_id", CurrentPersonId),
            new SqlParameter("@opp_id", oppId),
            new SqlParameter("@info", Clean(info)));

        if (ShowProcResult(result)) return RedirectToAction(nameof(MyApplications));

        // The procedure tells the student to "check ViewMissingRequirements" - the Details page lists them.
        if (result.Message.Contains("eligibility", StringComparison.OrdinalIgnoreCase))
            ShowError(result.Message, "Look at \"What you are still missing\" below: add those completed courses and skills to your profile (My profile), then apply again.");
        return RedirectToAction(nameof(Details), new { id = oppId });
    }

    public async Task<IActionResult> MyApplications()
    {
        var rows = await _sp.QueryAsync("SELECT * FROM dbo.ViewMyApplications(@me) ORDER BY app_date DESC",
            new SqlParameter("@me", CurrentPersonId));
        return View(rows);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Withdraw(int appId)
    {
        var result = await _sp.ExecAsync("dbo.WithdrawApplication",
            new SqlParameter("@app_id", appId),
            new SqlParameter("@student_id", CurrentPersonId));   // the procedure checks ownership

        // KEY IDEA 3: read the row back to be sure.
        var status = await _db.Applications.AsNoTracking().Where(a => a.AppId == appId)
            .Select(a => a.Status).FirstOrDefaultAsync();
        ShowProcResult(result, status == "Withdrawn" && !result.LooksLikeError);
        return RedirectToAction(nameof(MyApplications));
    }
}
