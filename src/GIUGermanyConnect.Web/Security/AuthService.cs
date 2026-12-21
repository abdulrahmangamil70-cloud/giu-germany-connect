

using System.Data;
using System.Security.Claims;
using GIUGermanyConnect.Web.Services;
using Microsoft.AspNetCore.Authentication;
using Microsoft.AspNetCore.Authentication.Cookies;
using Microsoft.AspNetCore.Identity;
using Microsoft.Data.SqlClient;

namespace GIUGermanyConnect.Web.Security;


public class AuthService
{
    // PasswordHasher (built into ASP.NET Core) = PBKDF2 with a random salt and many iterations. The salt is stored INSIDE the hash string, so one column is enough.

    private static readonly PasswordHasher<object> Hasher = new();
    private static readonly object HashUser = new();

    private readonly StoredProcedureRunner _sp;

    public AuthService(StoredProcedureRunner sp) => _sp = sp;

    public static string HashPassword(string password) => Hasher.HashPassword(HashUser, password);

    public static bool VerifyPassword(string hash, string password) =>
        Hasher.VerifyHashedPassword(HashUser, hash, password) != PasswordVerificationResult.Failed;

    /// <summary>Calls dbo.UserLogin and returns the single row, or null if the email is unknown.</summary>
    public async Task<DataRow?> GetLoginRowAsync(string email)
    {
        var table = await _sp.ExecQueryAsync("dbo.UserLogin", new SqlParameter("@email", email));
        return table.Rows.Count == 1 ? table.Rows[0] : null;
    }

    /// <summary>
    /// Turns the UserLogin row into a ClaimsPrincipal. A "claim" is one fact about the
    /// user (id, name, a role) that is written into the encrypted login cookie and
    /// sent back by the browser with every request. [Authorize(Roles = ...)] reads
    /// the role claims, which is how each user only sees the pages of their own role(s).
    /// </summary>
    public static ClaimsPrincipal BuildPrincipal(DataRow row)
    {
        var claims = new List<Claim>
        {
            new(AppClaims.PersonId, row["person_id"].ToString()!),
            new(ClaimTypes.Name, (string)row["full_name"]),
            new(ClaimTypes.Email, (string)row["email"]),
        };
        if (row["profile_picture"] is string pic)
            claims.Add(new Claim(AppClaims.ProfilePicture, pic));
        if (row["interviewer_id"] is int interviewerId)
            claims.Add(new Claim(AppClaims.InterviewerId, interviewerId.ToString()));

        void AddRole(string role) => claims.Add(new Claim(ClaimTypes.Role, role));
        if ((bool)row["is_system_admin"]) AddRole(Roles.SystemAdmin);
        if ((bool)row["is_student"]) AddRole(Roles.Student);
        if ((bool)row["is_giu_academic"])
        {
            AddRole(Roles.GIUAcademic);
            AddRole(Roles.CooperationCoordinator);
            AddRole(Roles.ProgramCoordinator);
        }
        if ((bool)row["is_partner_professor"]) AddRole(Roles.PartnerProfessor);
        if ((bool)row["is_company_rep"]) AddRole(Roles.CompanyRep);
        if ((bool)row["is_topic_provider"]) AddRole(Roles.TopicProvider);
        if (row["interviewer_id"] is int) AddRole(Roles.Interviewer);

        var identity = new ClaimsIdentity(claims, CookieAuthenticationDefaults.AuthenticationScheme);
        return new ClaimsPrincipal(identity);
    }

    /// <summary>Writes the login cookie.</summary>
    public static Task SignInAsync(HttpContext http, DataRow row) =>
        http.SignInAsync(CookieAuthenticationDefaults.AuthenticationScheme, BuildPrincipal(row));
}
