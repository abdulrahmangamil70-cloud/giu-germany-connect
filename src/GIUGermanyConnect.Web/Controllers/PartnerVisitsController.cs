
// Component 2 - Partner Professor:
//   request a visit to GIU               -> RequestVisit (dbo.RequestVisit)
//   view the agenda of MY visits         -> Visits + Agenda (dbo.ViewVisitAgenda)
// A professor can only open the agenda of a visit that belongs to them: the
// visit is looked up with partner_prof_id = CurrentPersonId before the function is called.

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

[Authorize(Roles = Roles.PartnerProfessor)]
public class PartnerVisitsController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public PartnerVisitsController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Visits()
    {
        var me = CurrentPersonId;
        var rows = await _db.ProfessorVisits.AsNoTracking()
            .Where(v => v.PartnerProfId == me)
            .OrderByDescending(v => v.StartDate)
            .Select(v => new VisitRow(v.VisitId, v.StartDate, v.EndDate, v.Status, v.HostFaculty.Name,
                                      v.Agreement != null ? v.Agreement.Title : null, v.Purpose, v.AgendaItems.Count))
            .ToListAsync();
        return View(rows);
    }

    [HttpGet]
    public async Task<IActionResult> RequestVisit() =>
        View(await Fill(new RequestVisitViewModel { StartDate = DateTime.Today.AddDays(30), EndDate = DateTime.Today.AddDays(34) }));

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> RequestVisit(RequestVisitViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.RequestVisit",
            new SqlParameter("@partner_prof_id", CurrentPersonId),
            new SqlParameter("@agreement_id", vm.AgreementId),
            new SqlParameter("@host_faculty_id", vm.HostFacultyId),
            new SqlParameter("@start_date", vm.StartDate!.Value.Date),
            new SqlParameter("@end_date", vm.EndDate!.Value.Date),
            new SqlParameter("@purpose", Clean(vm.Purpose)));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Visits));
    }

    public async Task<IActionResult> Agenda(int id)
    {
        var me = CurrentPersonId;
        var vm = await _db.ProfessorVisits.AsNoTracking()
            .Where(v => v.VisitId == id && v.PartnerProfId == me)
            .Select(v => new VisitAgendaViewModel
            {
                VisitId = v.VisitId, Professor = v.PartnerProf.Person.FullName, Faculty = v.HostFaculty.Name,
                Start = v.StartDate, End = v.EndDate, Status = v.Status, Purpose = v.Purpose, CanEdit = false
            })
            .FirstOrDefaultAsync();
        if (vm == null)
        {
            ShowError($"Visit {id} is not one of your visits.", "Open a visit from the \"My visits\" list.");
            return RedirectToAction(nameof(Visits));
        }
        vm.Agenda = await _sp.QueryAsync("SELECT * FROM dbo.ViewVisitAgenda(@v) ORDER BY seq_no", new SqlParameter("@v", id));
        // Same page design as the coordinator's agenda, but read-only (CanEdit = false).
        return View("~/Views/Cooperation/Agenda.cshtml", vm);
    }

    private async Task<RequestVisitViewModel> Fill(RequestVisitViewModel vm)
    {
        var me = CurrentPersonId;
        // Only ACTIVE agreements with MY university can be used (the procedure checks this too).
        var myUni = await _db.PartnerProfessors.Where(p => p.PersonId == me)
            .Select(p => (int?)p.Pdept.PartnerUniId).FirstOrDefaultAsync();
        vm.Agreements = await _db.CooperationAgreements.AsNoTracking()
            .Where(a => a.PartnerUniId == myUni && a.Status == "Active")
            .OrderBy(a => a.Title)
            .Select(a => new SelectListItem($"#{a.AgreementId} {a.Title} (until {a.EndDate:yyyy-MM-dd})", a.AgreementId.ToString()))
            .ToListAsync();
        vm.Faculties = await _db.Faculties.AsNoTracking().OrderBy(f => f.Name)
            .Select(f => new SelectListItem(f.Name, f.FacultyId.ToString()))
            .ToListAsync();
        return vm;
    }
}
