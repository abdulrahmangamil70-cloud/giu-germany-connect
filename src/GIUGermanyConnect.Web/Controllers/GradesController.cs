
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
public class GradesController : AppController
{
    private const string TablesMissingHint =
        "Run SQL/Course_Feedback.sql in the GIUGermanyConnect database (it is safe to run again), then reload this page.";

    private readonly GiuConnectContext _db;

    public GradesController(GiuConnectContext db)
    {
        _db = db;
    }

    public async Task<IActionResult> Index()
    {
        var me = CurrentPersonId;
        var vm = new GradesViewModel();

        var info = await _db.Students.AsNoTracking()
            .Where(s => s.PersonId == me)
            .Select(s => new { s.Gpa, s.CurrentSemester, ProgramName = s.Program.Name, Credits = s.Program.TotalCreditHours })
            .FirstOrDefaultAsync();
        if (info != null)
        {
            vm.Gpa = info.Gpa;
            vm.CurrentSemester = info.CurrentSemester;
            vm.ProgramName = info.ProgramName;
            vm.ProgramCredits = info.Credits;
        }

        var completed = await _db.Students.AsNoTracking()
            .Where(s => s.PersonId == me)
            .SelectMany(s => s.Courses)
            .Select(c => new { c.CourseId, c.Code, c.Title, c.CreditHours, c.Level })
            .ToListAsync();
        completed = completed.OrderBy(c => c.Level).ThenBy(c => c.Code).ToList();

        var scores = new Dictionary<int, int>();
        try
        {
            scores = await _db.CourseSelfRatings.AsNoTracking()
                .Where(x => x.StudentId == me)
                .ToDictionaryAsync(x => x.CourseId, x => x.Score);
        }
        catch (SqlException)
        {
            ShowError("The grades tables were not found in the database.", TablesMissingHint);
        }

        var grades = new Dictionary<int, (int Semester, decimal Grade)>();
        try
        {
            var gradeRows = await _db.CourseGrades.AsNoTracking()
                .Where(x => x.StudentId == me)
                .ToListAsync();
            grades = gradeRows.ToDictionary(x => x.CourseId, x => (x.Semester, x.Grade));
        }
        catch (SqlException)
        {
            ShowError("The grades table was not found in the database.", "Run SQL/Course_Grades.sql in the GIUGermanyConnect database, then reload this page.");
        }

        foreach (var c in completed)
        {
            vm.Courses.Add(new GradeCourseRow
            {
                CourseId = c.CourseId,
                Code = c.Code,
                Title = c.Title,
                CreditHours = c.CreditHours,
                Level = c.Level,
                Score = scores.TryGetValue(c.CourseId, out var myScore) ? myScore : 0,
                Semester = grades.TryGetValue(c.CourseId, out var gr) ? gr.Semester : c.Level,
                Grade = grades.TryGetValue(c.CourseId, out var gr2) ? gr2.Grade : (decimal?)null
            });
        }
        vm.DoneCredits = completed.Sum(c => c.CreditHours);
        vm.HasGrades = vm.Courses.Any(c => c.Grade.HasValue);

        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> SelfRate(int courseId, int score)
    {
        if (score < 1 || score > 5)
            return Fail("The score must be between 1 and 5 stars.", "Click one of the five stars.");

        var me = CurrentPersonId;
        try
        {
            var isCompleted = await _db.Students
                .Where(s => s.PersonId == me)
                .SelectMany(s => s.Courses)
                .AnyAsync(c => c.CourseId == courseId);
            if (!isCompleted)
                return Fail("You can only rate yourself in a course you completed.",
                            "Add the course to \"Completed courses\" in My student profile first.");

            var row = await _db.CourseSelfRatings.FirstOrDefaultAsync(x => x.StudentId == me && x.CourseId == courseId);
            var isNew = row == null;
            if (row == null)
            {
                _db.CourseSelfRatings.Add(new CourseSelfRating
                {
                    StudentId = me,
                    CourseId = courseId,
                    Score = score,
                    RatedAt = DateTime.Now
                });
            }
            else
            {
                row.Score = score;
                row.RatedAt = DateTime.Now;
            }
            await _db.SaveChangesAsync();

            return Json(new
            {
                ok = true,
                message = isNew ? "Saved. Your self-assessment was added to the chart." : "Updated. The chart now shows your new score.",
                score,
                label = GradeScale.Labels[score]
            });
        }
        catch (Exception ex) when (ex is DbUpdateException || ex is SqlException)
        {
            return Fail("The score could not be saved because of a database problem.", TablesMissingHint);
        }
    }

    private JsonResult Fail(string message, string hint) => Json(new { ok = false, message, hint });
}
