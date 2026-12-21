
// Component 1 - Student part:
//   "view my profile (program, department, faculty)"  -> Index    (ViewMyProfile)
//   "update semester / language level / CV"           -> Update      (UpdateStudentProfile)
//   "record a completed course"                       -> AddCourse      (AddCompletedCourse)
//   "add a skill"                                     -> AddSkill       (AddMySkill)
// SECURITY: the student id is ALWAYS CurrentPersonId (from the login cookie).not read from the form, so a student cannot edit another student's profile.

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

[Authorize(Roles = Roles.Student)]
public class StudentProfileController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public StudentProfileController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Index()
    {
        var me = CurrentPersonId;
        var profile = await _sp.QueryAsync("SELECT * FROM dbo.ViewMyProfile(@id)", new SqlParameter("@id", me));

       
        var completed = await _db.Students.Where(s => s.PersonId == me)
            .SelectMany(s => s.Courses)
            .OrderBy(c => c.Code)
            .Select(c => new SimpleRow(c.CourseId, c.Code + " - " + c.Title, c.CreditHours + " CH"))
            .ToListAsync();
        var skills = await _db.Students.Where(s => s.PersonId == me)
            .SelectMany(s => s.Skills)
            .OrderBy(k => k.Name)
            .Select(k => new SimpleRow(k.SkillId, k.Name, k.Category))
            .ToListAsync();

        var completedIds = completed.Select(c => c.Id).ToList();
        var skillIds = skills.Select(s => s.Id).ToList();

        var vm = new StudentProfileViewModel
        {
            Profile = profile.Rows.Count > 0 ? profile.Rows[0] : null,
            CompletedCourses = completed,
            Skills = skills,
            // Only offer what is not on the profile yet.
            CourseChoices = await _db.Courses.AsNoTracking()
                .Where(c => !completedIds.Contains(c.CourseId))
                .OrderBy(c => c.Code)
                .Select(c => new SelectListItem(c.Code + " - " + c.Title, c.CourseId.ToString()))
                .ToListAsync(),
            SkillChoices = await _db.Skills.AsNoTracking()
                .Where(k => !skillIds.Contains(k.SkillId))
                .OrderBy(k => k.Name)
                .Select(k => new SelectListItem(k.Name + (k.Category != null ? " (" + k.Category + ")" : ""), k.SkillId.ToString()))
                .ToListAsync()
        };
        return View(vm);
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> Update([Bind(Prefix = "Update")] UpdateStudentProfileForm form)
    {
        if (!ModelState.IsValid)
        {
            ShowError(ModelState.Values.SelectMany(v => v.Errors).First().ErrorMessage);
            return RedirectToAction(nameof(Index));
        }

        // Empty fields are sent as NULL -> the procedure keeps the current value.
        var result = await _sp.ExecAsync("dbo.UpdateStudentProfile",
            new SqlParameter("@person_id", CurrentPersonId),
            new SqlParameter("@current_semester", form.CurrentSemester),
            new SqlParameter("@language_level", Clean(form.LanguageLevel)),
            new SqlParameter("@cv", Clean(form.Cv)));
        ShowProcResult(result);
        return RedirectToAction(nameof(Index));
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> AddCourse(int? courseId)
    {
        if (courseId == null)
        {
            ShowError("No course was selected.", "Choose a course from the list, then press \"Add course\".");
            return RedirectToAction(nameof(Index));
        }
        var result = await _sp.ExecAsync("dbo.AddCompletedCourse",
            new SqlParameter("@student_id", CurrentPersonId),
            new SqlParameter("@course_id", courseId));
        ShowProcResult(result);
        return RedirectToAction(nameof(Index));
    }

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> AddSkill(int? skillId)
    {
        if (skillId == null)
        {
            ShowError("No skill was selected.", "Choose a skill from the list, then press \"Add skill\".");
            return RedirectToAction(nameof(Index));
        }
        var result = await _sp.ExecAsync("dbo.AddMySkill",
            new SqlParameter("@student_id", CurrentPersonId),
            new SqlParameter("@skill_id", skillId));
        ShowProcResult(result);
        return RedirectToAction(nameof(Index));
    }
}
