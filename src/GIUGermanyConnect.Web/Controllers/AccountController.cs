// General Component items covered here:
//   a) System Admins register their personal account   
//   c) All users log in and log out                      
//   Bonus 1) Users upload a profile picture         

using System.Data;
using GIUGermanyConnect.Web.Models.ViewModels;
using GIUGermanyConnect.Web.Security;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Authorization;
using Microsoft.AspNetCore.Mvc;
using Microsoft.Data.SqlClient;

namespace GIUGermanyConnect.Web.Controllers;

public class AccountController : AppController
{
    private readonly StoredProcedureRunner _sp;
    private readonly AuthService _auth;
    private readonly IWebHostEnvironment _env;

    public AccountController(StoredProcedureRunner sp, AuthService auth, IWebHostEnvironment env)
    {
        _sp = sp;
        _auth = auth;
        _env = env;
    }

    // ================================================================ LOGIN
    [AllowAnonymous]
    [HttpGet]
    public IActionResult Login(string? returnUrl = null)
    {
        if (User.Identity?.IsAuthenticated == true) return RedirectToAction("Index", "Home");
        return View(new LoginViewModel { ReturnUrl = returnUrl });
    }

    [AllowAnonymous]
    [HttpPost]
    [ValidateAntiForgeryToken]   // blocks forms posted from other websites (CSRF)
    public async Task<IActionResult> Login(LoginViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        DataRow? row = await _auth.GetLoginRowAsync(vm.Email.Trim());

        
        const string wrongCredentials = "Wrong email or password.";
        const string wrongCredentialsHint = "Check the spelling of your email and password (passwords are case-sensitive) and try again.";

        if (row == null)
        {
            ShowError(wrongCredentials, wrongCredentialsHint);
            return View(vm);
        }
        if (row["password_hash"] is not string hash)
        {
            // Person exists (e.g. created in Milestone 2 sample data) but was never given a password.
            ShowError("This account has no password yet.",
                      "Ask a System Admin to open your profile (People list) and set a password for you.");
            return View(vm);
        }
        if (!AuthService.VerifyPassword(hash, vm.Password))
        {
            ShowError(wrongCredentials, wrongCredentialsHint);
            return View(vm);
        }

        
        var status = (string)row["account_status"];
        if (status != "Active")
        {
            ShowError($"Your account is {status}.",
                      "Contact a System Admin and ask them to activate your account.");
            return View(vm);
        }

        await AuthService.SignInAsync(HttpContext, row);
        ShowSuccess($"Welcome back, {row["full_name"]}!");

        // Url.IsLocalUrl prevents an "open redirect" to a malicious external site.
        if (!string.IsNullOrEmpty(vm.ReturnUrl) && Url.IsLocalUrl(vm.ReturnUrl))
            return Redirect(vm.ReturnUrl);
        return RedirectToAction("Index", "Home");
    }

    // =============================================================== LOGOUT
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Logout()
    {
        await HttpContext.SignOutAsync(CookieAuthenticationDefaults.AuthenticationScheme);
        ShowSuccess("You have been logged out.");
        return RedirectToAction(nameof(Login));
    }

    // ===================================================== REGISTER (ADMIN)
    [AllowAnonymous]
    [HttpGet]
    public IActionResult Register() => View(new RegisterAdminViewModel());

    [AllowAnonymous]
    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> Register(RegisterAdminViewModel vm)
    {
        if (!ModelState.IsValid) return View(vm);

        // The password is hashed HERE
        var newId = new SqlParameter("@new_person_id", SqlDbType.Int) { Direction = ParameterDirection.Output };
        var result = await _sp.ExecAsync("dbo.RegisterSystemAdmin",
            new SqlParameter("@full_name", vm.FullName.Trim()),
            new SqlParameter("@email", vm.Email.Trim()),
            new SqlParameter("@phone", string.IsNullOrWhiteSpace(vm.Phone) ? null : vm.Phone.Trim()),
            new SqlParameter("@password_hash", AuthService.HashPassword(vm.Password)),
            newId);

        if (newId.Value is not int)
        {
            ShowError(result.Message);
            return View(vm);
        }

        // Log the new admin in straight away.
        var row = await _auth.GetLoginRowAsync(vm.Email.Trim());
        if (row != null) await AuthService.SignInAsync(HttpContext, row);
        ShowSuccess($"Your System Admin account was created (person ID {newId.Value}). You are now logged in.");
        return RedirectToAction("Index", "Home");
    }

    // ======================================================== ACCESS DENIED
    [AllowAnonymous]
    public IActionResult AccessDenied() => View();

    // ============================================ MY PROFILE + PICTURE (BONUS)
    [HttpGet]
    public async Task<IActionResult> MyProfile()
    {
        var info = await _sp.QueryAsync("SELECT * FROM dbo.ViewPersonInfo(@id)", new SqlParameter("@id", CurrentPersonId));
        if (info.Rows.Count == 0) return NotFound();
        return View(new PersonDetailsViewModel { Info = info.Rows[0], IsMe = true });
    }

    private static readonly string[] AllowedImageTypes = [".jpg", ".jpeg", ".png", ".gif", ".webp"];
    private const long MaxImageBytes = 2 * 1024 * 1024; // 2 MB

    [HttpPost]
    [ValidateAntiForgeryToken]
    public async Task<IActionResult> UploadPicture(IFormFile? picture)
    {
        // Validate BEFORE saving anything: never trust an uploaded file.
        if (picture == null || picture.Length == 0)
        {
            ShowError("No file was selected.", "Click 'Choose file', pick an image and press Upload.");
            return RedirectToAction(nameof(MyProfile));
        }
        var extension = Path.GetExtension(picture.FileName).ToLowerInvariant();
        if (!AllowedImageTypes.Contains(extension) || !picture.ContentType.StartsWith("image/"))
        {
            ShowError("Only image files can be used as a profile picture.", "Choose a .jpg, .png, .gif or .webp file.");
            return RedirectToAction(nameof(MyProfile));
        }
        if (picture.Length > MaxImageBytes)
        {
            ShowError("The image is larger than 2 MB.", "Resize or compress the image and upload it again.");
            return RedirectToAction(nameof(MyProfile));
        }

        // We choose the file name ourselves (never use the user's file name)
        var folder = Path.Combine(_env.WebRootPath, "uploads", "profiles");
        Directory.CreateDirectory(folder);
        var fileName = $"{CurrentPersonId}_{Guid.NewGuid():N}{extension}";
        await using (var stream = System.IO.File.Create(Path.Combine(folder, fileName)))
            await picture.CopyToAsync(stream);

        var relativePath = $"/uploads/profiles/{fileName}";
        var result = await _sp.ExecAsync("dbo.UpdateProfilePicture",
            new SqlParameter("@person_id", CurrentPersonId),
            new SqlParameter("@profile_picture", relativePath));

        if (result.LooksLikeError)
        {
            ShowError(result.Message);
            return RedirectToAction(nameof(MyProfile));
        }

        // Re-issue the login cookie so the new picture appears in the navigation bar.
        var row = await _auth.GetLoginRowAsync(User.FindFirst(System.Security.Claims.ClaimTypes.Email)!.Value);
        if (row != null) await AuthService.SignInAsync(HttpContext, row);
        ShowSuccess("Your profile picture was updated.");
        return RedirectToAction(nameof(MyProfile));
    }
}
