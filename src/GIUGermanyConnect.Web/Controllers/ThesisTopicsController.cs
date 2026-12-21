
// Component 3 - Topic Provider:
//   submit a thesis topic  -> Submit (dbo.SubmitThesisTopic)
//   my submitted topics    -> Index  (dbo.ViewMySubmittedTopics)
// The provider id is always CurrentPersonId.

using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.AspNetCore.Mvc.Rendering;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

[Authorize(Roles = Roles.TopicProvider)]
public class ThesisTopicsController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public ThesisTopicsController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Index()
    {
        var rows = await _sp.QueryAsync("SELECT * FROM dbo.ViewMySubmittedTopics(@me) ORDER BY opp_id DESC",
            new SqlParameter("@me", CurrentPersonId));
        return View(rows);
    }

    [HttpGet]
    public async Task<IActionResult> Submit() =>
        View(await Fill(new SubmitThesisTopicViewModel { AppOpenDate = DateTime.Today, AppCloseDate = DateTime.Today.AddMonths(2) }));

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Submit(SubmitThesisTopicViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.SubmitThesisTopic",
            new SqlParameter("@provider_id", CurrentPersonId),
            new SqlParameter("@title", vm.Title.Trim()),
            new SqlParameter("@description", Clean(vm.Description)),
            new SqlParameter("@app_open_date", vm.AppOpenDate!.Value.Date),
            new SqlParameter("@app_close_date", vm.AppCloseDate!.Value.Date),
            new SqlParameter("@capacity", vm.Capacity),
            new SqlParameter("@location_mode", vm.LocationMode),
            new SqlParameter("@agreement_id", vm.AgreementId),
            new SqlParameter("@expected_outcomes", Clean(vm.ExpectedOutcomes)),
            new SqlParameter("@funding_info", Clean(vm.FundingInfo)),
            new SqlParameter("@travel_info", Clean(vm.TravelInfo)),
            new SqlParameter("@accommodation_info", Clean(vm.AccommodationInfo)),
            new SqlParameter("@supervisor_id", vm.SupervisorId),
            new SqlParameter("@co_supervisor_id", vm.CoSupervisorId));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Index));
    }

    private async Task<SubmitThesisTopicViewModel> Fill(SubmitThesisTopicViewModel vm)
    {
        vm.Agreements = await _db.CooperationAgreements.AsNoTracking()
            .Where(a => a.Status == "Active" || a.Status == "Pending")
            .OrderBy(a => a.Title)
            .Select(a => new SelectListItem($"#{a.AgreementId} {a.Title} ({a.PartnerUni.Uni.Name})", a.AgreementId.ToString()))
            .ToListAsync();
        vm.Supervisors = await _db.GiuAcademics.AsNoTracking().OrderBy(a => a.Person.FullName)
            .Select(a => new SelectListItem($"{a.Person.FullName} ({a.AcademicRank}, {a.Dept.Name})", a.PersonId.ToString()))
            .ToListAsync();
        vm.CoSupervisors = await _db.PartnerProfessors.AsNoTracking().OrderBy(p => p.Person.FullName)
            .Select(p => new SelectListItem($"{p.Person.FullName} ({p.Pdept.PartnerUni.Uni.Name})", p.PersonId.ToString()))
            .ToListAsync();
        return vm;
    }
}
