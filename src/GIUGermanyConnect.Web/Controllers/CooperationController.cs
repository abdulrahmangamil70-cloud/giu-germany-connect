
// Component 2 - Cooperation Coordinator 
//   create a mobility agreement            -> CreateAgreement  (dbo.CreateMobilityAgreement)
//   update the status of an agreement      -> UpdateStatus     (dbo.UpdateAgreementStatus)
//   agreements expiring in the next N days -> Expiring         (dbo.GetExpiringAgreements)
//   history of a partner university        -> PartnerHistory   (dbo.ViewPartnerHistory)
//   schedule a professor visit             -> ScheduleVisit    (dbo.ScheduleProfessorVisit)
//   add an agenda item to a visit          -> AddAgendaItem    (dbo.AddAgendaItem)
//   my coordinated visits                  -> Visits           (dbo.ViewMyCoordinatedVisits)
// The coordinator is ALWAYS the logged-in academic (CurrentPersonId).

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

[Authorize(Roles = Roles.CooperationCoordinator)]
public class CooperationController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public CooperationController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    // ================================================================ AGREEMENTS
    public async Task<IActionResult> Agreements(bool mineOnly = false)
    {
        var me = CurrentPersonId;
        var query = _db.CooperationAgreements.AsNoTracking();
        if (mineOnly) query = query.Where(a => a.CoordinatorId == me);

        var rows = await query.OrderBy(a => a.EndDate)
            .Select(a => new AgreementRow(
                a.AgreementId, a.Title, a.PartnerUni.Uni.Name,
                a.MobilityAgreement != null ? "Mobility" : a.ResearchAgreement != null ? "Research" : a.GeneralMoU != null ? "General MoU" : "Cooperation",
                a.StartDate, a.EndDate, a.Status, a.Coordinator.Person.FullName, a.CoordinatorId == me))
            .ToListAsync();

        return View(new AgreementsViewModel { Agreements = rows, MineOnly = mineOnly });
    }

    [HttpGet]
    public async Task<IActionResult> CreateAgreement() =>
        View(await Fill(new CreateMobilityAgreementViewModel { StartDate = DateTime.Today, EndDate = DateTime.Today.AddYears(3) }));

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> CreateAgreement(CreateMobilityAgreementViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.CreateMobilityAgreement",
            new SqlParameter("@title", vm.Title.Trim()),
            new SqlParameter("@scope", Clean(vm.Scope)),
            new SqlParameter("@start_date", vm.StartDate!.Value.Date),
            new SqlParameter("@end_date", vm.EndDate!.Value.Date),
            new SqlParameter("@partner_uni_id", vm.PartnerUniId),
            new SqlParameter("@coordinator_id", CurrentPersonId),     // me, never from the form
            new SqlParameter("@exchange_terms", Clean(vm.ExchangeTerms)),
            new SqlParameter("@double_degree_terms", Clean(vm.DoubleDegreeTerms)),
            new SqlParameter("@seat_quota", vm.SeatQuota),
            new SqlParameter("@tuition_arrangement", Clean(vm.TuitionArrangement)));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Agreements), new { mineOnly = true });
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> UpdateStatus(int agreementId, string status, bool mineOnly = false)
    {
        // Only the coordinator of an agreement may change it.
        var agreement = await _db.CooperationAgreements.AsNoTracking().FirstOrDefaultAsync(a => a.AgreementId == agreementId);
        if (agreement == null || agreement.CoordinatorId != CurrentPersonId)
        {
            ShowError("You can only change the status of agreements that you coordinate.",
                      "Use the \"Only mine\" filter to see your agreements, or ask that agreement's coordinator.");
            return RedirectToAction(nameof(Agreements), new { mineOnly });
        }
        if (agreement.Status == status)
        {
            ShowError($"Agreement {agreementId} is already {status}.", "Choose a different status in the drop-down, then press Update.");
            return RedirectToAction(nameof(Agreements), new { mineOnly });
        }

        var result = await _sp.ExecAsync("dbo.UpdateAgreementStatus",
            new SqlParameter("@agreement_id", agreementId),
            new SqlParameter("@status", status));

        // KEY IDEA 3: reliable check - read the status back from the table.
        var now = await _db.CooperationAgreements.AsNoTracking()
            .Where(a => a.AgreementId == agreementId).Select(a => a.Status).FirstAsync();
        ShowProcResult(result, now == status);
        return RedirectToAction(nameof(Agreements), new { mineOnly });
    }

    public async Task<IActionResult> Expiring(int days = 90)
    {
        if (days < 1 || days > 3650)
        {
            ShowError("The number of days must be between 1 and 3650.", "Type a number of days such as 30, 90 or 365.");
            days = 90;
        }
        var rows = await _sp.QueryAsync("SELECT * FROM dbo.GetExpiringAgreements(@days) ORDER BY days_remaining",
            new SqlParameter("@days", days));
        return View(new ExpiringAgreementsViewModel { Days = days, Rows = rows });
    }

    public async Task<IActionResult> PartnerHistory(int? uniId)
    {
        var vm = new PartnerHistoryViewModel
        {
            UniId = uniId,
            Universities = await PartnerUniversityList()
        };
        if (uniId != null)
        {
            vm.UniversityName = await _db.Universities.Where(u => u.UniId == uniId).Select(u => u.Name).FirstOrDefaultAsync();
            vm.Rows = await _sp.QueryAsync("SELECT * FROM dbo.ViewPartnerHistory(@uni) ORDER BY start_date",
                new SqlParameter("@uni", uniId));
        }
        return View(vm);
    }

    // ==================================================================== VISITS
    public async Task<IActionResult> Visits()
    {
        var rows = await _sp.QueryAsync("SELECT * FROM dbo.ViewMyCoordinatedVisits(@me) ORDER BY start_date DESC",
            new SqlParameter("@me", CurrentPersonId));
        return View(rows);
    }

    [HttpGet]
    public async Task<IActionResult> ScheduleVisit() =>
        View(await Fill(new ScheduleVisitViewModel { StartDate = DateTime.Today.AddDays(14), EndDate = DateTime.Today.AddDays(18) }));

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> ScheduleVisit(ScheduleVisitViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.ScheduleProfessorVisit",
            new SqlParameter("@partner_prof_id", vm.PartnerProfId),
            new SqlParameter("@host_faculty_id", vm.HostFacultyId),
            new SqlParameter("@coordinator_id", CurrentPersonId),
            new SqlParameter("@agreement_id", vm.AgreementId),
            new SqlParameter("@start_date", vm.StartDate!.Value.Date),
            new SqlParameter("@end_date", vm.EndDate!.Value.Date),
            new SqlParameter("@purpose", Clean(vm.Purpose)),
            new SqlParameter("@travel_arr", Clean(vm.TravelArr)),
            new SqlParameter("@accommodation_arr", Clean(vm.AccommodationArr)));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Visits));
    }

    public async Task<IActionResult> Agenda(int id)
    {
        var vm = await LoadAgenda(id);
        if (vm == null)
        {
            ShowError($"Visit {id} is not one of the visits you coordinate.", "Open a visit from the \"My coordinated visits\" list.");
            return RedirectToAction(nameof(Visits));
        }
        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> AddAgendaItem([Bind(Prefix = "NewItem")] AgendaItemForm form)
    {
        var vm = await LoadAgenda(form.VisitId);
        if (vm == null)
        {
            ShowError($"Visit {form.VisitId} is not one of the visits you coordinate.", "Open a visit from the \"My coordinated visits\" list.");
            return RedirectToAction(nameof(Visits));
        }
        if (!ModelState.IsValid)
        {
            vm.NewItem = form;
            return View(nameof(Agenda), vm);
        }

        var result = await _sp.ExecAsync("dbo.AddAgendaItem",
            new SqlParameter("@visit_id", form.VisitId),
            new SqlParameter("@activity_type", form.ActivityType),
            new SqlParameter("@title", form.Title.Trim()),
            new SqlParameter("@date_time", form.DateTime),
            new SqlParameter("@location", Clean(form.Location)),
            new SqlParameter("@audience", Clean(form.Audience)));

        if (!ShowProcResult(result))
        {
            vm.NewItem = form;
            return View(nameof(Agenda), vm);
        }
        return RedirectToAction(nameof(Agenda), new { id = form.VisitId });
    }

    // ================================================================== helpers
    /// <summary>Loads a visit + its agenda (dbo.ViewVisitAgenda) if I coordinate it; otherwise null.</summary>
    private async Task<VisitAgendaViewModel?> LoadAgenda(int visitId)
    {
        var me = CurrentPersonId;
        var vm = await _db.ProfessorVisits.AsNoTracking()
            .Where(v => v.VisitId == visitId && v.CoordinatorId == me)
            .Select(v => new VisitAgendaViewModel
            {
                VisitId = v.VisitId, Professor = v.PartnerProf.Person.FullName, Faculty = v.HostFaculty.Name,
                Start = v.StartDate, End = v.EndDate, Status = v.Status, Purpose = v.Purpose, CanEdit = true
            })
            .FirstOrDefaultAsync();
        if (vm == null) return null;

        vm.Agenda = await _sp.QueryAsync("SELECT * FROM dbo.ViewVisitAgenda(@v) ORDER BY seq_no", new SqlParameter("@v", visitId));
        vm.NewItem = new AgendaItemForm { VisitId = visitId, DateTime = vm.Start.ToDateTime(new TimeOnly(10, 0)) };
        return vm;
    }

    private async Task<List<SelectListItem>> PartnerUniversityList() =>
        await _db.PartnerUniversities.AsNoTracking().OrderBy(u => u.Uni.Name)
            .Select(u => new SelectListItem($"{u.Uni.Name} ({u.Uni.Country}) - {u.PartnershipStatus}", u.UniId.ToString()))
            .ToListAsync();

    private async Task<CreateMobilityAgreementViewModel> Fill(CreateMobilityAgreementViewModel vm)
    {
        vm.Universities = await PartnerUniversityList();
        return vm;
    }

    private async Task<ScheduleVisitViewModel> Fill(ScheduleVisitViewModel vm)
    {
        vm.Professors = await _db.PartnerProfessors.AsNoTracking().OrderBy(p => p.Person.FullName)
            .Select(p => new SelectListItem($"{p.Person.FullName} - {p.Pdept.PartnerUni.Uni.Name}", p.PersonId.ToString()))
            .ToListAsync();
        vm.Faculties = await _db.Faculties.AsNoTracking().OrderBy(f => f.Name)
            .Select(f => new SelectListItem(f.Name, f.FacultyId.ToString()))
            .ToListAsync();
        vm.Agreements = await _db.CooperationAgreements.AsNoTracking()
            .Where(a => a.Status != "Expired" && a.Status != "Terminated")
            .OrderBy(a => a.PartnerUni.Uni.Name)
            .Select(a => new SelectListItem($"#{a.AgreementId} {a.Title} ({a.PartnerUni.Uni.Name}, {a.Status})", a.AgreementId.ToString()))
            .ToListAsync();
        return vm;
    }
}
