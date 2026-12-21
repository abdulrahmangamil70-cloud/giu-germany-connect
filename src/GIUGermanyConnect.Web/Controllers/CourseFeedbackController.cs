
using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models.Db;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

public class CourseFeedbackController : AppController
{
    public static readonly string[] IssueCategories = { "Wrong content", "Broken file", "Wrong information", "Other" };

    private const string TablesMissingHint =
        "Run SQL/Course_Feedback.sql in the GIUGermanyConnect database (SSMS or Visual Studio), then reload this page.";

    private readonly GiuConnectContext _db;

    public CourseFeedbackController(GiuConnectContext db)
    {
        _db = db;
    }

    [Authorize(Roles = Roles.Student)]
    public async Task<IActionResult> Index()
    {
        var me = CurrentPersonId;
        var vm = new CourseFeedbackViewModel { Categories = IssueCategories };

        try
        {
            var ids = await MyCourseIdsAsync();
            var courses = await _db.Courses.AsNoTracking()
                .Where(c => ids.Contains(c.CourseId))
                .OrderBy(c => c.Code)
                .ToListAsync();

            var stats = await _db.CourseRatings.AsNoTracking()
                .Where(x => ids.Contains(x.CourseId))
                .GroupBy(x => x.CourseId)
                .Select(g => new { CourseId = g.Key, Avg = g.Average(x => (double)x.Rating), Count = g.Count() })
                .ToListAsync();

            var mine = await _db.CourseRatings.AsNoTracking()
                .Where(x => x.StudentId == me)
                .ToDictionaryAsync(x => x.CourseId, x => x.Rating);

            foreach (var c in courses)
            {
                var s = stats.FirstOrDefault(x => x.CourseId == c.CourseId);
                vm.Courses.Add(new CourseCardRow
                {
                    CourseId = c.CourseId,
                    Code = c.Code,
                    Title = c.Title,
                    CreditHours = c.CreditHours,
                    Level = c.Level,
                    Average = s == null ? 0 : s.Avg,
                    RatingCount = s == null ? 0 : s.Count,
                    MyRating = mine.TryGetValue(c.CourseId, out var myStars) ? myStars : 0
                });
            }

            var titles = courses.ToDictionary(c => c.CourseId, c => c.Code + " - " + c.Title);
            var issues = await _db.CourseIssues.AsNoTracking()
                .Where(i => i.StudentId == me)
                .OrderByDescending(i => i.ReportedAt)
                .ToListAsync();

            foreach (var i in issues)
            {
                vm.MyIssues.Add(new MyIssueRow
                {
                    IssueId = i.IssueId,
                    CourseText = titles.TryGetValue(i.CourseId, out var title) ? title : "Course #" + i.CourseId,
                    Category = i.Category,
                    Description = i.Description,
                    Status = i.Status,
                    ReportedAt = i.ReportedAt
                });
            }
        }
        catch (SqlException)
        {
            ShowError("The course feedback tables were not found in the database.", TablesMissingHint);
        }

        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken, Authorize(Roles = Roles.Student)]
    public async Task<IActionResult> Rate(int courseId, int rating)
    {
        if (rating < 1 || rating > 5)
            return Fail("The rating must be between 1 and 5 stars.", "Click one of the five stars.");

        try
        {
            if (!(await MyCourseIdsAsync()).Contains(courseId))
                return Fail("You can only rate courses of your own program or courses you completed.",
                            "Pick a course from your \"My courses\" list.");

            var me = CurrentPersonId;
            var existing = await _db.CourseRatings.FirstOrDefaultAsync(x => x.StudentId == me && x.CourseId == courseId);
            var isNew = existing == null;

            if (existing == null)
            {
                _db.CourseRatings.Add(new CourseRating
                {
                    StudentId = me,
                    CourseId = courseId,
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

            var all = await _db.CourseRatings.AsNoTracking()
                .Where(x => x.CourseId == courseId)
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

    [HttpPost, ValidateAntiForgeryToken, Authorize(Roles = Roles.Student)]
    public async Task<IActionResult> ReportIssue(int courseId, string? category, string? description)
    {
        description = (description ?? "").Trim();

        if (string.IsNullOrWhiteSpace(category) || !IssueCategories.Contains(category))
            return Fail("Please choose what kind of problem it is.", "Pick one option from the \"Issue type\" list.");
        if (description.Length < 10)
            return Fail("The description is too short (at least 10 characters are needed).",
                        "Write what is wrong and where you saw it, in at least 10 characters.");
        if (description.Length > 1000)
            return Fail("The description is too long (maximum 1000 characters).", "Shorten the text and send it again.");

        try
        {
            if (!(await MyCourseIdsAsync()).Contains(courseId))
                return Fail("You can only report issues of your own program's courses or courses you completed.",
                            "Pick a course from your \"My courses\" list.");

            var me = CurrentPersonId;
            var duplicate = await _db.CourseIssues.AnyAsync(i =>
                i.StudentId == me && i.CourseId == courseId && i.Status == "Open" && i.Description == description);
            if (duplicate)
                return Fail("You already sent this same report and it is still open.",
                            "Wait for the System Admin to resolve it, or describe a different problem.");

            _db.CourseIssues.Add(new CourseIssue
            {
                StudentId = me,
                CourseId = courseId,
                Category = category,
                Description = description,
                Status = "Open",
                ReportedAt = DateTime.Now
            });
            await _db.SaveChangesAsync();
        }
        catch (Exception ex) when (ex is DbUpdateException || ex is SqlException)
        {
            return Fail("The report could not be saved because of a database problem.", TablesMissingHint);
        }

        ShowSuccess("Your report was sent to the System Admin. Thank you for helping us improve the courses!");
        return Json(new { ok = true });
    }

    [Authorize(Roles = Roles.SystemAdmin)]
    public async Task<IActionResult> Issues(string? status)
    {
        var filter = status == "Open" || status == "Resolved" ? status : "";
        var vm = new CourseIssuesViewModel { Filter = filter };

        try
        {
            var query = _db.CourseIssues.AsNoTracking().AsQueryable();
            if (filter != "") query = query.Where(i => i.Status == filter);

            var issues = await query
                .OrderBy(i => i.Status == "Open" ? 0 : 1)
                .ThenByDescending(i => i.ReportedAt)
                .ToListAsync();

            var courseIds = issues.Select(i => i.CourseId).Distinct().ToList();
            var studentIds = issues.Select(i => i.StudentId).Distinct().ToList();

            var courseNames = await _db.Courses.AsNoTracking()
                .Where(c => courseIds.Contains(c.CourseId))
                .ToDictionaryAsync(c => c.CourseId, c => c.Code + " - " + c.Title);
            var studentNames = await _db.People.AsNoTracking()
                .Where(p => studentIds.Contains(p.PersonId))
                .ToDictionaryAsync(p => p.PersonId, p => p.FullName);

            foreach (var i in issues)
            {
                vm.Issues.Add(new AdminIssueRow
                {
                    IssueId = i.IssueId,
                    CourseText = courseNames.TryGetValue(i.CourseId, out var courseName) ? courseName : "Course #" + i.CourseId,
                    StudentName = studentNames.TryGetValue(i.StudentId, out var studentName) ? studentName : "Student #" + i.StudentId,
                    Category = i.Category,
                    Description = i.Description,
                    Status = i.Status,
                    ReportedAt = i.ReportedAt
                });
            }

            var summary = await _db.CourseRatings.AsNoTracking()
                .GroupBy(x => x.CourseId)
                .Select(g => new { CourseId = g.Key, Avg = g.Average(x => (double)x.Rating), Count = g.Count() })
                .ToListAsync();
            var summaryIds = summary.Select(s => s.CourseId).ToList();
            var summaryNames = await _db.Courses.AsNoTracking()
                .Where(c => summaryIds.Contains(c.CourseId))
                .ToDictionaryAsync(c => c.CourseId, c => c.Code + " - " + c.Title);

            vm.Ratings = summary
                .Select(s => new CourseRatingSummaryRow
                {
                    CourseText = summaryNames.TryGetValue(s.CourseId, out var summaryName) ? summaryName : "Course #" + s.CourseId,
                    Average = Math.Round(s.Avg, 1),
                    Count = s.Count
                })
                .OrderByDescending(r => r.Average)
                .ThenBy(r => r.CourseText)
                .ToList();
        }
        catch (SqlException)
        {
            ShowError("The course feedback tables were not found in the database.", TablesMissingHint);
        }

        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken, Authorize(Roles = Roles.SystemAdmin)]
    public async Task<IActionResult> SetIssueStatus(int id, string? status, string? filter)
    {
        if (status != "Open" && status != "Resolved")
        {
            ShowError("The new status is not valid.", "Use the \"Mark resolved\" or \"Reopen\" button.");
            return RedirectToAction(nameof(Issues), new { status = filter });
        }

        var issue = await _db.CourseIssues.FirstOrDefaultAsync(i => i.IssueId == id);
        if (issue == null)
        {
            ShowError("That report does not exist (it may have been removed).", "Reload the list and try again.");
            return RedirectToAction(nameof(Issues), new { status = filter });
        }

        if (issue.Status == status)
        {
            ShowError("The report already has the status \"" + status + "\".", "Reload the list to see the current status.");
            return RedirectToAction(nameof(Issues), new { status = filter });
        }

        issue.Status = status;
        await _db.SaveChangesAsync();
        ShowSuccess("Report #" + id + " is now \"" + status + "\".");
        return RedirectToAction(nameof(Issues), new { status = filter });
    }

    private async Task<List<int>> MyCourseIdsAsync()
    {
        var me = CurrentPersonId;
        var programId = await _db.Students.Where(s => s.PersonId == me)
            .Select(s => s.ProgramId).FirstOrDefaultAsync();
        var inProgram = await _db.Courses.Where(c => c.ProgramId == programId)
            .Select(c => c.CourseId).ToListAsync();
        var completed = await _db.Students.Where(s => s.PersonId == me)
            .SelectMany(s => s.Courses).Select(c => c.CourseId).ToListAsync();
        return inProgram.Union(completed).ToList();
    }

    private JsonResult Fail(string message, string hint) => Json(new { ok = false, message, hint });
}
