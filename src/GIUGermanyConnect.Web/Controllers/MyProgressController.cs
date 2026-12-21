
// Component 4 - Student:
//   my upcoming and past interviews -> Interviews     (dbo.ViewMyInterviews, column "timing")
//   my participations               -> Participations (dbo.ViewMyParticipations)

using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace GIUGermanyConnect.Web.Controllers;

[Authorize(Roles = Roles.Student)]
public class MyProgressController : AppController
{
    private readonly StoredProcedureRunner _sp;

    public MyProgressController(StoredProcedureRunner sp) => _sp = sp;

    public async Task<IActionResult> Interviews()
    {
        // The function itself labels each interview 'Upcoming' or 'Past'; we just split on it.
        const string sql = "SELECT * FROM dbo.ViewMyInterviews(@me) WHERE timing = @timing ORDER BY interview_date, interview_time";
        var vm = new MyInterviewsViewModel
        {
            Upcoming = await _sp.QueryAsync(sql, new SqlParameter("@me", CurrentPersonId), new SqlParameter("@timing", "Upcoming")),
            Past = await _sp.QueryAsync(sql.Replace("ORDER BY interview_date, interview_time", "ORDER BY interview_date DESC"),
                                        new SqlParameter("@me", CurrentPersonId), new SqlParameter("@timing", "Past"))
        };
        return View(vm);
    }

    public async Task<IActionResult> Participations()
    {
        var rows = await _sp.QueryAsync("SELECT * FROM dbo.ViewMyParticipations(@me) ORDER BY start_date DESC",
            new SqlParameter("@me", CurrentPersonId));
        return View(rows);
    }
}
