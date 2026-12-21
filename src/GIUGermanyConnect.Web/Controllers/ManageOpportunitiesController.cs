
// Component 3 - Program Coordinator (every GIU academic has this role):
//   create a short program                       -> CreateShortProgram (dbo.CreateShortProgram)
//   add an eligible program to an opportunity    -> AddEligibleProgram (dbo.AddEligibleProgram)
// Index lists the opportunities (EF read) and links to Component 4 (applications).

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

[Authorize(Roles = Roles.ProgramCoordinator)]
public class ManageOpportunitiesController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public ManageOpportunitiesController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Index(string? type)
    {
        var query = _db.Opportunities.AsNoTracking();
        if (type != null && OpportunityTypes.All.Contains(type)) query = query.Where(o => o.Type == type);
        else type = null;

        var rows = await query.OrderByDescending(o => o.AppCloseDate)
            .Select(o => new OpportunityRow(o.OppId, o.Title, o.Type, o.Status, o.AppOpenDate, o.AppCloseDate,
                                            o.Capacity, o.LocationMode, o.Programs.Count, o.Applications.Count))
            .ToListAsync();
        return View(new ManageOpportunitiesViewModel { Type = type, Opportunities = rows });
    }

    // ------------------------------------------------------------ short program
    [HttpGet]
    public async Task<IActionResult> CreateShortProgram() =>
        View(await Fill(new CreateShortProgramViewModel { AppOpenDate = DateTime.Today, AppCloseDate = DateTime.Today.AddMonths(1) }));

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> CreateShortProgram(CreateShortProgramViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.CreateShortProgram",
            new SqlParameter("@title", vm.Title.Trim()),
            new SqlParameter("@description", Clean(vm.Description)),
            new SqlParameter("@app_open_date", vm.AppOpenDate!.Value.Date),
            new SqlParameter("@app_close_date", vm.AppCloseDate!.Value.Date),
            new SqlParameter("@capacity", vm.Capacity),
            new SqlParameter("@location_mode", vm.LocationMode),
            new SqlParameter("@agreement_id", vm.AgreementId),
            new SqlParameter("@duration", Clean(vm.Duration)),
            new SqlParameter("@location", Clean(vm.Location)),
            new SqlParameter("@hosting_arrangements", Clean(vm.HostingArrangements)),
            new SqlParameter("@host_uni_id", vm.HostUniId));

        if (!ShowProcResult(result)) return View(await Fill(vm));

        // Next natural step: choose which programs may apply.
        var newId = await _db.Opportunities.Where(o => o.Title == vm.Title.Trim() && o.Type == "Short Program")
            .OrderByDescending(o => o.OppId).Select(o => o.OppId).FirstAsync();
        return RedirectToAction(nameof(EligiblePrograms), new { id = newId });
    }

    // -------------------------------------------------------- eligible programs
    public async Task<IActionResult> EligiblePrograms(int id)
    {
        var vm = await _db.Opportunities.AsNoTracking().Where(o => o.OppId == id)
            .Select(o => new EligibleProgramsViewModel
            {
                OppId = o.OppId, Title = o.Title, Type = o.Type,
                Current = o.Programs.OrderBy(p => p.Name)
                    .Select(p => new SimpleRow(p.ProgramId, p.Name, p.DegreeLevel)).ToList()
            })
            .FirstOrDefaultAsync();
        if (vm == null)
        {
            ShowError($"Opportunity {id} does not exist.", "Choose an opportunity from the list.");
            return RedirectToAction(nameof(Index));
        }
        var currentIds = vm.Current.Select(c => c.Id).ToList();
        vm.Choices = await _db.Programs.AsNoTracking().Where(p => !currentIds.Contains(p.ProgramId))
            .OrderBy(p => p.Name)
            .Select(p => new SelectListItem($"{p.Name} ({p.DegreeLevel})", p.ProgramId.ToString()))
            .ToListAsync();
        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> AddEligibleProgram(int oppId, int? programId)
    {
        if (programId == null)
            ShowError("No program was selected.", "Choose a program from the list, then press \"Add\".");
        else
            ShowProcResult(await _sp.ExecAsync("dbo.AddEligibleProgram",
                new SqlParameter("@opp_id", oppId),
                new SqlParameter("@program_id", programId)));
        return RedirectToAction(nameof(EligiblePrograms), new { id = oppId });
    }

    private async Task<CreateShortProgramViewModel> Fill(CreateShortProgramViewModel vm)
    {
        vm.Agreements = await _db.CooperationAgreements.AsNoTracking()
            .Where(a => a.Status == "Active" || a.Status == "Pending")
            .OrderBy(a => a.Title)
            .Select(a => new SelectListItem($"#{a.AgreementId} {a.Title} ({a.PartnerUni.Uni.Name})", a.AgreementId.ToString()))
            .ToListAsync();
        vm.Universities = await _db.Universities.AsNoTracking().OrderBy(u => u.Name)
            .Select(u => new SelectListItem($"{u.Name} ({u.Country})", u.UniId.ToString()))
            .ToListAsync();
        return vm;
    }
}
