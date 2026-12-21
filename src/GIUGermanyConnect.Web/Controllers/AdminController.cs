
// General Component items covered here
//   b) add students, GIU academics, partner professors, company rep
//   d) view the complete information of any person                   
//   e) activate, deactivate or suspend an account   


using System.Data;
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
public class AdminController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly GiuConnectContext _db;

    public AdminController(StoredProcedureRunner sp, GiuConnectContext db)
    {
        _sp = sp;
        _db = db;
    }

    // ============================================================ DASHBOARD
    public async Task<IActionResult> Index()
    {
        var vm = new AdminHomeViewModel
        {
            Stats = await _sp.QueryAsync("SELECT * FROM dbo.GetUserStatsByRole()"),
            TotalPeople = await _db.People.CountAsync(),
            WithoutLogin = await _db.People.CountAsync(p => p.UserAccount == null)
        };
        return View(vm);
    }

    // =============================================== LIST + VIEW PERSON
  
    public async Task<IActionResult> People(string? search, string? role, string? status)
    {
        var query = _db.People.AsNoTracking().AsQueryable();

        if (!string.IsNullOrWhiteSpace(search))
        {
            var s = search.Trim();
            query = query.Where(p => p.FullName.Contains(s) || p.Email.Contains(s) || p.PersonId.ToString() == s);
        }
        if (!string.IsNullOrEmpty(status)) query = query.Where(p => p.AccountStatus == status);
        query = role switch
        {
            Roles.SystemAdmin => query.Where(p => p.SystemAdmin != null),
            Roles.Student => query.Where(p => p.Student != null),
            Roles.GIUAcademic => query.Where(p => p.GiuAcademic != null),
            Roles.PartnerProfessor => query.Where(p => p.PartnerProfessor != null),
            Roles.CompanyRep => query.Where(p => p.CompanyRep != null),
            _ => query
        };

        
        var people = await query
            .OrderBy(p => p.PersonId)
            .Select(p => new
            {
                p.PersonId, p.FullName, p.Email, p.AccountStatus,
                IsAdmin = p.SystemAdmin != null, IsStudent = p.Student != null,
                IsAcademic = p.GiuAcademic != null, IsPartner = p.PartnerProfessor != null,
                IsRep = p.CompanyRep != null, HasLogin = p.UserAccount != null
            })
            .ToListAsync();

        var vm = new PeopleListViewModel
        {
            Search = search, Role = role, Status = status,
            People = people.Select(p => new PersonListItem
            {
                PersonId = p.PersonId, FullName = p.FullName, Email = p.Email,
                AccountStatus = p.AccountStatus, HasLogin = p.HasLogin,
                Roles = new[]
                {
                    p.IsAdmin ? Roles.SystemAdmin : null, p.IsStudent ? Roles.Student : null,
                    p.IsAcademic ? Roles.GIUAcademic : null, p.IsPartner ? Roles.PartnerProfessor : null,
                    p.IsRep ? Roles.CompanyRep : null
                }.Where(r => r != null).Select(r => r!).ToList()
            }).ToList()
        };
        return View(vm);
    }

    public async Task<IActionResult> Person(int id)
    {

        DataTable info = await _sp.QueryAsync("SELECT * FROM dbo.ViewPersonInfo(@id)", new SqlParameter("@id", id));
        if (info.Rows.Count == 0)
        {
            ShowError($"Person {id} does not exist.", "Pick the person from the People list.");
            return RedirectToAction(nameof(People));
        }
        return View(new PersonDetailsViewModel { Info = info.Rows[0], IsMe = id == CurrentPersonId });
    }

    // ============================================ACTIVATE / DEACTIVATE / SUSPEND
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> SetStatus(int id, string status)
    {
        // Business rule added in the UI: an admin cannot lock themselves out.
        if (id == CurrentPersonId)
        {
            ShowError("You cannot change the status of your own account.",
                      "Ask another System Admin to do it if it is really needed.");
            return RedirectToAction(nameof(Person), new { id });
        }

        var result = await _sp.ExecAsync("dbo.UpdateAccountStatus",
            new SqlParameter("@person_id", id),
            new SqlParameter("@account_status", status));

        // Reliable success check: read the row back and compare.
        var newStatus = await _db.People.AsNoTracking()
            .Where(p => p.PersonId == id).Select(p => p.AccountStatus).FirstOrDefaultAsync();
        ShowProcResult(result, newStatus == status && !result.LooksLikeError);
        return RedirectToAction(nameof(Person), new { id });
    }

    
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> ResetPassword(ResetPasswordViewModel vm)
    {
        if (!ModelState.IsValid)
        {
            ShowError(ModelState.Values.SelectMany(v => v.Errors).First().ErrorMessage,
                      "Enter a password with at least 8 characters.");
            return RedirectToAction(nameof(Person), new { id = vm.PersonId });
        }
        var ok = await SetPasswordAsync(vm.PersonId, vm.NewPassword);
        if (ok) ShowSuccess($"The password of person {vm.PersonId} was set. Give it to the user so they can log in.");
        return RedirectToAction(nameof(Person), new { id = vm.PersonId });
    }

    // =====================================================  ADD ACCOUNTS


    // ---------- Student
    [HttpGet]
    public async Task<IActionResult> AddStudent() => View(await FillStudentLists(new AddStudentViewModel()));

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> AddStudent(AddStudentViewModel vm)
    {
        if (!ModelState.IsValid) return View(await FillStudentLists(vm));

        var result = await _sp.ExecAsync("dbo.AddStudent",
            new SqlParameter("@full_name", vm.FullName.Trim()),
            new SqlParameter("@email", vm.Email.Trim()),
            new SqlParameter("@phone", Clean(vm.Phone)),
            new SqlParameter("@student_no", vm.StudentNo.Trim()),
            new SqlParameter("@current_semester", vm.CurrentSemester),
            new SqlParameter("@gpa", vm.Gpa),
            new SqlParameter("@language_level", Clean(vm.LanguageLevel)),
            new SqlParameter("@cv", Clean(vm.Cv)),
            new SqlParameter("@program_id", vm.ProgramId));

        var newId = await FinishAccountAsync(result, vm);
        if (newId == null) return View(await FillStudentLists(vm));
        return RedirectToAction(nameof(Person), new { id = newId });
    }

    // ---------- GIU academic
    [HttpGet]
    public async Task<IActionResult> AddAcademic() => View(await FillAcademicLists(new AddAcademicViewModel()));

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> AddAcademic(AddAcademicViewModel vm)
    {
        if (!ModelState.IsValid) return View(await FillAcademicLists(vm));

        var result = await _sp.ExecAsync("dbo.AddGIUAcademic",
            new SqlParameter("@full_name", vm.FullName.Trim()),
            new SqlParameter("@email", vm.Email.Trim()),
            new SqlParameter("@phone", Clean(vm.Phone)),
            new SqlParameter("@academic_rank", vm.AcademicRank.Trim()),
            new SqlParameter("@dept_id", vm.DeptId));

        var newId = await FinishAccountAsync(result, vm);
        if (newId == null) return View(await FillAcademicLists(vm));
        return RedirectToAction(nameof(Person), new { id = newId });
    }

    // ---------- Partner professor
    [HttpGet]
    public async Task<IActionResult> AddPartnerProfessor() => View(await FillPartnerLists(new AddPartnerProfessorViewModel()));

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> AddPartnerProfessor(AddPartnerProfessorViewModel vm)
    {
        if (!ModelState.IsValid) return View(await FillPartnerLists(vm));

        var result = await _sp.ExecAsync("dbo.AddPartnerProfessor",
            new SqlParameter("@full_name", vm.FullName.Trim()),
            new SqlParameter("@email", vm.Email.Trim()),
            new SqlParameter("@phone", Clean(vm.Phone)),
            new SqlParameter("@title", Clean(vm.Title)),
            new SqlParameter("@pdept_id", vm.PdeptId));

        var newId = await FinishAccountAsync(result, vm);
        if (newId == null) return View(await FillPartnerLists(vm));
        return RedirectToAction(nameof(Person), new { id = newId });
    }

    // ---------- Company representative
    [HttpGet]
    public IActionResult AddCompanyRep() => View(new AddCompanyRepViewModel());

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> AddCompanyRep(AddCompanyRepViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        var result = await _sp.ExecAsync("dbo.AddCompanyRep",
            new SqlParameter("@full_name", vm.FullName.Trim()),
            new SqlParameter("@email", vm.Email.Trim()),
            new SqlParameter("@phone", Clean(vm.Phone)),
            new SqlParameter("@company_name", vm.CompanyName.Trim()),
            new SqlParameter("@sector", Clean(vm.Sector)),
            new SqlParameter("@position", Clean(vm.Position)),
            new SqlParameter("@location", Clean(vm.Location)));

        var newId = await FinishAccountAsync(result, vm);
        if (newId == null) return View(vm);
        return RedirectToAction(nameof(Person), new { id = newId });
    }

    // ============================================================= HELPERS

    /// <summary>
    /// Steps 3 + 4 of the pattern above. Returns the new person_id, or null on failure
    /// (in that case the error banner is already set).
    /// Why look the email up instead of trusting the message? The Add* procedures
    /// refuse duplicate emails, so "a Person with this email now exists" proves the
    /// INSERT committed. Text messages can change; the data cannot lie.
    /// </summary>
    private async Task<int?> FinishAccountAsync(ProcResult result, NewAccountViewModel vm)
    {
        var email = vm.Email.Trim();
        var newId = result.LooksLikeError
            ? null
            : await _db.People.AsNoTracking().Where(p => p.Email == email)
                              .Select(p => (int?)p.PersonId).FirstOrDefaultAsync();
        if (newId == null)
        {
            ShowError(result.Message.Length > 0 ? result.Message : "The account could not be created.");
            return null;
        }
        if (!await SetPasswordAsync(newId.Value, vm.Password)) return newId; // error banner already set
        ShowSuccess($"{result.Message.TrimEnd('.')}. The account can now log in with {email} and the password you chose.");
        return newId;
    }

    private async Task<bool> SetPasswordAsync(int personId, string password)
    {
        var success = new SqlParameter("@success", SqlDbType.Bit) { Direction = ParameterDirection.Output };
        var result = await _sp.ExecAsync("dbo.SetAccountPassword",
            new SqlParameter("@person_id", personId),
            new SqlParameter("@password_hash", AuthService.HashPassword(password)),
            success);
        if (success.Value is true) return true;
        ShowError(result.Message, "Open the person from the People list and use 'Set password' to try again.");
        return false;
    }

    // Drop-down lists. Users choose from existing rows instead of typing IDs, which
    // prevents most "X doesn't exist" errors before they happen.
    private async Task<AddStudentViewModel> FillStudentLists(AddStudentViewModel vm)
    {
        vm.Programs = await _db.Programs.AsNoTracking().OrderBy(p => p.Name)
            .Select(p => new SelectListItem($"{p.Name} ({p.DegreeLevel})", p.ProgramId.ToString()))
            .ToListAsync();
        return vm;
    }

    private async Task<AddAcademicViewModel> FillAcademicLists(AddAcademicViewModel vm)
    {
        vm.Departments = await _db.Departments.AsNoTracking().OrderBy(d => d.Name)
            .Select(d => new SelectListItem($"{d.Name} — {d.Faculty.Name}", d.DeptId.ToString()))
            .ToListAsync();
        return vm;
    }

    private async Task<AddPartnerProfessorViewModel> FillPartnerLists(AddPartnerProfessorViewModel vm)
    {
        vm.PartnerDepartments = await _db.PartnerDepartments.AsNoTracking()
            .OrderBy(d => d.PartnerUni.Uni.Name).ThenBy(d => d.Name)
            .Select(d => new SelectListItem($"{d.PartnerUni.Uni.Name} — {d.Name}", d.PdeptId.ToString()))
            .ToListAsync();
        return vm;
    }
}
