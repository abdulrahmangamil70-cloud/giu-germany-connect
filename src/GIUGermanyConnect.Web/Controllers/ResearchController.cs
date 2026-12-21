
// Component 5 - research collaboration:
//   GIU Academic:      create a research project (I become Principal Investigator) -> Create (dbo.CreateResearchProject)
//                      list my projects                                            -> Index  (EF read of GIU_Participates)
//   Partner Professor: join a project with a role                                  -> Join   (dbo.JoinResearchProject)
//                      view my projects                                            -> Join   (dbo.ViewMyResearchProjects)
// Each action has its own [Authorize(Roles = ...)] because two roles share this controller.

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

public class ResearchController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public ResearchController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    // ============================================================ GIU academic
    [Authorize(Roles = Roles.GIUAcademic)]
    public async Task<IActionResult> Index()
    {
        var me = CurrentPersonId;
        var rows = await _db.GiuParticipates.AsNoTracking().Where(g => g.AcademicId == me)
            .OrderByDescending(g => g.Project.StartDate)
            .Select(g => new ProjectRow(g.ProjectId, g.Project.Title, g.Project.Status, g.Project.StartDate, g.Project.EndDate,
                                        g.Role, g.Project.ResAgreement != null ? g.Project.ResAgreement.Agreement.Title : null,
                                        g.Project.PpParticipates.Count))
            .ToListAsync();
        return View(rows);
    }

    [HttpGet, Authorize(Roles = Roles.GIUAcademic)]
    public async Task<IActionResult> Create() => View(await Fill(new CreateResearchProjectViewModel { StartDate = DateTime.Today }));

    [HttpPost, ValidateAntiForgeryToken, Authorize(Roles = Roles.GIUAcademic)]
    public async Task<IActionResult> Create(CreateResearchProjectViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.CreateResearchProject",
            new SqlParameter("@title", vm.Title.Trim()),
            new SqlParameter("@description", Clean(vm.Description)),
            new SqlParameter("@start_date", vm.StartDate!.Value.Date),
            new SqlParameter("@end_date", vm.EndDate?.Date),
            new SqlParameter("@res_agreement_id", vm.ResAgreementId),
            new SqlParameter("@academic_id", CurrentPersonId));     // me = Principal Investigator

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Index));
    }

    // ======================================================= partner professor
    [HttpGet, Authorize(Roles = Roles.PartnerProfessor)]
    public async Task<IActionResult> Join() => View(await Fill(new JoinProjectViewModel()));

    [HttpPost, ValidateAntiForgeryToken, Authorize(Roles = Roles.PartnerProfessor)]
    public async Task<IActionResult> Join(JoinProjectViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.JoinResearchProject",
            new SqlParameter("@partner_prof_id", CurrentPersonId),
            new SqlParameter("@project_id", vm.ProjectId),
            new SqlParameter("@role", vm.Role.Trim()));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Join));
    }

    // ================================================================= helpers
    private async Task<CreateResearchProjectViewModel> Fill(CreateResearchProjectViewModel vm)
    {
        vm.Agreements = await _db.ResearchAgreements.AsNoTracking()
            .OrderBy(r => r.Agreement.Title)
            .Select(r => new SelectListItem($"#{r.AgreementId} {r.Agreement.Title} ({r.Agreement.PartnerUni.Uni.Name}, {r.Agreement.Status})", r.AgreementId.ToString()))
            .ToListAsync();
        return vm;
    }

    private async Task<JoinProjectViewModel> Fill(JoinProjectViewModel vm)
    {
        var me = CurrentPersonId;
        vm.MyProjects = await _sp.QueryAsync("SELECT * FROM dbo.ViewMyResearchProjects(@me) ORDER BY project_id DESC",
            new SqlParameter("@me", me));
        // Offer only projects that can still be joined and that I am not already in.
        vm.Projects = await _db.ResearchProjects.AsNoTracking()
            .Where(p => p.Status != "Completed" && p.Status != "Cancelled" && !p.PpParticipates.Any(x => x.PartnerProfId == me))
            .OrderBy(p => p.Title)
            .Select(p => new SelectListItem($"#{p.ProjectId} {p.Title} ({p.Status})", p.ProjectId.ToString()))
            .ToListAsync();
        return vm;
    }
}
