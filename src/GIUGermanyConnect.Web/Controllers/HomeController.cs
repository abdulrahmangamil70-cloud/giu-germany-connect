using System.Diagnostics;
using GIUGermanyConnect.Web.Data;
using GIUGermanyConnect.Web.Models;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.EntityFrameworkCore;

namespace GIUGermanyConnect.Web.Controllers;

public class HomeController : AppController
{
    private readonly GiuConnectContext _db;
    private readonly IWebHostEnvironment _env;

    private static readonly decimal[] SampleGermanGrades = { 1.0m, 1.3m, 1.7m, 2.0m, 2.3m, 2.7m, 3.0m };

    public HomeController(GiuConnectContext db, IWebHostEnvironment env)
    {
        _db = db;
        _env = env;
    }

    public async Task<IActionResult> Index()
    {
        var model = new HomeBannerViewModel();
        try
        {
            var partners = await _db.PartnerUniversities.AsNoTracking()
                .Select(p => new { p.Uni.Name, p.Uni.Country })
                .ToListAsync();
            model.Partners = partners.Count;
            model.Countries = partners.Select(p => p.Country).Distinct().Count();
            model.Courses = await _db.Courses.AsNoTracking().CountAsync();
            foreach (var p in partners.OrderBy(p => p.Name))
            {
                var slug = System.Text.RegularExpressions.Regex.Replace(p.Name.ToLowerInvariant(), "[^a-z0-9]+", "-").Trim('-');
                var file = Path.Combine(_env.WebRootPath, "img", "universities", slug + ".jpg");
                if (System.IO.File.Exists(file)) model.Logos.Add(new PartnerLogo(p.Name, slug));
            }
        }
        catch (Exception)
        {
        }

        if (User.IsInRole(Roles.Student))
        {
            await PopulateStudentGradesAsync(model);
        }

        return View(model);
    }

    private async Task PopulateStudentGradesAsync(HomeBannerViewModel model)
    {
        var me = CurrentPersonId;
        int programId = 0;

        try
        {
            var student = await _db.Students.AsNoTracking()
                .Where(s => s.PersonId == me)
                .Select(s => new { s.StudentNo, ProgramName = s.Program.Name, s.Gpa, s.ProgramId })
                .FirstOrDefaultAsync();
            if (student != null)
            {
                model.StudentNo = student.StudentNo;
                model.StudentProgram = student.ProgramName;
                model.StudentGpa = student.Gpa;
                programId = student.ProgramId;
            }
        }
        catch (Exception)
        {
        }

        // 1) Real per-course grades from Course_Grade
        try
        {
            var rows = await (
                from g in _db.CourseGrades.AsNoTracking()
                join c in _db.Courses.AsNoTracking() on g.CourseId equals c.CourseId
                where g.StudentId == me
                orderby g.Semester, c.Code
                select new HomeGradeRow(c.Code, c.Title, c.CreditHours, g.Semester, g.Grade, false)
            ).Take(8).ToListAsync();

            if (rows.Count > 0)
            {
                model.StudentGrades = rows;
                model.GradesAreEstimated = false;
                return;
            }
        }
        catch (Exception)
        {
        }

        // 2) Fallback: completed courses or program courses with generated German-scale grades
        try
        {
            var courses = await _db.Students.AsNoTracking()
                .Where(s => s.PersonId == me)
                .SelectMany(s => s.Courses)
                .Select(c => new { c.CourseId, c.Code, c.Title, c.CreditHours, c.Level })
                .OrderBy(c => c.Level)
                .ThenBy(c => c.Code)
                .Take(6)
                .ToListAsync();

            if (courses.Count == 0 && programId > 0)
            {
                courses = await _db.Courses.AsNoTracking()
                    .Where(c => c.ProgramId == programId)
                    .OrderBy(c => c.Level)
                    .ThenBy(c => c.Code)
                    .Select(c => new { c.CourseId, c.Code, c.Title, c.CreditHours, c.Level })
                    .Take(6)
                    .ToListAsync();
            }

            if (courses.Count == 0)
            {
                courses = await _db.Courses.AsNoTracking()
                    .OrderBy(c => c.Level)
                    .ThenBy(c => c.Code)
                    .Select(c => new { c.CourseId, c.Code, c.Title, c.CreditHours, c.Level })
                    .Take(6)
                    .ToListAsync();
            }

            if (courses.Count > 0)
            {
                var baseIdx = model.StudentGpa.HasValue
                    ? Math.Clamp((int)Math.Round((double)(model.StudentGpa.Value - 1.0m) * 2.0), 0, SampleGermanGrades.Length - 2)
                    : 2;

                model.StudentGrades = courses.Select((c, idx) =>
                {
                    var offset = ((me + c.CourseId * 3 + idx) % 3) - 1;
                    var gradeIdx = Math.Clamp(baseIdx + offset, 0, SampleGermanGrades.Length - 1);
                    return new HomeGradeRow(c.Code, c.Title, c.CreditHours, c.Level, SampleGermanGrades[gradeIdx], true);
                }).ToList();
                model.GradesAreEstimated = true;
                return;
            }
        }
        catch (Exception)
        {
        }

        // 3) Final fallback if database has no courses at all
        model.GradesAreEstimated = true;
        model.StudentGrades = new List<HomeGradeRow>
        {
            new("CSEN102", "Introduction to Programming", 6, 1, 1.3m, true),
            new("CSEN301", "Data Structures and Algorithms", 6, 3, 1.7m, true),
            new("CSEN401", "Databases I", 6, 4, 1.0m, true),
            new("CSEN503", "Computer Networks", 6, 5, 2.0m, true),
            new("CSEN901", "Machine Learning", 6, 7, 1.7m, true)
        };
    }

    [HttpGet]
    public async Task<IActionResult> QuickSearch(string? q)
    {
        var term = (q ?? "").Trim();
        if (term.Length < 2)
            return Json(Array.Empty<object>());

        var results = new List<object>();

        try
        {
            var unis = await _db.Universities.AsNoTracking()
                .Where(u => u.Name.Contains(term) || (u.City != null && u.City.Contains(term)) || u.Country.Contains(term))
                .OrderBy(u => u.Name)
                .Take(4)
                .Select(u => new
                {
                    kind = "University",
                    title = u.Name,
                    subtitle = (u.City != null ? u.City + ", " : "") + u.Country,
                    url = Url.Action("Index", "Universities", new { q = u.Name })
                })
                .ToListAsync();
            results.AddRange(unis);

            var courses = await _db.Courses.AsNoTracking()
                .Where(c => c.Code.Contains(term) || c.Title.Contains(term))
                .OrderBy(c => c.Code)
                .Take(4)
                .Select(c => new
                {
                    kind = "Course",
                    title = c.Code + " - " + c.Title,
                    subtitle = c.CreditHours + " CH · Level " + c.Level,
                    url = User.IsInRole(Roles.Student)
                        ? Url.Action("Index", "CourseFeedback")
                        : (User.IsInRole(Roles.SystemAdmin) ? Url.Action("Index", "Catalog") : Url.Action("Index", "Universities"))
                })
                .ToListAsync();
            results.AddRange(courses);

            if (User.IsInRole(Roles.Student))
            {
                var today = DateOnly.FromDateTime(DateTime.Today);
                var opps = await _db.Opportunities.AsNoTracking()
                    .Where(o => o.Title.Contains(term) || o.Type.Contains(term))
                    .Where(o => o.AppOpenDate <= today && o.AppCloseDate >= today)
                    .OrderBy(o => o.AppCloseDate)
                    .Take(4)
                    .Select(o => new
                    {
                        kind = "Opportunity",
                        title = o.Title,
                        subtitle = o.Type + " · Closes " + o.AppCloseDate.ToString("yyyy-MM-dd"),
                        url = Url.Action("Details", "Opportunities", new { id = o.OppId })
                    })
                    .ToListAsync();
                results.AddRange(opps);
            }

            if (User.IsInRole(Roles.SystemAdmin))
            {
                var people = await _db.People.AsNoTracking()
                    .Where(p => p.FullName.Contains(term) || p.Email.Contains(term))
                    .OrderBy(p => p.FullName)
                    .Take(3)
                    .Select(p => new
                    {
                        kind = "Person",
                        title = p.FullName,
                        subtitle = p.Email,
                        url = Url.Action("Person", "Admin", new { id = p.PersonId })
                    })
                    .ToListAsync();
                results.AddRange(people);
            }
        }
        catch (Exception)
        {
        }

        if (User.IsInRole(Roles.Student))
        {
            var doctorHits = new (string Key, string Name, string Sub)[]
            {
                ("caroline-sabty", "Dr. Caroline Sabty", "Databases doctor"),
                ("slim", "Prof. Dr. Slim Abdennadher", "President of GIU · Computer Science"),
                ("nada", "Dr. Nada Sharaf", "GIU doctor"),
                ("john", "Dr. John Zaki", "GIU doctor"),
                ("doaa", "Dr. Doaa Elsakout", "GIU doctor"),
                ("maggie", "Dr. Maggie Shamma", "GIU doctor")
            };
            foreach (var d in doctorHits.Where(x => x.Name.Contains(term, StringComparison.OrdinalIgnoreCase) || x.Sub.Contains(term, StringComparison.OrdinalIgnoreCase)))
            {
                results.Add(new
                {
                    kind = "Doctor",
                    title = d.Name,
                    subtitle = d.Sub,
                    url = Url.Action("Profile", "Doctors", new { id = d.Key })
                });
            }
        }

        return Json(results.Take(10));
    }

    [AllowAnonymous]
    [ResponseCache(Duration = 0, Location = ResponseCacheLocation.None, NoStore = true)]
    public IActionResult Error()
    {
        return View(new ErrorViewModel { RequestId = Activity.Current?.Id ?? HttpContext.TraceIdentifier });
    }
}
