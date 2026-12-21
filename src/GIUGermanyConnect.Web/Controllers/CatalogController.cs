// Component 1 - System Admin part:
//   "add a new academic program"      -> AddProgram        
//   "add a new course"                -> AddCourse           
//   "add a new partner university"    -> AddPartnerUniversity 

// Index only LISTS what exists , so the admin can see the result.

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

[Authorize(Roles = Roles.SystemAdmin)]
public class CatalogController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public CatalogController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    public async Task<IActionResult> Index()
    {
        var vm = new CatalogViewModel
        {
            Programs = await _db.Programs.AsNoTracking().OrderBy(p => p.Name)
                .Select(p => new ProgramRow(p.ProgramId, p.Name, p.DegreeLevel, p.TotalCreditHours,
                                            p.Dept.Name, p.Dept.Faculty.Name, p.Courses.Count))
                .ToListAsync(),
            Courses = await _db.Courses.AsNoTracking().OrderBy(c => c.Code)
                .Select(c => new CourseRow(c.CourseId, c.Code, c.Title, c.CreditHours, c.Level, c.Program.Name))
                .ToListAsync(),
            Universities = await _db.PartnerUniversities.AsNoTracking().OrderBy(u => u.Uni.Name)
                .Select(u => new PartnerUniRow(u.UniId, u.Uni.Name, u.Uni.Country, u.Uni.City, u.PartnershipStatus, u.ContactInfo))
                .ToListAsync()
        };
        return View(vm);
    }

    // ---------------------------------------------------------------- program
    [HttpGet]
    public async Task<IActionResult> AddProgram() => View(await Fill(new AddProgramViewModel()));

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> AddProgram(AddProgramViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.AddProgram",
            new SqlParameter("@name", vm.Name.Trim()),
            new SqlParameter("@degree_level", vm.DegreeLevel),
            new SqlParameter("@total_credit_hours", vm.TotalCreditHours),
            new SqlParameter("@description", Clean(vm.Description)),
            new SqlParameter("@dept_id", vm.DeptId));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Index));
    }

    // ---------------------------------------------------------------- course
    [HttpGet]
    public async Task<IActionResult> AddCourse(int? programId) =>
        View(await Fill(new AddCourseViewModel { ProgramId = programId }));

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> AddCourse(AddCourseViewModel vm)
    {
        if (!ModelState.IsValid) return View(await Fill(vm));

        var result = await _sp.ExecAsync("dbo.AddCourse",
            new SqlParameter("@code", vm.Code.Trim()),
            new SqlParameter("@title", vm.Title.Trim()),
            new SqlParameter("@credit_hours", vm.CreditHours),
            new SqlParameter("@level", vm.Level),
            new SqlParameter("@program_id", vm.ProgramId));

        if (!ShowProcResult(result)) return View(await Fill(vm));
        return RedirectToAction(nameof(Index));
    }

    // ------------------------------------------------------- partner university
    [HttpGet]
    public IActionResult AddPartnerUniversity() => View(new AddPartnerUniversityViewModel());

    [HttpPost, ValidateAntiForgeryToken]
    public async Task<IActionResult> AddPartnerUniversity(AddPartnerUniversityViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        var result = await _sp.ExecAsync("dbo.AddPartnerUniversity",
            new SqlParameter("@name", vm.Name.Trim()),
            new SqlParameter("@country", vm.Country.Trim()),
            new SqlParameter("@city", Clean(vm.City)),
            new SqlParameter("@description", Clean(vm.Description)),
            new SqlParameter("@partnership_status", vm.PartnershipStatus),
            new SqlParameter("@contact_info", Clean(vm.ContactInfo)));

        if (!ShowProcResult(result)) return View(vm);
        return RedirectToAction(nameof(Index));
    }

    // ------------------------------------------------------------ drop-downs
    private async Task<AddProgramViewModel> Fill(AddProgramViewModel vm)
    {
        vm.Departments = await _db.Departments.AsNoTracking().OrderBy(d => d.Name)
            .Select(d => new SelectListItem($"{d.Name} ({d.Faculty.Name})", d.DeptId.ToString()))
            .ToListAsync();
        return vm;
    }

    private async Task<AddCourseViewModel> Fill(AddCourseViewModel vm)
    {
        vm.Programs = await _db.Programs.AsNoTracking().OrderBy(p => p.Name)
            .Select(p => new SelectListItem($"{p.Name} ({p.DegreeLevel})", p.ProgramId.ToString()))
            .ToListAsync();
        return vm;
    }
}
