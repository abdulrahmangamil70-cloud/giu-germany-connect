
// Component 5 - reports:
//   Cooperation Coordinator: partner dashboard       -> PartnerDashboard (dbo.GetPartnerDashboard)
//   Program Coordinator:     fill rates of open opps  -> FillRates        (dbo.GetOpportunityFillRates)

using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;

namespace GIUGermanyConnect.Web.Controllers;

public class ReportsController : AppController
{
    private readonly StoredProcedureRunner _sp;

    public ReportsController(StoredProcedureRunner sp) => _sp = sp;

    [Authorize(Roles = Roles.CooperationCoordinator)]
    public async Task<IActionResult> PartnerDashboard() =>
        View(await _sp.QueryAsync("SELECT * FROM dbo.GetPartnerDashboard() ORDER BY active_agreements DESC, partner_university"));

    [Authorize(Roles = Roles.ProgramCoordinator)]
    public async Task<IActionResult> FillRates() =>
        View(await _sp.QueryAsync("SELECT * FROM dbo.GetOpportunityFillRates() ORDER BY fill_percentage DESC"));
}
