
using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models.Db;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

[Authorize(Roles = Roles.Student)]
public class DoctorsController : AppController
{
    private static readonly DoctorInfo[] AllDoctors =
    {
        new DoctorInfo("caroline-sabty", "Dr. Caroline Sabty", "Databases doctor",
                       "Informatics and Computer Science - German International University",
                       "caroline-sabty.jpg", "CS", true),
        new DoctorInfo("slim", "Prof. Dr. Slim Abdennadher", "President of GIU - Professor of Computer Science", "German International University", "slim.jpg", "SA", false),
        new DoctorInfo("nada", "Dr. Nada Sharaf", "GIU doctor", "German International University", "nada.jpg", "NS", false),
        new DoctorInfo("john", "Dr. John Zaki", "GIU doctor", "German International University", "john.jpg", "JZ", false),
        new DoctorInfo("doaa", "Dr. Doaa Elsakout", "GIU doctor", "German International University", "doaa.jpg", "DE", false),
        new DoctorInfo("maggie", "Dr. Maggie Shamma", "GIU doctor", "German International University", "maggie.jpg", "MS", false)
    };

    private const string TablesMissingHint =
        "Run SQL/Course_Feedback.sql in the GIUGermanyConnect database (it is safe to run again), then reload this page.";

    private readonly GiuConnectContext _db;

    public DoctorsController(GiuConnectContext db)
    {
        _db = db;
    }

    public async Task<IActionResult> Index()
    {
        var vm = new DoctorsIndexViewModel();
        foreach (var doctor in AllDoctors)
            vm.Doctors.Add(await BuildCardAsync(doctor));
        return View(vm);
    }

    public async Task<IActionResult> Profile(string? id)
    {
        var doctor = AllDoctors.FirstOrDefault(d => d.Key == id);
        if (doctor == null)
        {
            ShowError("That doctor was not found.", "Open a doctor from the list on the Doctors page.");
            return RedirectToAction(nameof(Index));
        }
        return View(await BuildCardAsync(doctor));
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Rate(string? id, int rating)
    {
        var doctor = AllDoctors.FirstOrDefault(d => d.Key == id);
        if (doctor == null)
            return Fail("That doctor was not found.", "Reload the page and try again.");
        if (rating < 1 || rating > 5)
            return Fail("The rating must be between 1 and 5 stars.", "Click one of the five stars.");

        var me = CurrentPersonId;
        try
        {
            var existing = await _db.DoctorRatings.FirstOrDefaultAsync(x => x.PersonId == me && x.DoctorKey == doctor.Key);
            var isNew = existing == null;
            if (existing == null)
            {
                _db.DoctorRatings.Add(new DoctorRating
                {
                    PersonId = me,
                    DoctorKey = doctor.Key,
                    Rating = rating,
                    RatedAt = DateTime.Now
                });
            }
            else
            {
                existing.Rating = rating;
                existing.RatedAt = DateTime.Now;
            }
            await _db.SaveChangesAsync();

            var all = await _db.DoctorRatings.AsNoTracking()
                .Where(x => x.DoctorKey == doctor.Key)
                .Select(x => x.Rating)
                .ToListAsync();

            return Json(new
            {
                ok = true,
                message = isNew ? "Thank you! Your rating was saved." : "Your rating was updated.",
                average = Math.Round(all.Average(), 1),
                count = all.Count,
                mine = rating
            });
        }
        catch (Exception ex) when (ex is DbUpdateException || ex is SqlException)
        {
            return Fail("The rating could not be saved because of a database problem.", TablesMissingHint);
        }
    }

    private async Task<DoctorCardViewModel> BuildCardAsync(DoctorInfo doctor)
    {
        var card = new DoctorCardViewModel { Doctor = doctor };
        var me = CurrentPersonId;
        try
        {
            var ratings = await _db.DoctorRatings.AsNoTracking()
                .Where(x => x.DoctorKey == doctor.Key)
                .Select(x => new { x.PersonId, x.Rating })
                .ToListAsync();
            card.Count = ratings.Count;
            card.Average = ratings.Count == 0 ? 0 : Math.Round(ratings.Average(x => (double)x.Rating), 1);
            var mine = ratings.FirstOrDefault(x => x.PersonId == me);
            card.MyRating = mine == null ? 0 : mine.Rating;
        }
        catch (SqlException)
        {
            ShowError("The doctor rating table was not found in the database.", TablesMissingHint);
        }
        return card;
    }

    private JsonResult Fail(string message, string hint) => Json(new { ok = false, message, hint });
}
